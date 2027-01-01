#!/usr/bin/env python3
"""BluDroid chain switcher — pick which chain BluDroid pushes, from Linux."""

import os
import tkinter as tk
from tkinter import ttk, messagebox
import subprocess
import threading

PKG = "com.edikiuspy.ps5blu"
APP = f"/data/data/{PKG}/files/ps5blu/app"
BK  = "/data/local/tmp/ps5onetap/chains"

# (label, chain filename, firmware region)
CHAINS = [
    ("JB + Bypass + M2 Linux boot", "chain-bypass+linux.txt", "rejected M.2 (Gen3 or Gen4) · fw 7.00–13.60"),
    ("JB + Bypass + Pldmgr", "chain-bypass+pldmgr.txt", "Gen3 or Gen4 · fw 7.00–13.60"),
    ("JB + M2 Linux boot", "chain-linux.txt", "only for a PS5-formatted Gen4 · fw 4.00–13.60"),
    ("JB + USB Linux boot", "chain-usb.txt", "fw 4.00–13.60"),
    ("JB + Pldmgr", "chain-pldmgr.txt", "fw 4.00–13.60"),
]

# GPU VRAM for Linux, for the chains that start it from the M.2. The chosen size
# is sent to the PS5 as a tiny payload before m2loader, which reads it.
VRAM_CHAINS = ("chain-bypass+linux.txt", "chain-linux.txt")
VRAM = [("Keep current", None), ("512 MB", 512), ("2 GB", 2048),
        ("4 GB", 4096), ("6 GB", 6144), ("8 GB", 8192)]
PAYLOADS = os.path.join(os.path.dirname(os.path.realpath(__file__)), "..", "payload")

def adb(*args, su=False, timeout=15):
    """Run an adb command, return (ok, stdout+stderr)."""
    cmd = ["adb"] + list(args)
    if su:
        # last arg is the shell command, wrap in su -c
        cmd = ["adb", "shell", "su", "-c", args[-1]] if args[0] == "shell" else cmd
    try:
        r = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        return r.returncode == 0, (r.stdout + r.stderr).strip()
    except Exception as e:
        return False, str(e)

def detect_device():
    ok, out = adb("devices")
    if not ok:
        return None
    for line in out.splitlines()[1:]:
        if "\tdevice" in line:
            return line.split("\t")[0]
    return None

# The app dir is SELinux app_data_file with per-app MLS categories, so root
# (magisk domain) can neither read nor write chain.txt directly. Act AS the
# app's own uid instead. Resolve the uid via pm (not blocked by the app label).
APPUID = f"$(pm list packages -U {PKG} | sed -n 's/.*uid://p')"

def current_chain():
    ok, out = adb("shell", "su", "-c",
                  f"U={APPUID}; su $U -c 'head -1 {APP}/chain.txt 2>/dev/null'")
    if not ok or not out:
        return "?"
    return out.strip().lstrip("# ")[:60]

def switch_chain(fname, mb=None):
    """Make fname the active chain, with a VRAM step first if mb is set."""
    src, dst, extra = f"{BK}/{fname}", f"{APP}/chain.txt", ""
    build = f"cp -f {src} {dst}"
    if mb and fname in VRAM_CHAINS:
        elf = f"setvram-{mb}.elf"
        tmp = f"/data/local/tmp/{elf}"
        ok, out = adb("push", os.path.join(PAYLOADS, elf), tmp)
        if not ok:
            return False, out
        adb("shell", "chmod", "644", tmp)
        # keep the comment on line 1: current_chain() shows it
        build = (f"cp -f {tmp} {APP}/{elf} && chmod 644 {APP}/{elf} && "
                 f"{{ head -n 1 {src}; echo {elf}; tail -n +2 {src}; }} > {dst}")
    # Write chain.txt AS the app uid (see APPUID note above).
    ok, out = adb("shell", "su", "-c",
                  f"U={APPUID}; su $U -c '{build} && chmod 644 {dst}' && echo OK")
    return ok and "OK" in out, out

