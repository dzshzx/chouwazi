# chouwazi 开发指南

使用与验证状态见 `README.md`，构建工具链见 `docs/BUILDING.md`，发版步骤见 `docs/TESTFLIGHT.md`。

## 共享实现
- 抽选逻辑只改 `lib/draw_round.dart`，触点、按钮与生命周期逻辑只改 `lib/game_session.dart`，改动同步更新 `test/`；各平台壳不复制状态机或界面。
- 简/繁/英界面文案统一维护在 `lib/strings.dart`。

## 构建与发版
- 仅维护 Android 与 iOS 两端，升级 Flutter 须重新验证两端。本机 Linux 可构建 APK，iOS 必须在 macOS/Xcode 构建。
- 多指触控、显示与震动须实机验证，验证结论变化时同步更新 `README.md`「验证状态」。
- **发版**：`~/workspace/fleet-state/tools/rollout/rollout release chouwazi`（升 `minor` 或 `major` 须维护者确认）。

## 平台与隐私约束
- 新增权限或联网能力须同步更新隐私说明。
