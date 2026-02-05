# UI.Components Coding Practices (Storybook)

**Applies to:** Contributions to the `@commify/titan-scp-components` Angular Storybook library

This document defines the standards for creating and maintaining design system components. For general frontend practices, see the [Global Frontend Practices](../../Titan.SingleCustomerPortal/sharp-mccarthy/docs/coding-practices/frontend-practices.md).

---

## Component Creation

### Standard Component Template

```typescript
import {
  Component,
  Input,
  Output,
  EventEmitter,
  ChangeDetectionStrategy,
  ViewEncapsulation
} from '@angular/core';

@Component({
  selector: 'cc-component-name',  // ALWAYS use cc- prefix
  templateUrl: './component-name.component.html',
  styleUrls: ['./component-name.component.scss'],
  encapsulation: ViewEncapsulation.None,  // Required for theming
  changeDetection: ChangeDetectionStrategy.OnPush  // Required
})
export class ComponentNameComponent {
  @Input() size: 'sm' | 'md' | 'lg' = 'md';
  @Input() color: 'primary' | 'accent' | 'warn' = 'primary';
  @Input() disabled = false;

  @Output() actionTriggered = new EventEmitter<void>();

  onAction(): void {
    if (!this.disabled) {
      this.actionTriggered.emit();
    }
  }
}
```

### Key Component Rules

| Rule | Required Value | Purpose |
|------|----------------|---------|
| Selector prefix | `cc-` | Component library namespace |
| View encapsulation | `ViewEncapsulation.None` | Allows theming/design tokens |
| Change detection | `ChangeDetectionStrategy.OnPush` | Performance |
| Input defaults | Sensible defaults | Immediate usability |

### Selector Naming

```typescript
// CORRECT - cc- prefix, kebab-case
selector: 'cc-basic-button'
selector: 'cc-text-input'
selector: 'cc-date-picker'
selector: 'cc-alert-toast'

// INCORRECT - DO NOT USE
selector: 'scp-basic-button'   // Wrong prefix (scp- is for apps)
selector: 'basicButton'        // Not kebab-case
selector: 'cc-BasicButton'     // Not kebab-case
```

---

## Story Writing

### Standard Story Structure

```typescript
import { Meta, StoryObj, moduleMetadata } from '@storybook/angular';
import { CommonModule } from '@angular/common';
import { ComponentNameComponent } from './component-name.component';
import { ESENDEX, TEXTANYWHERE } from '../../../.storybook/decorators';

export default {
  title: 'Category/ComponentName',
  component: ComponentNameComponent,
  tags: ['autodocs'],
  decorators: [
    moduleMetadata({
      imports: [CommonModule]
    }),
    ESENDEX  // Default theme
  ],
  argTypes: {
    size: {
      control: 'select',
      options: ['sm', 'md', 'lg'],
      description: 'Component size',
      table: {
        defaultValue: { summary: 'md' }
      }
    },
    color: {
      control: 'select',
      options: ['primary', 'accent', 'warn'],
      description: 'Color theme'
    },
    disabled: {
      control: 'boolean',
      description: 'Disable state'
    }
  }
} as Meta<ComponentNameComponent>;

type Story = StoryObj<ComponentNameComponent>;

// Default story (required)
export const Default: Story = {
  args: {
    size: 'md',
    color: 'primary',
    disabled: false
  }
};

// Size variants
export const Small: Story = {
  args: { ...Default.args, size: 'sm' }
};

export const Large: Story = {
  args: { ...Default.args, size: 'lg' }
};

// Color variants
export const Accent: Story = {
  args: { ...Default.args, color: 'accent' }
};

export const Warn: Story = {
  args: { ...Default.args, color: 'warn' }
};

// State variants
export const Disabled: Story = {
  args: { ...Default.args, disabled: true }
};

// TextAnywhere theme variant
export const TextAnywhereTheme: Story = {
  decorators: [TEXTANYWHERE],
  args: { ...Default.args }
};
```

### Story Categories

Organize stories in these categories:

| Category | Components |
|----------|------------|
| `Actions/` | Buttons, links, clickable elements |
| `Inputs/` | Text inputs, selects, checkboxes |
| `Feedback/` | Alerts, toasts, dialogs, spinners |
| `Layout/` | Accordions, tabs, steppers |
| `Data Display/` | Tables, badges, charts |
| `Navigation/` | Tabs, breadcrumbs, pagination |

### Story Naming Convention

```typescript
// GOOD - Clear, descriptive names
export const Default: Story = { };
export const WithIcon: Story = { };
export const Loading: Story = { };
export const Disabled: Story = { };
export const Small: Story = { };
export const TextAnywhereTheme: Story = { };

// BAD - Unclear names
export const Story1: Story = { };
export const Test: Story = { };
```

