# Place the following files here before running `install.sh`

| File | Source | Notes |
|---|---|---|
| `gen4-bypasser.elf` | https://github.com/azurejelly/ps5-m2-gen4-bypass/releases | 1.1.0-b1 or later; rename `gen4-bypasser-1.1.0-b1.elf` to `gen4-bypasser.elf` |
| `wobkot-elfldr.elf` | same release | Modified elfldr that attaches to SceRemotePlay |
| `autoloader-std.elf` | https://github.com/itsPLK/ps5-unified-autoloader/releases | itsPLK's standard autoloader; rename `autoloader.elf` to `autoloader-std.elf` |
| `m2loader.elf` | https://github.com/abrocoma/PS5-Linux-Flasher/releases | Our M.2 loader |
| `usbloader.elf` | https://github.com/abrocoma/PS5-Linux-Flasher/releases | Our USB loader (named `usbloader.elf`) |

Why not bundled: respects upstream ownership and avoids re-hosting jailbreak binaries.
The rest of this repository is our own (chains, patch, module, switcher) and ships inside.
