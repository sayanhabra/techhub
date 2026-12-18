"""Idempotent database seed script for TechHub+ initial catalog, flags, and guides."""

import asyncio
import os

from sqlalchemy import select

from app.core.database import async_session_factory
from app.core.security import hash_password
from app.modules.auth.models import User
from app.modules.catalog.models import Category, FeatureFlag, Tool
from app.modules.guides.models import RecoveryGuide
from app.modules.users.models import UserPreference

SEED_CATEGORIES = [
    {
        "slug": "pdf-tools",
        "name": "PDF Tools",
        "description": "Fast, private on-device PDF utilities",
        "icon_name": "picture_as_pdf",
        "accent_hex": "#2563EB",
        "sort_order": 1,
    },
    {
        "slug": "image-tools",
        "name": "Image Tools",
        "description": "Compress, resize, convert, and crop images locally",
        "icon_name": "image",
        "accent_hex": "#22D3EE",
        "sort_order": 2,
    },
    {
        "slug": "qr-barcode",
        "name": "QR & Barcode",
        "description": "Offline QR & UPI code generator and scanner",
        "icon_name": "qr_code_2",
        "accent_hex": "#2563EB",
        "sort_order": 3,
    },
    {
        "slug": "everyday-tools",
        "name": "Everyday Smart Tools",
        "description": "Calculators, converters, notes, and developer helpers",
        "icon_name": "calculate",
        "accent_hex": "#F59E0B",
        "sort_order": 4,
    },
    {
        "slug": "recovery-assistant",
        "name": "Recovery Assistant",
        "description": "Official Android & app backup restoration guides",
        "icon_name": "restore",
        "accent_hex": "#2563EB",
        "sort_order": 5,
    },
    {
        "slug": "entertainment",
        "name": "Entertainment",
        "description": "Licensed ringtones, alarm tones, and HD wallpapers",
        "icon_name": "music_note",
        "accent_hex": "#22D3EE",
        "sort_order": 6,
    },
    {
        "slug": "offers-recharge",
        "name": "Offers & Recharge",
        "description": "Verified mobile recharge deals and coupons",
        "icon_name": "local_offer",
        "accent_hex": "#F59E0B",
        "sort_order": 7,
    },
    {
        "slug": "ai-utilities",
        "name": "AI Utilities",
        "description": "Optional credit-based AI text & productivity tools",
        "icon_name": "auto_awesome",
        "accent_hex": "#2563EB",
        "sort_order": 8,
    },
]

SEED_TOOLS = [
    (
        "pdf-tools",
        "image-to-pdf",
        "Image to PDF",
        "Convert photos to PDF locally",
        "offline",
        True,
        1,
    ),
    ("pdf-tools", "pdf-merge", "PDF Merge", "Combine multiple PDFs on-device", "offline", True, 2),
    ("pdf-tools", "pdf-split", "PDF Split", "Split PDF pages locally", "offline", False, 3),
    (
        "pdf-tools",
        "pdf-compress",
        "PDF Compressor",
        "Reduce PDF file size offline",
        "offline",
        True,
        4,
    ),
    (
        "image-tools",
        "image-compress",
        "Image Compressor",
        "Compress JPG/PNG/WebP locally",
        "offline",
        True,
        1,
    ),
    (
        "image-tools",
        "passport-photo",
        "Passport Photo Resizer",
        "Crop & size official ID photos",
        "offline",
        False,
        2,
    ),
    (
        "qr-barcode",
        "upi-qr-generator",
        "UPI QR Generator",
        "Create instant offline UPI payment QRs",
        "offline",
        True,
        1,
    ),
    (
        "qr-barcode",
        "wifi-qr-generator",
        "Wi-Fi QR Generator",
        "Share Wi-Fi credentials securely",
        "offline",
        False,
        2,
    ),
    (
        "everyday-tools",
        "gst-calculator",
        "GST Calculator",
        "Calculate inclusive/exclusive GST",
        "offline",
        True,
        1,
    ),
    (
        "everyday-tools",
        "digital-notes",
        "Digital Notes",
        "Offline-first notes with cloud sync",
        "hybrid",
        False,
        2,
    ),
    (
        "ai-utilities",
        "ai-summarizer",
        "AI Text Summarizer",
        "Summarize long articles using AI credits",
        "online",
        False,
        1,
    ),
]


