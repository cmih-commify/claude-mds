# Step-by-Step: Using the SDD Flow in Claude

This guide walks you through using the full setup (CLAUDE.md, rules, specs, MCP) so that **starting from a Jira ticket**, Claude creates code changes in the **correct repos** and follows design and practices.

---

## Prerequisites (Before You Start)

1. **Workspace:** Open a workspace that includes the repos you need. At minimum:
   - **Titan.SingleCustomerPortal** (Shell) — so Claude can read `CLAUDE.md`, `.claude/rules/`, `specs/`, and `docs/`.
   - The **app repo(s)** in scope for the ticket (e.g. **Titan.SingleCustomerPortal.MessageHub** for MessageHub work).
   - **Titan.SingleCustomerPortal.UI.Components** when the ticket touches shared components or Storybook.
   - Optionally: **Titan.SingleCustomerPortal.UI.Common**, **Titan.SingleCustomerPortal.BFF.Common**, **Titan.SingleCustomerPortal.Configs** if the ticket scope includes them.

2. **MCP:** Jira (Atlassian) MCP is connected. For UI work with Figma designs, Figma MCP and (if available) Storybook MCP should be connected.

3. **Technical Specifications (optional but helpful):** If your ticket is in `docs/Technical-Specifications-ECP-Tickets.md` (main Shell repo), either have the main repo in the workspace or a copy of that file under Shell `docs/` so Claude can read the canonical spec.

---

## Step 1: Give Claude the Ticket and the Goal

**You say (example):**

