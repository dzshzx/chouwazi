#!/usr/bin/env bash
# 检查编译产物 APK（而不只查源码清单）：核对应用 ID、最低 Android 版本，
# 并确认权限仅包含震动以及 AndroidX 的 signature 级内部广播权限。
# 用法：bash scripts/check-apk.sh <aapt> <apk>
set -euo pipefail
aapt=$1
apk=$2
internal=com.alex.fingerdraw.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION
fail() {
  echo "$1" >&2
  exit 1
}

badging=$("$aapt" dump badging "$apk")
grep -qF "package: name='com.alex.fingerdraw'" <<<"$badging" || fail 'Application ID changed'
grep -qF "sdkVersion:'23'" <<<"$badging" || fail 'Minimum Android version changed'
permissions=$(grep -oE "uses-permission(-sdk-[0-9]+)?: name='[^']+'" <<<"$badging" | sed -E "s/.*name='([^']+)'$/\1/" | sort -u || true)
unexpected=$(grep -vxF -e android.permission.VIBRATE -e "$internal" <<<"$permissions" || true)
[[ -z "$unexpected" ]] || fail "Unexpected permissions: $(tr '\n' ' ' <<<"$unexpected")"
if grep -qxF "$internal" <<<"$permissions"; then
  # 顶层 <permission> 元素持续到下一个同深度元素为止。
  "$aapt" dump xmltree "$apk" AndroidManifest.xml | awk -v want="$internal" '
    function close_block() { if (in_permission && name == want && level == "2") ok = 1 }
    /^    E:/ { close_block(); in_permission = 0 }
    index($0, "    E: permission ") { in_permission = 1; name = ""; level = "" }
    in_permission && name == "" && match($0, /android:name\([^)]*\)="[^"]+"/) {
      name = substr($0, RSTART, RLENGTH); sub(/^[^"]*"/, "", name); sub(/"$/, "", name)
    }
    in_permission && level == "" && match($0, /android:protectionLevel\([^)]*\)=\(type 0x[0-9a-f]+\)0x[0-9a-f]+/) {
      level = substr($0, RSTART, RLENGTH); sub(/.*\)0x/, "", level); sub(/^0+/, "", level)
    }
    END { close_block(); exit !ok }
  ' || fail 'AndroidX receiver permission must remain signature-only'
fi
echo 'Verified Android identity, minimum version and offline permissions.'