class App(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("PS5-OneTap-M2")
        self.geometry("600x640")
        self.resizable(False, False)

        ttk.Label(self, text="PS5-OneTap-M2",
                  font=("Sans", 18, "bold")).pack(pady=(10, 0))
        ttk.Label(self, text="One-tap Linux on a rejected M.2 — from your phone",
                  foreground="#555").pack(pady=(0, 4))
        self.status = ttk.Label(self, text="Checking phone…", foreground="gray")
        self.status.pack()

        frm = ttk.Frame(self); frm.pack(pady=14, padx=20, fill="x")
        self.buttons = []
        for label, fname, fw in CHAINS:
            b = ttk.Button(frm, text=label, width=48,
                           command=lambda f=fname, l=label: self.switch(f, l))
            b.pack(pady=(6, 0), fill="x")
            ttk.Label(frm, text=fw, foreground="#777", font=("Sans", 8),
                      anchor="center", justify="center").pack(pady=(0, 2), fill="x")
            self.buttons.append(b)

        vrow = ttk.Frame(self); vrow.pack()
        ttk.Label(vrow, text="Linux VRAM (M2 Linux boot only):").grid(row=0, column=0, padx=4)
        self.vram = ttk.Combobox(vrow, values=[v[0] for v in VRAM], state="readonly", width=13)
        self.vram.current(0)
        self.vram.grid(row=0, column=1, padx=4)
        ttk.Label(self, text="choose it first, then press a chain above", foreground="#777",
                  font=("Sans", 8)).pack()

        ttk.Separator(self, orient="horizontal").pack(fill="x", padx=16, pady=8)
        self.active = ttk.Label(self, text="Active: (?)", font=("Sans", 10))
        self.active.pack()

        row = ttk.Frame(self); row.pack(pady=10)
        ttk.Button(row, text="Launch BluDroid",
                   command=self.launch).grid(row=0, column=0, padx=4)
        ttk.Button(row, text="Refresh", command=self.refresh).grid(row=0, column=1, padx=4)
        ttk.Button(row, text="Quit", command=self.destroy).grid(row=0, column=2, padx=4)

        self.log = tk.Text(self, height=4, font=("Monospace", 9),
                           bg="#111", fg="#ddd")
        self.log.pack(fill="x", padx=16, pady=(6, 10))

        self.after(100, self.refresh)

    def say(self, msg):
        self.log.insert("end", msg + "\n"); self.log.see("end")

    def set_enabled(self, ok):
        state = "normal" if ok else "disabled"
        for b in self.buttons: b.configure(state=state)

    def refresh(self):
        def work():
            dev = detect_device()
            if not dev:
                self.status.configure(text="No phone detected (adb) — plug in and enable USB debugging", foreground="#b00")
                self.set_enabled(False)
                self.active.configure(text="Active: (no phone)")
                return
            self.status.configure(text="Phone connected", foreground="#070")
            self.set_enabled(True)
            self.active.configure(text=f"Active: {current_chain()}")
        threading.Thread(target=work, daemon=True).start()

    def switch(self, fname, label):
        size, mb = VRAM[self.vram.current()]
        if mb and fname in VRAM_CHAINS:
            label += f", VRAM {size}"
        def work():
            self.say(f"→ switching to {label}")
            ok, out = switch_chain(fname, mb)
            if ok:
                self.say("   done.")
                self.active.configure(text=f"Active: {label}")
            else:
                self.say(f"   FAILED: {out}")
                messagebox.showerror("Switch failed", out or "unknown error")
        threading.Thread(target=work, daemon=True).start()

    def launch(self):
        ok, out = adb("shell", "monkey", "-p", PKG,
                      "-c", "android.intent.category.LAUNCHER", "1")
        self.say("launched BluDroid" if ok else f"launch failed: {out}")

if __name__ == "__main__":
    App().mainloop()
