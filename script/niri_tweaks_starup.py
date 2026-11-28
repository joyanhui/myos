#!/usr/bin/env python3
import asyncio
import json
import os
import shlex
import signal
import subprocess
import sys
import tempfile
import time
import tkinter as tk
import zlib
from pathlib import Path
from tkinter import ttk

from dbus_next import Message, MessageFlag, MessageType, NameFlag, RequestNameReply
from dbus_next.aio import MessageBus
from dbus_next.constants import PropertyAccess
from dbus_next.service import ServiceInterface, dbus_property, method

SCRIPT_DIR = Path(__file__).resolve().parent
CONFIG_PATH = Path.home() / ".config/niri/niri_tweaks_startup_config.json"
TILEMOD = "niri_tilemod"
CUSTOM_LAYOUT = "niri_custom_layout"
UNSTACK = "niri_unstack_all"
MODES = (TILEMOD, CUSTOM_LAYOUT)
DEFAULT_ARGS = {
    TILEMOD: "-n 5 -b 2 3",
    CUSTOM_LAYOUT: "2 3 -w 65 45 -a left",
    UNSTACK: "-c 0 -r 0",
}
ALL_ACTIONS = {
    TILEMOD: "全部Tilemod",
    CUSTOM_LAYOUT: "全部自定义布局",
    UNSTACK: "全部恢复默认",
}
SCRIPTS = {
    TILEMOD: (
        "自动平铺 · Tilemod",
        "-n 2 -b 2 3",
        "-n 2  自动堆叠时每列最多 2 个窗口。设为 0 或 1 可关闭堆叠。\n"
        "-b 2 3  自动堆叠的目标为第 2 至第 3 列，默认从左数。\n"
        "-rtl  新窗口从右向左排列，列号也从右数。",
    ),
    CUSTOM_LAYOUT: (
        "自定义布局 · Custom Layout",
        "2 3 -w 45 55 -a focused",
        "2 3  第一列放 2 个窗口，第二列放 3 个。\n"
        "-w 45 55  两列宽度分别为 45% 和 55%。只写 -w 则等宽。\n"
        "-a focused  从聚焦窗口开始选取。left 选最左侧，right 选最右侧。",
    ),
    UNSTACK: (
        "解除堆叠",
        "-c 40 -r",
        "-c 40  将每列宽度设为 40%。只写 -c 则切换预设宽度。\n"
        "-r  重置窗口高度。-r 50 将窗口高度设为 50%。\n"
        "-c 0 和 -r 0 保留原尺寸。-l 向左拆列，默认向右。",
    ),
}
RESTART_STATE_ENV = "NIRI_TWEAKS_RESTART_STATE"
ITEM_SERVICE = "local.NiriTweaks"
ITEM_PATH = "/StatusNotifierItem"
WATCHER = "org.kde.StatusNotifierWatcher"
DBUS_STRING = "s"
DBUS_BOOLEAN = "b"
DBUS_INT32 = "i"
DBUS_PIXMAPS = "a(iiay)"
FLAME_ARGB = zlib.decompress(
    bytes.fromhex(
        "78daed964148145118c7ad2c30c84b44174f1df320281891bb0a5b929182b85e3c249468"
        "a59b3bb350eb8ab65b2705c1082f7a118a0e9eb20e1188e05525a2482b4f752a22d2128c"
        "42fefd3f66d6ddd97debb4b3e3ecc50ffeccdbd9f7deef9bf7def77dafa464df0ab13268"
        "670fa3bba658fc6668f5a711f1158bff18ba3f461f8ac13e8edec01634ff37ea186e9ff3"
        "9a1f2517a646a07bba07a588377c4ee36f531710f16c1f8208fb90c6177da12a106af082"
        "3f8bb03f932f5aa22426f782790a5a9d3c8f205eb9a560273505ddf57d4840f38d71cda5"
        "5dcb3676e18b3a28b7d83719df32e713f38cb7f169c7ff4e497c16caaee637ff36e7dca0"
        "8e32d776dab0939a28700d24afaf66cc394d5d865ef73ffc3fd409841ce7852e458c893e"
        "65bdbb7f29970f7d3c2b4ef9cbe6beefaed879e0f520100da8fe5f607d70c23e89fe406e"
        "a69ee6d7dc2d60ed1ef0a853d5f7277500f9f39b10cef1ed03f4ebd975a33dde6ab0452b"
        "7781a146d5987284cee4cbbfc275537ff77c3ff02101249a8017bd29be487e67f3652ddd"
        "c8efc0c3608af52a06bc1db2f23fd2afd196cc714e6a730d228a187bd967e5a9645d831f"
        "d441c4f3deff43686fff9ac55f8adaf3a54f6accf302ee46e359fcc53bf67ce9931a1334"
        "6b861393dcb56ee1cff6d8f39ff624fbbf71b8f6e926b5667b872f67fe7d3c377b953198"
        "b8287da53e57314fbb51ff6e30eefe5a6240625dc57ed096ac538d2ed65fb17ae6f1773b"
        "3e0c33cfcc5c0316344333578d7746bead84b62777618909d90fb9f3af91b549fda256a8"
        "49fae7e5fd73dfdcb17f94c8a321"
    )
)


