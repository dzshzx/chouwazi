# 抽袜子 · chouwazi

Android 与 iOS 共用 Flutter/Dart 源码的离线随机选择工具，无账号、无广告，不收集或上传数据（[支持与隐私](https://chouwazi.646598.xyz/)）。

## 核心功能

- **多指抽选**：2～10 指按住屏幕，经 0.8 秒准备与 3 秒倒计时后等概率选出一位；增减手指重置倒计时，移动不重置。
- **结果冻结**：选中后保持结果直至全部松开再点「再来一轮」；系统取消触控或切后台会清理未完成轮次并保留已有结果。
- **触控与多语言**：软件上限 10 指（受设备与系统手势限制），支持震动开关、简/繁/英三语及应用内离线隐私页。
- **完全离线**：不发起联网请求；Android 仅申请震动权限，iOS 无需系统权限。

## 构建与运行

最低支持 Android 6.0（API 23）与 iOS 15。需先安装 [fvm](https://github.com/btwld/fvm)，Flutter 版本由 `.fvmrc` 固定。

```sh
# 共享源码检查（依赖锁、格式、分析、Dart 测试、脚本与 tool/ Go 检查）
bash scripts/check.sh

# 本地运行与 Android 构建
fvm flutter pub get --enforce-lockfile
fvm flutter run
fvm flutter build apk --release

# iOS 构建（需 macOS 与 Xcode）
fvm flutter precache --ios && (cd ios && pod install)
fvm flutter build ios --simulator --debug --no-codesign
fvm flutter build ios --release --no-codesign
```

手动工作流 `.github/workflows/build.yml` 构建双端试用包，`.github/workflows/release.yml` 签名并发布 TestFlight。

## 文档索引

- [构建指南](docs/BUILDING.md)：工具链、产物校验与两端构建说明
- [发版指南](docs/TESTFLIGHT.md)：版本规则、签名配置与 [TestFlight 安装](docs/TESTFLIGHT.md#testflight-安装)
- [发布与审核](docs/APP-STORE.md)：App Store 材料、支持站点与上架说明
- [iOS 真机试用](ios/DEVICE-TESTING.md)：Xcode 真机安装与实测清单

## 版权与许可

© 2026 dzshzx。仓库暂未附带开源许可证文件。
