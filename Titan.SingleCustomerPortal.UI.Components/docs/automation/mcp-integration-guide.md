# MCP Integration Guide

Guide for automated Figma-to-code workflows using Figma MCP, Storybook MCP, and Jira MCP.

**Before writing UI code or creating new components, follow the hard rules in:**
- [Figma rules](figma-rules.md) — Get design context first; use design tokens only; no hard-coded hex.
- [Storybook rules](storybook-rules.md) — List components first; reuse existing components before creating new ones.

## Overview

This document provides the reference data needed for automated tools to correctly implement UI components from Figma designs.

## Workflow Integration Points

### 1. Figma MCP → Design Extraction

When extracting from Figma, map the following:

#### Component Detection Rules

| Figma Node Type | Component Mapping |
|-----------------|-------------------|
| Button (filled) | `cc-basic-button` |
| Button (outline) | `cc-stroked-button` |
| Button (text) | `cc-flat-button` |
| Input Field | `cc-text-input` |
| Dropdown | `cc-dropdown` |
| Checkbox | `cc-checkbox` |
| Radio Group | `cc-radio-group` |
| Toggle | `cc-toggle` |
| Alert/Banner | `cc-alert` |
| Modal | `cc-modal-dialog` |
| Table | `cc-table` |
| Tabs | `cc-tab-group` |

#### Property Extraction

```json
{
  "figmaNode": {
    "name": "Button/Primary/Medium",
    "type": "COMPONENT"
  },
  "mapping": {
    "component": "BasicButtonComponent",
    "selector": "cc-basic-button",
    "props": {
      "color": "primary",
      "size": "md"
    }
  }
}
```

### 2. Storybook MCP → Component Discovery

#### Story File Pattern
```
projects/commify/scp-components/src/lib/basic-components/{component}/stories/*.stories.ts
```

#### Story Metadata Structure
```typescript
{
  title: 'Example/{Category}/{Component}/{Variant}',
  component: ComponentClass,
  args: {
    // Default props
  },
  argTypes: {
    // Prop controls
  }
}
```

#### Query Available Components
Look for files matching: `**/*.stories.ts`

Each story exports:
- Default export with metadata
- Named exports for variants (Esendex, TextAnywhere)

### 3. Jira MCP → Task Tracking

#### Component Implementation Checklist

For each Figma component to implement:

```markdown
## Implementation Checklist

- [ ] Identify component from catalog
- [ ] Extract design tokens (colors, spacing, typography)
- [ ] Map Figma properties to component inputs
- [ ] Handle all states (default, hover, active, disabled)
- [ ] Implement responsive behavior
- [ ] Add form validation if applicable
- [ ] Test with both themes (Esendex, TextAnywhere)
- [ ] Verify accessibility
```

---

## Component Resolution Algorithm

### Step 1: Identify Figma Element Type

```
IF element has "Button" in name OR type is BUTTON:
  → Map to button components
IF element has "Input" OR "Field" in name:
  → Map to input components
IF element has "Dropdown" OR "Select":
  → Map to dropdown components
...
```

### Step 2: Determine Size

```
Height 32px → size="sm"
Height 48px → size="md"
Height 56px → size="lg"
```

### Step 3: Determine Color

```
Teal (#1bb0b0) → color="primary"
Purple (#42145f) → color="accent"
Red (#b80001) → color="warn"
```

### Step 4: Determine State

```
Opacity < 1 OR greyed → isDisabled="true"
Has loading indicator → isProcessing="true"
Has active indicator → isActive="true"
```

---

## Design Token Resolution

### Color Resolution

```typescript
const colorMap = {
  '#086565': '--primary-color-100',
  '#108c8c': '--primary-color-200',
  '#1bb0b0': '--primary-color-300',  // Main primary
  '#41c4c4': '--primary-color-400',
  '#66d4d4': '--primary-color-500',
  '#ace6e6': '--primary-color-600',
  '#e6fafa': '--primary-color-700',

  '#220732': '--secondary-color-100',
  '#320d49': '--secondary-color-200',
  '#42145f': '--secondary-color-300',  // Main secondary
  // ...

  '#0053b8': '$info',
  '#008055': '$success',
  '#f9c439': '$warning',
  '#b80001': '$danger',
};
```

