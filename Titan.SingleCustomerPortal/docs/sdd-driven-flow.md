# SDD-Driven Implementation Flow

Orchestration for an AI-driven implementation flow: **Jira ticket (and SDD) as entry point** → plan → gather design (Figma/Storybook) → implement → sync back to Jira.

## Prerequisites

- **Specs available:** Technical Specifications (e.g. `docs/Technical-Specifications-ECP-Tickets.md`) in workspace, or Jira ticket description used as spec. See [README-specs.md](README-specs.md).
- **MCP:** Jira (Atlassian) MCP configured. For UI work: Figma MCP and Storybook (or Storybook MCP) when available.
- **Rules and practices:** [Frontend practices](coding-practices/frontend-practices.md), [Backend practices](coding-practices/backend-practices.md), [.claude/rules/](../.claude/rules/).

## Entry Point: Jira + SDD

- **Source:** Jira ticket (e.g. ECP-4607) and, when present, the matching section in Technical-Specifications-ECP-Tickets.md.
- **Spec shape:** Scope (Apps/Libs), BFF changes, UI changes, UI.Components, UI.Common/BFF.Common, Configs, Clarification questions, Risks.

## Orchestration Steps

| Step | Action | Tools / docs |
|------|--------|--------------|
| 1 | **Resolve Jira context** | Jira MCP: get `cloudId`, then `getJiraIssue(cloudId, issueKey)`. Read summary, description, acceptance criteria, links. |
| 2 | **Load or derive SDD** | If Technical-Specifications is in workspace, find the section for this ticket. Else use Jira description + comments as spec. |
| 3 | **Determine scope** | From SDD "Scope (Apps / Libs)" table: which of Shell, MessageHub, Contacts, Inbox, TemplateManager, Reports, UI.Components, UI.Common, BFF.Common, Configs are in scope. |
| 4 | **Optional: create feature spec** | Create `specs/features/{TICKET}-spec.md` with plan; optionally `specs/tasks/` breakdown. See [specs/README.md](../specs/README.md). |
| 5 | **BFF work** | If BFF in scope: follow [Backend practices](coding-practices/backend-practices.md) and SDD "BFF changes". No Figma/Storybook. |
| 6 | **UI / Figma work** | If UI or UI.Components in scope and ticket has Figma link: use Figma MCP to extract design; map via [Figma mapping](../Titan.SingleCustomerPortal.UI.Components/docs/component-catalog/figma-mapping.md) and [MCP Integration Guide](../Titan.SingleCustomerPortal.UI.Components/docs/automation/mcp-integration-guide.md). **Before writing UI code:** run get design context (Figma); **before new component:** run list components (Storybook). Use design tokens only. |
| 7 | **Implement** | Apply [Frontend practices](coding-practices/frontend-practices.md) or [Backend practices](coding-practices/backend-practices.md). Use [.claude/rules/](../.claude/rules/) as hard laws. |
| 8 | **Jira follow-up** | Per [Jira MCP instructions](automation/jira-mcp-instructions.md): add comment (progress/blockers), create sub-tasks if needed, transition when appropriate. |

## When to Use Figma vs Storybook vs Jira

- **Figma MCP:** When the ticket or SDD references a Figma link or "implement from design." Use for design extraction and mapping to components; never hard-code hex — use design tokens.
- **Storybook:** When implementing or reusing UI.Components. Check component inventory first; do not create a new component if one exists in Storybook that fits.
- **Jira MCP:** At start (load issue), during work (comments, sub-tasks), at end (transition, link to branch/PR if desired).

## References

- [README-specs](README-specs.md) — Where Technical Specifications live and how to use them from worktrees.
- [Steering](../specs/steering.md) — Mission and non-negotiables.
- [MCP Integration Guide](Titan.SingleCustomerPortal.UI.Components/docs/automation/mcp-integration-guide.md) (UI.Components repo).
- [Safety](automation/safety.md) — Hooks and human-in-the-loop for destructive actions.
