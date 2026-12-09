#!/usr/bin/env bash
# 仓库约定的源码断言：只读已跟踪文件，不依赖 Flutter 与构建产物。
# 编译产物上的同类核对（APK 权限、iOS 应用包）在 scripts/check-apk.sh、scripts/check-ios.sh，只在手动 build.yml 跑。
# 用法：bash scripts/check-rules.sh（scripts/lint.sh 调用它）。兼容 macOS 自带的 bash 3.2。
# 报错只给文件名与规则，不打印命中的内容。
set -euo pipefail
cd "$(dirname "$0")/.."

failed=0
fail() {
  echo "check-rules: $1" >&2
  failed=1
}

# 抽选与倒计时：随机索引用 Random.secure 保证等概率，倒计时用单调 Stopwatch，不用墙钟。
grep -qF 'Random.secure()' lib/draw_round.dart || fail 'lib/draw_round.dart 须用 Random.secure() 取随机索引'
grep -qF 'Stopwatch()' lib/game_screen.dart || fail 'lib/game_screen.dart 的倒计时须用单调 Stopwatch'
for f in $(git grep -l -E '(^|[^A-Za-z0-9_.])Random\(' -- 'lib/*.dart' || true); do
  fail "$f 用了 Random()：随机数一律用 Random.secure()"
done
for f in $(git grep -l -F 'DateTime.now(' -- 'lib/*.dart' || true); do
  fail "$f 用了 DateTime.now()：计时用单调 Stopwatch"
done

# 版本号只由 release.yml 在构建时传入，pubspec.yaml 保持占位。
grep -qx 'version: 0.0.0+1' pubspec.yaml || fail 'pubspec.yaml 须保持占位版本 version: 0.0.0+1，真实版本由 release.yml 构建时传入'

# 包名不可改。
grep -qF 'applicationId = "com.alex.fingerdraw"' android/app/build.gradle ||
  fail 'android/app/build.gradle 的 applicationId 须为 com.alex.fingerdraw（包名不可改）'
pbx=ios/Runner.xcodeproj/project.pbxproj
if [ -n "$(grep -F 'PRODUCT_BUNDLE_IDENTIFIER' "$pbx" | grep -vE 'PRODUCT_BUNDLE_IDENTIFIER = "?com\.alex\.chouwazi"?;' || true)" ]; then
  fail "$pbx 的 PRODUCT_BUNDLE_IDENTIFIER 须为 com.alex.chouwazi（包名不可改）"
fi

# 离线承诺：Android 源码清单只申请震动权限；iOS 保留应用隐私清单。
manifest=android/app/src/main/AndroidManifest.xml
# 先把清单拼成一行，属性换行写的 <uses-permission …> 也能整体取到。
perms=$(tr '\n' ' ' <"$manifest" | grep -oE '<uses-permission[^>]*>' || true)
if [ -n "$(grep -v 'android:name="android.permission.VIBRATE"' <<<"$perms" || true)" ]; then
  fail "$manifest 只能申请 VIBRATE 权限；确要新增须先改隐私说明与本检查"
fi
[ -f ios/Runner/PrivacyInfo.xcprivacy ] || fail 'ios/Runner/PrivacyInfo.xcprivacy（应用隐私清单）不得删除'

refs=$(mktemp)
# 原生 iOS 资源须登记到 project.pbxproj：ios/Runner 下每个文件按 Xcode 的引用路径
# （顶层文件名、X.lproj/文件名、整个 .xcassets 目录）在 pbxproj 里有 path = 条目。
git ls-files -- ios/Runner | sed -e 's|^ios/Runner/||' -e 's|^\([^/]*\.xcassets\)/.*|\1|' -e 's|^\([^/]*\.lproj/[^/]*\)$|\1|' |
  awk -F/ '/\.lproj\// { print; next } { print $1 }' | sort -u >"$refs"
while IFS= read -r ref; do
  grep -qE "path = \"?$(printf '%s' "$ref" | sed 's/[.[\*^$]/\\&/g')\"?;" "$pbx" ||
    fail "ios/Runner/$ref 未登记到 $pbx（在 Xcode 里加进 Runner 目标）"
done <"$refs"
rm -f "$refs"

# 桌面应用名：lib/strings.dart 的 app_name 与 Android、iOS 原生资源逐语言一致。
app_name() { # app_name <语言>：取 lib/strings.dart 里该语言的 app_name
  awk -v lang="'$1': {" 'index($0, lang) { on = 1 } on && /'\''app_name'\''/ { sub(/.*'\''app_name'\'': '\''/, ""); sub(/'\''.*/, ""); print; exit }' lib/strings.dart
}
android_name() { sed -n 's|.*<string name="app_name">\([^<]*\)</string>.*|\1|p' "android/app/src/main/res/$1/strings.xml" 2>/dev/null; }
ios_name() { sed -n 's|^"CFBundleDisplayName" = "\(.*\)";$|\1|p' "ios/Runner/$1.lproj/InfoPlist.strings" 2>/dev/null; }
check_name() { # check_name <语言> <原生资源> <取到的名称>
  [ -n "$3" ] && [ "$3" = "$(app_name "$1")" ] || fail "$2 的应用名与 lib/strings.dart 的 $1 app_name 不一致，须同步修改"
}
check_name en android/values "$(android_name values)"
check_name zh-Hans android/values-zh "$(android_name values-zh)"
hant=values-zh-rTW
[ -f "android/app/src/main/res/$hant/strings.xml" ] || hant=values-zh
check_name zh-Hant "android/$hant" "$(android_name "$hant")"
for lang in en zh-Hans zh-Hant; do
  check_name "$lang" "ios/$lang.lproj" "$(ios_name "$lang")"
done
check_name en ios/Runner/Info.plist "$(awk '/<key>CFBundleDisplayName<\/key>/ { getline; gsub(/.*<string>|<\/string>.*/, ""); print; exit }' ios/Runner/Info.plist)"

# 签名材料与本机路径不得入库（.gitignore 挡不住 git add -f；gitleaks 只在推送时查内容，不认扩展名与路径）。
for f in $(git ls-files -- '*.p12' '*.p8' '*.jks' '*.keystore' '*.mobileprovision' '*.cer' '*.pem' '*.key'); do
  fail "$f 是签名材料，不得入库：git rm --cached 后放进本机钥匙串或 CI 机密"
done
for f in $(git grep -l -I -E '(/home|/Users)/[A-Za-z0-9_.-]+/' || true); do
  fail "$f 含本机家目录路径（/home/<用户>/ 或 /Users/<用户>/），改成相对路径或 ~"
done

# 签名材料、上传日志与 IPA 不发布为 Actions artifacts：发版工作流不上传 artifact，其他工作流不上传这几类文件。
grep -qF 'actions/upload-artifact' .github/workflows/release.yml &&
  fail 'release.yml 不得用 actions/upload-artifact：签名材料、上传日志与 IPA 不发布为 artifacts'
for wf in .github/workflows/*.yml; do
  awk '/uses: actions\/upload-artifact/ { on = 1; ind = index($0, "-"); next }
    on && /^ *- / && index($0, "-") <= ind { on = 0 }
    on && /\.(ipa|p8|p12|mobileprovision|log)([^A-Za-z]|$)/ { bad = 1 }
    END { exit bad }' "$wf" || fail "$wf 的 upload-artifact 上传了 IPA、签名材料或日志，去掉这些路径"
done

exit "$failed"
