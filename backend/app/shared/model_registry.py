"""Central import of all SQLAlchemy models for Alembic metadata discovery."""

from app.modules.ai.models import AICreditBalance, AIUsageLog
from app.modules.auth.models import RefreshToken, User
from app.modules.catalog.models import Category, FeatureFlag, Tool
from app.modules.daily_vibe.models import (
    Quote,
    QuoteCategory,
    QuoteGenerationJob,
    QuotePreference,
    QuoteReport,
)
from app.modules.entitlements.models import InternalTester
from app.modules.guides.models import GuideBookmark, GuideProgress, RecoveryGuide
from app.modules.media.models import MediaCategory, MediaItem
from app.modules.notifications.models import DeviceToken, NotificationLog, NotificationRead
from app.modules.offers.models import Offer
from app.modules.sync.models import Note, ToolHistory, UserFavorite
from app.modules.users.models import UserPreference

__all__ = [
    "AICreditBalance",
    "AIUsageLog",
    "Category",
    "DeviceToken",
    "FeatureFlag",
    "GuideBookmark",
    "GuideProgress",
    "InternalTester",
    "MediaCategory",
    "MediaItem",
    "Note",
    "NotificationLog",
    "NotificationRead",
    "Offer",
    "Quote",
    "QuoteCategory",
    "QuoteGenerationJob",
    "QuotePreference",
    "QuoteReport",
    "RecoveryGuide",
    "RefreshToken",
    "Tool",
    "ToolHistory",
    "User",
    "UserFavorite",
    "UserPreference",
]
