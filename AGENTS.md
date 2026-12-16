# chouwazi

文档：`docs/BUILDING.md`（构建）、`docs/TESTFLIGHT.md`（发版）、`docs/APP-STORE.md`（上架）。

## 硬约束
- 抽选改 `lib/draw_round.dart`，交互改 `lib/game_session.dart`（同步 `test/`）；原生壳不复制逻辑。
- 单测未覆：用 `Random.secure` 等概率与 `Stopwatch` 单调计时（`lib/game_screen.dart`）。
- 简/繁/英文案入 `lib/strings.dart`；改桌面名同步双端原生。
- 新增 iOS 原生资源须登记 `ios/Runner.xcodeproj/project.pbxproj`。
- 不手改 `pubspec.yaml` 占位版本与双端包名；保离线边界，扩权或联网须同步隐私说明。
## 检查
- `bash scripts/check.sh`；多指触控、显示与震动按 `ios/DEVICE-TESTING.md` 实机验收。
