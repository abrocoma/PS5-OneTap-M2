#!/usr/bin/env bash
# PS5-OneTap-M2 installer - run from a Linux PC with adb and the phone plugged in.
# Needs the phone's "USB debugging" on and BluDroid already installed.
set -eu

HERE="$(cd "$(dirname "$0")" && pwd)"
PKG=com.edikiuspy.ps5blu
APP=/data/data/$PKG/files/ps5blu

say() { printf '\n==> %s\n' "$*"; }
die() { printf '\n[-] %s\n' "$*" >&2; exit 1; }

command -v adb >/dev/null || die "adb not installed. Install android-tools."
adb devices | awk 'NR>1 && $2=="device"{found=1} END{exit !found}' \
  || die "No phone detected. Enable USB debugging + plug in."

# 1) Require BluDroid app to be installed
adb shell "pm list packages $PKG" | grep -q "$PKG" \
  || die "BluDroid not installed. Install PS5BluAutoloader*.apk from https://github.com/edikiuspy/BluDroid/releases first."

# 2) Collect the binaries user downloaded next to this script
need=(
  "gen4-bypasser.elf       (from https://github.com/azurejelly/ps5-m2-gen4-bypass/releases, rename if needed)"
  "wobkot-elfldr.elf       (from https://github.com/azurejelly/ps5-m2-gen4-bypass/releases)"
  "autoloader-std.elf      (from https://github.com/itsPLK/ps5-unified-autoloader/releases, rename autoloader.elf -> autoloader-std.elf)"
  "m2loader.elf            (from https://github.com/abrocoma/PS5-Linux-Flasher/releases)"
  "usbloader.elf           (from https://github.com/abrocoma/PS5-Linux-Flasher/releases)"
)
missing=0
for n in gen4-bypasser.elf wobkot-elfldr.elf autoloader-std.elf m2loader.elf usbloader.elf; do
  [ -f "$HERE/binaries/$n" ] || { echo "   missing: binaries/$n"; missing=1; }
done
if [ $missing -eq 1 ]; then
  echo
  echo "Place the following in binaries/ then rerun install.sh:"
  for n in "${need[@]}"; do echo "   - $n"; done
  exit 2
fi

say "Pushing binaries to BluDroid app dir"
# gen4-bypasser is pushed as autoloader.elf (what BluDroid pushes by default -> chain.txt overrides)
adb push "$HERE/binaries/gen4-bypasser.elf"  /sdcard/.ps5onetap.autoloader.elf >/dev/null
adb push "$HERE/binaries/wobkot-elfldr.elf"  /sdcard/.ps5onetap.wobkot-elfldr.elf >/dev/null
adb push "$HERE/binaries/autoloader-std.elf" /sdcard/.ps5onetap.autoloader-std.elf >/dev/null
adb push "$HERE/binaries/m2loader.elf"       /sdcard/.ps5onetap.m2loader.elf >/dev/null
adb push "$HERE/binaries/usbloader.elf"      /sdcard/.ps5onetap.usbloader.elf >/dev/null
adb push "$HERE/patches/blu_autoload-chain.patch" /sdcard/.ps5onetap.patch >/dev/null
for f in "$HERE"/chains/chain-*.txt; do
  adb push "$f" "/sdcard/.ps5onetap.$(basename "$f")" >/dev/null
done
adb push "$HERE/magisk-module/bludroid-su.zip" /sdcard/.ps5onetap.bludroid-su.zip >/dev/null

say "Applying everything with root"
adb shell su -c "
set -eu
P=$PKG; A=$APP
# Place binaries
cp /sdcard/.ps5onetap.autoloader.elf       \$A/app/autoloader.elf
cp /sdcard/.ps5onetap.wobkot-elfldr.elf    \$A/app/ps5-blu-point/external/wobkot-elfldr.elf
cp /sdcard/.ps5onetap.autoloader-std.elf   \$A/app/autoloader-std.elf
cp /sdcard/.ps5onetap.m2loader.elf         \$A/app/m2loader.elf
cp /sdcard/.ps5onetap.usbloader.elf        \$A/app/usbloader.elf

# Patch blu_autoload.py (idempotent: skip if already patched)
if ! grep -q chain.txt \$A/app/blu_autoload.py; then
  cp \$A/app/blu_autoload.py \$A/app/blu_autoload.py.orig
  cd \$A/app
  patch -p1 < /sdcard/.ps5onetap.patch
fi

# Chain variants under a known path for the switcher app
mkdir -p /data/local/tmp/ps5onetap/chains
for f in /sdcard/.ps5onetap.chain-*.txt; do
  cp \$f /data/local/tmp/ps5onetap/chains/\$(basename \$f | sed 's/^\\.ps5onetap\\.//')
done

# Default active chain = bypass+linux
cp /data/local/tmp/ps5onetap/chains/chain-bypass+linux.txt \$A/app/chain.txt

# Fix perms
chown -R u0_a250:u0_a250 \$A/app/autoloader.elf \$A/app/m2loader.elf \
  \$A/app/usbloader.elf \$A/app/autoloader-std.elf \$A/app/chain.txt \
  \$A/app/blu_autoload.py \$A/app/ps5-blu-point/external/wobkot-elfldr.elf
chmod 644 \$A/app/*.elf \$A/app/chain.txt \$A/app/blu_autoload.py

# Install Magisk module (bludroid-su)
mkdir -p /data/adb/modules/bludroid-su/system/bin
cp /sdcard/.ps5onetap.bludroid-su.zip /tmp/bludroid-su.zip
cd /data/adb/modules/bludroid-su && unzip -o /tmp/bludroid-su.zip >/dev/null && touch update

# Clean staging
rm -f /sdcard/.ps5onetap.*
echo DONE
"

say "Setup complete. Reboot the phone so Magisk loads the bludroid-su module."
echo "After reboot, open BluDroid -> Run. Active chain: bypass+linux (rejected M.2 -> Linux)."
echo "Switch chains later with the Linux desktop app: switcher/bludroid-chain.py"