def default_settings():
    settings = {name: {"args": shlex.split(DEFAULT_ARGS[name])} for name in SCRIPTS}
    for name in MODES:
        settings[name]["autostart"] = False
    return settings


def load_settings():
    settings = default_settings()
    try:
        data = json.loads(CONFIG_PATH.read_text(encoding="utf-8"))
    except FileNotFoundError:
        return settings
    if not isinstance(data, dict):
        raise ValueError("Expected a JSON object")
    for name, entry in settings.items():
        saved = data.get(name, {})
        if not isinstance(saved, dict):
            raise ValueError(f"Expected an object for {name}")
        args = saved.get("args", entry["args"])
        if not isinstance(args, list) or not all(
            isinstance(arg, str) and "\0" not in arg for arg in args
        ):
            raise ValueError(f"Expected an array of command-line arguments for {name}")
        entry["args"] = args or entry["args"]
        if name in MODES:
            autostart = saved.get("autostart", False)
            if not isinstance(autostart, bool):
                raise ValueError(f"Expected a boolean autostart for {name}")
            entry["autostart"] = autostart
    if settings[TILEMOD]["autostart"]:
        settings[CUSTOM_LAYOUT]["autostart"] = False
    return settings


def save_settings(settings):
    CONFIG_PATH.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(
        dir=CONFIG_PATH.parent, mode="w", encoding="utf-8", delete=False
    ) as file:
        temp_path = Path(file.name)
        try:
            json.dump(settings, file, ensure_ascii=False, indent=2)
            file.write("\n")
            file.close()
            temp_path.replace(CONFIG_PATH)
        finally:
            temp_path.unlink(missing_ok=True)


def script_command(name, args):
    path = SCRIPT_DIR / "niri_tweaks" / f"{name}.py"
    if not path.is_file():
        raise FileNotFoundError(path)
    return [sys.executable, str(path), *args]


class InheritedChild:
    def __init__(self, pid):
        if not isinstance(pid, int) or pid <= 0:
            raise ValueError("Invalid inherited child PID")
        self.pid = pid
        self.returncode = None

    def poll(self, options=os.WNOHANG):
        if self.returncode is None:
            try:
                pid, status = os.waitpid(self.pid, options)
            except ChildProcessError:
                self.returncode = 0
            else:
                if pid:
                    self.returncode = os.waitstatus_to_exitcode(status)
        return self.returncode

    def wait(self, timeout=None):
        if timeout is None:
            return self.poll(0)
        deadline = time.monotonic() + timeout
        while (code := self.poll()) is None:
            remaining = deadline - time.monotonic()
            if remaining <= 0:
                raise subprocess.TimeoutExpired(self.pid, timeout)
            time.sleep(min(0.02, remaining))
        return code


