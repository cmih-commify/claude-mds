# UI.Components Library Architecture

Angular 20 Storybook component library implementing the Single Customer Portal Design System.

## Overview

**Package:** `@commify/titan-scp-components`
**Framework:** Angular 20.3.9
**Storybook:** 10.0.3
**Component Prefix:** `cc-`

## Project Structure

```
app/projects/commify/scp-components/
├── src/
│   ├── lib/
│   │   ├── basic-components/        # 40+ UI components
│   │   ├── constants/               # Application constants
│   │   ├── directives/              # Angular directives
│   │   ├── enums/                   # Type enums
│   │   ├── models/                  # Data models/interfaces
│   │   ├── utilities/               # Helper functions
│   │   ├── validators/              # Form validators
│   │   ├── material.module.ts       # Material imports
│   │   ├── matIconRegistry.module.ts
│   │   ├── shared.module.ts
│   │   └── register-icons.service.ts # 100+ icons
│   └── public-api.ts                # Library exports
├── assets/
│   ├── components-themes/           # 27 component theme files
│   ├── themes-palettes/             # Brand themes
│   ├── _variables.scss              # Design tokens
│   ├── _typography.scss             # Typography system
│   ├── _spacing.scss                # Spacing utilities
│   ├── _mixins.scss                 # SCSS mixins
│   └── _shadows.scss                # Shadow system
└── .storybook/
    ├── main.js                      # Storybook config
    └── preview.js                   # Story setup
```

## Component Categories

### Form Controls
- Buttons (Basic, Flat, Stroked, Copy)
- Inputs (Text, Password, Email, Phone, Number, Search, URL, Autocomplete)
- Selection (Checkbox, Radio, Toggle, Dropdown, MultiSelect)
- Date/Time (DatePicker, TimePicker)
- Text (TextArea, Chips)

### Feedback
- Alerts (Alert, Toast, Notification)
- Dialogs (Modal, Dialog)
- Spinner

### Layout
- Accordion
- Tabs (Static, Routed)
- Stepper

### Data Display
- Table
- Pagination
- Badges
- Charts

### File Handling
- Upload (with preview)

### Filters
- FilterPanel
- FilterField
- FilterControls

## Storybook Configuration

### Story Structure
```typescript
export default {
  title: 'Example/Category/Component',
  component: ComponentClass,
  decorators: [
    applicationConfig({ providers: [provideAnimations()] }),
    moduleMetadata({ imports: [RequiredModules] }),
    componentWrapperDecorator(ThemeProviderComponent),
  ],
  argTypes: {
    size: { options: ['sm', 'md', 'lg'], control: { type: 'radio' } },
    color: { options: ['primary', 'accent', 'warn'], control: { type: 'radio' } },
  },
} as Meta;
```

### Theme Decorators
```typescript
// stories.decorators.ts
export const ESENDEX = (story) => {
  document.body.classList.remove('text-anywhere');
  document.body.classList.add('esendex');
  return story();
};

export const TEXTANYWHERE = (story) => {
  document.body.classList.remove('esendex');
  document.body.classList.add('text-anywhere');
  return story();
};
```

### Story Files
- 87 story files total
- Pattern: `component-name.stories.ts`
- Multiple files per component for variants

## Component API Patterns

### Standard Input Pattern
```typescript
@Input() size: 'sm' | 'md' | 'lg' = 'md';
@Input() color: 'primary' | 'accent' | 'warn' = 'primary';
@Input() isDisabled: boolean = false;
@Input() isActive: boolean = false;
@Input() cssClass: string = '';
```

### Form Control Integration
```typescript
@Input() inputFormControl: AbstractControl;
@Input() labelText: string;
@Input() placeholder: string = '';
@Input() hintText: string = null;

@Output() isBlured: EventEmitter<boolean>;
```

### Event Pattern
```typescript
@Output() clickButton: EventEmitter<MouseEvent> = new EventEmitter();
@Output() valueChanged: EventEmitter<T> = new EventEmitter();
```

## Styling Architecture

### SCSS Imports
```scss
@use "@angular/material" as mat;
@import "~@commify/titan-scp-components/assets/variables";
@import "~@commify/titan-scp-components/assets/typography";
@import "~@commify/titan-scp-components/assets/spacing";
@import "~@commify/titan-scp-components/assets/mixins";
```

### Theme Mixin Pattern
```scss
@mixin component-name($theme) {
  $primary: map-get($theme, primary);
  $accent: map-get($theme, accent);

  .cc-component {
    color: mat.m2-get-color-from-palette($primary, 500);

    &:hover {
      background: mat.m2-get-color-from-palette($primary, 100);
    }
  }
}
```

### Component Styling
```scss
.cc-component-name {
  position: relative;
  transition: all 0.15s ease-in;
  border-radius: $border-radius-1;
  padding: map-get($spacers, 3);
}
```

## Validators

Available form validators:
- `NoEmptyWhitespaceValidator`
- `EmailValidator`
- `MatchWithValidator`
- `MinValidator` / `MaxValidator`
- `MinLengthValidator` / `MaxLengthValidator`
- `SameOrBeforeDateValidator` / `SameOrAfterDateValidator`
- `RequiredValidator`
- `RegExpValidator`

## Icon System

### Registration
Icons registered via `RegisterIconsService` (100+ icons)

### Usage
```html
<mat-icon svgIcon="icon-name"></mat-icon>
<mat-icon>material_icon_name</mat-icon>
```

### Common Icons
- `icon-basic-x` (close)
- `icon-tick` (check)
- `icon-expand-more`
- `icon-notifications-alert`
- `icon-action-make-visible` / `icon-action-make-hidden`

## Build & Development

### Scripts
```bash
npm run storybook          # Start Storybook (port 6006)
npm run build-storybook    # Build static Storybook
npm run build              # Build library
```

### Dependencies
- Angular 20.3.9
- Angular Material 20.2.11
- Angular CDK 20.2.11
- Storybook 10.0.3
- TypeScript 5.9.0

## Documentation Files

- [Design Tokens](../design-system/design-tokens.md) - Colors, typography, spacing
- [Component Reference](../component-catalog/component-reference.md) - All components with APIs
- [Figma Mapping](../component-catalog/figma-mapping.md) - Figma to code reference
