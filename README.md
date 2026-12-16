# 抽袜子 · chouwazi

Android/iOS 离线多指抽选应用（Flutter），无账号无广告（[支持与隐私](https://chouwazi.646598.xyz/)）。

## 核心亮点

- **多指抽选**：2～10 指按屏，0.8s 准备与 3s 倒计时后等概率选一；增减重置，移动不重置。
- **结果冻结**：选中后冻结至全松开再重开；打断或切后台清未完成轮次并保结果。
- **触控三语**：上限 10 指，支持震动开关、简/繁/英三语及应用内离线隐私页。
- **完全离线**：无联网请求；Android 仅震动权限，iOS 零系统权限。

## 运行与构建

Android 6.0+ / iOS 15+；先装 [fvm](https://github.com/btwld/fvm)（版本见 `.fvmrc`）。

```sh
bash scripts/check.sh  # 源码检查
fvm flutter pub get --enforce-lockfile
fvm flutter run
fvm flutter build apk --release
fvm flutter build ios --release --no-codesign  # 需 macOS
```

## 文档索引

- [构建指南](docs/BUILDING.md)：工具链、产物校验与两端构建
- [发版指南](docs/TESTFLIGHT.md)：版本、签名与上传
- [TestFlight 安装](docs/TESTFLIGHT.md#testflight-安装)：测试安装
- [发布与审核](docs/APP-STORE.md)：商店材料、支持站点与上架
- [iOS 真机试用](ios/DEVICE-TESTING.md)：Xcode 安装与实测清单

© 2026 dzshzx。仓库暂未附带开源许可证文件。