class TweaksWindow:
    def __init__(self, root, restart_state=None):
        self.root = root
        self.exiting = False
        self.restarting = False
        self.active_mode = None
        self.active_args = None
        self.daemon = None
        self.job_name = None
        self.job = None
        self.pending = None
        self.notice = tk.StringVar()
        self.toggle_buttons = {}
        self.run_buttons = []
        try:
            settings = load_settings()
        except (OSError, ValueError) as error:
            settings = default_settings()
            self.notice.set(f"读取配置失败 · {error}")

        self.saved_settings = settings
        self.args = {
            name: tk.StringVar(value=shlex.join(entry["args"]))
            for name, entry in settings.items()
        }
        autostart = next((name for name in MODES if settings[name]["autostart"]), "")
        self.autostart = tk.StringVar(value=autostart)
        self.status = {
            name: tk.StringVar(value="已停止" if name in MODES else "")
            for name in SCRIPTS
        }

        root.title("Niri Tweaks")
        root.protocol("WM_DELETE_WINDOW", root.withdraw)
        root.bind("<Escape>", lambda _event: root.withdraw())
        self.configure_theme()
        self.build_window()
        for variable in (*self.args.values(), self.autostart):
            variable.trace_add("write", self.refresh_apply)
        self.refresh_apply()
        root.update_idletasks()
        root.minsize(max(700, root.winfo_reqwidth()), root.winfo_reqheight())
        if restart_state is not None:
            self.restore_children(restart_state)
            if restart_state["visible"]:
                self.show()
        elif autostart:
            self.start_mode(autostart)

    def configure_theme(self):
        background = "#11161e"
        surface = "#1b2330"
        field = "#121925"
        border = "#354356"
        ink = "#ebeff5"
        muted = "#b3c0cf"
        accent = "#99c8ff"
        on_accent = "#101e30"
        font = "Noto Sans CJK SC"

        self.root.configure(background=background)
        style = ttk.Style(self.root)
        style.theme_use("clam")
        style.configure(
            ".",
            background=background,
            foreground=ink,
            font=(font, 10),
            bordercolor=border,
            lightcolor=border,
            darkcolor=border,
            focuscolor=accent,
            focusthickness=1,
            selectbackground="#345573",
            selectforeground=ink,
        )
        style.map(
            ".",
            background=[("active", surface), ("disabled", background)],
            foreground=[("disabled", muted)],
            selectbackground=[("!focus", "#2d4056")],
            selectforeground=[("!focus", ink)],
        )
        style.configure("Heading.TLabel", font=(font, 16, "bold"))
        style.configure("Hint.TLabel", foreground=muted)
        style.configure("Section.TFrame", background=surface)
        style.configure("Section.TLabel", background=surface)
        style.configure(
            "SectionTitle.TLabel", background=surface, font=(font, 11, "bold")
        )
        style.configure("SectionHint.TLabel", background=surface, foreground=muted)
        style.configure("Example.TLabel", background=surface, foreground=accent)
        style.configure("Status.TLabel", background=surface, foreground=accent)
        style.configure(
            "TEntry", fieldbackground=field, insertcolor=ink, padding=(8, 5)
        )
        style.map(
            "TEntry",
            bordercolor=[("focus", accent)],
            lightcolor=[("focus", accent)],
            fieldbackground=[("disabled", surface), ("readonly", field)],
            background=[("readonly", field)],
        )
        style.configure(
            "TButton", background="#273447", padding=(11, 5), relief="flat", width=0
        )
        style.map(
            "TButton",
            background=[
                ("disabled", surface),
                ("pressed", "#1b283a"),
                ("active", "#344760"),
            ],
            bordercolor=[("focus", accent)],
            lightcolor=[],
            darkcolor=[],
        )
        style.configure(
            "Apply.TButton",
            background=accent,
            foreground=on_accent,
            bordercolor=accent,
            lightcolor=accent,
            darkcolor=accent,
            focuscolor=on_accent,
            padding=(18, 5),
        )
        style.map(
            "Apply.TButton",
            background=[
                ("disabled", surface),
                ("pressed", "#7ab0ed"),
                ("active", "#b6d9ff"),
            ],
            foreground=[("disabled", muted), ("!disabled", on_accent)],
            bordercolor=[("disabled", border)],
            lightcolor=[("disabled", border)],
            darkcolor=[("disabled", border)],
        )
        style.configure(
            "TCheckbutton",
            background=surface,
            foreground=ink,
            padding=(4, 4),
            indicatorbackground=field,
            indicatorforeground=on_accent,
            upperbordercolor="#6f8297",
            lowerbordercolor="#6f8297",
            indicatormargin=(0, 0, 6, 0),
        )
        style.map(
            "TCheckbutton",
            background=[("active", surface), ("disabled", surface)],
            foreground=[("disabled", muted), ("!disabled", ink)],
            indicatorbackground=[
                ("disabled", border),
                ("selected", accent),
                ("pressed", "#3b4e65"),
                ("active", "#283951"),
            ],
            indicatorforeground=[("disabled", muted), ("selected", on_accent)],
        )

    def build_window(self):
        body = ttk.Frame(self.root, padding=(20, 16))
        body.pack(fill="both", expand=True)
        ttk.Label(body, text="窗口布局", style="Heading.TLabel").pack(anchor="w")
        ttk.Label(
            body,
            text="留空使用默认参数。「应用」保存参数和随程序启动设置。",
            style="Hint.TLabel",
            wraplength=572,
        ).pack(anchor="w", pady=(2, 2))

        for name, (title, example, hint) in SCRIPTS.items():
            section = ttk.Frame(body, style="Section.TFrame", padding=(14, 10))
            section.pack(fill="x", pady=(10, 0))
            header = ttk.Frame(section, style="Section.TFrame")
            header.pack(fill="x", pady=(0, 7))
            ttk.Label(header, text=title, style="SectionTitle.TLabel").pack(side="left")
            ttk.Label(
                header, textvariable=self.status[name], style="Status.TLabel"
            ).pack(side="left", padx=(12, 0))
            if name in MODES:
                toggle = ttk.Button(
                    header,
                    text="启动",
                    command=lambda name=name: self.toggle_mode(name),
                )
                toggle.pack(side="right", padx=(0, 6))
                self.toggle_buttons[name] = toggle
                ttk.Checkbutton(
                    header,
                    text="随程序启动",
                    variable=self.autostart,
                    onvalue=name,
                    offvalue="",
                ).pack(side="right", padx=(0, 6))
            controls = ttk.Frame(section, style="Section.TFrame")
            controls.pack(fill="x")
            all_button = ttk.Button(
                controls,
                text=ALL_ACTIONS[name],
                command=lambda name=name: self.run_once(name, all_workspaces=True),
            )
            current_button = ttk.Button(
                controls,
                text="在当前工作区执行",
                command=lambda name=name: self.run_once(name),
            )
            all_button.pack(side="right")
            current_button.pack(side="right", padx=6)
            self.run_buttons.extend((all_button, current_button))
            ttk.Entry(
                controls, textvariable=self.args[name], font="TkFixedFont", width=26
            ).pack(side="left", fill="x", expand=True)
            ttk.Label(section, text=f"示例  {example}", style="Example.TLabel").pack(
                anchor="w", pady=(6, 1)
            )
            ttk.Label(
                section, text=hint, style="SectionHint.TLabel", wraplength=572
            ).pack(anchor="w")

        footer = ttk.Frame(body)
        footer.pack(fill="x", pady=(14, 0))
        self.apply_button = ttk.Button(
            footer, text="应用", command=self.apply, style="Apply.TButton"
        )
        self.apply_button.pack(side="right")
        ttk.Button(footer, text="重启托盘", command=self.restart).pack(
            side="right", padx=(8, 0)
        )
        ttk.Button(footer, text="退出托盘", command=self.quit).pack(
            side="right", padx=8
        )
        ttk.Label(
            footer, textvariable=self.notice, style="Hint.TLabel", wraplength=360
        ).pack(side="left")

    def show(self):
        self.root.deiconify()
        self.root.lift()

    def quit(self):
        self.exiting = True

    def restart(self):
        self.restarting = True

    def restart_state(self):
        return {
            "active_mode": self.active_mode,
            "active_args": self.active_args,
            "daemon_pid": self.daemon.pid if self.daemon is not None else None,
            "job_name": self.job_name,
            "job_pid": self.job.pid if self.job is not None else None,
            "visible": self.root.winfo_viewable(),
        }

    def restore_children(self, state):
        self.active_mode = state["active_mode"]
        self.active_args = state["active_args"]
        if state["daemon_pid"] is not None:
            self.daemon = InheritedChild(state["daemon_pid"])
            self.status[self.active_mode].set("运行中")
        elif self.active_mode is not None:
            self.status[self.active_mode].set("已暂停")
        if state["job_pid"] is not None:
            self.job_name = state["job_name"]
            self.job = InheritedChild(state["job_pid"])
            self.status[self.job_name].set("执行中")
        self.refresh_actions()

    def arguments(self, name):
        try:
            args = shlex.split(self.args[name].get()) or shlex.split(DEFAULT_ARGS[name])
            if any("\0" in arg for arg in args):
                raise ValueError("Invalid null character in arguments")
            for arg in args:
                if arg.split("=", 1)[0] in {
                    "--workspace-id",
                    "--all-workspaces",
                    "--watch",
                }:
                    raise ValueError(f"{arg} is managed by the panel controls")
        except ValueError as error:
            raise ValueError(f"{SCRIPTS[name][0]} · {error}") from error
        return args

    def current_settings(self):
        settings = {name: {"args": self.arguments(name)} for name in SCRIPTS}
        for name in MODES:
            settings[name]["autostart"] = self.autostart.get() == name
        return settings

    def refresh_apply(self, *_):
        try:
            dirty = self.current_settings() != self.saved_settings
        except ValueError:
            dirty = True
        self.apply_button.state(["!disabled" if dirty else "disabled"])

    def apply(self):
        try:
            settings = self.current_settings()
            if settings == self.saved_settings:
                return
            save_settings(settings)
        except (OSError, ValueError) as error:
            self.notice.set(f"保存失败 · {error}")
            return
        previous = self.saved_settings
        self.saved_settings = settings
        self.refresh_apply()
        self.notice.set("设置已保存")
        name = self.active_mode
        if (
            name
            and settings[name]["args"] != previous[name]["args"]
            and settings[name]["args"] != self.active_args
        ):
            self.active_args = settings[name]["args"]
            if self.job_name is None:
                self.stop_daemon()
                self.launch_daemon()

    def refresh_actions(self):
        state = "disabled" if self.job_name else "!disabled"
        for name, button in self.toggle_buttons.items():
            button.configure(text="停止" if name == self.active_mode else "启动")
            button.state([state])
        for button in self.run_buttons:
            button.state([state])

    def toggle_mode(self, name):
        if self.job_name is not None:
            return
        self.reap_children()
        if self.active_mode == name:
            self.stop_mode()
        else:
            self.start_mode(name)

    def start_mode(self, name):
        try:
            args = self.arguments(name)
        except ValueError as error:
            self.notice.set(f"启动失败 · {error}")
            return
        self.stop_mode()
        self.active_mode = name
        self.active_args = args
        self.notice.set("")
        self.launch_daemon()
        self.refresh_actions()

    def launch_daemon(self):
        name = self.active_mode
        if name is None:
            return
        mode_args = ["--watch"] if name == CUSTOM_LAYOUT else []
        try:
            command = script_command(name, [*mode_args, *self.active_args])
            self.daemon = subprocess.Popen(command, start_new_session=True)
        except (OSError, ValueError) as error:
            self.active_mode = self.active_args = None
            self.status[name].set("启动失败")
            self.notice.set(f"启动失败 · {error}")
            self.refresh_actions()
        else:
            self.status[name].set("运行中")

    @staticmethod
    def terminate(process):
        if process is None or process.poll() is not None:
            return
        try:
            os.killpg(process.pid, signal.SIGTERM)
            process.wait(timeout=1)
        except subprocess.TimeoutExpired:
            os.killpg(process.pid, signal.SIGKILL)
            process.wait()
        except ProcessLookupError:
            process.wait()

    def stop_daemon(self):
        self.terminate(self.daemon)
        self.daemon = None

    def stop_mode(self):
        if self.active_mode is None:
            return
        self.stop_daemon()
        self.status[self.active_mode].set("已停止")
        self.active_mode = self.active_args = None
        self.refresh_actions()

    def run_once(self, name, all_workspaces=False):
        if self.job_name is not None:
            return
        self.reap_children()
        try:
            args = self.arguments(name)
            if all_workspaces:
                scope = ["--all-workspaces"]
            else:
                workspaces = json.loads(
                    subprocess.check_output(
                        ["niri", "msg", "--json", "workspaces"], text=True, timeout=2
                    )
                )
                workspace_id = next(
                    (ws["id"] for ws in workspaces if ws["is_focused"]), None
                )
                if workspace_id is None:
                    self.notice.set("未找到当前工作区")
                    return
                scope = ["--workspace-id", str(workspace_id)]
            command = script_command(name, [*scope, *args])
        except (OSError, ValueError, subprocess.SubprocessError) as error:
            self.notice.set(f"无法执行 · {error}")
            return
        self.stop_daemon()
        if self.active_mode is not None and self.active_mode != name:
            self.status[self.active_mode].set("已暂停")
        self.job_name = name
        self.status[name].set("执行中")
        self.notice.set("")
        self.refresh_actions()
        self.root.withdraw()
        self.pending = self.root.after(150, self.begin_job, command)

    def begin_job(self, command):
        self.pending = None
        try:
            self.job = subprocess.Popen(command, start_new_session=True)
        except (OSError, ValueError) as error:
            self.finish_job(str(error))

    def finish_job(self, error=None):
        self.status[self.job_name].set("执行失败" if error else "执行完成")
        self.job_name = self.job = None
        self.notice.set(f"执行失败 · {error}" if error else "执行完成")
        self.launch_daemon()
        self.refresh_actions()
        if error:
            self.show()

    def reap_children(self):
        if self.daemon is not None and (code := self.daemon.poll()) is not None:
            name = self.active_mode
            self.daemon = self.active_mode = self.active_args = None
            self.status[name].set(f"退出码 {code}" if code else "已停止")
            self.refresh_actions()
        if self.job is not None and (code := self.job.poll()) is not None:
            self.finish_job(f"退出码 {code}" if code else None)

    def shutdown(self):
        if self.pending is not None:
            self.root.after_cancel(self.pending)
        self.terminate(self.job)
        self.stop_daemon()


