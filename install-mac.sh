#!/bin/bash
# Antigravity Desktop 一键汉化（Apple 芯片 Mac）· wutuobangai · MIT
# 汉化本身由社区项目 Ace2025001/antigravity-desktop-zhcn（MIT）完成；本脚本只负责下载、校验、调用和引导。
set -eu
umask 077
release=3.1.11
digest=2932f7b879bf02eb11441bdb669d99b6f51ad64c2c77632e0ba3e5c52affa561
project=https://github.com/Ace2025001/antigravity-desktop-zhcn
source_url="$project/releases/download/v$release/Antigravity-Windows%2BMac.zip"
google_download=https://antigravity.google/download
mode=${1:-install}
case "$mode" in install|--check) ;; *) echo "此入口支持双击安装或 --check 检查。"; exit 2 ;; esac
fail() { echo "未完成：$*" >&2; exit 1; }
offer_page() {
  echo "$1"; echo "$2"
  if [ "$mode" = install ]; then
    /usr/bin/osascript - "$1" "$2" <<'APPLESCRIPT' || true
on run argv
  set picked to display dialog (item 1 of argv) buttons {"关闭", "查看官网"} default button "关闭" with title "反重力汉化"
  if button returned of picked is "查看官网" then open location (item 2 of argv)
end run
APPLESCRIPT
  fi
  exit 2
}
[ "$(/usr/bin/uname -s)" = Darwin ] && [ "$(/usr/sbin/sysctl -n hw.optional.arm64 2>/dev/null || true)" = 1 ] || fail "这个入口适用于 Apple 芯片 Mac。Windows 用户可在原作者发布页使用 Windows 入口：$project/releases"
original=/Applications/Antigravity.app
[ -d "$original" ] || original="$HOME/Applications/Antigravity.app"
[ -d "$original" ] || offer_page "请从 Google 下载 Antigravity Desktop。安装后再打开此文件。" "$google_download"
version=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "$original/Contents/Info.plist")
echo "检测到 Antigravity Desktop $version · Apple 芯片 Mac"
unverified=0
case "$version" in
  2.36.0) ;;
  2.*) unverified=1; echo "此 2.x 版本会先检查官方签名及资源结构，安装前再由你确认。" ;;
  *)
    echo "本入口在 Mac 上实测过 2.36.0。你的版本是 $version。"
    echo "其他版本的适配说明：$project/releases"
    echo "Google 官方安装与升级：$google_download"
    if [ "$mode" = install ]; then
      /usr/bin/osascript - "$version" "$project/releases" "$google_download" <<'APPLESCRIPT' || true
on run argv
  set v to item 1 of argv
  set ans to display dialog ("当前是 " & v & "，本入口实测过 2.36.0。可以查看现有版本的适配说明，或去 Google 查看官方升级。升级后请重新打开本入口检查。") buttons {"关闭", "查看版本适配", "Google 官方下载"} default button "查看版本适配" with title "版本检查"
  if button returned of ans is "查看版本适配" then open location (item 2 of argv)
  if button returned of ans is "Google 官方下载" then open location (item 3 of argv)
end run
APPLESCRIPT
    fi
    exit 2 ;;
esac
/usr/bin/codesign --verify --deep --strict "$original" || fail "Google 客户端签名校验失败。可从 $google_download 重新取得官方客户端。"
/usr/bin/codesign -dv --verbose=4 "$original" 2>&1 | /usr/bin/grep -qx 'TeamIdentifier=EQHXZ8M8AV' || fail "当前客户端的签名身份与本次验证的 Google 原版不符。"
store="$HOME/Library/Application Support/反重力汉化"
mkdir -p "$store"
/usr/bin/shlock -f "$store/install.lock" -p "$$" || fail "已有一个汉化窗口在运行。请回到那个窗口。"
stage=''
cleanup() { if [ -n "$stage" ] && [ -d "$stage" ]; then /bin/rm -rf "$stage"; fi; /bin/rm -f "$store/install.lock"; }
trap cleanup EXIT
trap 'exit 130' INT TERM HUP
stage=$(/usr/bin/mktemp -d "$store/.下载.XXXXXXXX")
archive="$store/Antigravity-Windows+Mac-$release.zip"
package_dir=$(cd "$(dirname "$0")" && /bin/pwd -P)
offline="$package_dir/Antigravity-Windows+Mac.zip"
valid_archive() {
  [ -f "$1" ] && [ "$(/usr/bin/shasum -a 256 "$1" | /usr/bin/cut -d' ' -f1)" = "$digest" ]
}
if ! valid_archive "$archive"; then
  if valid_archive "$offline"; then
    echo "已找到随包附带的汉化工具 v$release，指纹核对通过。"
    /bin/cp "$offline" "$stage/下载.zip"
  else
    echo "正在从汉化包作者的 GitHub 发布页下载 v$release …"
    /usr/bin/curl --fail --location --silent --show-error --retry 2 --connect-timeout 15 --speed-limit 10240 --speed-time 60 --max-time 1800 --proto '=https' --proto-redir '=https' -o "$stage/下载.zip" "$source_url" || fail "下载未完成（约 74MB，要能连上 GitHub）。国内网络请开代理后重新运行，或到 https://wutuobangai.top 下载离线包后双击。"
  fi
  valid_archive "$stage/下载.zip" || fail "下载文件的 SHA-256 与发布记录不符。"
  /bin/mv -f "$stage/下载.zip" "$archive"
