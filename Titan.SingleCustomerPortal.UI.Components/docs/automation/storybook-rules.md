# Storybook Rules (Component Inventory)

**Hard rules for creating or reusing UI components.** Follow these so the agent does not duplicate or invent components that already exist.

## Before Creating Any New Component

1. **Run the Storybook MCP "list all components" (or equivalent) command** — or inspect the codebase for `**/*.stories.ts` — to get the current inventory of components.
2. **Check whether a component that fits the design already exists.** Match by purpose and API (e.g. button, input, dropdown, toggle). Use [component-reference.md](../component-catalog/component-reference.md) and the Figma → component mapping in [figma-mapping.md](../component-catalog/figma-mapping.md).
3. **If a suitable component exists:** Import and use it with the correct selector and props (e.g. `cc-basic-button`, `cc-text-input`). Do not build a new button or input from scratch.
4. **If no suitable component exists:** Then create a new component and add a Storybook story. Follow [coding-practices.md](../coding-practices.md) and the MCP Integration Guide for story metadata (title, args, argTypes, variants for Esendex/TextAnywhere).

## Story File Pattern

- Stories live under: `projects/commify/scp-components/src/lib/basic-components/{component}/stories/*.stories.ts`.
- Each story file exports: default export (metadata: title, component, args, argTypes) and named exports for variants.

## Verification (When Available)

- If the tooling supports it: after implementing a component, render it in Storybook and compare (e.g. screenshot or visual diff) to the Figma design to catch mismatches. Use design tokens only; fix any hard-coded values.
