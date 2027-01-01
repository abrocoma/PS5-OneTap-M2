# Loaders

You normally don't need to touch this folder — `install.sh` handles everything.

## Our own loaders (committed here)

| File | Source |
|---|---|
| `m2loader.elf` | [PS5-Linux-Flasher](https://github.com/abrocoma/PS5-Linux-Flasher) (ours) |
| `usbloader.elf` | [PS5-Linux-Flasher](https://github.com/abrocoma/PS5-Linux-Flasher) (ours) |

These ship in the repo, so a clone already has them.

## Upstream loaders (downloaded by `install.sh`)

`install.sh` fetches these automatically, pinned to the exact tested versions and
checksum-verified, straight from each project's own release page. They are **not**
committed here — we don't re-host other people's jailbreak binaries.

| File | From | Pinned version | sha256 |
|---|---|---|---|
| `gen4-bypasser.elf` | [azurejelly/ps5-m2-gen4-bypass](https://github.com/azurejelly/ps5-m2-gen4-bypass/releases) | `1.1.0-b1` | `bcaa7966…` |
| `wobkot-elfldr.elf` | [azurejelly/ps5-m2-gen4-bypass](https://github.com/azurejelly/ps5-m2-gen4-bypass/releases) (modified elfldr, attaches to SceRemotePlay) | `1.1.0-b1` | `71d8856f…` |
| `autoloader-std.elf` | [itsPLK/ps5-unified-autoloader](https://github.com/itsPLK/ps5-unified-autoloader/releases) | `v0.1.8-eb06156` | `6396e3d4…` |

## Offline / manual install

If the PC can't reach GitHub, download the three files above yourself, rename them to
the names in the table, and drop them in this folder. `install.sh` checks the sha256 of
anything already present and skips the download.