---

## Theme Decorators

### Using ESENDEX (Default)

```typescript
import { ESENDEX } from '../../../.storybook/decorators';

export default {
  decorators: [ESENDEX]  // Applied to all stories in file
} as Meta;
```

### Using TEXTANYWHERE

```typescript
import { TEXTANYWHERE } from '../../../.storybook/decorators';

// For single story
export const TextAnywhereTheme: Story = {
  decorators: [TEXTANYWHERE],
  args: { /* ... */ }
};

// For all stories in file
export default {
  decorators: [TEXTANYWHERE]
} as Meta;
```

### Multi-Theme Story Pattern

Always include both theme variants for key components:

```typescript
// Default with Esendex theme (primary)
export const Default: Story = {
  args: { /* ... */ }
};

// Same component with TextAnywhere theme
export const TextAnywhereTheme: Story = {
  decorators: [TEXTANYWHERE],
  args: { /* same as Default */ }
};
```

---

## Design Token Usage

### Color Tokens

```scss
// In component SCSS
@use 'design-tokens' as tokens;

.cc-button {
  // Primary colors
  background-color: var(--primary-300);
  color: var(--primary-contrast);

  &:hover {
    background-color: var(--primary-400);
  }

  // Accent variant
  &--accent {
    background-color: var(--secondary-300);
  }

  // Semantic colors
  &--success {
    background-color: var(--success);
  }

  &--danger {
    background-color: var(--danger);
  }
}
```

### Spacing Tokens

```scss
.cc-card {
  // Use spacing scale: 0=0, 1=4px, 2=8px, 3=16px, 4=24px, 5=32px
  padding: var(--spacing-3);  // 16px
  margin-bottom: var(--spacing-4);  // 24px
  gap: var(--spacing-2);  // 8px
}
```

### Typography Tokens

```scss
.cc-heading {
  font-family: var(--font-family);
  font-size: var(--font-size-lg);
  font-weight: var(--font-weight-bold);
  line-height: var(--line-height-tight);
}

.cc-body {
  font-size: var(--font-size-md);
  line-height: var(--line-height-normal);
}
```

### Size Tokens

```scss
.cc-input {
  // Size variants: sm=32px, md=48px, lg=56px
  &--sm {
    height: var(--size-sm);
    font-size: var(--font-size-sm);
  }

  &--md {
    height: var(--size-md);
    font-size: var(--font-size-md);
  }

  &--lg {
    height: var(--size-lg);
    font-size: var(--font-size-lg);
  }
}
```

### Shadow Tokens

```scss
.cc-dropdown {
  &__menu {
    box-shadow: var(--shadow-md);
  }
}

.cc-modal {
  box-shadow: var(--shadow-lg);
}
```

---

## Component Styling

### BEM Naming Convention

```scss
// Block
.cc-button {
  // Element
  &__icon {
    margin-right: var(--spacing-2);
  }

  &__label {
    font-weight: var(--font-weight-medium);
  }

  // Modifier
  &--primary {
    background-color: var(--primary-300);
  }

  &--disabled {
    opacity: 0.5;
    cursor: not-allowed;
  }

  &--sm {
    height: var(--size-sm);
  }
}
```

### CSS Custom Properties for Theming

```scss
.cc-button {
  // Use CSS variables for theming support
  background-color: var(--button-bg, var(--primary-300));
  color: var(--button-text, var(--primary-contrast));
  border-radius: var(--button-radius, var(--border-radius-md));

  &:hover {
    background-color: var(--button-bg-hover, var(--primary-400));
  }
}
```

### Host Binding for Size

```typescript
@Component({
  selector: 'cc-button',
  host: {
    '[class.cc-button--sm]': 'size === "sm"',
    '[class.cc-button--md]': 'size === "md"',
    '[class.cc-button--lg]': 'size === "lg"',
    '[class.cc-button--disabled]': 'disabled'
  }
})
export class ButtonComponent {
  @Input() size: 'sm' | 'md' | 'lg' = 'md';
  @Input() disabled = false;
}
```

---

## Module and Export Pattern

### Component Module

```typescript
import { NgModule } from '@angular/core';
import { CommonModule } from '@angular/common';
import { BasicButtonComponent } from './basic-button.component';

@NgModule({
  declarations: [BasicButtonComponent],
  imports: [CommonModule],
  exports: [BasicButtonComponent]
})
export class BasicButtonModule { }
```

### Public API Export

In `public-api.ts`:

```typescript
// Export module
export * from './lib/basic-button/basic-button.module';

// Export component (for standalone usage)
export * from './lib/basic-button/basic-button.component';
```

