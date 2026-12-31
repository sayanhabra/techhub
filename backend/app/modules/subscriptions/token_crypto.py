"""Optional at-rest encryption for Google Play purchase tokens (no custom crypto)."""

from __future__ import annotations

from app.core.config import Settings


def encrypt_purchase_token_if_configured(
    token: str,
    settings: Settings,
) -> tuple[str | None, str | None]:
    """Encrypt a purchase token with Fernet when key + `cryptography` are available.

    Returns `(None, None)` when at-rest encryption is not configured so the
    caller still persists the deterministic SHA-256 `purchase_token_hash`.
    """
    key = (settings.subscription_token_encryption_key or "").strip()
    if not key:
        return None, None
    try:
        from cryptography.fernet import Fernet
    except ImportError as exc:
        raise RuntimeError(
            "SUBSCRIPTION_TOKEN_ENCRYPTION_KEY is set, but `cryptography` is not installed."
        ) from exc
    ciphertext = Fernet(key.encode("utf-8")).encrypt(token.strip().encode("utf-8")).decode("ascii")
    return ciphertext, settings.subscription_token_key_id


def decrypt_purchase_token(ciphertext: str, settings: Settings) -> str:
    """Decrypt a stored purchase token for server-only Google Play re-verification."""
    key = (settings.subscription_token_encryption_key or "").strip()
    if not key:
        raise RuntimeError("SUBSCRIPTION_TOKEN_ENCRYPTION_KEY is required to decrypt token.")
    from cryptography.fernet import Fernet

    return Fernet(key.encode("utf-8")).decrypt(ciphertext.encode("ascii")).decode("utf-8")
