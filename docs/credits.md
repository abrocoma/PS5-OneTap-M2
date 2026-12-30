# Credits & attribution

Full upstream tree, oldest-to-newest:

| Layer | Project | What it does |
|---|---|---|
| Kernel exploit | [Gl0ttis/ps5-blu-point](https://github.com/Gl0ttis/ps5-blu-point) | DHCPv6 pre-auth RCE + Relapse kernel ROP |
| Final escalation | [ufm42/kexp](https://github.com/ufm42/kexp) | Kernel exploit stage (bundled in Relapse) |
| Autoloader stdlib | [itsPLK/ps5-unified-autoloader](https://github.com/itsPLK/ps5-unified-autoloader) | `autoloader.elf` → pldmgr setup |
| Wrapper runner | [Darkatek7/ps5-blu-point-autoloader](https://github.com/Darkatek7/ps5-blu-point-autoloader) | `blu_autoload.py` end-to-end runner (we patch this) |
| M.2 bypass payloads | [azurejelly/ps5-m2-gen4-bypass](https://github.com/azurejelly/ps5-m2-gen4-bypass) | `gen4-bypasser.elf` + modified SceRemotePlay-attach `wobkot-elfldr.elf`. Firmware **7.00–13.60** (experimental, Linux-only); per-version offsets derived from [Gl0ttis/ps5-ddd-bypass](https://github.com/Gl0ttis/ps5-ddd-bypass)'s `.bss` base + firmware-detection approach. Full code patches first verified on 13.20, so edges like 13.60 are "limited capacity". |
| Phone client | [edikiuspy/BluDroid](https://github.com/edikiuspy/BluDroid) | Android app that runs the whole chain on arm64 phones |
| Linux loaders | [ps5-linux/ps5-linux-loader](https://github.com/ps5-linux/ps5-linux-loader) | `m2loader.elf` / `usbloader.elf` codebase (we build via [PS5-Linux-Flasher](https://github.com/abrocoma/PS5-Linux-Flasher)) |

## Our contribution

- `patches/blu_autoload-chain.patch` — chain.txt multi-push extension to `blu_autoload.py`
- `magisk-module/bludroid-su.zip` — adds `/system/bin/su` → `/product/bin/su` for phones where Magisk puts `su` elsewhere (OnePlus/OOS)
- `chains/chain-*.txt` — three chain variants
- `switcher/bludroid-chain.py` — Linux GUI to switch chain mode via adb
- `install.sh` — one-command setup via adb
- Integration testing proving the azurejelly bypass + m2loader can chain back-to-back in one elfldr session
