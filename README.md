# 3K Timer V9

A native macOS menu bar timer for 1-minute and 3-minute chart candles.

## Requirements

- macOS 13 or later
- Apple Command Line Tools (the installer can request them if missing)

## Install

1. Download **3K-Timer-v9.zip** from the [V9 release](https://github.com/lss130/3k-timer/releases/tag/v9).
2. Unzip it.
3. Open the `3K` folder and double-click `install.command`.
4. Follow the prompts. The installer builds and installs `3K.app` in Applications.

The app is distributed as source plus an installer script. The script compiles the app locally on your Mac.

## Build from source

From the `3K` directory:

```sh
xcrun swiftc -swift-version 5 -O -target "$(uname -m)-apple-macosx13.0" 3K.swift -o 3K
```

## License

No license has been specified yet. All rights remain with the author.
