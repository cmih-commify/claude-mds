# Figma Rules (Design Bridge)

**Hard rules for any UI work that has a Figma design.** Follow these before writing front-end code for a UI ticket.

## Before Writing Any Front-End Code for a UI Ticket

1. **Run the Figma MCP "get design context" (or equivalent) tool** for the frame or component set referenced in the ticket (e.g. link in Jira description). Do not guess layout, spacing, or colors from the ticket text alone.
2. **Extract variable definitions** (colors, typography, spacing) from Figma when the MCP provides them. Map Figma variable names to the project's design tokens (see [design-tokens.md](../design-system/design-tokens.md) and [figma-mapping.md](../component-catalog/figma-mapping.md)).
3. **Do not hard-code hex values (or raw pixel values for spacing/typography).** Reuse project design tokens (e.g. `var(--primary-color-300)`, `$danger`, or SCSS variables from the design system). If Figma shows a color, find the matching token in [figma-mapping.md](../component-catalog/figma-mapping.md) or [design-tokens.md](../design-system/design-tokens.md).

## Mapping Design to Components

- Use [figma-mapping.md](../component-catalog/figma-mapping.md) to map Figma elements to Angular components (e.g. Button → `cc-basic-button`, Input → `cc-text-input`).
- Use [mcp-integration-guide.md](mcp-integration-guide.md) for the component resolution algorithm (size, color, state) and code generation templates.
- If a Figma element does not match any component in the catalog, log a warning and add a TODO or flag for manual review (e.g. via Jira comment); do not invent a new component without checking Storybook first (see [storybook-rules.md](storybook-rules.md)).

## Triangular Governance

- **Figma** = source of truth for design (layout, tokens, states).
- **Storybook** = source of truth for component existence and API.
- **Code** = implementation that must align with both. Never implement a visual that contradicts the design system or a component that already exists in Storybook under a different name.
