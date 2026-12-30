# PS5-OneTap-M2

**One-tap boot into Linux on a rejected M.2 drive, from your phone — no PC needed per boot.**

Works on M.2 drives the PS5 rejects as "incompatible" (e.g. a Gen3 drive), on **firmware 7.00–13.60**. The bypass is **experimental and Linux-only** — the drive becomes accessible from Linux, not from the PS5 OS. Also includes a standard phone-jailbreak chain and a USB-boot chain for normal use.

![Chain switcher app](docs/images/switcher.png)

## What this is

A small packaging over existing phone-based PS5 jailbreak tools that:
1. Fires the DHCPv6 blu-point RCE chain (via BluDroid)
2. Pushes the M.2 capability-check bypass (via azurejelly's modified elfldr + bypasser)
3. Immediately pushes our `m2loader.elf` in the same elfldr session
4. kexecs straight into Linux on the rejected M.2

**One tap. ~25 seconds. From phone to Linux.**

## What this is NOT

- Not an installer for Linux itself — you still need a working M.2 Linux setup (install via PS5-CachyOS + Flasher first).
- Not an upstream fork — just a thin layer over existing tools, with heavy credits.
- Not a bypass for PS5 OS game storage (upstream's capability-check bypass does not make rejected drives accepted for PS5 game storage).

## Requirements

- **Rooted Android phone**, arm64, Android 8+. Magisk/KernelSU.
- **BluDroid** app installed (edikiuspy's release — [download here](https://github.com/edikiuspy/BluDroid/releases))
- **Jailbroken PS5.** The blu-point exploit supports firmware 2.00–13.60, but **the M.2 bypass itself is firmware 7.00–13.60** (experimental, Linux-only; lower firmwares pending).
- **PS5 Linux already installed** on the M.2 drive — via [PS5-CachyOS](https://github.com/abrocoma/PS5-CachyOS) + [PS5-Linux-Flasher](https://github.com/abrocoma/PS5-Linux-Flasher).
- **Starter files** on PS5 internal (`/data/ps5-linux/`) — installed by [Linux Flasher](https://github.com/abrocoma/PS5-Linux-Flasher) → **M.2 Setup**.
- A Linux PC (or any Linux desktop) with `adb` for the initial setup.

## Install

```bash
git clone https://github.com/abrocoma/PS5-OneTap-M2
cd PS5-OneTap-M2
# Drop the 5 upstream binaries into binaries/ (see binaries/README.md for links)
./install.sh
```

The script:
- Pushes the binaries into BluDroid's app directory
- Patches `blu_autoload.py` to support multi-push via `chain.txt`
- Installs a small Magisk module (`bludroid-su`) that adds `/system/bin/su` → `/product/bin/su` for phones where Magisk puts `su` elsewhere (needed on some OnePlus/OOS builds)
- Sets the active chain to `bypass+linux`

**Reboot the phone once** after install so Magisk picks up the module.

## Use

1. Insert your rejected M.2 → PS5 shows "incompatible M.2 drive" screen.
2. Turn on your phone's Wi-Fi hotspot.
3. Make sure your PS5 is saved to that hotspot (do this once on a normal boot — PS5 auto-reconnects).
4. Open **BluDroid** → tap **Run**.
5. ~25 seconds later, Linux boots on the rejected M.2.

## Chain modes

Switch which chain BluDroid runs with the included Linux desktop app (`switcher/bludroid-chain.py`) or by hand:

```bash
adb shell "su -c 'cp /data/local/tmp/ps5onetap/chains/chain-CHAINNAME.txt \
  /data/data/com.edikiuspy.ps5blu/files/ps5blu/app/chain.txt'"
```

| Chain | What it does | When |
|---|---|---|
| **chain-bypass+linux.txt** (default) | bypass → m2loader → Linux | Rejected M.2 (needs the bypass), fw 7.00–13.60 |
| **chain-bypass+pldmgr.txt** | bypass → pldmgr on the PS5 | Rejected M.2, then launch payloads from the console, fw 7.00–13.60 |
| **chain-linux.txt** | m2loader → Linux (no bypass) | PS5-accepted/formatted M.2 with our setup, fw 2.00–13.60 |
| **chain-bypass-only.txt** | bypass only, leaves elfldr on 9021 | Unlock a rejected M.2, then push a payload by hand |
| **chain-pldmgr.txt** | standard autoloader → pldmgr → jailbroken PS5 home | Normal boot, want PS5 OS jailbroken |
| **chain-usb.txt** | usbloader → Linux from USB | Boot from a flashed CachyOS USB drive |

## Credits

All the heavy lifting is upstream — we're a packaging layer.

- **[Gl0ttis/ps5-blu-point](https://github.com/Gl0ttis/ps5-blu-point)** — DHCPv6 pre-auth RCE + Relapse kernel exploit.
- **[Darkatek7/ps5-blu-point-autoloader](https://github.com/Darkatek7/ps5-blu-point-autoloader)** — `blu_autoload.py` wrapper (we patch it to add multi-push).
- **[azurejelly/ps5-m2-gen4-bypass](https://github.com/azurejelly/ps5-m2-gen4-bypass)** — Modified elfldr (SceRemotePlay attach) and `gen4-bypasser.elf` (M.2 capability patch).
- **[edikiuspy/BluDroid](https://github.com/edikiuspy/BluDroid)** — The Android app that runs the whole chain from a phone.
- **[itsPLK/ps5-unified-autoloader](https://github.com/itsPLK/ps5-unified-autoloader)** — Standard autoloader → pldmgr starter.
- **[ufm42/kexp](https://github.com/ufm42/kexp)** — Kernel escalation stage inside Relapse.
- **[ps5-linux-loader](https://github.com/ps5-linux/ps5-linux-loader)** — The `m2loader.elf` / `usbloader.elf` codebase our loaders build on.

Our contribution: chain.txt multi-push patch, `bludroid-su` Magisk module, chain variants, the Linux chain-switcher app, and the integration/testing docs.

## License

GPL-3.0 (matching the loaders codebase we depend on).
