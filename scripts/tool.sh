#!/usr/bin/env bash
# 编译 tool/ 下的 Go 辅助工具并在仓库根目录运行。
# 用法：bash scripts/tool.sh <store-site|testflight-assets|ios-screenshots> [参数]
# 参数中的相对路径均相对于仓库根目录。CHOUWAZI_TOOL 指定编译输出路径（默认
# build/tool/chouwazi-tool）；testflight.sh 会设置该变量以便清理阶段复用。
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
bin=${CHOUWAZI_TOOL:-$root/build/tool/chouwazi-tool}
go -C "$root/tool" build -o "$bin" .
cd "$root"
exec "$bin" "$@"