### Spacing Resolution

```typescript
const spacingMap = {
  0: 0,
  4: 1,
  8: 2,
  16: 3,
  24: 4,
  32: 5,
  40: 6,
  48: 7,
  64: 8,
  80: 9,
  96: 10,
  128: 11,
};

// Usage: map-get($spacers, spacingMap[pixelValue])
```

### Typography Resolution

```typescript
const typographyMap = {
  '112px': 'headline-1',
  '56px': 'headline-2',
  '45px': 'headline-3',
  '34px': 'headline-4',
  '24px': 'headline-5',
  '20px': 'headline-6',
  '18px': 'subtitle-1',
  '16px-600': 'subtitle-2',
  '16px': 'body-1',
  '16px-bold': 'body-2',
  '14px': 'body-small',
  '12px': 'caption',
};
```

---

## Code Generation Templates

### Button Generation

```typescript
// Input: Figma button with primary color, medium size, "Submit" text
// Output:
`<cc-basic-button
  color="primary"
  size="md"
  (clickButton)="onSubmit()">
  Submit
</cc-basic-button>`
```

### Input Generation

```typescript
// Input: Figma text field with "Email" label, placeholder
// Output:
`<cc-email-input
  labelText="Email"
  placeholder="Enter your email"
  size="md"
  [inputFormControl]="form.get('email')">
</cc-email-input>`
```

### Form Group Generation

```typescript
// Input: Figma form with multiple fields
// Output:
`<form [formGroup]="form">
  <div class="d-flex flex-column gap-4">
    <cc-text-input
      labelText="Name"
      [inputFormControl]="form.get('name')">
    </cc-text-input>

    <cc-email-input
      labelText="Email"
      [inputFormControl]="form.get('email')">
    </cc-email-input>

    <cc-basic-button
      color="primary"
      type="submit"
      [isDisabled]="form.invalid">
      Submit
    </cc-basic-button>
  </div>
</form>`
```

---

## Validation Rules

### Required Component Props

| Component | Required Props |
|-----------|----------------|
| `cc-text-input` | `labelText`, `inputFormControl` |
| `cc-dropdown` | `items`, `labelText`, `dropdownFormControl` |
| `cc-checkbox` | `checkboxFormControl` |
| `cc-radio-group` | `items`, `radioFormControl` |
| `cc-date-picker` | `labelText`, `dateFormControl` |
| `cc-table` | `dataSource`, `columns` |

### Valid Prop Values

```typescript
const validSizes = ['sm', 'md', 'lg'];
const validColors = ['primary', 'accent', 'warn'];
const validAlertVariants = ['generic', 'warn', 'info', 'success', 'error'];
const validButtonTypes = ['submit', 'button', 'reset'];
```

---

## Error Handling

### Unknown Component

If Figma element doesn't match any component:
1. Log warning with element details
2. Generate placeholder comment
3. Flag for manual review in Jira

### Missing Props

If required prop cannot be extracted:
1. Use default value if available
2. Add TODO comment
3. Create sub-task in Jira

### Theme Mismatch

If colors don't match design system:
1. Find closest matching token
2. Add comment with original value
3. Flag for design review

---

## Integration Endpoints

### Storybook URLs

- **Local:** `http://localhost:6006`
- **Docs:** `http://localhost:6006/?path=/docs`
- **Component:** `http://localhost:6006/?path=/story/example-{category}-{component}`

### API Patterns

```typescript
// Get component stories
GET /api/stories/{componentName}

// Get component args
GET /api/args/{componentName}

// Get design tokens
GET /assets/variables.scss
```

---

## Best Practices

### 1. Always Check Storybook First
Before generating code, verify component exists in Storybook with matching variant.

### 2. Use Design Tokens
Never hardcode colors, spacing, or typography. Always use design tokens.

### 3. Preserve Accessibility
Ensure generated code includes proper labels, ARIA attributes, and keyboard support.

### 4. Test Both Themes
Generated components must work with both Esendex and TextAnywhere themes.

### 5. Form Integration
For any form element, always generate with FormControl binding.

### 6. Responsive Considerations
Use flexbox utilities and responsive spacing classes.
