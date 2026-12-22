#!/usr/bin/env python3
import os
import socket
import subprocess
import sys
import threading
import time
import tkinter as tk
from tkinter import ttk, messagebox

ADB = "adb"
SCRCPY = "scrcpy"
DEFAULT_ADDR = "192.168.1.110:5555"
KNOWN_ADDRS = [DEFAULT_ADDR]
LAST_FILE = os.path.expanduser("~/.config/myPyScrcpy/last_addr.txt")


def run(cmd, timeout=10):
    try:
        p = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout)
        return (p.stdout or "") + (p.stderr or "")
    except Exception as e:
        return str(e)


def normalize_addr(text):
    text = (text or "").strip()
    if text.startswith("adb connect "):
        text = text[len("adb connect "):].strip()
    if not text:
        return ""
    if text.isdigit():
        return "192.168.1.110:" + text
    if ":" not in text:
        return text + ":5555"
    return text


def port_open(addr, timeout=1.5):
    try:
        host, port = addr.rsplit(":", 1)
        with socket.create_connection((host, int(port)), timeout=timeout):
            return True
    except Exception:
        return False


def adb_devices():
    out = run([ADB, "devices", "-l"], timeout=10)
    devices = {}
    for line in out.splitlines()[1:]:
        parts = line.strip().split()
        if len(parts) < 2:
            continue
        model = ""
        for part in parts[2:]:
            if part.startswith("model:"):
                model = part[len("model:"):].replace("_", " ")
        devices[parts[0]] = (parts[1], model)
    return devices


def discover_avahi():
    found = []
    for service in ("_adb._tcp", "_adb-tls-connect._tcp"):
        out = run(["avahi-browse", "-rtp", service], timeout=6)
        for line in out.splitlines():
            fields = line.split(";")
            if len(fields) >= 9 and fields[0] == "=" and fields[2] == "IPv4":
                addr = fields[7] + ":" + fields[8]
                if addr not in found:
                    found.append(addr)
    return found


def adb_connect(addr):
    if not port_open(addr):
        return False, addr + " 端口不通，手机无线调试可能没开，或 IP/端口不对"
    out = run([ADB, "connect", addr], timeout=10).strip()
    for _ in range(10):
        if run([ADB, "-s", addr, "get-state"], timeout=5).strip() == "device":
            return True, out
        time.sleep(0.5)
    return False, out or (addr + " 连接后状态不正常")


def sort_key(item):
    serial, (state, _model) = item
    return (0 if state == "device" else 1,
            0 if serial.endswith(":5555") else 1,
            serial)


def scan_devices(status=None):
    run([ADB, "start-server"], timeout=15)
    devices = adb_devices()
    for round_no in range(2):
        if any(state == "device" for state, _ in devices.values()):
            break
        candidates = []
        for addr in KNOWN_ADDRS + discover_avahi():
            if addr not in candidates:
                candidates.append(addr)
        candidates.sort(key=lambda a: 0 if a.endswith(":5555") else 1)
        tried_ips = set()
        for addr in candidates:
            if devices.get(addr, ("", ""))[0] == "device":
                continue
            ip = addr.rsplit(":", 1)[0]
            if ip in tried_ips:
                continue
            if status:
                status("正在尝试连接 " + addr)
            ok, _msg = adb_connect(addr)
            if ok:
                tried_ips.add(ip)
            devices = adb_devices()
            if any(state == "device" for state, _ in devices.values()):
                break
        if round_no == 0 and not any(s == "device" for s, _ in devices.values()):
            time.sleep(1)
            devices = adb_devices()
    working_ips = {s.rsplit(":", 1)[0] for s, (st, _) in devices.items()
                   if st == "device" and ":" in s}
    for serial, (state, _model) in list(devices.items()):
        if state != "device" and ":" in serial \
                and serial.rsplit(":", 1)[0] in working_ips:
            run([ADB, "disconnect", serial], timeout=5)
    devices = adb_devices()
    return sorted(devices.items(), key=sort_key)


def ensure_device(serial):
    if run([ADB, "-s", serial, "get-state"], timeout=5).strip() == "device":
        return True, ""
    if ":" not in serial:
        return False, serial + " 状态不正常，请重新插拔 USB 或在手机上确认授权"
    run([ADB, "disconnect", serial], timeout=5)
    return adb_connect(serial)


def load_last_addr():
    try:
        with open(LAST_FILE) as f:
            addr = normalize_addr(f.read())
            if addr:
                return addr
    except Exception:
        pass
    return DEFAULT_ADDR


def save_last_addr(addr):
    try:
        os.makedirs(os.path.dirname(LAST_FILE), exist_ok=True)
        with open(LAST_FILE, "w") as f:
            f.write(addr + "\n")
    except Exception:
        pass


