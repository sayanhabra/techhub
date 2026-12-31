"""Phase M.8.2 real ECDSA-SHA256 AdMob SSV security tests (mocked key endpoint only)."""

import base64

import httpx
import pytest
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import ec
from sqlalchemy import select

from app.core.config import Settings
from app.core.exceptions import BadRequestError
from app.modules.ads_rewards.service import create_reward_attempt, process_verified_ssv_reward
from app.modules.ads_rewards.ssv import (
    ADMOB_VERIFIER_KEYS_URL,
    clear_ssv_key_cache,
    verify_admob_ssv_query,
)
from app.modules.ai.models import AICreditBalance


def _make_ec_keypair() -> tuple[ec.EllipticCurvePrivateKey, str]:
    priv = ec.generate_private_key(ec.SECP256R1())
    pem = (
        priv.public_key()
        .public_bytes(
            encoding=serialization.Encoding.PEM,
            format=serialization.PublicFormat.SubjectPublicKeyInfo,
        )
        .decode("utf-8")
    )
    return priv, pem


def _sign_query(priv: ec.EllipticCurvePrivateKey, base_query: str, key_id: str) -> str:
    sig = priv.sign(base_query.encode("utf-8"), ec.ECDSA(hashes.SHA256()))
    b64 = base64.urlsafe_b64encode(sig).decode("ascii").rstrip("=")
    return f"{base_query}&signature={b64}&key_id={key_id}"


@pytest.mark.asyncio
async def test_real_ecdsa_valid_tampered_unknown_and_malformed():
    assert ADMOB_VERIFIER_KEYS_URL == "https://www.gstatic.com/admob/reward/verifier-keys.json"
    priv, pem = _make_ec_keypair()
    other_priv, _ = _make_ec_keypair()
    keys = {"1001": pem}

    base_q = "ad_network=5450213213286189855&custom_data=att-1&reward_amount=2&transaction_id=tx-1"
    signed = _sign_query(priv, base_q, "1001")

    # 1. Valid signature accepted
    verified = await verify_admob_ssv_query(signed, keys_override=keys)
    assert verified.transaction_id == "tx-1"
    assert verified.custom_data == "att-1"
    assert verified.key_id == "1001"

    # 2. Tampered query / reward_amount rejected
    tampered = signed.replace("reward_amount=2", "reward_amount=999")
    with pytest.raises(BadRequestError, match="Invalid AdMob SSV signature"):
        await verify_admob_ssv_query(tampered, keys_override=keys)

    # 3. Tampered custom_data rejected
    tampered_cd = signed.replace("custom_data=att-1", "custom_data=att-evil")
    with pytest.raises(BadRequestError, match="Invalid AdMob SSV signature"):
        await verify_admob_ssv_query(tampered_cd, keys_override=keys)

    # 4. Signed with wrong private key rejected
    wrong_sig = _sign_query(other_priv, base_q, "1001")
    with pytest.raises(BadRequestError, match="Invalid AdMob SSV signature"):
        await verify_admob_ssv_query(wrong_sig, keys_override=keys)

    # 5. Unknown key_id rejected
    unknown_kid = _sign_query(priv, base_q, "9999")
    with pytest.raises(BadRequestError, match="Unknown AdMob SSV key_id"):
        await verify_admob_ssv_query(unknown_kid, keys_override=keys)

    # 6. Malformed / missing parameters rejected
    with pytest.raises(BadRequestError, match="Missing AdMob SSV signature"):
        await verify_admob_ssv_query(base_q, keys_override=keys)
    with pytest.raises(BadRequestError, match="key_id"):
        await verify_admob_ssv_query(f"{base_q}&signature=AAAA", keys_override=keys)
    with pytest.raises(BadRequestError, match="Malformed"):
        await verify_admob_ssv_query(f"{base_q}&signature=!!!&key_id=1001", keys_override=keys)


@pytest.mark.asyncio
async def test_ecdsa_public_key_caching_and_rotation():
    clear_ssv_key_cache()
    priv1, pem1 = _make_ec_keypair()
    priv2, pem2 = _make_ec_keypair()
    calls = 0
    serve_rotated = False

    def handler(request: httpx.Request) -> httpx.Response:
        nonlocal calls
        calls += 1
        assert str(request.url) == ADMOB_VERIFIER_KEYS_URL
        if not serve_rotated:
            return httpx.Response(200, json={"keys": [{"keyId": 1, "pem": pem1}]})
        return httpx.Response(
            200,
            json={"keys": [{"keyId": 1, "pem": pem1}, {"keyId": 2, "pem": pem2}]},
        )

    base_q = "custom_data=att-rot&transaction_id=tx-rot-1"
    async with httpx.AsyncClient(transport=httpx.MockTransport(handler)) as http:
        q1 = _sign_query(priv1, base_q, "1")
        await verify_admob_ssv_query(q1, http_client=http)
        await verify_admob_ssv_query(q1, http_client=http)
        assert calls == 1  # Cached!

        # Rotate key and verify cache refreshes cleanly on unknown key_id
        serve_rotated = True
        q2 = _sign_query(priv2, base_q, "2")
        res = await verify_admob_ssv_query(q2, http_client=http)
        assert res.key_id == "2"
        assert calls == 2

    clear_ssv_key_cache()


@pytest.mark.asyncio
async def test_real_ecdsa_grants_two_bonus_credits_once(db_session, regular_user):
    cfg = Settings(
        _env_file=None,
        environment="test",
        jwt_secret_key="test-suite-secret-key-at-least-32-bytes-long",
        database_url="sqlite+aiosqlite:///:memory:",
        ai_provider="stub",
        ad_rewarded_enabled=True,
        ad_rewarded_credit_amount=2,
        ad_rewarded_daily_limit=3,
        ad_rewarded_daily_credit_cap=6,
    )
    priv, pem = _make_ec_keypair()
    attempt = await create_reward_attempt(db_session, regular_user, cfg)
    base_q = (
        f"ad_network=1&custom_data={attempt.id}&reward_amount=999"
        "&transaction_id=tx-real-ecdsa-1"
    )
    signed = _sign_query(priv, base_q, "42")

    verified = await verify_admob_ssv_query(signed, keys_override={"42": pem})
    first = await process_verified_ssv_reward(
        db_session,
        attempt_id=attempt.id,
        verified_transaction_id=verified.transaction_id,
        settings=cfg,
    )
    dup = await process_verified_ssv_reward(
        db_session,
        attempt_id=attempt.id,
        verified_transaction_id=verified.transaction_id,
        settings=cfg,
    )
    assert first["credited"] is True
    assert first["amount"] == 2  # Server ignores reward_amount=999 in callback!
    assert dup["status"] == "duplicate"
    assert dup["credited"] is False

    bal = (
        await db_session.execute(
            select(AICreditBalance).where(AICreditBalance.user_id == regular_user.id)
        )
    ).scalar_one()
    assert bal.bonus_credits == 2
    assert bal.purchased_credits == 0
