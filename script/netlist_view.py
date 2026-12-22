#!/usr/bin/env python3
import math
import re
import sys
import tkinter as tk
from pathlib import Path


def parse(path):
    text = Path(path).read_text(encoding="utf-8", errors="ignore")
    text = text.replace("\r\n", "\n")
    comps = {}
    nets = {}
    section = ""
    joined = re.sub(r",\n\s*", " ", text)
    for raw in joined.splitlines():
        line = raw.strip()
        if not line:
            continue
        if line.startswith("$"):
            section = line
            continue
        if section == "$PACKAGES" and ";" in line:
            left, right = line.split(";", 1)
            parts = [p.strip().strip("'") for p in left.split("!")]
            footprint = parts[0] if parts else ""
            value = parts[2] if len(parts) > 2 else ""
            for name in right.split():
                comps[name] = {"value": value, "footprint": footprint}
        elif section == "$NETS" and ";" in line:
            left, right = line.split(";", 1)
            net = left.strip().strip("'")
            pins = []
            for tok in right.split():
                if "." in tok:
                    comp, pin = tok.rsplit(".", 1)
                    pins.append((comp, pin))
                    comps.setdefault(comp, {"value": "", "footprint": ""})
            if net:
                nets[net] = pins
    comp_nets = {}
    for net, pins in nets.items():
        for comp, pin in pins:
            comp_nets.setdefault(comp, []).append((net, pin))
    return comps, nets, comp_nets


