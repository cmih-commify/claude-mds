# Single Customer Portal (SCP)

Full-stack monorepo: .NET 8 BFF + Angular 20 SPA with Module Federation. This file is the **root context** for Claude. Read it first; pull in rules and docs when relevant to the task.

---

## What (Tech Stack — Be Specific)

**Backend:** .NET 8, ASP.NET Core Web API (minimal API or controller-based as in existing code), Refit for HTTP clients, FluentValidation, FluentResults, Auth0 (JWT). No application-owned database; data via downstream APIs (PlatS, MQS, etc.).

**Frontend:** Angular 20, Module Federation via `@angular-architects/native-federation`. Standalone components preferred for new code; NgModules allowed where existing code uses them. State: service-based (BehaviorSubject/RxJS) and NgRx where already in use. Angular Material, Auth0. Component prefix: `scp-` in apps; `cc-` in UI.Components library. Use `@if` / `@for` / `@switch` (new control flow); typed reactive forms; OnPush change detection; `takeUntilDestroyed(DestroyRef)` for subscriptions.

**Apps:** Shell (this repo), MessageHub, Inbox, Contacts, Reports, TemplateManager — each with own BFF and UI; remotes loaded by Shell at runtime.

---

## Why (Architecture Philosophy)

- **Thin BFF:** Controllers only orchestrate; all business logic lives in services. This keeps APIs stable and testable.
- **Module Federation boundaries:** Remotes do not import each other directly; they communicate via shell routing and shared event bus. This avoids circular deps and keeps deploy independence.
- **Design tokens over hard-coded values:** UI must use design system tokens (Figma/Storybook/SCSS variables). No hard-coded hex colors or arbitrary spacing in new code.
- **Spec and scope first:** For Jira-driven work, resolve scope (which apps/libs) and technical spec before implementing. Use Technical-Specifications or ticket body; create `specs/features/{ticket}-spec.md` when running the SDD flow.
- **Testability:** Services and components are testable in isolation; mocks at boundaries (Refit, HTTP, Auth). No business logic in controllers or in templates.

---

## How (Commands and Workflows)

**Build & run (Backend):**
```bash
cd bff/src/API
dotnet restore
dotnet build
dotnet run --project API
dotnet test
```

**Build & run (Frontend):**
```bash
cd ui/scp-app
npm install
npm start              # Dev server with local SSL proxy
npm run devProxy       # Dev server with dev backend
npm test               # Karma unit tests
npm run lint           # ESLint
npm run build          # Production build
```

**Non-obvious / environment:**
- Local BFF config: `bff/src/API/appsettings.Local.json` (not committed).
- UI runtime config: `ui/scp-app/src/assets/config.json`; proxy configs in `proxy.*.config.json`.
- If using Redis or local Docker services, document flush/cache commands in this section or in `docs/` when added.

---

## Rules (Pull In When Relevant)

These are **hard laws**. Load by path when the task touches that area:

- [.claude/rules/architecture.md](.claude/rules/architecture.md) — Module Federation boundaries, BFF layers, no direct cross-remote imports.
- [.claude/rules/api-conventions.md](.claude/rules/api-conventions.md) — REST naming, security (Authorize, RequiresAccountAccess), HTTP semantics, Refit.
- [.claude/rules/testing.md](.claude/rules/testing.md) — AAA, xUnit/Moq/FluentAssertions, Karma/Jasmine, negative constraints (e.g. no repository in BFF tests, no logic in controllers).

---

## Documentation

- [Backend Architecture](docs/architecture/backend-architecture.md)
- [Frontend Architecture](docs/architecture/frontend-architecture.md)
- [Backend Practices](docs/coding-practices/backend-practices.md)
- [Frontend Practices](docs/coding-practices/frontend-practices.md)
- [SDD-Driven Flow](docs/sdd-driven-flow.md) — Jira → spec → Figma/Storybook → implement → Jira.
- [How to use the SDD flow in Claude](docs/how-to-use-sdd-flow-in-claude.md) — Step-by-step runbook from a Jira ticket to code changes in the right repos.
- [Technical Specifications](docs/README-specs.md) — Where to find SDD/specs (main repo or worktree).
- [Steering (mission & constraints)](specs/steering.md)
- [Specs process](specs/README.md) — How to create feature specs and task breakdowns from Jira.

---

## Project Structure

```
├── bff/src/           # .NET 8 BFF (API, Services, Titan.*)
├── ui/scp-app/        # Angular 20 Shell SPA
├── docs/               # Architecture, practices, automation
├── specs/              # steering.md, feature specs, task breakdowns
├── scripts/            # CI/CD (Azure DevOps)
└── .claude/rules/      # Architecture, API, testing rules
```

---

## Personal Overrides

- **CLAUDE.local** (in project root, gitignored): Add your own preferences (e.g. concise responses, no emojis in commits). See `CLAUDE.local.example` for a template. Never commit CLAUDE.local.
