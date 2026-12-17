"""Ask before opening web or mail links requested by an SSH terminal."""

import os
import re
import socket
import subprocess
from urllib.parse import urlsplit


def allowed_url(value):
    if not isinstance(value, str) or len(value) > 4096 or not value.isascii():
        return False
    if not value.isprintable() or " " in value or "\\" in value:
        return False
    try:
        url = urlsplit(value)
        if url.scheme == "mailto":
            return bool(url.path) and not url.netloc
        return (url.scheme in ("https", "http") and bool(url.hostname)
                and url.username is None and url.password is None)
    except ValueError:
        return False


def on_set_user_var(boss, window, data):
    key = data.get("key")
    if key not in ("codextui_open_url", "codextui_preview_html") or data.get("value") is None:
        return
    value = data["value"]
    window.set_user_var(key, None)
    # Any process writing to the terminal could request this. Always show
    # the destination locally, including when the terminal is running SSH.
    if window is not boss.active_window or not allowed_url(value):
        return

    if key == "codextui_preview_html":
        preview_html(boss, window, value)
        return

    def finish(accepted):
        if accepted:
            boss.open_url(value, program=["/usr/bin/open"])

    boss.confirm("Open this link on this Mac?\n\n" + value, finish,
                 window=window, title="Codextui link")


def ssh_master(window):
    # Only use the local foreground ssh invocation, never terminal-supplied
    # arguments. Discard the remote command after the destination.
    if not window.ssh_kitten_cmdline():
        return
    for process in window.child.foreground_processes:
        args = list(process["cmdline"] or ())
        if not args or os.path.basename(args[0]) != "ssh" or "--" not in args:
            continue
        i = args.index("--")
        if len(args) > i + 1 and any("ControlPath=" in a for a in args[1:i]):
            return args[1:i + 2]


def preview_html(boss, window, value):
    from kitty.fast_data_types import add_timer
    url = urlsplit(value)
    if not re.fullmatch(r"127\.0\.0\.1:[0-9]{4,5}", url.netloc) or url.scheme != "http":
        return
    if not 1024 <= int(url.netloc.split(":")[1]) <= 65535:
        return
    if not re.fullmatch(r"/codextui-[0-9a-f]{32}/[^/]+", url.path):
        return
    master = ssh_master(window)
    if not master:
        boss.show_error("HTML preview", "Reconnect using kitten ssh with connection sharing enabled.")
        return

    def finish(accepted):
        if not accepted:
            return
        with socket.socket() as sock:
            sock.bind(("127.0.0.1", 0))
            local = "127.0.0.1:" + str(sock.getsockname()[1])
        spec = local + ":" + url.netloc

        def control(action):
            return subprocess.Popen(
                ["/usr/bin/ssh", "-O", action, "-L", spec, *master],
                stdin=subprocess.DEVNULL, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)

        process = control("forward")

        def check(_):
            if process.poll() is None:
                add_timer(check, 0.05, False)
            elif process.returncode:
                boss.show_error("HTML preview", "Could not forward the preview over this SSH connection.")
            else:
                add_timer(lambda _: control("cancel"), 1800, False)
                boss.open_url(url._replace(netloc=local).geturl(), program=["/usr/bin/open"])

        add_timer(check, 0.05, False)

    boss.confirm("Forward this HTML preview over SSH for 30 minutes and open it on this Mac?\n\n" + value,
                 finish, window=window, title="Codextui HTML preview")
