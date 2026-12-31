# TechHub+ Wallet Architecture (Reference Pointer)

The authoritative, up-to-date unified AI credit wallet architecture is maintained in:

- [credit_wallet_architecture.md](credit_wallet_architecture.md)
- [entitlement_architecture.md](entitlement_architecture.md)
- [subscription_lifecycle.md](subscription_lifecycle.md)
- [wallet_expiry_policy.md](wallet_expiry_policy.md)
- [postgresql_test_setup.md](postgresql_test_setup.md)

## Quick Summary
- **6 sources (deduction order):** `free → tester → subscription → bonus → legacy_paid → purchased`.
- **Tables:** `ai_credit_balances`, `ai_credit_reservations`, `ai_credit_ledger`, `subscription_plans`, `user_subscriptions`.
- **Safety:** Atomic conditional `UPDATE` + `FOR UPDATE` on PostgreSQL, unique `request_id` & `idempotency_key`, delayed-refund expiry guards (`skipped_expired` with `orig=<N>`), read-only `reconcile_user_wallet()`, and central `has_effective_premium()` / `resolve_entitlements()`.