class TrayItem(ServiceInterface):
    def __init__(self, window):
        super().__init__("org.kde.StatusNotifierItem")
        self.window = window

    @dbus_property(access=PropertyAccess.READ)
    def Category(self) -> DBUS_STRING:
        return "ApplicationStatus"

    @dbus_property(access=PropertyAccess.READ)
    def Id(self) -> DBUS_STRING:
        return "niri-tweaks"

    @dbus_property(access=PropertyAccess.READ)
    def Title(self) -> DBUS_STRING:
        return "Niri Tweaks"

    @dbus_property(access=PropertyAccess.READ)
    def Status(self) -> DBUS_STRING:
        return "Active"

    @dbus_property(access=PropertyAccess.READ)
    def IconPixmap(self) -> DBUS_PIXMAPS:
        return [[32, 32, FLAME_ARGB]]

    @dbus_property(access=PropertyAccess.READ)
    def ItemIsMenu(self) -> DBUS_BOOLEAN:
        return False

    @method()
    def Activate(self, _x: DBUS_INT32, _y: DBUS_INT32):
        self.window.show()


async def register_tray(bus):
    dbus_service = "org.freedesktop.DBus"
    dbus_path = "/org/freedesktop/DBus"
    node = await bus.introspect(dbus_service, dbus_path)
    dbus = bus.get_proxy_object(dbus_service, dbus_path, node).get_interface(
        dbus_service
    )
    changed = asyncio.Event()

    def watcher_changed(name, _old_owner, _new_owner):
        if name == WATCHER:
            changed.set()

    dbus.on_name_owner_changed(watcher_changed)
    changed.set()
    while True:
        await changed.wait()
        changed.clear()
        reply = await bus.call(
            Message(
                destination=WATCHER,
                path="/StatusNotifierWatcher",
                interface=WATCHER,
                member="RegisterStatusNotifierItem",
                signature="s",
                body=[ITEM_PATH],
                flags=MessageFlag.NO_AUTOSTART,
            )
        )
        if (
            reply.message_type == MessageType.ERROR
            and reply.error_name != "org.freedesktop.DBus.Error.NameHasNoOwner"
        ):
            print(
                f"Tray registration failed: {reply.error_name}: {reply.body}",
                file=sys.stderr,
            )


