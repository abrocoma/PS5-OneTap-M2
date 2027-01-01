#!/usr/bin/env bash
# PS5-OneTap-M2 installer - run from a Linux PC with adb + curl and the phone plugged in.
# Before running: USB debugging on, BluDroid installed AND opened once, root granted to Shell.
# The three upstream loaders are downloaded automatically (pinned, checksum-verified);
# our own loaders ship in binaries/.
set -eu

HERE="$(cd "$(dirname "$0")" && pwd)"
PKG=com.edikiuspy.ps5blu
APP=/data/data/$PKG/files/ps5blu

say() { printf '\n==> %s\n' "$*"; }
die() { printf '\n[-] %s\n' "$*" >&2; exit 1; }

command -v adb  >/dev/null || die "adb not installed. Install android-tools."
command -v curl >/dev/null || die "curl not installed. Install curl (needed to fetch the upstream loaders)."
adb devices | awk 'NR>1 && $2=="device"{found=1} END{exit !found}' \
  || die "No phone detected. Enable USB debugging + plug in."

# 1) Require BluDroid app to be installed
adb shell "pm list packages $PKG" | grep -q "$PKG" \
  || die "BluDroid not installed. Install PS5BluAutoloader*.apk from https://github.com/edikiuspy/BluDroid/releases first."

# 1a) Root must be granted to the adb shell (everything below writes BluDroid's private dir)
adb shell su -c id 2>/dev/null | grep -q 'uid=0' \
  || die "No root via adb shell. In Magisk -> Superuser, grant root to 'Shell', then rerun."

# 1b) BluDroid must have been opened once, so it has unpacked blu_autoload.py + its tree
adb shell "su -c '[ -f $APP/app/blu_autoload.py ]'" \
  || die "BluDroid has not unpacked its files yet. Open the BluDroid app once (let it load, then close it) and rerun."

# 2) Loaders. Our own two (m2loader.elf, usbloader.elf) ship bundled in binaries/.
#    The three upstream ones are fetched here, pinned to the exact tested versions,
#    straight from their own release pages - we never re-host other people's binaries.
BIN="$HERE/binaries"
fetch() { # name  url  sha256
  local dest="$BIN/$1" url="$2" sha="$3"
  if [ -f "$dest" ] && printf '%s  %s' "$sha" "$dest" | sha256sum -c --status 2>/dev/null; then
    echo "   have   $1"; return 0
  fi
  echo "   fetch  $1"
  curl -fL --retry 3 -o "$dest" "$url" \
    || die "download failed: $url
Place $1 in binaries/ by hand (see binaries/README.md) and rerun."
  printf '%s  %s' "$sha" "$dest" | sha256sum -c --status 2>/dev/null \
    || die "checksum mismatch for $1 (expected $sha). Delete binaries/$1 and retry."
}

say "Fetching upstream loaders (pinned versions, checksum-verified)"
fetch gen4-bypasser.elf \
  "https://github.com/azurejelly/ps5-m2-gen4-bypass/releases/download/1.1.0-b1/gen4-bypasser-1.1.0-b1.elf" \
  "bcaa7966f3bbae6f4744fa8053a76cbb1108f5cf85decf3906277fd1aba6c401"
fetch wobkot-elfldr.elf \
  "https://github.com/azurejelly/ps5-m2-gen4-bypass/releases/download/1.1.0-b1/wobkot-elfldr.elf" \
  "71d8856f3eafe7e1504e0fc31e1c3812b07dd4652c3cc05c15eea74a92f28ee9"
fetch autoloader-std.elf \
  "https://github.com/itsPLK/ps5-unified-autoloader/releases/download/v0.1.8-eb06156/ps5-unified-autoloader-v0.1.8-eb06156.elf" \
  "6396e3d4fd18c25dc2172b3550e6ff3dcd625f800b95295bf0b827a09c7069a1"

# Our own bundled loaders - just confirm the repo shipped them
for n in m2loader.elf usbloader.elf; do
  [ -f "$BIN/$n" ] || die "missing bundled loader binaries/$n (incomplete clone?)."
done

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
# Resolve BluDroid's app uid (varies per phone) instead of hardcoding it
U=\$(pm list packages -U \$P | sed -n 's/.*uid://p')
[ -n \"\$U\" ] || { echo '[-] could not resolve BluDroid uid'; exit 1; }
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
chown -R \$U:\$U \$A/app/autoloader.elf \$A/app/m2loader.elf \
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