class Viewer:
    def __init__(self, path, focus):
        self.comps, self.nets, self.comp_nets = parse(path)
        self.root = tk.Tk()
        self.root.title(Path(path).name + " 网表")
        self.root.geometry("1250x950")
        self.root.configure(bg="#101418")
        bar = tk.Frame(self.root, bg="#161c22")
        bar.pack(fill="x")
        tk.Label(bar, text=Path(path).name, bg="#161c22", fg="#e6edf3", font=("", 11, "bold")).pack(side="left", padx=10, pady=8)
        self.query = tk.StringVar()
        entry = tk.Entry(bar, textvariable=self.query, width=28, bg="#0d1117", fg="#e6edf3", insertbackground="#e6edf3")
        entry.pack(side="left", padx=4, pady=8)
        entry.bind("<Return>", lambda e: self.draw(self.query.get().strip()))
        tk.Button(bar, text="查看", command=lambda: self.draw(self.query.get().strip()), bg="#0e7c86", fg="white", relief="flat", padx=14).pack(side="left", padx=4)
        self.back_btn = tk.Button(bar, text="后退", command=self.back, bg="#222b34", fg="#e6edf3", relief="flat", padx=10, state="disabled")
        self.back_btn.pack(side="left", padx=4)
        self.fwd_btn = tk.Button(bar, text="前进", command=self.forward, bg="#222b34", fg="#e6edf3", relief="flat", padx=10, state="disabled")
        self.fwd_btn.pack(side="left", padx=4)
        tk.Label(bar, text="点击节点切换中心，滚轮缩放，拖动平移", bg="#161c22", fg="#8b98a5").pack(side="left", padx=8)
        self.info = tk.Label(bar, text="", bg="#161c22", fg="#8b98a5")
        self.info.pack(side="left", padx=8)
        self.canvas = tk.Canvas(self.root, bg="#101418", highlightthickness=0)
        self.canvas.pack(fill="both", expand=True)
        self.scale = 0.72
        self.ox = 625
        self.oy = 460
        self.nodes = []
        self.focus = focus
        self.history = []
        self.hindex = -1
        self.drag = None
        self.canvas.bind("<Button-1>", self.on_click)
        self.canvas.bind("<B1-Motion>", self.on_drag)
        self.canvas.bind("<ButtonRelease-1>", lambda e: setattr(self, "drag", None))
        self.canvas.bind("<MouseWheel>", self.on_wheel)
        self.canvas.bind("<Button-4>", lambda e: self.zoom(1.12))
        self.canvas.bind("<Button-5>", lambda e: self.zoom(0.89))
        self.canvas.bind("<Configure>", lambda e: self.render())
        self.root.bind("<Alt-Left>", lambda e: self.back())
        self.root.bind("<Alt-Right>", lambda e: self.forward())
        self.canvas.bind("<Button-8>", lambda e: self.back())
        self.canvas.bind("<Button-9>", lambda e: self.forward())
        self.draw(focus)

    def xy(self, x, y):
        return self.ox + x * self.scale, self.oy + y * self.scale

    def edge(self, x1, y1, x2, y2, label=""):
        a, b = self.xy(x1, y1)
        c, d = self.xy(x2, y2)
        self.canvas.create_line(a, b, c, d, fill="#3d4c5c")
        if label:
            self.canvas.create_text((a + c) / 2, (b + d) / 2 - 4, text=label, fill="#8b98a5", font=("", 9))

    def node(self, x, y, label, kind, target=None):
        w = max(58, len(label) * 9 + 20)
        h = 34 if kind == "center" else 30
        a, b = self.xy(x - w / 2, y - h / 2)
        c, d = self.xy(x + w / 2, y + h / 2)
        fills = {"comp": ("#0e4d57", "#14a3b5"), "net": ("#5c3a10", "#d98a1f"), "center": ("#0e7c86", "#7ee0ea"), "more": ("#222b34", "#55636f")}
        fill, outline = fills[kind]
        self.canvas.create_rectangle(a, b, c, d, fill=fill, outline=outline, width=2 if kind == "center" else 1)
        self.canvas.create_text((a + c) / 2, (b + d) / 2, text=label, fill="#e6edf3", font=("", 13 if kind == "center" else 11, "bold" if kind == "center" else "normal"))
        if target:
            self.nodes.append((x - w / 2, y - h / 2, x + w / 2, y + h / 2, target))

    def draw(self, name):
        if name in self.comp_nets or name in self.nets:
            if not self.history or self.history[self.hindex] != name:
                self.history = self.history[: self.hindex + 1] + [name]
                self.hindex += 1
            self.focus = name
            self.query.set(name)
        else:
            self.info.config(text="没找到 " + name)
            return
        self.update_nav()
        self.render()

    def update_nav(self):
        self.back_btn.config(state="normal" if self.hindex > 0 else "disabled")
        self.fwd_btn.config(state="normal" if self.hindex < len(self.history) - 1 else "disabled")

    def back(self):
        if self.hindex > 0:
            self.hindex -= 1
            self.focus = self.history[self.hindex]
            self.query.set(self.focus)
            self.update_nav()
            self.render()

    def forward(self):
        if self.hindex < len(self.history) - 1:
            self.hindex += 1
            self.focus = self.history[self.hindex]
            self.query.set(self.focus)
            self.update_nav()
            self.render()

    def render(self):
        if not hasattr(self, "focus"):
            return
        self.canvas.delete("all")
        self.nodes = []
        name = self.focus
        if name in self.comp_nets:
            self.render_comp(name)
        else:
            self.render_net(name)

    def render_comp(self, comp):
        by_net = {}
        for net, pin in self.comp_nets[comp]:
            by_net.setdefault(net, []).append(pin)
        info = self.comps.get(comp, {})
        desc = info.get("value") if info.get("value") not in ("", "{Value}") else info.get("footprint", "")
        self.info.config(text=f"{comp} {desc}，共 {len(by_net)} 个网络")
        groups = []
        for net, pins in by_net.items():
            all_pins = self.nets[net]
            others = [(c, p) for c, p in all_pins if c != comp]
            big = len(all_pins) > 16
            groups.append((net, ",".join(pins), [] if big else others[:12], len(all_pins) if big else max(0, len(others) - 12), big))
        total = sum(max(1, len(g[2]) + (1 if g[3] else 0)) for g in groups)
        angle = -math.pi / 2
        placed = []
        for g in groups:
            slots = max(1, len(g[2]) + (1 if g[3] else 0))
            span = math.pi * 2 * slots / total
            mid = angle + span / 2
            r = 330 if len(placed) % 2 else 245
            placed.append((g, r * math.cos(mid), r * math.sin(mid), angle, span))
            angle += span
        for (net, pin, others, more, big), nx, ny, start, span in placed:
            self.edge(0, 0, nx, ny, pin)
            items = [(c, p, c, "comp") for c, p in others]
            if more:
                items.append((f"{more} 个引脚" if big else f"+{more} 个", "", net, "more"))
            for i, (label, p, target, kind) in enumerate(items):
                ang = start + span * (i + 0.5) / max(1, len(items))
                x, y = 520 * math.cos(ang), 520 * math.sin(ang)
                self.edge(nx, ny, x, y, p)
                self.node(x, y, label, kind, target)
            self.node(nx, ny, net, "net", net)
        self.node(0, 0, comp, "center")

    def render_net(self, net):
        pins = self.nets[net]
        self.info.config(text=f"{net}，共 {len(pins)} 个引脚")
        for i, (comp, pin) in enumerate(pins):
            ang = -math.pi / 2 + math.pi * 2 * i / max(1, len(pins))
            r = (560 if i % 2 else 430) if len(pins) > 36 else 520 if len(pins) > 24 else 380
            x, y = r * math.cos(ang), r * math.sin(ang)
            self.edge(0, 0, x, y, pin)
            self.node(x, y, comp, "comp", comp)
        self.node(0, 0, net, "center")

    def on_click(self, event):
        self.drag = (event.x, event.y, self.ox, self.oy, False)
        wx = (event.x - self.ox) / self.scale
        wy = (event.y - self.oy) / self.scale
        for x1, y1, x2, y2, target in reversed(self.nodes):
            if x1 <= wx <= x2 and y1 <= wy <= y2:
                self.draw(target)
                self.drag = None
                return

    def on_drag(self, event):
        if self.drag:
            self.ox = self.drag[2] + event.x - self.drag[0]
            self.oy = self.drag[3] + event.y - self.drag[1]
            self.render()

    def zoom(self, factor):
        self.scale = min(2.5, max(0.25, self.scale * factor))
        self.render()

    def on_wheel(self, event):
        self.zoom(1.12 if event.delta > 0 else 0.89)


def main():
    if len(sys.argv) < 2:
        print("用法: netlist_view.py Netlist.tel [元件位号或网络名]")
        return 1
    comps, nets, comp_nets = parse(sys.argv[1])
    if not nets:
        print("没解析到网络，确认是 .tel 网表文件")
        return 1
    focus = sys.argv[2] if len(sys.argv) > 2 else max(comp_nets, key=lambda c: len(comp_nets[c]))
    Viewer(sys.argv[1], focus).root.mainloop()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