> Implement the Jira ticket **ECP-4607** ([link](https://esendex.atlassian.net/browse/ECP-4607)). Use our SDD flow: load the ticket, determine scope, then implement in the right repos. Do not merge or push; stop after creating the changes and updating Jira with a summary comment.

**Or shorter:**

> Run the SDD-driven flow for **ECP-4607**. Implement in the correct repos and add a Jira comment when done.

This tells Claude to use the flow and which ticket to start from.

---

## Step 2: Claude Loads Context (Claude Does This)

Claude should:

1. **Read root context:** Open **Titan.SingleCustomerPortal/CLAUDE.md** (What/Why/How, rules links, docs links).
2. **Load Jira ticket:** Call Jira MCP:
   - `getAccessibleAtlassianResources` → get `cloudId`.
   - `getJiraIssue(cloudId, "ECP-4607")` → get summary, description, acceptance criteria, links.
3. **Load or find SDD:** Look for a section for ECP-4607 in `docs/Technical-Specifications-ECP-Tickets.md`. If not found, use the Jira description as the spec (tickets like ECP-4607 already contain Scope, BFF, UI, Configs, etc.).
4. **Read steering:** Open **specs/steering.md** to respect mission and non-negotiables.
5. **Read relevant rules:** Open **.claude/rules/architecture.md**, **.claude/rules/api-conventions.md**, **.claude/rules/testing.md** (and **docs/automation/figma-rules.md** and **docs/automation/storybook-rules.md** if UI/Storybook is in scope).
6. **Read practices:** Open **docs/coding-practices/backend-practices.md** and **docs/coding-practices/frontend-practices.md** for the areas in scope.

You can **explicitly ask** Claude to do this if it doesn’t do it on its own:

> Before implementing, please: (1) Load Jira ECP-4607 via MCP, (2) Read CLAUDE.md and specs/steering.md, (3) Read .claude/rules/ and the coding practices for the repos in scope.

---

## Step 3: Determine Scope and Repos

From the ticket (or Technical-Specifications), Claude identifies the **Scope** table, e.g.:

| Shell | MessageHub | Contacts | Inbox | TemplateManager | Reports | UI.Components | UI.Common | BFF.Common | Configs |
|-------|------------|----------|-------|-----------------|---------|---------------|-----------|------------|---------|
| **Yes** | N/A        | N/A      | N/A   | N/A             | N/A     | Maybe         | N/A       | Maybe      | Maybe   |

**Repos to touch for ECP-4607:**

- **Titan.SingleCustomerPortal** (Shell) — BFF + UI (Shop, RCS card, contact modal).
- **Titan.SingleCustomerPortal.Configs** — if Configs says “Yes” or “Maybe” and the spec says “add RCS product entry.”
- **Titan.SingleCustomerPortal.UI.Components** — only if a new shared component is needed (here it’s N/A or Maybe).
- **Titan.SingleCustomerPortal.BFF.Common** — only if shared DTOs or helpers are needed.

Claude should **list the repos and the planned changes** (e.g. “Shell BFF: add RCS to catalogue; Shell UI: add RCS card + contact modal; Configs: add RCS product with selfServe: false”) so you can confirm before it edits.

You can ask:

> From the ticket scope, list which repos you will change and what you will do in each. Confirm before making edits.

---

## Step 4: Optional — Create a Feature Spec and Task Breakdown

For larger or ambiguous tickets, Claude can:

1. Create **specs/features/ECP-4607-spec.md** with:
   - Ticket key and summary
   - Scope table
   - BFF / UI / Configs bullets from the ticket
   - Clarification questions and risks
2. Optionally create **specs/tasks/ECP-4607-1-config.md**, **ECP-4607-2-bff.md**, **ECP-4607-3-ui.md** with atomic steps.

Then implement **in that order** (e.g. config → BFF → UI). For small tickets you can skip this and go straight to implementation.

You can say:

> Create specs/features/ECP-4607-spec.md and a short task breakdown in specs/tasks/, then implement in that order.

---

## Step 5: Design Context (Only When UI Is in Scope)

If the ticket has a **Figma link** (e.g. in “UX/UI Specifications”):

1. Claude should follow **docs/automation/figma-rules.md**: run the Figma MCP “get design context” (or equivalent) for that link.
2. Map design to components using **UI.Components** docs (figma-mapping.md, design-tokens.md). Use **design tokens only**; no hard-coded hex.
3. Follow **docs/automation/storybook-rules.md**: before creating a new component, “list components” (or search `*.stories.ts`) and **reuse** an existing component if one fits (e.g. product card, button, modal).

You can say:

> The ticket has a Figma link. Before writing UI, get design context from Figma and check Storybook for existing components. Use design tokens only.

---

## Step 6: Implement in the Right Repos

Claude should create or edit files **only in the repos that are in scope**, and follow the rules and practices:

- **Shell BFF (Titan.SingleCustomerPortal/bff/):** Controllers, services, Refit clients, DTOs. Follow **.claude/rules/api-conventions.md** and **backend-practices.md**. E.g. add RCS to product catalogue endpoint, “contact only” flag.
- **Shell UI (Titan.SingleCustomerPortal/ui/scp-app/):** Components, routes, services. Follow **frontend-practices.md** (scp- prefix, OnPush, typed forms, `@if`/`@for`), **.claude/rules/architecture.md** (no cross-remote imports). E.g. add RCS product card, “Contact us to subscribe” button, reuse existing contact modal.
- **Configs (Titan.SingleCustomerPortal.Configs):** If in scope, add or update config (e.g. RCS product with `selfServe: false`) in the correct env/region folder.
- **UI.Components:** Only if the spec says to add or change a shared component; then add component + story and follow **UI.Components** coding practices and **storybook-rules.md**.

Claude should **not** edit MessageHub, Inbox, Contacts, etc. if they are N/A in the scope table.

You can say:

> Implement only in the repos we agreed in scope. For each file you create or change, name the repo and the path.

---

## Step 7: Tests and Lint

- **Backend:** Add or update unit tests (xUnit, Moq, FluentAssertions, AAA). Run `dotnet test` in the BFF project.
- **Frontend:** Add or update spec for new components (“should create” at minimum). Run `npm test` and `npm run lint` in the app’s `ui/scp-app`.

You can say:

> After implementing, run the tests and linter for the repos you changed and fix any failures.

---

## Step 8: Jira Follow-Up

Claude should use Jira MCP to:

1. **Add a comment** to ECP-4607, e.g.:
   - “Implementation complete for Shell BFF and UI: RCS product card, contact-only flow, config entry. Changes in: [list of repos and paths]. Ready for review. No merge/push performed.”
2. Optionally **create sub-tasks** if the ticket was split (e.g. “BFF – RCS in catalogue”, “UI – RCS card and modal”).
3. Optionally **transition** the ticket (e.g. to “In Progress” or “Done”) if your workflow allows it.

You can say:

> Add a Jira comment to ECP-4607 summarizing what was implemented and in which repos. Do not transition the ticket without my approval.

---

## Step 9: Safety and What Claude Should Not Do

- **Do not** run `git push`, `git merge`, or `git push --force` unless you explicitly ask.
- **Do not** run destructive commands (e.g. drop table, delete folders) without asking for confirmation (see **docs/automation/safety.md**).
- **Do not** edit repos that are not in the ticket’s scope.

You can say:

> Do not push or merge. If you need to run any destructive or irreversible command, ask me first.

---

## Quick Reference: One Prompt to Kick Off the Flow

You can paste this and replace the ticket key:

```
Implement Jira ticket ECP-4607 using our SDD flow.

1. Load the ticket via Jira MCP and read CLAUDE.md, specs/steering.md, and .claude/rules/.
2. Determine scope and list which repos you will change and what you’ll do in each. Wait for my confirmation.
3. If the ticket has a Figma link, get design context and check Storybook before writing UI; use design tokens only.
4. Implement only in those repos, following backend and frontend practices.
5. Run tests and lint for the changed repos and fix failures.
6. Add a Jira comment summarizing the changes and repos. Do not push or merge.
```

---

## If Something Goes Wrong

- **Claude doesn’t load Jira:** Ensure Atlassian MCP is connected and you’ve granted access. Ask Claude to call `getAccessibleAtlassianResources` then `getJiraIssue(cloudId, "ECP-4607")`.
- **Claude edits the wrong repo:** Reiterate the scope table and say “Only edit [list repos]. Do not edit [other repos].”
- **Claude ignores design tokens or creates a duplicate component:** Point it to **docs/automation/figma-rules.md** and **docs/automation/storybook-rules.md** and ask it to follow “before UI code” and “before new component” steps.
- **Technical Specifications not found:** Either add the main Shell repo to the workspace or copy `Technical-Specifications-ECP-Tickets.md` into Shell `docs/`. The Jira description alone is enough for tickets that already contain the full spec (like ECP-4607).
