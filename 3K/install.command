#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
fail() { echo "安装失败：$1"; echo '按回车关闭窗口。'; read -r _ || true; exit 1; }
trap 'fail "编译或安装过程出错，请查看上方信息。"' ERR
[[ "$(uname -s)" == Darwin ]] || fail '请在 Mac 上运行。'
if ! xcode-select -p >/dev/null 2>&1 || ! xcrun --find swiftc >/dev/null 2>&1; then
  echo '需要 Apple Command Line Tools（无需完整 Xcode）。正在请求安装。'
  xcode-select --install || true
  fail '请完成系统弹出的工具安装，再双击本脚本。'
fi
major="$(sw_vers -productVersion | cut -d. -f1)"
[[ "$major" -ge 13 ]] || fail '需要 macOS 13 或更新版本。'
[[ -f 3K.swift ]] || fail '未找到 3K.swift，请完整解压 ZIP。'
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
app="$work/3K.app"
mkdir -p "$app/Contents/MacOS"
cat > "$app/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>3K</string>
<key>CFBundleIdentifier</key><string>local.klinetimer.native</string>
<key>CFBundleName</key><string>3K</string>
<key>CFBundleDisplayName</key><string>3K</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleVersion</key><string>9</string>
<key>CFBundleShortVersionString</key><string>9.0</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
echo '正在编译原生应用…'
xcrun swiftc -swift-version 5 -O -target "$(uname -m)-apple-macosx13.0" 3K.swift -o "$app/Contents/MacOS/3K"
/usr/bin/codesign --force --sign - "$app"
/usr/bin/codesign --verify "$app"
# Prefer the shared Applications folder, with a per-user fallback requiring no admin access.
if [[ -w /Applications ]]; then dest=/Applications; else dest="$HOME/Applications"; mkdir -p "$dest"; fi
target="$dest/3K.app"
if [[ -e "$target" || -e "$dest/K线倒计时.app" || -e "$HOME/Applications/K线倒计时.app" || -e "/Applications/K线倒计时.app" ]]; then
  echo '检测到已有版本。请先从菜单栏退出旧版本后继续。'
  echo '按回车继续，或关闭窗口取消。'; read -r _
fi
/usr/bin/ditto "$app" "$target"
open -n "$target"
echo "安装完成：$target"
echo '以后可直接从应用程序目录打开。'
