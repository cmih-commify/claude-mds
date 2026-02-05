# API Conventions (BFF and Downstream)

**Consistency is mandatory.** Follow these patterns so front-end and other consumers can rely on a predictable API surface.

## REST Endpoint Naming

- **Collection endpoints MUST use plural nouns:** `/api/users`, `/api/accounts`, `/api/contacts`. NOT `/api/user`, `/api/getUsers`.
- **Single-resource by id:** `GET/PUT/DELETE /api/{resource}/{id}`. Example: `GET /api/accounts/{accountReference}/billing`.
- **Update operations:** Use `PUT` for full replacement and make them idempotent. Use `PATCH` only when the API explicitly supports partial updates and it is documented.
- **Create:** `POST /api/{resource}` with body. Return `201 Created` with `Location` header when a new resource is created.
- **Nested resources:** `/api/accounts/{accountReference}/users`, `/api/accounts/{accountReference}/billing`. Account context in path, not only in query.

## Security

- **All endpoints MUST be protected by default.** Use `[Authorize(AuthenticationSchemes = TenantJwtPolicy.SchemeName)]` (or project equivalent) on controllers or base classes.
- **Account-scoped endpoints MUST use `[RequiresAccountAccess]`** (or equivalent) so that the authenticated user is validated against the account in the request.
- **Explicit opt-in for anonymous:** Only endpoints that are intentionally public (e.g. health, webhooks with other auth) may use `[AllowAnonymous]`. Do NOT add anonymous access to new endpoints without explicit requirement.
- **No PII in logs.** Do not log full request bodies, tokens, or personally identifiable information. Use structured logging with IDs/references only.

## HTTP Semantics

- **200 OK** for successful GET/PUT that return a body.
- **204 No Content** for successful DELETE or PUT that returns no body.
- **201 Created** for successful POST that creates a resource; include resource location when applicable.
- **400 Bad Request** for validation failures (with error details in body).
- **404 Not Found** when the requested resource does not exist.
- **5xx** only for unexpected server errors; include correlation ID for support.

## Refit (Downstream) Conventions

- **Interface per downstream API.** One Refit interface per Titan.* project (e.g. `IAccountsApiClient`).
- **Use attributes:** `[Get]`, `[Post]`, `[Put]`, `[Delete]`, `[Body]`, `[Query]`, `[Header]`.
- **Return types:** Prefer `Task<T>` for success payloads; exceptions or `Result<T>` as per project pattern. Do not return raw `HttpResponseMessage` unless required.
