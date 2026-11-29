#!/usr/bin/env bash
# 检查实际生成的 iOS 应用包是否包含共享应用资源、隐私清单和多语言名称，
# 并确认真机构建未携带调试网络服务。需在 macOS 上通过 plutil 运行。
# 用法：bash scripts/check-ios.sh <Runner.app>...
# 若设置了 RELEASE_VERSION 与 RELEASE_BUILD（release.yml），每个应用包的版本号与构建号必须与之匹配。
set -euo pipefail
fail() {
  echo "$1" >&2
  exit 1
}
# value APP KEYPATH 从 Info.plist 输出字符串或数值；has APP KEYPATH 检查任意类型的键是否存在。
value() { plutil -extract "$2" raw -o - "$1/Info.plist"; }
has() { plutil -extract "$2" xml1 -o - "$1/Info.plist" >/dev/null 2>&1; }

for app in "$@"; do
  [[ "$(value "$app" CFBundleIdentifier)" == com.alex.chouwazi ]] || fail "Unexpected bundle identifier in $app"
  [[ "$(value "$app" MinimumOSVersion)" == 15.0 ]] || fail "Unexpected minimum iOS version in $app"
  for name in PrivacyInfo.xcprivacy Assets.car Frameworks/Flutter.framework/Flutter \
    Frameworks/App.framework/flutter_assets/AssetManifest.bin; do
    [[ -f "$app/$name" ]] || fail "Missing $name in $app"
  done
  for language in en zh-Hans zh-Hant; do
    [[ -f "$app/$language.lproj/InfoPlist.strings" ]] || fail "Missing $language app name"
  done
  platform=$(value "$app" CFBundleSupportedPlatforms.0)
  if [[ "$platform" == iPhoneOS ]] && ! has "$app" CFBundleSupportedPlatforms.1; then
    ! has "$app" NSLocalNetworkUsageDescription || fail 'Device release includes debug network service'
    ! has "$app" NSBonjourServices || fail 'Device release advertises a network service'
  fi
  version=$(value "$app" CFBundleShortVersionString)
  build=$(value "$app" CFBundleVersion)
  [[ -z "${RELEASE_VERSION:-}" || "$version" == "$RELEASE_VERSION" ]] || fail "$app has version $version, expected $RELEASE_VERSION"
  [[ -z "${RELEASE_BUILD:-}" || "$build" == "$RELEASE_BUILD" ]] || fail "$app has build $build, expected $RELEASE_BUILD"
  echo "Verified $app: $platform, $version ($build)"
done
