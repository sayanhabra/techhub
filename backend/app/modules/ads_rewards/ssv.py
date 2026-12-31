"""Official Google AdMob Rewarded Ad Server-Side Verification (SSV) verifier.

Follows Google's official specification:
- Verifier keys URL: https://www.gstatic.com/admob/reward/verifier-keys.json
- Signed content: exact raw query string substring before `&signature=`
- Signature: URL-safe base64-encoded ECDSA (SHA-256) DER signature
- Never accepts arbitrary key URLs (SSRF-proof) and fails closed on any error.
"""

from __future__ import annotations

import base64
import binascii
import logging
import time
from dataclasses import dataclass
from urllib.parse import parse_qs

import httpx

from app.core.exceptions import BadRequestError, ExternalServiceError

logger = logging.getLogger("techhub.ads_rewards.ssv")

# Constant official Google endpoint (never parameterized by request input).
ADMOB_VERIFIER_KEYS_URL = "https://www.gstatic.com/admob/reward/verifier-keys.json"
_KEY_CACHE_TTL_SECONDS = 86400  # 24h bounded cache

_cached_keys: dict[str, str] = {}
_cache_expires_at: float = 0.0


@dataclass(frozen=True, slots=True)
class VerifiedSSVPayload:
    transaction_id: str
    custom_data: str
    key_id: str


def clear_ssv_key_cache() -> None:
    """Clear in-memory verifier key cache (for tests)."""
    global _cached_keys, _cache_expires_at
    _cached_keys = {}
    _cache_expires_at = 0.0


async def _fetch_google_verifier_keys(
    *,
    force_refresh: bool = False,
    http_client: httpx.AsyncClient | None = None,
) -> dict[str, str]:
    global _cached_keys, _cache_expires_at
    now = time.monotonic()
    if not force_refresh and _cached_keys and now < _cache_expires_at:
        return _cached_keys

    try:
        if http_client is not None:
            resp = await http_client.get(ADMOB_VERIFIER_KEYS_URL, timeout=10.0)
        else:
            async with httpx.AsyncClient(timeout=10.0) as client:
                resp = await client.get(ADMOB_VERIFIER_KEYS_URL)
    except httpx.HTTPError as exc:
        if _cached_keys:
            return _cached_keys
        raise ExternalServiceError("Unable to retrieve AdMob verifier keys.") from exc

    if resp.status_code != 200:
        if _cached_keys:
            return _cached_keys
        raise ExternalServiceError("AdMob verifier keys endpoint returned an error.")

    try:
        data = resp.json()
    except ValueError as exc:
        raise ExternalServiceError("Malformed AdMob verifier keys payload.") from exc

    keys_list = data.get("keys") if isinstance(data, dict) else None
    if not isinstance(keys_list, list):
        raise ExternalServiceError("Malformed AdMob verifier keys list.")

    parsed: dict[str, str] = {}
    for item in keys_list:
        if isinstance(item, dict) and item.get("keyId") is not None and item.get("pem"):
            parsed[str(item["keyId"])] = str(item["pem"])
    if not parsed:
        raise ExternalServiceError("AdMob verifier keys list is empty.")

    _cached_keys = parsed
    _cache_expires_at = now + _KEY_CACHE_TTL_SECONDS
    return _cached_keys


def _split_signed_query(raw_query: str) -> tuple[bytes, str, str]:
    """Extract exact signed message bytes before `&signature=`, plus signature & key_id."""
    marker = "&signature="
    idx = raw_query.find(marker)
    if idx <= 0:
        raise BadRequestError("Missing AdMob SSV signature parameter.")

    signed_bytes = raw_query[:idx].encode("utf-8")
    params = parse_qs(raw_query, keep_blank_values=True)
    sig_vals = params.get("signature")
    key_vals = params.get("key_id")
    if not sig_vals or not sig_vals[0]:
        raise BadRequestError("Missing AdMob SSV signature value.")
    if not key_vals or not key_vals[0]:
        raise BadRequestError("Missing AdMob SSV key_id parameter.")
    return signed_bytes, sig_vals[0], key_vals[0]


def _decode_urlsafe_signature(raw_sig: str) -> bytes:
    padded = raw_sig + "=" * ((4 - len(raw_sig) % 4) % 4)
    try:
        return base64.b64decode(padded.encode("ascii"), altchars=b"-_", validate=True)
    except (binascii.Error, ValueError) as exc:
        raise BadRequestError("Malformed AdMob SSV signature encoding.") from exc


async def verify_admob_ssv_query(
    raw_query: str,
    *,
    keys_override: dict[str, str] | None = None,
    http_client: httpx.AsyncClient | None = None,
) -> VerifiedSSVPayload:
    """Verify exact AdMob SSV query string using ECDSA-SHA256 against Google public keys."""
    signed_bytes, raw_sig, key_id = _split_signed_query(raw_query)
    sig_bytes = _decode_urlsafe_signature(raw_sig)

    try:
        from cryptography.exceptions import InvalidSignature
        from cryptography.hazmat.primitives import hashes, serialization
        from cryptography.hazmat.primitives.asymmetric import ec
    except ImportError as exc:
        raise ExternalServiceError(
            "AdMob SSV verification requires `cryptography` installed on the server."
        ) from exc

    if keys_override is not None:
        keys = keys_override
    else:
        keys = await _fetch_google_verifier_keys(http_client=http_client)
        if key_id not in keys:
            keys = await _fetch_google_verifier_keys(force_refresh=True, http_client=http_client)

    pem = keys.get(key_id)
    if not pem:
        raise BadRequestError("Unknown AdMob SSV key_id.")

    try:
        pub_key = serialization.load_pem_public_key(pem.encode("utf-8"))
        if not isinstance(pub_key, ec.EllipticCurvePublicKey):
            raise BadRequestError("Unsupported AdMob SSV public key type.")
        pub_key.verify(sig_bytes, signed_bytes, ec.ECDSA(hashes.SHA256()))
    except InvalidSignature as exc:
        raise BadRequestError("Invalid AdMob SSV signature.") from exc

    params = parse_qs(raw_query, keep_blank_values=True)
    tx_id = (params.get("transaction_id") or [""])[0].strip()
    custom_data = (params.get("custom_data") or [""])[0].strip()
    if not tx_id or not custom_data:
        raise BadRequestError("Missing transaction_id or custom_data in verified SSV callback.")

    return VerifiedSSVPayload(
        transaction_id=tx_id,
        custom_data=custom_data,
        key_id=key_id,
    )
