## 0.2.0

- **Proxy mode**: Added `DifyClient.proxy(baseUrl, {jwtToken, jwtTokenFactory})` and `DifyHttpClient.proxy(...)` for routing through a backend proxy with JWT authentication.
  - Sets `Authorization: Bearer <jwt>` instead of `Bearer <apiKey>`.
  - Token factory support (`JwtTokenFactory`) for rotating tokens (e.g. Supabase session refresh).
- **`user` field now optional** across all API methods (`chat`, `conversations`, `files`, `audio`). Omit it in proxy mode — the proxy injects it from JWT claims.
- **Warning log** emitted (via `dart:developer`) when using the direct API key constructor in a frontend context.

**Breaking change**: `user` parameters changed from `required String` to `String?`. Existing callers passing `user:` continue to work unchanged.

## 0.1.0

- Initial release — core HTTP client framework.
