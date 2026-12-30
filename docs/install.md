# Install details

## Prerequisites

### On the phone
- arm64 Android 8+ with Magisk or KernelSU root.
- **BluDroid** installed: `adb install PS5BluAutoloader-*.apk` (download from [edikiuspy/BluDroid releases](https://github.com/edikiuspy/BluDroid/releases))
- Launch BluDroid once so it unpacks its bundled Python runtime (~50 MB in app storage).
- USB debugging enabled.

### On the PS5
- Firmware 2.00 – 13.60 for the jailbreak itself; **the M.2 bypass is firmware 7.00 – 13.60** (experimental, Linux-only)
- Jailbreak-ready (not required for install, but needed for actual use)
- Linux already installed on the M.2 drive
- Starter files installed in `/data/ps5-linux/` (done by Linux Flasher's "M.2 Setup")

### On your Linux computer
- `adb` (`sudo pacman -S android-tools` on Arch/CachyOS)
- Phone connected via USB, debugging authorized

## Steps

1. Download the 5 upstream binaries listed in `binaries/README.md`.
2. Place them in `binaries/`.
3. Run `./install.sh`.
4. Reboot the phone.

## Verifying

Open BluDroid. In its config, the interface should be `wlan1` (hotspot mode) or `wlan0` (joined to router). Firmware = 13.60. Repo = `Darkatek7/ps5-blu-point-autoloader`.

Tap **Run** — the app should ask for root (grant it). It will wait for the PS5 to send DHCPv6 solicits. The whole chain takes ~25 seconds.

## Switching chains

Use `switcher/bludroid-chain.py` (desktop app, 3 buttons) or the adb one-liner in the main README.
