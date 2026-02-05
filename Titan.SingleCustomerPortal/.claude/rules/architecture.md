# Architecture Rules (Hard Boundaries)

**Non-negotiable.** These rules apply when editing any SCP codebase (Shell, federated apps, BFF).

## Module Federation (Frontend)

- **Modules MUST communicate via the shared event bus / shell routing.** Direct imports between federated applications (MessageHub, Inbox, Contacts, Reports, TemplateManager) and the Shell are FORBIDDEN across remote boundaries.
- **Remotes are loaded dynamically** via `loadRemoteModule()`. Do NOT use relative imports like `import ... from '../../message-hub/...'` to pull in code from another app.
- **Shared dependencies** (Angular, Material, UI.Components) are configured in federation config. Use the exposed shared modules; do not bundle duplicate copies.
- **Component selector prefix:** All Shell and app components MUST use the `scp-` prefix. UI.Components library uses `cc-` prefix.

## BFF (Backend)

- **Controllers MUST remain thin.** All business logic belongs in the service layer. Controllers only: validate request, call service, map result to HTTP response.
- **Data access:** BFF does not own a database. Data is fetched via Refit HTTP clients to downstream services (PlatS, MQS, etc.). Do NOT add Entity Framework DbContext to the BFF unless explicitly required by a new pattern.
- **Layered flow:** Controllers → Services → Refit clients (Titan.*). The domain/integration layer MUST NOT reference API/Controllers directly.
- **One feature = one extension.** Register feature services via `Add{Feature}Services(IConfiguration)` extension methods; do not put unrelated registrations in the same extension.

## Cross-Cutting

- **Configuration:** URLs and feature flags come from configuration (appsettings, config.json). Do NOT hardcode base URLs or environment-specific values in code.
- **Multi-tenancy:** Tenant is resolved by request (hostname/auth). All account-scoped operations MUST validate account access (e.g. `[RequiresAccountAccess]` or equivalent).
