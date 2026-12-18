"""Tests for Recovery Guides, Entertainment Media, Offers, and Notifications."""

from datetime import UTC, datetime, timedelta

from httpx import AsyncClient
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.guides.models import RecoveryGuide
from app.modules.media.models import MediaCategory, MediaItem
from app.modules.notifications.models import NotificationLog
from app.modules.offers.models import Offer


async def test_guides_media_offers_and_notifications(
    client: AsyncClient,
    db_session: AsyncSession,
    user_headers: dict[str, str],
) -> None:
    guide = RecoveryGuide(
        slug="android-notification-history",
        platform="android",
        title="Enable Android Notification History",
        summary="View recently dismissed notifications on Android 11+.",
        disclaimer="Only notifications received after enabling history are visible.",
        steps_json=[
            {
                "step_number": 1,
                "title": "Open Settings",
                "instruction": "Navigate to Notifications -> Notification history.",
                "android_settings_action": "android.settings.NOTIFICATION_HISTORY",
            }
        ],
        android_min_sdk=30,
    )
    media_cat = MediaCategory(
        slug="minimal-ringtones",
        name="Minimal Ringtones",
        media_type="ringtone",
    )
    db_session.add_all([guide, media_cat])
    await db_session.flush()

    media_item = MediaItem(
        category_id=media_cat.id,
        title="Electric Pulse",
        media_type="ringtone",
        s3_object_key="ringtones/electric_pulse.mp3",
        mime_type="audio/mpeg",
        file_size_bytes=245000,
        duration_seconds=18,
        license_type="original",
        attribution="TechHub+ Studio",
    )
    active_offer = Offer(
        title="Jio 299 Recharge Cashback",
        description="Get up to ₹30 cashback via partner UPI.",
        offer_type="recharge",
        operator="jio",
        affiliate_url="https://example.com/jio-299",
        source_name="PartnerUPI",
        is_trending=True,
        expires_at=datetime.now(UTC) + timedelta(days=7),
    )
    expired_offer = Offer(
        title="Expired Deal",
        description="Should not appear",
        offer_type="coupon",
        affiliate_url="https://example.com/old",
        source_name="OldPartner",
        expires_at=datetime.now(UTC) - timedelta(days=1),
    )
    broadcast = NotificationLog(
        user_id=None,
        title="New Offline PDF Tools",
        body="Merge and split PDFs faster on-device.",
    )
    db_session.add_all([media_item, active_offer, expired_offer, broadcast])
    await db_session.commit()

    # Guides
    guides_res = await client.get("/api/v1/guides?platform=android")
    assert guides_res.status_code == 200
    assert len(guides_res.json()) == 1

    guide_detail = await client.get("/api/v1/guides/android-notification-history")
    assert guide_detail.status_code == 200
    assert guide_detail.json()["android_min_sdk"] == 30

    # Media items & download
    items_res = await client.get("/api/v1/media/items?media_type=ringtone")
    assert items_res.status_code == 200
    assert items_res.json()["total"] == 1

    dl_res = await client.post(f"/api/v1/media/items/{media_item.id}/download")
    assert dl_res.status_code == 200
    assert "electric_pulse.mp3" in dl_res.json()["download_url"]

    # Offers (expired excluded)
    offers_res = await client.get("/api/v1/offers?operator=jio")
    assert offers_res.status_code == 200
    assert offers_res.json()["total"] == 1

    click_res = await client.post(f"/api/v1/offers/{active_offer.id}/click")
    assert click_res.status_code == 200
    assert click_res.json()["click_count"] == 1

    # Notifications
    dev_res = await client.post(
        "/api/v1/notifications/devices",
        headers=user_headers,
        json={"fcm_token": "fcm_sample_token_1234567890", "platform": "android"},
    )
    assert dev_res.status_code == 200

    feed = await client.get("/api/v1/notifications", headers=user_headers)
    assert feed.status_code == 200
    assert len(feed.json()) == 1

    mark = await client.post(
        f"/api/v1/notifications/{broadcast.id}/read",
        headers=user_headers,
    )
    assert mark.status_code == 200
    assert mark.json()["is_read"] is True
