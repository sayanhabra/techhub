"""Initial development seed dataset for TechHub+ DailyVibe.

IMPORTANT:
Every quote below is an ORIGINAL, unattributed sample written solely for
initial development and schema validation. None are copied from famous authors
and no author names are fabricated (`author_name = None`, `source_type = 'seed'`).
Replace or expand via editorial review before production launch.
"""

import hashlib
import re
import unicodedata
from datetime import UTC, datetime

from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession

from app.modules.daily_vibe.models import Quote, QuoteCategory


def compute_content_hash(text: str, language: str) -> str:
    """Compute stable SHA-256 hash over NFKC-normalized, whitespace-collapsed text."""
    normalized = unicodedata.normalize("NFKC", text).strip().lower()
    normalized = re.sub(r"\s+", " ", normalized)
    return hashlib.sha256(f"{language}:{normalized}".encode("utf-8")).hexdigest()


SEED_QUOTE_CATEGORIES: list[dict] = [
    {
        "slug": "love",
        "name_en": "Love",
        "name_bn": "ভালোবাসা",
        "name_hi": "प्रेम",
        "description": "Warm reflections on care and affection",
        "icon_name": "favorite",
        "accent_hex": "#EC4899",
        "sort_order": 1,
    },
    {
        "slug": "life",
        "name_en": "Life",
        "name_bn": "জীবন",
        "name_hi": "जीवन",
        "description": "Grounded thoughts for everyday moments",
        "icon_name": "explore",
        "accent_hex": "#2563EB",
        "sort_order": 2,
    },
    {
        "slug": "motivation",
        "name_en": "Motivation",
        "name_bn": "অনুপ্রেরণা",
        "name_hi": "प्रेरणा",
        "description": "Steady encouragement to keep moving forward",
        "icon_name": "bolt",
        "accent_hex": "#F59E0B",
        "sort_order": 3,
    },
    {
        "slug": "friendship",
        "name_en": "Friendship",
        "name_bn": "বন্ধুত্ব",
        "name_hi": "दोस्ती",
        "description": "Celebrating trust and shared memories",
        "icon_name": "group",
        "accent_hex": "#14B8A6",
        "sort_order": 4,
    },
    {
        "slug": "sad-emotional",
        "name_en": "Sad/Emotional",
        "name_bn": "দুঃখ ও অনুভূতি",
        "name_hi": "भावनात्मक",
        "description": "Gentle words for quieter, heavier days",
        "icon_name": "water_drop",
        "accent_hex": "#6366F1",
        "sort_order": 5,
    },
    {
        "slug": "success",
        "name_en": "Success",
        "name_bn": "সাফল্য",
        "name_hi": "सफलता",
        "description": "Focus, discipline, and patient progress",
        "icon_name": "emoji_events",
        "accent_hex": "#16A34A",
        "sort_order": 6,
    },
    {
        "slug": "self-love",
        "name_en": "Self-love",
        "name_bn": "আত্মপ্রেম",
        "name_hi": "आत्म-प्रेम",
        "description": "Kindness and respect toward yourself",
        "icon_name": "spa",
        "accent_hex": "#A855F7",
        "sort_order": 7,
    },
    {
        "slug": "attitude",
        "name_en": "Attitude",
        "name_bn": "মনোভাব",
        "name_hi": "नज़रिया",
        "description": "Calm confidence and clear boundaries",
        "icon_name": "shield",
        "accent_hex": "#0F172A",
        "sort_order": 8,
    },
    {
        "slug": "family",
        "name_en": "Family",
        "name_bn": "পরিবার",
        "name_hi": "परिवार",
        "description": "Gratitude for home and togetherness",
        "icon_name": "home",
        "accent_hex": "#EA580C",
        "sort_order": 9,
    },
    {
        "slug": "happiness",
        "name_en": "Happiness",
        "name_bn": "খুশি",
        "name_hi": "खुशी",
        "description": "Simple reminders of joy in the present",
        "icon_name": "wb_sunny",
        "accent_hex": "#EAB308",
        "sort_order": 10,
    },
]

