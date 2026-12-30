# Chain variants

BluDroid pushes payloads to the PS5's elfldr (TCP 9021) after the RCE. Our `chain.txt` patch to `blu_autoload.py` lets you push a sequence instead of a single file. A line starting with `!` is a delay in ms before the next payload.

Chain files live on the phone at `/data/local/tmp/ps5onetap/chains/`. Switch by copying one over the active `chain.txt` in BluDroid's app dir — the Linux desktop switcher (`switcher/bludroid-chain.py`) does this for you.

> `autoloader.elf` is `gen4-bypasser.elf` renamed on the phone (so BluDroid's single-push fallback still fires the bypass if `chain.txt` is missing). `autoloader-std.elf` is the itsPLK unified autoloader that starts pldmgr.

| Chain | Pushes | For | Firmware |
|---|---|---|---|
| `chain-bypass+linux.txt` | bypass → m2loader | rejected M.2 (Gen3/Gen4) → straight into Linux | 7.00–13.60 |
| `chain-bypass+pldmgr.txt` | bypass → pldmgr | rejected M.2, then Payload Manager on the PS5 | 7.00–13.60 |
| `chain-bypass-only.txt` | bypass only | unlock a rejected M.2, then push a payload by hand | 7.00–13.60 |
| `chain-linux.txt` | m2loader (no bypass) | PS5-accepted/formatted M.2 → Linux | 2.00–13.60 |
| `chain-usb.txt` | usbloader | Linux from a flashed CachyOS USB drive | 2.00–13.60 |
| `chain-pldmgr.txt` | autoloader-std → pldmgr | normal jailbreak, no bypass | 2.00–13.60 |

The M.2 bypass is experimental and Linux-only (see the README).

## chain-bypass+linux.txt

```
autoloader.elf
m2loader.elf
```

- Fires `gen4-bypasser.elf` to unlock the rejected M.2, then `m2loader.elf` kexecs Linux from `/data/ps5-linux/`. One tap, phone to Linux.

## chain-bypass+pldmgr.txt

```
autoloader.elf
!3000
autoloader-std.elf
```

- Fires the bypass; the console boots normally, then after a short delay `autoloader-std.elf` starts pldmgr so you can launch payloads (e.g. testflasher) from the PS5 screen. Tune the `!3000` delay if pldmgr doesn't appear.

## chain-bypass-only.txt

```
autoloader.elf
```

- Fires the bypass and stops, leaving the modified `wobkot-elfldr` listening on 9021. Push the next payload by hand, e.g. from a PC: `nc -q0 <PS5_IP> 9021 < testflasher.elf`.

## chain-linux.txt

```
m2loader.elf
```

- No bypass. For a PS5-accepted M.2 (e.g. a formatted Gen4) that already has the m2linux setup: jailbreak → `m2loader.elf` → kexec into Linux.

## chain-usb.txt

```
usbloader.elf
```

- No bypass. Pushes `usbloader.elf`, which boots Linux from a CachyOS USB drive plugged into the PS5 (accessed via `/mnt/usb*`).

## chain-pldmgr.txt

```
autoloader-std.elf
```

- Pushes the standard itsPLK autoloader → pldmgr starts on PS5 → reads `/data/pldmgr/autoload.txt`.
- No M.2 bypass; for a normal boot (no rejected drive in slot).
