# PS5-OneTap-M2

**One-tap boot into Linux on a rejected M.2 drive, from your phone — no PC needed per boot.**

Works on M.2 drives the PS5 rejects as "incompatible" (e.g. a Gen3 drive), on **firmware 7.00–13.60**. The bypass is **experimental and Linux-only** — the drive becomes accessible from Linux, not from the PS5 OS. Also includes a standard phone-jailbreak chain and a USB-boot chain for normal use.

<p align="center"><img src="docs/images/switcher.png" alt="Chain switcher app" width="460"></p>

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

**On the PS5**
- **Jailbroken PS5, firmware 4.00–13.60.** The M.2 slot only works from firmware 4.00, so that's the floor for anything here. **The M.2 bypass itself is firmware 7.00–13.60** (experimental, Linux-only; lower firmwares pending).
- **PS5 Linux already installed** on the M.2 drive — via [PS5-CachyOS](https://github.com/abrocoma/PS5-CachyOS) + [PS5-Linux-Flasher](https://github.com/abrocoma/PS5-Linux-Flasher).
- **Starter files** on PS5 internal (`/data/ps5-linux/`) — installed by [Linux Flasher](https://github.com/abrocoma/PS5-Linux-Flasher) → **M.2 Setup**.

**On the phone**
- **Rooted Android**, arm64, Android 8+ (Magisk or KernelSU).
- **[BluDroid](https://github.com/edikiuspy/BluDroid/releases)** installed **and opened once** — the first launch unpacks the files the installer patches.
- Root **granted to "Shell"** (Magisk → Superuser), and **USB debugging** on.

**On the Linux PC (one-time setup only)**
- `adb` and `curl` installed, plus an internet connection — `install.sh` downloads the upstream loaders for you.

## Install

One-time setup from a Linux PC. You do **not** download any loaders by hand — the installer fetches them.

**1. Prep the phone:** install BluDroid, **open it once** (let it finish loading, then close it), and in **Magisk → Superuser** grant root to **Shell**. Turn on **USB debugging** and plug the phone into the PC.

**2. Clone and run the installer:**

```bash
git clone https://github.com/abrocoma/PS5-OneTap-M2
cd PS5-OneTap-M2
./install.sh
```

The installer will:
- Check your setup (adb/curl present, phone connected, BluDroid installed + opened, root working)
- **Download the three upstream loaders** — pinned to tested versions and checksum-verified — straight from their own release pages (our own two loaders already ship in `binaries/`; nothing to fetch by hand — see [binaries/README.md](binaries/))
- Push all loaders into BluDroid's app directory
- Patch `blu_autoload.py` to support multi-push via `chain.txt`
- Install the `bludroid-su` Magisk module (maps `/system/bin/su` → `/product/bin/su` on phones — e.g. some OnePlus/OOS builds — that put `su` elsewhere)
- Set the default chain to `bypass+linux`

**3. Reboot the phone once** so Magisk loads the `bludroid-su` module.

**4. Configure BluDroid (once).** Open BluDroid and set:
- **Firmware** — your PS5's firmware (e.g. `13.60`)
- **Interface** — your phone's hotspot AP interface (often `wlan1` or `ap0`)
- **Target IP** — the PS5's IP address on your hotspot

  To find the IP: on a **normal** boot, connect the PS5 to the phone's hotspot (PS5 *Settings → Network*), then read its address under *Settings → Network → Connection Status* (or your phone's hotspot "connected devices" list). The PS5 keeps that address and auto-reconnects next time — if your phone allows it, reserve/pin the IP so it never changes.

> Offline PC? You can pre-place the three upstream loaders in `binaries/` yourself — [binaries/README.md](binaries/) lists the exact files and versions — and the installer will skip the download.

## Use (every boot — phone only, no PC)

1. Turn on your phone's **Wi-Fi hotspot**.
2. **Power on the PS5 with the rejected M.2 inserted** → it joins the hotspot and shows the "incompatible M.2 drive" screen.
3. Open **BluDroid** → tap **Run**.
4. ~25 seconds later, Linux boots on the rejected M.2.

> First time only: make sure the PS5 is actually saved to the hotspot and its IP is set in BluDroid (setup step 4), so it reconnects on its own every boot after.

Want to change which chain runs, or set the Linux VRAM size? Use the desktop switcher (below).

## Chain modes

Use the included Linux desktop app — plug in the phone and run:

```bash
python3 switcher/bludroid-chain.py     # needs python3 + tkinter + adb
```

Pick a chain (and optionally a **Linux VRAM** size) and it sets the active chain on the phone. Or do it by hand:

```bash
adb shell "su -c 'cp /data/local/tmp/ps5onetap/chains/chain-CHAINNAME.txt \
  /data/data/com.edikiuspy.ps5blu/files/ps5blu/app/chain.txt'"
```

| Chain | What it does | When |
|---|---|---|
| **chain-bypass+linux.txt** (default) | bypass → m2loader → Linux | Rejected M.2 (needs the bypass), fw 7.00–13.60 |
| **chain-bypass+pldmgr.txt** | bypass → pldmgr on the PS5 | Rejected M.2, then launch payloads from the console, fw 7.00–13.60 |
| **chain-linux.txt** | m2loader → Linux (no bypass) | PS5-accepted/formatted M.2 with our setup, fw 4.00–13.60 |
| **chain-usb.txt** | usbloader → Linux from USB | Boot from a flashed CachyOS USB drive |
| **chain-pldmgr.txt** | standard autoloader → pldmgr → jailbroken PS5 home | Normal boot, want PS5 OS jailbroken |

## Linux VRAM

The switcher app can also set how much memory the GPU gets in Linux. Pick a size under **Linux VRAM**, then press one of the two **M2 Linux boot** chains. The phone sends a tiny payload before `m2loader.elf`, which writes `/data/ps5-linux/vram.txt` on the PS5.

- The size is set again at every start with that chain. **Keep current** leaves the PS5's own setting alone from then on.
- Needs the starter files on the PS5 (Linux Flasher → **M.2 Setup**).
- A Linux USB drive plugged into the PS5 has priority: m2loader then uses the `vram.txt` on that drive.

The payloads ship prebuilt in `payload/` (one `setvram-<size>.elf` per size — our own code, so they're committed here). To rebuild them yourself: `cd payload && make PS5_PAYLOAD_SDK=/path/to/ps5-payload-sdk`.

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
