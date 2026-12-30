#!/usr/bin/env python3
"""BluDroid chain switcher — pick which chain BluDroid pushes, from Linux."""

import tkinter as tk
from tkinter import ttk, messagebox
import subprocess
import threading

PKG = "com.edikiuspy.ps5blu"
APP = f"/data/data/{PKG}/files/ps5blu/app"
BK  = "/data/local/tmp/ps5onetap/chains"

CHAINS = [
    ("Bypass + Linux  (rejected M.2 → Linux)", "chain-bypass+linux.txt"),
    ("Pldmgr          (normal jailbreak)",     "chain-pldmgr.txt"),
    ("USB             (Linux from USB drive)", "chain-usb.txt"),
]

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

def current_chain():
    ok, out = adb("shell", "su", "-c", f"head -1 {APP}/chain.txt 2>/dev/null")
    if not ok or not out:
        return "?"
    return out.strip().lstrip("# ")[:60]

class App(tk.Tk):
    def __init__(self):
        super().__init__()
        self.title("PS5-OneTap-M2")
        self.geometry("520x370")
        self.resizable(False, False)

        ttk.Label(self, text="PS5-OneTap-M2",
                  font=("Sans", 18, "bold")).pack(pady=(10, 0))
        ttk.Label(self, text="One-tap Linux on a rejected M.2 — from your phone",
                  foreground="#555").pack(pady=(0, 4))
        self.status = ttk.Label(self, text="Checking phone…", foreground="gray")
        self.status.pack()

        frm = ttk.Frame(self); frm.pack(pady=14, padx=20, fill="x")
        self.buttons = []
        for label, fname in CHAINS:
            b = ttk.Button(frm, text=label, width=48,
                           command=lambda f=fname, l=label: self.switch(f, l))
            b.pack(pady=4, fill="x")
            self.buttons.append(b)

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
        def work():
            self.say(f"→ switching to {label}")
            ok, out = adb("shell", "su", "-c",
                          f"cp -f {BK}/{fname} {APP}/chain.txt && "
                          f"chown u0_a250:u0_a250 {APP}/chain.txt && chmod 644 {APP}/chain.txt && echo OK")
            if ok and "OK" in out:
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
