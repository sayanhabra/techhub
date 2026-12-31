"""Central import of all SQLAlchemy models for Alembic metadata discovery."""

from app.modules.ads_rewards.models import AdRewardAttempt, AdRewardEvent
from app.modules.ai.models import (
    AICreditBalance,
    AICreditLedgerEntry,
    AICreditReservation,
    AIUsageLog,
)
from app.modules.auth.models import RefreshToken, User
from app.modules.catalog.models import Category, FeatureFlag, Tool
from app.modules.credit_recharge.models import CreditPack, CreditPurchase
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
from app.modules.rtdn.models import GooglePlayRTDNEvent
from app.modules.subscriptions.models import SubscriptionPlan, UserSubscription
from app.modules.sync.models import Note, ToolHistory, UserFavorite
from app.modules.users.models import UserPreference

__all__ = [
    "AdRewardAttempt",
    "AdRewardEvent",
    "AICreditBalance",
    "AICreditLedgerEntry",
    "AICreditReservation",
    "AIUsageLog",
    "Category",
    "CreditPack",
    "CreditPurchase",
    "DeviceToken",
    "FeatureFlag",
    "GooglePlayRTDNEvent",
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
    "SubscriptionPlan",
    "Tool",
    "ToolHistory",
    "User",
    "UserFavorite",
    "UserPreference",
    "UserSubscription",
]
