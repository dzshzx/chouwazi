#!/usr/bin/env bash
set +x
set -euo pipefail
umask 077

# 即使前面步骤失败也必须执行清理。只有 `testflight.sh sign` 将辅助工具编译到
# RUNNER_TEMP 后才会生成签名状态目录，因此优先复用已有二进制文件，仅在缺失时重新编译。
state_dir="${RUNNER_TEMP}/chouwazi-testflight-${GITHUB_RUN_ID}-${GITHUB_RUN_ATTEMPT}"
if [[ ! -e "$state_dir" && ! -L "$state_dir" ]]; then
  exit 0
fi
tool="$RUNNER_TEMP/chouwazi-tool"
if [[ -x "$tool" ]]; then
  exec "$tool" testflight-assets cleanup
fi
CHOUWAZI_TOOL="$tool" exec bash scripts/tool.sh testflight-assets cleanup