async def run_seed() -> None:
    async with async_session_factory() as db:
        category_map: dict[str, Category] = {}
        for item in SEED_CATEGORIES:
            existing = (
                await db.execute(select(Category).where(Category.slug == item["slug"]))
            ).scalar_one_or_none()
            if existing is None:
                existing = Category(**item)
                db.add(existing)
                await db.flush()
            category_map[item["slug"]] = existing

        for cat_slug, slug, name, desc, mode, featured, order in SEED_TOOLS:
            existing_tool = (
                await db.execute(select(Tool).where(Tool.slug == slug))
            ).scalar_one_or_none()
            if existing_tool is None:
                db.add(
                    Tool(
                        category_id=category_map[cat_slug].id,
                        slug=slug,
                        name=name,
                        short_description=desc,
                        execution_mode=mode,
                        is_featured=featured,
                        sort_order=order,
                    )
                )

        default_flags = [
            ("ai_utilities_enabled", True, "Toggle optional AI Utilities module"),
            ("offers_module_enabled", True, "Toggle Offers & Recharge module"),
            ("ads_enabled", False, "Enable non-intrusive ads via remote config"),
        ]
        for key, enabled, desc in default_flags:
            existing_flag = (
                await db.execute(select(FeatureFlag).where(FeatureFlag.key == key))
            ).scalar_one_or_none()
            if existing_flag is None:
                db.add(FeatureFlag(key=key, is_enabled=enabled, description=desc))

        guide_slug = "whatsapp-google-drive-restore"
        existing_guide = (
            await db.execute(select(RecoveryGuide).where(RecoveryGuide.slug == guide_slug))
        ).scalar_one_or_none()
        if existing_guide is None:
            db.add(
                RecoveryGuide(
                    slug=guide_slug,
                    platform="whatsapp",
                    title="Restore WhatsApp Chats from Google Drive Backup",
                    summary=(
                        "Official steps to restore encrypted WhatsApp backups "
                        "linked to your Google account."
                    ),
                    disclaimer=(
                        "TechHub+ provides educational guidance only. WhatsApp backups require "
                        "the same phone number and Google account used when the backup was created."
                    ),
                    steps_json=[
                        {
                            "step_number": 1,
                            "title": "Verify Google Account",
                            "instruction": (
                                "Ensure the device is signed into the Google account "
                                "holding your backup."
                            ),
                            "android_settings_action": "android.settings.SYNC_SETTINGS",
                        },
                        {
                            "step_number": 2,
                            "title": "Reinstall & Verify Number",
                            "instruction": (
                                "Open WhatsApp, verify your phone number, "
                                "and tap Restore when prompted."
                            ),
                            "android_settings_action": None,
                        },
                    ],
                    android_min_sdk=26,
                    sort_order=1,
                )
            )

        admin_email = os.getenv("SEED_ADMIN_EMAIL")
        admin_password = os.getenv("SEED_ADMIN_PASSWORD")
        if admin_email and admin_password:
            existing_admin = (
                await db.execute(select(User).where(User.email == admin_email.lower()))
            ).scalar_one_or_none()
            if existing_admin is None:
                admin = User(
                    email=admin_email.lower(),
                    password_hash=hash_password(admin_password),
                    full_name="TechHub+ Admin",
                    role="admin",
                    is_premium=True,
                )
                db.add(admin)
                await db.flush()
                db.add(UserPreference(user_id=admin.id))

        await db.commit()
    print("TechHub+ seed completed successfully.")


if __name__ == "__main__":
    asyncio.run(run_seed())
