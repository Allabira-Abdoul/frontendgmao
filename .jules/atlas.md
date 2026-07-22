## 2024-07-22 - [Auth JWT]
Learning: The JWT decoding logic was duplicated and mixed inside state notifiers (AuthNotifier) and repositories (AuthRepositoryImpl), violating SRP and OCP.
Action: Extracted it into a reusable `JwtDecoder` class inside `lib/core/utils/jwt/jwt_decoder.dart`.

## 2024-07-22 - [State Enums]
Learning: Every Notifier had its own State enum (e.g. AssetState, UserState, DashboardState) with exactly the same values (initial, loading, loaded, error), violating DRY and making generic state handling impossible.
Action: Created a single generic `ViewState` enum in `lib/core/state/view_state.dart` and replaced all specific ones with it.
