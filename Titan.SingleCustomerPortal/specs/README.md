# Specs and Task Breakdown

This folder holds **steering** (mission and constraints) and **feature specs** and **task breakdowns** produced when running the SDD-driven flow.

## Contents

- **steering.md** — Project north star: mission, non-negotiable constraints, out-of-scope. Read this before designing any feature.
- **features/** — One file per Jira ticket when using the SDD flow, e.g. `features/ECP-4607-spec.md`. Contains scope, requirements, and plan derived from the ticket (and optionally Technical-Specifications).
- **tasks/** — Atomic task breakdowns (optional), e.g. `tasks/ECP-4607-1-migration.md`, `ECP-4607-2-api.md`. Created **before** implementation so the agent (or developer) executes in order.

## SDD Flow: When to Create Specs

1. **Trigger:** You start work from a Jira ticket (e.g. ECP-4607).
2. **Load ticket:** Use Jira MCP to get issue description, comments, links. If Technical-Specifications-ECP-Tickets.md exists for this ticket, use that section as the canonical spec.
3. **Create feature spec:** Add `specs/features/{TICKET}-spec.md` (e.g. `ECP-4607-spec.md`) with:
   - Ticket key and summary
   - Scope (which apps/libs: Shell, MessageHub, UI.Components, etc.)
   - BFF / UI / UI.Components / Configs bullets from the ticket or Technical-Specifications
   - Clarification questions and risks (copy or summarize from ticket)
   - Optional: EARS-style requirements ("When X, the system shall Y") if you want testable, unambiguous requirements
4. **Task breakdown (optional):** For larger features, add `specs/tasks/{TICKET}-1-*.md`, `-2-*.md`, … with atomic steps (e.g. "1. Add RCS product to config. 2. Extend BFF catalogue endpoint. 3. Add RCS card to Shop UI."). Implement in order.
5. **Implement:** Follow [SDD-driven flow](../docs/sdd-driven-flow.md); use Figma/Storybook when UI is in scope; sync back to Jira (comments, sub-tasks, transitions).

## EARS (Optional Requirement Syntax)

For machine- and human-readable requirements, use:

- **When** [trigger], **the system shall** [response].

Example:

- When the user clicks the theme toggle, the system shall update the CSS root variables to the dark theme values.
- When the theme is changed, the system shall persist the user's preference via the user preferences API.

This format supports generating test cases and reduces ambiguity.
