"""Google Cloud Pub/Sub OIDC bearer identity token verification."""

from __future__ import annotations

from fastapi import Depends, Header

from app.core.config import Settings, get_request_settings
from app.core.exceptions import ExternalServiceError, UnauthorizedError

_VALID_ISSUERS = frozenset({"accounts.google.com", "https://accounts.google.com"})


def verify_pubsub_oidc_token(
    authorization: str | None = Header(default=None, alias="Authorization"),
    settings: Settings = Depends(get_request_settings),
) -> dict[str, object]:
    """Authenticate Google Pub/Sub push requests using verified Google OIDC JWTs."""
    if not settings.google_play_rtdn_enabled:
        raise ExternalServiceError("Google Play RTDN webhook is disabled.")
    if not authorization or not authorization.startswith("Bearer "):
        raise UnauthorizedError("Missing Pub/Sub OIDC bearer token.")

    raw_token = authorization.removeprefix("Bearer ").strip()
    if not raw_token:
        raise UnauthorizedError("Empty Pub/Sub OIDC bearer token.")

    audience = (settings.google_play_pubsub_audience or "").strip()
    expected_email = (settings.google_play_pubsub_service_account_email or "").strip().lower()
    if not audience or not expected_email:
        raise ExternalServiceError("RTDN Pub/Sub OIDC verification is not configured.")

    try:
        from google.auth.transport.requests import Request as GoogleAuthRequest
        from google.oauth2 import id_token
    except ImportError as exc:
        raise ExternalServiceError(
            "Pub/Sub OIDC verification requires `google-auth` installed."
        ) from exc

    try:
        claims = id_token.verify_oauth2_token(raw_token, GoogleAuthRequest(), audience=audience)
    except Exception as exc:
        raise UnauthorizedError("Invalid or expired Pub/Sub OIDC token.") from exc

    issuer = str(claims.get("iss") or "")
    email = str(claims.get("email") or "").lower()
    email_verified = bool(claims.get("email_verified", False))
    if issuer not in _VALID_ISSUERS:
        raise UnauthorizedError("Invalid Pub/Sub OIDC issuer.")
    if not email_verified or email != expected_email:
        raise UnauthorizedError("Unauthorized Pub/Sub push service account.")
    return dict(claims)
