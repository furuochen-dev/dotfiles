"""Ask before opening web or mail links requested by an SSH terminal."""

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
    if data.get("key") != "codextui_open_url" or data.get("value") is None:
        return
    value = data["value"]
    window.set_user_var("codextui_open_url", None)
    # Any process writing to the terminal could request this. Always show
    # the destination locally, including when the terminal is running SSH.
    if window is not boss.active_window or not allowed_url(value):
        return

    def finish(accepted):
        if accepted:
            boss.open_url(value, program=["/usr/bin/open"])

    boss.confirm("Open this link on this Mac?\n\n" + value, finish,
                 window=window, title="Codextui link")
