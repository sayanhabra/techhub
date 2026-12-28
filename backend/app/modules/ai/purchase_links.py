"""Optional public destinations shared across AI catalogs."""

from pydantic import HttpUrl


def destination(url: HttpUrl | None) -> str | None:
    if url and url.scheme == "https" and url.host and not (url.username or url.password):
        return str(url)
    return None
