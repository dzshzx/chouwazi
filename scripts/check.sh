#!/usr/bin/env bash
# 共享源码检查汇总入口，也是合入前检查；CI 只在 Linux 上调用本脚本：build.yml 的 Android 作业与 release.yml 的 gate 作业（发版传 gate=true 时才跑）。
# 用法：bash scripts/check.sh
# 本机与 CI 都经 fvm 按仓根 .fvmrc 取 Flutter：PATH 上须有 fvm（CI 由 scripts/ci-setup-fvm.sh 安装），
# flutter/dart 一律经 `fvm flutter …`、`fvm dart …` 调用。跑完后已跟踪文件须与开始时一致。
# tool/ 的 Go 模块：版本断言、gofmt、go vet、staticcheck 与 go test，go 直接用 PATH 上的。
# APK/iOS 真实构建、产物校验与真机体验不在此列，经手动 build.yml 与真机验证。
set -euo pipefail
cd "$(dirname "$0")/.."

tracked_state() { git status --porcelain --untracked-files=no && git diff HEAD | git hash-object --stdin; }
before=$(tracked_state)

bash scripts/flutter-install.sh
fvm flutter pub get --enforce-lockfile
fvm dart format --output=none --set-exit-if-changed lib test
fvm flutter analyze --no-pub
fvm flutter test --no-pub

while IFS= read -r -d '' f; do
  if [ -f "$f" ]; then
    bash -n "$f"
  fi
done < <(git ls-files -z --cached --others --exclude-standard -- '*.sh' '*.bash')

STATICCHECK="honnef.co/go/tools/cmd/staticcheck@v0.8.2"
(
  cd tool
  if grep -q '^toolchain' go.mod; then
    echo "check: tool/go.mod 不应有 toolchain 行，版本只由 go 行固定" >&2
    exit 1
  fi
  want="go$(sed -n 's/^go \([0-9][0-9.]*\)$/\1/p' go.mod)"
  have=$(go env GOVERSION 2>/dev/null || true)
  if [ "$have" != "$want" ]; then
    echo "check: tool 的 Go 工具链是 ${have:-（没有 go）}，与 tool/go.mod 的 $want 不符" >&2
    exit 1
  fi
  unformatted=$("$(go env GOROOT)/bin/gofmt" -l .)
  if [ -n "$unformatted" ]; then
    echo "check: 以下 Go 文件需运行 gofmt：" >&2
    echo "$unformatted" >&2
    exit 1
  fi
  go vet ./...
  GOPROXY="file://$(go env GOMODCACHE)/cache/download,$(go env GOPROXY)" go run "$STATICCHECK" ./...
  go test -count=1 ./...
)

if [[ "$(tracked_state)" != "$before" ]]; then
  echo "检查改动了已跟踪文件：" >&2
  git status --porcelain --untracked-files=no >&2
  exit 1
fi

echo "check: ok"
