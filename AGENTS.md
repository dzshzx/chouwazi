# chouwazi 开发指南

使用与验证状态见 `README.md`，构建工具链见 `docs/BUILDING.md`，发版步骤见 `docs/TESTFLIGHT.md`。

## 共享实现
- 抽选逻辑只改 `lib/draw_round.dart`，触点、按钮与生命周期逻辑只改 `lib/game_session.dart`，改动同步更新 `test/`；各平台壳不复制状态机或界面。
- 测试未覆盖、必须保持的行为：随机索引须使用 `Random.secure` 保证等概率；倒计时须使用单调 `Stopwatch`（`lib/game_screen.dart`）。
- 简/繁/英界面文案统一维护在 `lib/strings.dart`；修改桌面应用名时须同步更新 Android 与 iOS 原生资源。

## 构建与发版
- 仅维护 Android 与 iOS 两端，Flutter 版本由 `.fvmrc` 固定，升级须重新验证两端。本机 Linux 可构建 APK，iOS 必须在 macOS/Xcode 构建；新增原生 iOS 资源须登记到 `ios/Runner.xcodeproj/project.pbxproj`。
- **合入前检查**：`bash scripts/check.sh`。多指触控、显示与震动仍须实机验证，验证结论变化时同步更新 `README.md`「验证状态」。
- **发版**：`~/workspace/fleet-state/tools/rollout/rollout release chouwazi`（`pubspec.yaml` 保持占位版本不手改，升 `minor` 或 `major` 须维护者确认）。

## 平台与隐私约束
- 包名不可更改：Android 为 `com.alex.fingerdraw`，iOS 为 `com.alex.chouwazi`。
- 遵守离线承诺：Android 仅申请震动权限，AndroidX 内部广播保持 `signature` 级，iOS 保留应用与引擎隐私清单；新增权限或联网能力须同步更新隐私说明。
- 签名材料与本机路径不得入库。
