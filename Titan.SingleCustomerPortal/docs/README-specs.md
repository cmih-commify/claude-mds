# Technical Specifications (SDD) — Where to Find Them

Technical Specifications for ECP tickets live in the **main repository**, not necessarily in this worktree.

- **Canonical path (main repo):**  
  `Titan.SingleCustomerPortal/docs/Technical-Specifications-ECP-Tickets.md`

- **For AI-driven SDD flow:**
  1. **Preferred:** Add the main repo `Titan.SingleCustomerPortal` to your workspace so this file is readable.
  2. **Alternative:** Copy `Technical-Specifications-ECP-Tickets.md` from the main repo into this repo's `docs/` so it is available when only the worktree is open.

- **Template:** Each ticket section includes Scope (Apps/Libs), BFF changes, UI changes, UI.Components, UI.Common/BFF.Common, Configs, Clarification questions, Risks. See [SDD-driven flow](sdd-driven-flow.md) for orchestration.

- **Jira tickets:** Many tickets (e.g. ECP-4607) contain the same structure and a Figma link in the description. When Technical-Specifications is not in workspace, use the Jira issue body as the spec source.
