# chouwazi 开发指南

构建工具链见 `docs/BUILDING.md`，发版流程见 `docs/TESTFLIGHT.md`，真机验收见 `ios/DEVICE-TESTING.md`。

## 硬约束
- 抽选逻辑维护在 `lib/draw_round.dart`，触控与生命周期维护在 `lib/game_session.dart`（改动同步 `test/`）；各平台壳不复制状态机或界面。
- 测试未覆盖约束：随机索引须用 `Random.secure` 保证等概率；倒计时须用单调 `Stopwatch`（`lib/game_screen.dart`）。
- 简/繁/英文案统一在 `lib/strings.dart`；改桌面应用名须同步 Android 与 iOS 原生资源，新增 iOS 原生资源须登记到 `ios/Runner.xcodeproj/project.pbxproj`。
- `pubspec.yaml` 保持占位版本不手改（发版版本由 `release.yml` 按 tag 生成）。
- 包名不可更改：Android 为 `com.alex.fingerdraw`，iOS 为 `com.alex.chouwazi`；签名材料不入库。
- 遵守离线承诺：Android 仅申请震动权限（AndroidX 内部广播保持 `signature` 级），iOS 保留应用与引擎隐私清单；新增权限或联网能力须同步隐私说明。

## 检查与验收
- 共享源码检查：`bash scripts/check.sh`；多指触控、显示与震动须按 `ios/DEVICE-TESTING.md` 实机验证。
