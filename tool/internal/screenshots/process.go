package screenshots

import (
	"bufio"
	"bytes"
	"context"
	"errors"
	"fmt"
	"io"
	"os"
	"os/exec"
	"path/filepath"
	"strings"
	"sync"
	"sync/atomic"
	"syscall"
	"time"
)

// Error 消息仅包含可公开的本地受控元数据。
type Error string

func (e Error) Error() string { return string(e) }

func require(condition bool, message string) error {
	if condition {
		return nil
	}
	return Error(message)
}

// run 在超时时间限制内执行命令并返回标准输出。
func run(timeout time.Duration, args ...string) (string, error) {
	ctx, cancel := context.WithTimeout(context.Background(), timeout)
	defer cancel()
	command := exec.CommandContext(ctx, args[0], args[1:]...)
	var stdout bytes.Buffer
	command.Stdout, command.Stderr = &stdout, io.Discard
	err := command.Run()
	if ctx.Err() != nil {
		return "", errors.New("command timed out")
	}
	var exit *exec.ExitError
	if err != nil && !errors.As(err, &exit) {
		return "", errors.New("command could not start")
	}
	code := command.ProcessState.ExitCode()
	if err := require(code == 0, fmt.Sprintf("%s operation failed (exit=%d)", filepath.Base(args[0]), code)); err != nil {
		return "", err
	}
	return stdout.String(), nil
}

func run120(args ...string) (string, error) { return run(120*time.Second, args...) }

// cleanupStep 表示带固定公开标签的单个受限清理步骤。
type cleanupStep struct {
	label  string
	action func() error
}

// cleanup 会依次尝试所有清理步骤，并仅报告失败步骤的标签；若已有主错误待返回，则将清理失败信息输出到标准错误。
func cleanup(steps []cleanupStep, primary error, stderr io.Writer) error {
	var failures []string
	for _, step := range steps {
		if err := step.action(); err != nil {
			failures = append(failures, step.label)
		}
	}
	if len(failures) == 0 {
		return primary
	}
	message := "Cleanup failed: " + strings.Join(failures, ", ") + "; details kept private"
	if primary != nil {
		fmt.Fprintln(stderr, message)
		return primary
	}
	return Error(message)
}

// privateProcess 读取可能含认证信息的调试进程输出，且不向公开日志打印。
type privateProcess struct {
	command *exec.Cmd
	stdin   io.WriteCloser
	stdout  *os.File
	exited  atomic.Bool
	done    chan struct{}
	read    chan struct{}
	// 读取协程将每行输出暂存在无界队列中，避免无人等待输出时子进程因管道写满而阻塞。
	mutex  sync.Mutex
	queue  []string
	eof    bool
	notify chan struct{}
}

func (p *privateProcess) push(line string, eof bool) {
	p.mutex.Lock()
	if eof {
		p.eof = true
	} else {
		p.queue = append(p.queue, line)
	}
	p.mutex.Unlock()
	select {
	case p.notify <- struct{}{}:
	default:
	}
}

// next 返回队列中的下一行；队列为空时 ok 为 false，输出关闭且全部消费完后 end 为 true。
func (p *privateProcess) next() (line string, ok, end bool) {
	p.mutex.Lock()
	defer p.mutex.Unlock()
	if len(p.queue) > 0 {
		line, p.queue = p.queue[0], p.queue[1:]
		return line, true, false
	}
	return "", false, p.eof
}

func startPrivate(args ...string) (*privateProcess, error) {
	reader, writer, err := os.Pipe()
	if err != nil {
		return nil, err
	}
	command := exec.Command(args[0], args[1:]...)
	command.Stdout, command.Stderr = writer, writer
	stdin, err := command.StdinPipe()
	if err != nil {
		reader.Close()
		writer.Close()
		return nil, err
	}
	if err := command.Start(); err != nil {
		reader.Close()
		writer.Close()
		return nil, errors.New("process could not start")
	}
	writer.Close()
	process := &privateProcess{command: command, stdin: stdin, stdout: reader, notify: make(chan struct{}, 1),
		done: make(chan struct{}), read: make(chan struct{})}
	go func() {
		defer close(process.read)
		scanner := bufio.NewScanner(reader)
		scanner.Buffer(make([]byte, 64*1024), 16*1024*1024)
		for scanner.Scan() {
			process.push(scanner.Text()+"\n", false)
		}
		process.push("", true)
	}()
	go func() {
		_ = command.Wait()
		process.exited.Store(true)
		close(process.done)
	}()
	return process, nil
}

// waitFor 持续读取输出行，直到 parse 解析出结果、进程退出或超时。
func (p *privateProcess) waitFor(parse func(string) (string, bool), description string, timeout time.Duration) (string, error) {
	deadline := time.Now().Add(timeout)
	lines := 0
	vmMarker, errorMarker := false, false
	failure := func(reason string) error {
		return Error(fmt.Sprintf("%s: %s (lines=%d, vm_marker=%s, error_marker=%s, process_running=%s); debug output was kept private",
			description, reason, lines, capitalBool(vmMarker), capitalBool(errorMarker), capitalBool(!p.exited.Load())))
	}
	timer := time.NewTimer(time.Until(deadline))
	defer timer.Stop()
	for {
		if !time.Now().Before(deadline) {
			return "", failure("timed out")
		}
		line, ok, end := p.next()
		if end {
			return "", failure("process exited before it was ready")
		}
		if !ok {
			select {
			case <-p.notify:
				continue
			case <-timer.C:
				return "", failure("timed out")
			}
		}
		lines++
		vmMarker = vmMarker || strings.Contains(line, "The Dart VM service is listening on ")
		for _, marker := range []string{"[ERROR:", "Unhandled Exception", "FATAL"} {
			errorMarker = errorMarker || strings.Contains(line, marker)
		}
		if value, ok := parse(line); ok {
			return value, nil
		}
	}
}

// capitalBool 保持诊断标志约定的 True/False 首字母大写拼写。
func capitalBool(value bool) string {
	if value {
		return "True"
	}
	return "False"
}

func (p *privateProcess) close() error {
	if !p.exited.Load() {
		_ = p.command.Process.Signal(syscall.SIGTERM)
		select {
		case <-p.done:
		case <-time.After(10 * time.Second):
			_ = p.command.Process.Kill()
			select {
			case <-p.done:
			case <-time.After(10 * time.Second):
				return errors.New("process did not stop")
			}
		}
	}
	select {
	case <-p.read:
	case <-time.After(2 * time.Second):
	}
	// 孙进程仍可能持有管道写端，关闭读端以结束读取协程。
	_ = p.stdout.Close()
	if err := p.stdin.Close(); err != nil && !errors.Is(err, os.ErrClosed) {
		return err
	}
	return nil
}
