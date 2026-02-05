# UI.Components

Angular 20 Storybook component library implementing the Single Customer Portal Design System.

## Documentation

### Architecture
- [Library Architecture](docs/architecture/library-architecture.md) - Project structure and patterns
- [Coding Practices](docs/coding-practices.md) - Component creation guidelines

### Design System
- [Design Tokens](docs/design-system/design-tokens.md) - Colors, typography, spacing, shadows

### Component Catalog
- [Component Reference](docs/component-catalog/component-reference.md) - All components with APIs
- [Figma Mapping](docs/component-catalog/figma-mapping.md) - Figma to code reference

### Automation
- [MCP Integration Guide](docs/automation/mcp-integration-guide.md) - Automated Figma-to-code workflows

## Quick Start

### Installation
```bash
npm install @commify/titan-scp-components
```

### Import Module
```typescript
import { SharedModule } from '@commify/titan-scp-components';

@NgModule({
  imports: [SharedModule]
})
export class AppModule { }
```

### Use Components
```html
<cc-basic-button color="primary" size="md" (clickButton)="onClick()">
  Click Me
</cc-basic-button>

<cc-text-input
  labelText="Username"
  placeholder="Enter username"
  [inputFormControl]="form.get('username')">
</cc-text-input>
```

## Component Overview

| Category | Components |
|----------|------------|
| **Buttons** | BasicButton, FlatButton, StrokedButton, CopyButton |
| **Inputs** | Text, Password, Email, Phone, Number, Search, URL, Autocomplete |
| **Selection** | Checkbox, RadioGroup, Toggle, Dropdown, MultiSelect |
| **Date/Time** | DatePicker, TimePicker |
| **Feedback** | Alert, AlertToast, Spinner, Dialog, Modal |
| **Layout** | Accordion, TabGroup, Stepper |
| **Data** | Table, Pagination, Badge, Chart |
| **Upload** | Upload, UploadPreview |
| **Filters** | FilterPanel, FilterField |

## Design Tokens

### Sizes
- `sm` = 32px height
- `md` = 48px height (default)
- `lg` = 56px height

### Colors
- `primary` = Teal (#1bb0b0)
- `accent` = Purple (#42145f)
- `warn` = Red (#b80001)
- Semantic: `info`, `success`, `warning`, `danger`

### Spacing Scale
0=0, 1=4px, 2=8px, 3=16px, 4=24px, 5=32px, 6=40px, 7=48px, 8=64px

## Development

### Run Storybook
```bash
npm run storybook
# Opens at http://localhost:6006
```

### Build Library
```bash
npm run build
```

### Build Storybook
```bash
npm run build-storybook
```

## Figma Integration

For automated Figma-to-code workflows, see:
- [Figma Mapping](docs/component-catalog/figma-mapping.md)
- [MCP Integration Guide](docs/automation/mcp-integration-guide.md)

### Quick Mapping

| Figma | Component | Key Props |
|-------|-----------|-----------|
| Primary Button | `cc-basic-button` | `color="primary"` |
| Secondary Button | `cc-stroked-button` | `color="primary"` |
| Text Field | `cc-text-input` | `labelText`, `size` |
| Dropdown | `cc-dropdown` | `items`, `labelText` |
| Checkbox | `cc-checkbox` | `labelText` |
| Toggle | `cc-toggle` | `labels` |
| Alert | `cc-alert` | `variant` |
