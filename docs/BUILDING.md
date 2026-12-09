# 构建

两端构建工作流提供试用产物；iOS 商店签名与上传使用独立的[发版流程](TESTFLIGHT.md)。各端构建与检查命令以 `.github/workflows/build.yml` 为准。

## 工具链

升级 Flutter 时同时验证共享依赖、测试和两端编译：Flutter 或 Android 构建的 Gradle、插件版本变了，合入前本机 `fvm flutter build apk --release`，再推任务分支派发 `build.yml` 编两端。如果构建输出出现 CocoaPods 弃用提示，或 Flutter 宣布弃用 CocoaPods，就重开 [dzshzx/chouwazi#4](https://github.com/dzshzx/chouwazi/issues/4)（iOS 迁到 Swift Package Manager）。

- 升级 Flutter 要改的文件见 `scripts/flutter-install.sh` 头注释，改完 `fvm flutter pub upgrade`；周批里直接升到最新 patch，跨 minor 先问维护者。

## Android

Release 优化但使用调试签名供试用。持续分发或覆盖旧包须由维护者提供匹配的稳定签名；不能把 CI 的临时调试签名当作原 APK 的签名。

遇到手机不支持十指或系统三指手势拦截，按设备能力记录。

## iOS

必须在 macOS 上执行。CI 的模拟器 zip 与真机 zip 都含 `Runner.app`，只能在匹配的平台使用；真机包未签名，不是可直接安装的 IPA。签名与验收见 [iOS 真机试用指南](../ios/DEVICE-TESTING.md)。

Apple 自 2026-04-28 起要求上传包使用 Xcode 26 / iOS 26 SDK 或更新版本，见[官方要求](https://developer.apple.com/news/upcoming-requirements/)。签名、IPA 校验与商店上传见[发版指南](TESTFLIGHT.md)；上传成功须继续等待 Apple 处理并核对测试分发状态。

`AppDelegate` 有屏幕常亮的自定义代码，Flutter 不会自动迁移到 UIScene 生命周期，构建时会给出手动迁移提示；迁移须在 macOS 上验证屏幕常亮与生命周期。

Runner 保持 Flutter 标准构建 scheme，CLI 通过 `--debug` 或 `--release` 选择模式。Xcode 真机试用时在 Edit Scheme → Run → Build Configuration 选择 Release。Debug/Profile 调试时 Flutter 可能请求本地网络访问以支持 DevTools，不属于 Release 应用功能。

## CI 产物

每轮交付以 Actions 的源码 SHA、任务结论和实际下载文件为准；根 README 维护当前验证状态。