async def main(restart_state=None, restart_error=None):
    socket_path = os.environ.get("NIRI_SOCKET")
    if not socket_path or not Path(socket_path).is_socket():
        raise RuntimeError("Niri IPC socket not found")
    bus = await MessageBus().connect()
    if (
        await bus.request_name(ITEM_SERVICE, NameFlag.DO_NOT_QUEUE)
        != RequestNameReply.PRIMARY_OWNER
    ):
        bus.disconnect()
        return
    root = tk.Tk(className="Tk")
    root.withdraw()
    window = TweaksWindow(root, restart_state)
    if restart_error is not None:
        window.notice.set(f"重启失败 · {restart_error}")
    bus.export(ITEM_PATH, TrayItem(window))
    registration = asyncio.create_task(register_tray(bus))
    loop = asyncio.get_running_loop()
    for signum in (signal.SIGINT, signal.SIGTERM):
        loop.add_signal_handler(signum, window.quit)
    handoff = None
    try:
        while not window.exiting and bus.connected and Path(socket_path).is_socket():
            if window.restarting and window.pending is None:
                await bus.release_name(ITEM_SERVICE)
                handoff = window.restart_state()
                break
            if registration.done():
                registration.result()
            window.reap_children()
            root.update()
            await asyncio.sleep(0.05 if root.winfo_viewable() else 0.15)
    finally:
        registration.cancel()
        if handoff is None:
            window.shutdown()
        root.destroy()
        bus.disconnect()
        await asyncio.gather(registration, return_exceptions=True)
    return handoff


if __name__ == "__main__":
    saved_state = os.environ.pop(RESTART_STATE_ENV, None)
    restart_state = json.loads(saved_state) if saved_state is not None else None
    restart_error = None
    while (
        restart_state := asyncio.run(main(restart_state, restart_error))
    ) is not None:
        env = {**os.environ, RESTART_STATE_ENV: json.dumps(restart_state)}
        try:
            os.execve(sys.executable, [sys.executable, *sys.orig_argv[1:]], env)
        except OSError as error:
            restart_error = error