fi
vendor="$store/v$release"
running() { /bin/ps -ax -o comm= | /usr/bin/grep -Fxq "$1/Contents/MacOS/Antigravity"; }
localized="$HOME/Applications/Antigravity 中文.app"
# 每次都从已核过指纹的 zip 重新解压，不沿用旧目录（旧目录可能被改过或残缺）。
/usr/bin/ditto -x -k "$archive" "$stage/解压" || fail "汉化包解压失败。"
[ -d "$stage/解压/antigravity汉化包" ] || fail "汉化包结构不对。"
# 中文版正在用这个目录时不替换，避免它运行中读到一半。
if running "$localized" && [ -d "$vendor" ]; then :; else
  if [ -e "$vendor" ]; then /bin/rm -rf "$vendor"; fi
  /bin/mv "$stage/解压/antigravity汉化包" "$vendor"
fi
export AGY_MAC_SOURCE="$original"
export AGY_LANGUAGE_PACK="$vendor/语言包"
core="$AGY_LANGUAGE_PACK/核心程序"
node="$vendor/mac启动/配套程序/node"
[ -x "$node" ] || fail "缺少汉化包自带的 Mac 运行程序。"
tool() { "$node" "$core/scripts/macos.mjs" "$1"; }
tool check || offer_page "此构建未通过汉化兼容检查。可在原作者发布页查看针对这一版本的适配情况。" "$project/releases"
if [ "$mode" = --check ]; then echo "检查通过：下载、SHA-256、Mac 运行程序、Google 原版签名及版本适配。"; exit 0; fi
if [ "$unverified" = 1 ]; then
  /usr/bin/osascript - "$version" "$google_download" <<'APPLESCRIPT' || exit 2
on run argv
  set ans to display dialog ("版本 " & (item 1 of argv) & " 已通过静态结构检查，中文界面仍待实测。原版保留不动，只在独立副本里汉化。") buttons {"稍后", "Google 官方升级", "试试这个版本"} default button "稍后" with title "未实测的版本"
  if button returned of ans is "Google 官方升级" then open location (item 2 of argv)
  if button returned of ans is not "试试这个版本" then error number -128
end run
APPLESCRIPT
fi
cd "$core"
"$node" --input-type=module - <<'JS'
import {readUserSettings,writeUserSettings} from './src/lib/user-settings.mjs';
const {settings,exists}=await readUserSettings();
if(!exists) await writeUserSettings({...settings,onlineTranslate:false,titleAutoTranslate:false,titleWriteBack:false,packAutoUpdate:"ask",autoFollow:"ask"});
JS
if running "$localized"; then
  tool verify || fail "已有中文版的校验失败。请先退出中文版并重新检查。"
  /usr/bin/open "$localized"; echo "中文版正在运行，这次没有重新汉化。要重新检查或在 Google 更新后重新汉化，请先按 ⌘Q 退出中文版，再运行一次。"; exit 0
fi
opened_for_capture=0
if ! running "$original"; then
  /usr/bin/open -g "$original"
  opened_for_capture=1
fi
echo "正在从本机 Google 原版读取这一版本的界面资源 …"
captured=0
for ((n=0;n<30;n++)); do
  if running "$original" && tool capture > "$stage/采集.log" 2>&1; then captured=1; break; fi
  /bin/sleep 1
done
if [ "$captured" != 1 ]; then
  [ -f "$stage/采集.log" ] && /usr/bin/tail -n 8 "$stage/采集.log" >&2
  fail "未能读取原版首页。请正常打开原版，看到首页后重新运行本入口。"
fi
if [ "$opened_for_capture" = 1 ]; then
  /usr/bin/osascript -e 'tell application id "com.google.antigravity" to quit' || true
fi
if running "$original"; then
  echo "原版还开着。请等手头的任务结束，回到 Antigravity 按 ⌘Q 正常退出。这个窗口会自动继续。"
  while running "$original"; do /bin/sleep 1; done
fi
/bin/sleep 3
echo "正在生成中文版，大约需要半分钟，请不要关闭这个窗口 …"
trap '' INT TERM HUP
install_ok=1
tool install || install_ok=0
trap 'exit 130' INT TERM HUP
[ "$install_ok" = 1 ] || { /usr/bin/open "$original" || true; fail "汉化未完成，已尝试重新打开 Google 原版。"; }
tool verify || fail "生成的中文版未通过校验。你可以打开“应用程序”里的 Google 原版。"
tool launch || fail "已生成中文副本，但启动未完成。请检查 macOS 显示的提示。"
echo "安装完成。以后可在个人“应用程序”里打开「Antigravity 中文」。"
