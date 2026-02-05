# Figma to Component Mapping

Reference guide for mapping Figma design elements to Angular components.

## Quick Reference Table

| Figma Element | Component | Selector | Key Props |
|---------------|-----------|----------|-----------|
| Primary Button | BasicButtonComponent | `cc-basic-button` | `color="primary"` |
| Secondary Button | StrokedButtonComponent | `cc-stroked-button` | `color="primary"` |
| Text Button | FlatButtonComponent | `cc-flat-button` | `color="primary"` |
| Text Field | TextInputComponent | `cc-text-input` | `size`, `labelText` |
| Password Field | PasswordInputComponent | `cc-password-input` | `size`, `labelText` |
| Email Field | EmailInputComponent | `cc-email-input` | `size`, `labelText` |
| Search Field | SearchInputComponent | `cc-search-input` | `size`, `placeholder` |
| Dropdown/Select | DropdownComponent | `cc-dropdown` | `items`, `labelText` |
| Multi-Select | MultipleDropdownComponent | `cc-multiple-dropdown` | `options` |
| Checkbox | CheckboxComponent | `cc-checkbox` | `labelText`, `size` |
| Radio Button | RadioGroupComponent | `cc-radio-group` | `items` |
| Toggle/Switch | ToggleComponent | `cc-toggle` | `labels` |
| Date Picker | DatePickerComponent | `cc-date-picker` | `labelText` |
| Time Picker | TimePickerComponent | `cc-time-picker` | `labelText` |
| Text Area | TextAreaComponent | `cc-text-area` | `rows`, `labelText` |
| Badge/Tag | BadgeComponent | `cc-badge` | `color` |
| Chip | ChipListComponent | `cc-chip-list` | `items` |
| Alert Banner | AlertComponent | `cc-alert` | `variant` |
| Toast | AlertToastService | *Service* | `variant`, `message` |
| Modal/Dialog | ModalDialogComponent | `cc-modal-dialog` | *Via Service* |
| Accordion | AccordionComponent | `cc-accordion` | `accordionItems` |
| Tabs | TabGroupComponent | `cc-tab-group` | `tabs` |
| Stepper | StepperComponent | `cc-stepper` | `steps` |
| Data Table | TableComponent | `cc-table` | `dataSource` |
| Pagination | PaginationComponent | `cc-pagination` | `pageSize` |
| File Upload | UploadComponent | `cc-upload` | `accept`, `maxSize` |
| Spinner | SpinnerComponent | `cc-spinner` | - |

---

## Size Mapping

### Figma Size to Component Size

| Figma Label | Component `size` | Height |
|-------------|------------------|--------|
| Small / S | `'sm'` | 32px |
| Medium / M / Default | `'md'` | 48px |
| Large / L | `'lg'` | 56px |

---

## Color Mapping

### Figma Color to Component Color

| Figma Color | Component `color` | CSS Variable |
|-------------|-------------------|--------------|
| Teal / Primary | `'primary'` | `--primary-color-300` |
| Purple / Secondary | `'accent'` | `--secondary-color-300` |
| Red / Danger | `'warn'` | `$danger` |
| Blue / Info | `'info'` | `$info` |
| Green / Success | `'success'` | `$success` |
| Yellow / Warning | `'warning'` | `$warning` |

---

## State Mapping

### Figma States to Component Props

| Figma State | Component Property | Value |
|-------------|--------------------|-------|
| Default | - | Default props |
| Hover | - | CSS handles |
| Active/Pressed | `isActive` | `true` |
| Disabled | `isDisabled` | `true` |
| Loading | `isProcessing` | `true` |
| Error | Form control error | Set via FormControl |
| Focus | - | CSS handles |

---

## Spacing Mapping

### Figma Spacing to SCSS

| Figma Value | SCSS Variable | Class |
|-------------|---------------|-------|
| 4px | `map-get($spacers, 1)` | `.m-1`, `.p-1` |
| 8px | `map-get($spacers, 2)` | `.m-2`, `.p-2` |
| 16px | `map-get($spacers, 3)` | `.m-3`, `.p-3` |
| 24px | `map-get($spacers, 4)` | `.m-4`, `.p-4` |
| 32px | `map-get($spacers, 5)` | `.m-5`, `.p-5` |
| 40px | `map-get($spacers, 6)` | `.m-6`, `.p-6` |
| 48px | `map-get($spacers, 7)` | `.m-7`, `.p-7` |
| 64px | `map-get($spacers, 8)` | `.m-8`, `.p-8` |

