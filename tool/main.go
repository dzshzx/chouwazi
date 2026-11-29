// Command chouwazi-tool 包含仓库的构建辅助命令。请通过 scripts/tool.sh 运行，
// 该脚本会在仓库根目录编译并执行它：
//
//	生成商店站点：`bash scripts/tool.sh store-site [--preview] [--output DIR]`
//	管理 TestFlight 签名材料：`bash scripts/tool.sh testflight-assets <prepare|install|verify|cleanup|field NAME>`
//	采集 iOS 截图：`bash scripts/tool.sh ios-screenshots`
package main

import (
	"fmt"
	"os"

	"chouwazi/tool/internal/screenshots"
	"chouwazi/tool/internal/storesite"
	"chouwazi/tool/internal/testflight"
)

func main() {
	os.Exit(run(os.Args[1:]))
}

func run(args []string) int {
	if len(args) == 0 {
		fmt.Fprintln(os.Stderr, "usage: chouwazi-tool <store-site|testflight-assets|ios-screenshots> [arguments]")
		return 2
	}
	switch args[0] {
	case "store-site":
		return storesite.Main(args[1:], os.Stdout, os.Stderr)
	case "testflight-assets":
		return testflight.Main(args[1:], os.Stdout, os.Stderr)
	case "ios-screenshots":
		return screenshots.Main(args[1:], os.Stdout, os.Stderr)
	}
	fmt.Fprintf(os.Stderr, "unknown command %q\n", args[0])
	return 2
}