class App:
    def __init__(self, root, start_addr=""):
        self.root = root
        root.title("myPyScrcpy")
        root.geometry("520x420")
        self.procs = {}
        self.devices = []
        self.busy = False

        frame = ttk.Frame(root, padding=8)
        frame.pack(fill=tk.BOTH, expand=True)

        self.listbox = tk.Listbox(frame)
        self.listbox.pack(fill=tk.BOTH, expand=True, side=tk.LEFT)
        self.listbox.bind("<Double-Button-1>", lambda _e: self.connect())
        scroll = ttk.Scrollbar(frame, command=self.listbox.yview)
        scroll.pack(side=tk.RIGHT, fill=tk.Y)
        self.listbox.config(yscrollcommand=scroll.set)

        manual = ttk.Frame(root, padding=(8, 0, 8, 4))
        manual.pack(fill=tk.X)
        ttk.Label(manual, text="手动连接:").pack(side=tk.LEFT)
        self.addr_entry = ttk.Entry(manual)
        self.addr_entry.pack(side=tk.LEFT, fill=tk.X, expand=True, padx=4)
        self.addr_entry.insert(0, normalize_addr(start_addr) or load_last_addr())
        self.addr_entry.bind("<Return>", lambda _e: self.manual_connect())
        ttk.Button(manual, text="连接并投屏",
                   command=self.manual_connect).pack(side=tk.LEFT)

        hint = tk.Label(root, anchor=tk.W, padx=8, fg="gray",
                        text="可填 IP:端口、只填 IP、或只填手机上显示的端口号")
        hint.pack(fill=tk.X)

        btns = ttk.Frame(root, padding=8)
        btns.pack(fill=tk.X)
        ttk.Button(btns, text="刷新设备", command=self.scan).pack(side=tk.LEFT)
        ttk.Button(btns, text="投屏", command=self.connect).pack(side=tk.LEFT, padx=4)
        ttk.Button(btns, text="断开投屏", command=self.disconnect).pack(side=tk.LEFT)
        ttk.Button(btns, text="退出", command=root.destroy).pack(side=tk.RIGHT)

        self.status = tk.Label(root, text="就绪", anchor=tk.W, padx=8)
        self.status.pack(fill=tk.X)

        if start_addr:
            self.manual_connect()
        else:
            self.scan()

    def set_status(self, text):
        self.root.after(0, lambda: self.status.config(text=text))

    def show_devices(self, devices):
        self.devices = [serial for serial, _ in devices]
        self.listbox.delete(0, tk.END)
        for serial, (state, model) in devices:
            label = serial
            if model:
                label += "  " + model
            if state != "device":
                label += "  [" + state + "]"
            self.listbox.insert(tk.END, label)
        if self.devices:
            self.listbox.selection_set(0)
            ok = sum(1 for _s, (st, _m) in devices if st == "device")
            self.status.config(text="找到 %d 个设备，可用 %d 个" % (len(devices), ok))
        else:
            self.status.config(
                text="没找到设备：确认手机无线调试已开，或在上面手动填端口连接")

    def scan(self):
        if self.busy:
            return
        self.busy = True
        self.status.config(text="正在搜索设备…")

        def work():
            devices = scan_devices(self.set_status)
            self.busy = False
            self.root.after(0, lambda: self.show_devices(devices))

        threading.Thread(target=work, daemon=True).start()

    def manual_connect(self):
        if self.busy:
            return
        addr = normalize_addr(self.addr_entry.get())
        if not addr:
            messagebox.showinfo("提示", "请先填 IP:端口，或只填端口号")
            return
        self.addr_entry.delete(0, tk.END)
        self.addr_entry.insert(0, addr)
        self.busy = True
        self.status.config(text="正在手动连接 " + addr + " …")

        def work():
            ok, msg = adb_connect(addr)
            devices = scan_devices() if ok else sorted(adb_devices().items(),
                                                       key=sort_key)
            self.busy = False

            def done():
                self.show_devices(devices)
                if ok:
                    save_last_addr(addr)
                    if addr in self.devices:
                        idx = self.devices.index(addr)
                        self.listbox.selection_clear(0, tk.END)
                        self.listbox.selection_set(idx)
                    self.launch(addr)
                else:
                    self.status.config(text="手动连接失败")
                    messagebox.showerror("连接失败", msg)

            self.root.after(0, done)

        threading.Thread(target=work, daemon=True).start()

    def connect(self):
        sel = self.listbox.curselection()
        if not sel:
            messagebox.showinfo("提示", "请先选择设备，或在上面手动填端口连接")
            return
        self.launch(self.devices[sel[0]])

    def launch(self, serial):
        p = self.procs.get(serial)
        if p and p.poll() is None:
            self.status.config(text=serial + " 已在投屏")
            return
        self.status.config(text="正在连接 " + serial + " …")

        def work():
            ok, msg = ensure_device(serial)

            def done():
                if not ok:
                    self.status.config(text="连接失败")
                    messagebox.showerror("连接失败", msg)
                    self.scan()
                    return
                try:
                    proc = subprocess.Popen(
                        [SCRCPY, "--serial", serial],
                        stdout=subprocess.DEVNULL, stderr=subprocess.PIPE,
                        text=True)
                except Exception as e:
                    messagebox.showerror("错误", str(e))
                    return
                self.procs[serial] = proc
                self.status.config(text="正在投屏 " + serial)
                self.root.after(2500, lambda: self.check_proc(serial, proc))

            self.root.after(0, done)

        threading.Thread(target=work, daemon=True).start()

    def check_proc(self, serial, proc):
        if proc.poll() is None:
            return
        err = ""
        try:
            err = (proc.stderr.read() or "").strip()
        except Exception:
            pass
        self.procs.pop(serial, None)
        self.status.config(text="投屏已退出 " + serial)
        if err:
            messagebox.showerror("scrcpy 退出", err[-800:])

    def disconnect(self):
        sel = self.listbox.curselection()
        if not sel:
            return
        serial = self.devices[sel[0]]
        p = self.procs.pop(serial, None)
        if p and p.poll() is None:
            p.terminate()
        self.status.config(text="已断开投屏 " + serial)


def main(argv):
    if argv and argv[0] in ("-h", "--help"):
        print("用法: myPyScrcpy [IP:端口 | IP | 端口号]")
        print("      myPyScrcpy --scan    只搜索设备并打印，不打开窗口")
        return 0
    if argv and argv[0] == "--scan":
        devices = scan_devices(lambda text: print(text))
        for serial, (state, model) in devices:
            print(serial, state, model)
        if not devices:
            print("没找到设备")
        return 0 if any(st == "device" for _s, (st, _m) in devices) else 1
    root = tk.Tk()
    App(root, argv[0] if argv else "")
    root.mainloop()
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
