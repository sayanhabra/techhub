# TechHub+ Central Entitlement Architecture (Phase M.3.2)

## 1. Single Source of Truth
All server-side premium entitlement checks route through `app/modules/entitlements/service.py`:

- **`resolve_entitlements(db, user, settings)`**: Returns the full `EntitlementResponse` for `GET /api/v1/account/entitlements`.
- **`has_effective_premium(db, user, settings)`**: Strictly read-only boolean check safe inside active database transactions (never commits or mutates balances).

## 2. Effective Access Priority
1. **Active Internal Tester** (`get_active_tester`) — enabled, not revoked, not expired, and backend tester flag enabled.
2. **Active Verified Subscription** (`get_active_subscription`) — `active`, `grace_period`, or unexpired `cancelled`.
3. **Legacy `User.is_premium`** — preserved for backward compatibility only; **never** treated as a verified Google Play purchase and **never** authorizes subscription credit grants.
4. **Free** — default fail-closed state.

## 3. Unified Feature Modules (Phase M.3.2)
All three previously identified direct `user.is_premium` bypasses now call `has_effective_premium()`:
- `app/modules/ai_productivity_lab/service.py` (`generate()`)
- `app/modules/ai_writing_lab/policy.py` + `service.py` (`enforce_access()`, `enforce_counts()`)
- `app/modules/media/service.py` (`generate_media_download()`, preserving `user.role == "admin"` access for media items)

## 4. Legitimate Remaining `is_premium` Usages
- Catalog/schema metadata (`ai_document_lab/catalog.py`, `catalog/models.py`, `media/models.py`, `auth/models.py`, `auth/schemas.py`).
- Central resolver fallback (`entitlements/service.py`).
- Admin management and serialization.

## 5. Independence Guarantees
- Revoking an internal tester never revokes an active paid `UserSubscription`.
- Expiring a subscription never removes `purchased_credits`, `bonus_credits`, or `tester_credits`.
- Normal users cannot modify `is_premium`, `role`, or trigger subscription/tester credit grants.
- Client build flags (`INTERNAL_TESTING=true`) never grant server-side Premium access.