### SharedModule (Convenience)

```typescript
@NgModule({
  imports: [
    CommonModule,
    BasicButtonModule,
    FlatButtonModule,
    StrokedButtonModule,
    TextInputModule,
    DropdownModule,
    // ... all component modules
  ],
  exports: [
    BasicButtonModule,
    FlatButtonModule,
    StrokedButtonModule,
    TextInputModule,
    DropdownModule,
    // ... all component modules
  ]
})
export class SharedModule { }
```

---

## Figma-to-Code Workflow

### Mapping Figma to Components

When implementing from Figma designs:

1. **Identify the base component** in Figma
2. **Map to existing component** using [Figma Mapping](./component-catalog/figma-mapping.md)
3. **Extract props** from Figma variant properties
4. **Apply design tokens** instead of hardcoded values

### Common Figma Mappings

| Figma Component | Angular Component | Key Props |
|-----------------|-------------------|-----------|
| Button / Primary | `cc-basic-button` | `color="primary"` |
| Button / Secondary | `cc-stroked-button` | `color="primary"` |
| Button / Tertiary | `cc-flat-button` | `color="primary"` |
| Input / Text | `cc-text-input` | `labelText`, `size` |
| Input / Password | `cc-password-input` | `labelText` |
| Select / Dropdown | `cc-dropdown` | `items`, `labelText` |
| Checkbox | `cc-checkbox` | `labelText` |
| Toggle | `cc-toggle` | `labels` |
| Alert / Info | `cc-alert` | `variant="info"` |
| Alert / Success | `cc-alert` | `variant="success"` |
| Alert / Warning | `cc-alert` | `variant="warning"` |
| Alert / Error | `cc-alert` | `variant="danger"` |

### Figma Auto-Layout to CSS

| Figma Property | CSS Property |
|----------------|--------------|
| Auto-layout horizontal | `display: flex; flex-direction: row;` |
| Auto-layout vertical | `display: flex; flex-direction: column;` |
| Gap | `gap: var(--spacing-{n});` |
| Padding | `padding: var(--spacing-{n});` |
| Alignment | `justify-content` / `align-items` |

---

## Testing Requirements

### Component Tests

```typescript
describe('BasicButtonComponent', () => {
  let component: BasicButtonComponent;
  let fixture: ComponentFixture<BasicButtonComponent>;

  beforeEach(async () => {
    await TestBed.configureTestingModule({
      declarations: [BasicButtonComponent]
    }).compileComponents();

    fixture = TestBed.createComponent(BasicButtonComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });

  it('should apply size class', () => {
    component.size = 'sm';
    fixture.detectChanges();
    expect(fixture.nativeElement.classList).toContain('cc-button--sm');
  });

  it('should emit click event when not disabled', () => {
    spyOn(component.clickButton, 'emit');
    component.onClick();
    expect(component.clickButton.emit).toHaveBeenCalled();
  });

  it('should not emit click event when disabled', () => {
    component.disabled = true;
    spyOn(component.clickButton, 'emit');
    component.onClick();
    expect(component.clickButton.emit).not.toHaveBeenCalled();
  });
});
```

### Visual Regression (via Storybook)

Storybook snapshots serve as visual regression tests:
- Each story is a test case
- Theme variants ensure multi-tenant support
- Size/state variants ensure all configurations work

---

## Quick Reference

### Creating a New Component

1. **Create component folder** in `projects/commify/titan-scp-components/src/lib/`
2. **Create component** with `cc-` prefix and required settings
3. **Create module** exporting the component
4. **Create stories** with Default + theme variants
5. **Add to SharedModule** imports/exports
6. **Export in public-api.ts**
7. **Write unit tests**
8. **Update Figma mapping** docs

### Component Checklist

- [ ] Uses `cc-` selector prefix
- [ ] Uses `ViewEncapsulation.None`
- [ ] Uses `ChangeDetectionStrategy.OnPush`
- [ ] Has Default story with ESENDEX decorator
- [ ] Has TextAnywhere theme story
- [ ] Uses design tokens (no hardcoded colors/spacing)
- [ ] Follows BEM naming for CSS classes
- [ ] Exported in module
- [ ] Exported in public-api.ts
- [ ] Added to SharedModule
- [ ] Unit tests written
- [ ] Figma mapping documented

### Common Mistakes to Avoid

1. **Wrong selector prefix** - Use `cc-`, not `scp-`
2. **Missing ViewEncapsulation.None** - Required for theming
3. **Hardcoded colors** - Use design tokens
4. **Missing theme stories** - Always include ESENDEX and TEXTANYWHERE
5. **Not exported** - Add to public-api.ts AND SharedModule
6. **Complex logic in components** - Keep components presentational