# Original, unattributed initial development seed quotes (10 categories × 3 languages = 30).
SEED_QUOTES: list[dict] = [
    # Love
    {"category_slug": "love", "language": "en", "tone": "warm", "text": "Quiet attention often speaks louder than grand promises."},
    {"category_slug": "love", "language": "bn", "tone": "warm", "text": "বড় প্রতিশ্রুতির চেয়ে নীরব যত্নই ভালোবাসাকে বেশি গভীর করে।"},
    {"category_slug": "love", "language": "hi", "tone": "warm", "text": "बड़े वादों से कहीं अधिक खामोश देखभाल रिश्ते को गहरा बनाती है।"},
    # Life
    {"category_slug": "life", "language": "en", "tone": "reflective", "text": "Small honest steps shape a steadier path than sudden leaps."},
    {"category_slug": "life", "language": "bn", "tone": "reflective", "text": "হঠাৎ বড় লাফের চেয়ে ছোট সৎ পদক্ষেপই জীবনকে স্থির পথ দেখায়।"},
    {"category_slug": "life", "language": "hi", "tone": "reflective", "text": "अचानक बड़ी छलांग से बेहतर हैं छोटे और ईमानदार कदम।"},
    # Motivation
    {"category_slug": "motivation", "language": "en", "tone": "inspiring", "text": "Begin with the effort you have today; momentum follows action."},
    {"category_slug": "motivation", "language": "bn", "tone": "inspiring", "text": "আজ যতটুকু শক্তি আছে তা দিয়েই শুরু করুন; কাজের মধ্যেই গতি আসে।"},
    {"category_slug": "motivation", "language": "hi", "tone": "inspiring", "text": "आज जितनी ऊर्जा है उसी से शुरुआत करें; गति अपने-आप बनेगी।"},
    # Friendship
    {"category_slug": "friendship", "language": "en", "tone": "warm", "text": "Good friends leave room for laughter on bright days and silence on hard ones."},
    {"category_slug": "friendship", "language": "bn", "tone": "warm", "text": "সত্যিকারের বন্ধুরা আনন্দের দিনে হাসি আর কঠিন দিনে নীরব সঙ্গ দেয়।"},
    {"category_slug": "friendship", "language": "hi", "tone": "warm", "text": "सच्चे दोस्त अच्छे दिनों में हँसी और कठिन दिनों में शांत साथ देते हैं।"},
    # Sad/Emotional
    {"category_slug": "sad-emotional", "language": "en", "tone": "emotional", "text": "Even heavy evenings pass slowly when you give yourself time to breathe."},
    {"category_slug": "sad-emotional", "language": "bn", "tone": "emotional", "text": "নিজেকে একটু শ্বাস নেওয়ার সময় দিলে ভারী সন্ধ্যাও ধীরে ধীরে কেটে যায়।"},
    {"category_slug": "sad-emotional", "language": "hi", "tone": "emotional", "text": "खुद को साँस लेने का समय दें, भारी शामें भी धीरे-धीरे गुज़र जाती हैं।"},
    # Success
    {"category_slug": "success", "language": "en", "tone": "bold", "text": "Consistent habits quietly outperform occasional bursts of urgency."},
    {"category_slug": "success", "language": "bn", "tone": "bold", "text": "হঠাৎ তাড়াহুড়োর চেয়ে নিয়মিত অভ্যাসই নীরবে সাফল্য গড়ে তোলে।"},
    {"category_slug": "success", "language": "hi", "tone": "bold", "text": "अचानक की गई हड़बड़ी से कहीं आगे नियमित आदतें ले जाती हैं।"},
    # Self-love
    {"category_slug": "self-love", "language": "en", "tone": "calm", "text": "Speak to yourself with the same patience you offer someone you care for."},
    {"category_slug": "self-love", "language": "bn", "tone": "calm", "text": "প্রিয়জনকে যেমন ধৈর্য দেন, নিজের সঙ্গেও তেমন কোমলভাবে কথা বলুন।"},
    {"category_slug": "self-love", "language": "hi", "tone": "calm", "text": "जिस धैर्य से अपनों से बात करते हैं, वैसा ही व्यवहार खुद से भी करें।"},
    # Attitude
    {"category_slug": "attitude", "language": "en", "tone": "bold", "text": "Calm clarity needs no volume to protect your boundaries."},
    {"category_slug": "attitude", "language": "bn", "tone": "bold", "text": "নিজের সীমারেখা রক্ষা করতে চিৎকারের নয়, শান্ত স্পষ্টতার প্রয়োজন।"},
    {"category_slug": "attitude", "language": "hi", "tone": "bold", "text": "अपनी सीमाएँ तय करने के लिए शोर नहीं, शांत स्पष्टता काफी है।"},
    # Family
    {"category_slug": "family", "language": "en", "tone": "warm", "text": "Shared meals and ordinary conversations keep a house feeling like home."},
    {"category_slug": "family", "language": "bn", "tone": "warm", "text": "একসঙ্গে খাওয়া আর সাধারণ কথোপকথনই একটি বাড়িকে সত্যিকারের ঘর বানায়।"},
    {"category_slug": "family", "language": "hi", "tone": "warm", "text": "साथ बैठकर खाना और साधारण बातें ही किसी मकान को घर बनाती हैं।"},
    # Happiness
    {"category_slug": "happiness", "language": "en", "tone": "calm", "text": "Pause long enough to notice one simple thing that went right today."},
    {"category_slug": "happiness", "language": "bn", "tone": "calm", "text": "আজকের দিনে যে একটি ছোট কাজ ভালো হয়েছে, সেটি অনুভব করতে একটু থামুন।"},
    {"category_slug": "happiness", "language": "hi", "tone": "calm", "text": "आज जो एक छोटी बात अच्छी हुई, उसे महसूस करने के लिए पल भर रुकें।"},
]


async def seed_daily_vibe(session: AsyncSession) -> None:
    """Idempotently seed DailyVibe categories and original sample quotes."""
    category_map: dict[str, QuoteCategory] = {}
    for entry in SEED_QUOTE_CATEGORIES:
        existing = (
            await session.execute(
                select(QuoteCategory).where(QuoteCategory.slug == entry["slug"])
            )
        ).scalar_one_or_none()
        if existing is None:
            existing = QuoteCategory(**entry, is_active=True)
            session.add(existing)
            await session.flush()
        category_map[entry["slug"]] = existing

    now = datetime.now(UTC)
    for item in SEED_QUOTES:
        lang = item["language"]
        text = item["text"]
        digest = compute_content_hash(text, lang)
        existing_quote = (
            await session.execute(
                select(Quote).where(Quote.language == lang, Quote.content_hash == digest)
            )
        ).scalar_one_or_none()
        if existing_quote is not None:
            continue
        category = category_map[item["category_slug"]]
        session.add(
            Quote(
                text=text,
                language=lang,
                category_id=category.id,
                category_slug=category.slug,
                tone=item["tone"],
                author_name=None,
                source_type="seed",
                publication_status="published",
                content_hash=digest,
                published_at=now,
            )
        )
    await session.commit()
