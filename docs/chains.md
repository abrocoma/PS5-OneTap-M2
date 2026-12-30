# Chain variants

BluDroid pushes payloads to the PS5's elfldr (TCP 9021) after the RCE. Our `chain.txt` patch to `blu_autoload.py` lets you push a sequence instead of a single file.

Chain files live on the phone at `/data/local/tmp/ps5onetap/chains/`. Switch by copying one over the active `chain.txt` in BluDroid's app dir.

## chain-bypass+linux.txt

```
autoloader.elf
m2loader.elf
```

- `autoloader.elf` is swapped on the phone with `gen4-bypasser.elf` (we repurpose the filename so BluDroid's single-push path still works if chain.txt is missing).
- `m2loader.elf` kexecs Linux from `/data/ps5-linux/`.

## chain-pldmgr.txt

```
autoloader-std.elf
```

- Pushes the standard itsPLK autoloader → pldmgr starts on PS5 → reads `/data/pldmgr/autoload.txt`.
- No M.2 bypass; for a normal boot (no rejected drive in slot).

## chain-usb.txt

```
usbloader.elf
```

- No bypass. Pushes `usbloader.elf` which boots Linux from a CachyOS USB drive plugged into the PS5.
