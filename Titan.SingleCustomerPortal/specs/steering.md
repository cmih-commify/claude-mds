# Steering (Project North Star)

**Mission and non-negotiable constraints.** Every feature and technical decision must align with this. Check steering before designing or implementing.

## Mission

Single Customer Portal (SCP) provides a unified, multi-tenant portal for customers to manage messaging, contacts, billing, and account settings. It must be secure, accessible, and maintainable across Shell and federated apps (MessageHub, Inbox, Contacts, Reports, TemplateManager).

## Non-Negotiable Constraints

1. **Security first.** All BFF endpoints are protected by default (JWT, account-scoped where applicable). No PII in logs. Auth0 (or equivalent) for identity; no custom auth store for credentials.
2. **Multi-tenant by design.** Tenant resolution (e.g. by hostname) and tenant-specific config (Auth0, branding, feature flags) are required. Code must not assume a single tenant.
3. **Design system compliance.** UI uses the project's design tokens (Figma/SCSS variables). No hard-coded hex colors or ad-hoc spacing in new components. Use UI.Components library where applicable; follow frontend practices (OnPush, scp- prefix, typed forms).
4. **Module Federation boundaries.** No direct imports between federated apps and Shell across remote boundaries. Communication via shell routing and shared contracts.
5. **Desktop-friendly and accessible.** UI must be responsive and meet accessibility expectations (keyboard, screen readers, contrast). Run accessibility checks on front-end changes when feasible.
6. **Traceability.** Jira-driven work should be traceable: ticket → spec (or Technical-Specifications) → code. Prefer creating specs/features/{ticket}-spec.md when running the SDD flow.

## Out of Scope (Do Not Do)

- Do not add a general-purpose database to the BFF for new features unless explicitly required; data lives in downstream services.
- Do not bypass the shared event bus or routing to couple remotes directly.
- Do not introduce new auth mechanisms alongside Auth0 without explicit architecture approval.