---

## Typography Mapping

### Figma Text Styles to Angular Material

| Figma Style | Material Level | SCSS |
|-------------|----------------|------|
| H1 / Display | `headline-1` | `mat.m2-define-typography-level(7rem, ...)` |
| H2 | `headline-2` | `mat.m2-define-typography-level(3.5rem, ...)` |
| H3 | `headline-3` | `mat.m2-define-typography-level(2.8125rem, ...)` |
| H4 | `headline-4` | `mat.m2-define-typography-level(2.125rem, ...)` |
| H5 | `headline-5` | `mat.m2-define-typography-level(1.5rem, ...)` |
| H6 | `headline-6` | `mat.m2-define-typography-level(1.25rem, ...)` |
| Subtitle | `subtitle-1` | `mat.m2-define-typography-level(1.125rem, ...)` |
| Body | `body-1` | `mat.m2-define-typography-level(1rem, ...)` |
| Body Bold | `body-2` | `mat.m2-define-typography-level(1rem, 600, ...)` |
| Caption | `caption` | `mat.m2-define-typography-level(0.75rem, ...)` |
| Button | `button` | `mat.m2-define-typography-level(0.875rem, 600, ...)` |

---

## Shadow Mapping

### Figma Elevation to SCSS

| Figma Elevation | SCSS Variable |
|-----------------|---------------|
| Elevation 1 / Subtle | `$shadow-new-1` |
| Elevation 2 / Card | `$shadow-new-2` |
| Elevation 3 / Dropdown | `$shadow-new-3` |
| Elevation 4 / Modal | `$shadow-new-4` |
| Elevation 5 / Dialog | `$shadow-new-5` |

---

## Border Radius Mapping

| Figma Radius | SCSS Variable |
|--------------|---------------|
| 0 / None | `$border-radius-0` |
| 4px / Small | `$border-radius-1` |
| 8px / Medium | `$border-radius-2` |

---

## Common Patterns

### Button Row
```html
<div class="d-flex gap-3">
  <cc-basic-button color="primary">Primary</cc-basic-button>
  <cc-stroked-button color="primary">Secondary</cc-stroked-button>
</div>
```

### Form Field with Validation
```html
<cc-text-input
  labelText="Email"
  placeholder="Enter email"
  size="md"
  hintText="We'll never share your email"
  [inputFormControl]="form.get('email')">
</cc-text-input>
```

### Card with Shadow
```scss
.card {
  padding: map-get($spacers, 4);
  border-radius: $border-radius-2;
  box-shadow: $shadow-new-2;
  background: white;
}
```

### Alert with Icon
```html
<cc-alert variant="success" message="Operation completed successfully">
</cc-alert>
```

### Modal Dialog
```typescript
// Open modal
this.dialogService.open(ConfirmDialogComponent, {
  data: {
    title: 'Confirm Delete',
    message: 'Are you sure?',
    buttons: [DialogButtons.Cancel, DialogButtons.Confirm]
  }
});
```

---

## Figma Auto Layout → Flexbox

| Figma Property | CSS |
|----------------|-----|
| Direction: Horizontal | `flex-direction: row` |
| Direction: Vertical | `flex-direction: column` |
| Gap: 16 | `gap: 16px` / `.gap-3` |
| Padding: 24 | `padding: 24px` / `.p-4` |
| Align: Center | `align-items: center` |
| Justify: Space Between | `justify-content: space-between` |

### Utility Classes
```html
<div class="d-flex flex-row align-items-center justify-content-between gap-3 p-4">
  <!-- Content -->
</div>
```

---

## Icon Mapping

Icons are registered via `RegisterIconsService`. Use Material icons or registered SVG icons:

```html
<!-- Material icon -->
<mat-icon>check</mat-icon>

<!-- Registered SVG icon -->
<mat-icon svgIcon="icon-tick"></mat-icon>
<mat-icon svgIcon="icon-basic-x"></mat-icon>
<mat-icon svgIcon="icon-expand-more"></mat-icon>
```

### Common Icons
| Usage | Icon Name |
|-------|-----------|
| Close | `icon-basic-x` |
| Check/Success | `icon-tick` |
| Expand | `icon-expand-more` |
| Alert | `icon-notifications-alert` |
| Visibility | `icon-action-make-visible` |
| Hidden | `icon-action-make-hidden` |
