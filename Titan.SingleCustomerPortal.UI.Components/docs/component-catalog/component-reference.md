# Component Reference

Complete catalog of all available components for Figma-to-code implementation.

## Component Naming Convention

- **Selector Prefix:** `cc-` (e.g., `cc-button`, `cc-input`)
- **Import:** `@commify/titan-scp-components`

---

## Buttons

### BasicButtonComponent
**Selector:** `cc-basic-button`
**Usage:** Primary action buttons

```typescript
// Inputs
@Input() color: 'primary' | 'accent' | 'warn' = 'primary';
@Input() size: 'sm' | 'md' | 'lg' = 'md';
@Input() isDisabled: boolean = false;
@Input() isActive: boolean = false;
@Input() isProcessing: boolean = false;
@Input() type: 'submit' | 'button' | 'reset' = 'button';
@Input() routerLink: string = '';
@Input() cssClass: string = '';

// Outputs
@Output() clickButton: EventEmitter<MouseEvent>;
```

```html
<cc-basic-button
  color="primary"
  size="md"
  (clickButton)="handleClick($event)">
  Button Text
</cc-basic-button>
```

### FlatButtonComponent
**Selector:** `cc-flat-button`
**Usage:** Low emphasis actions

*Same API as BasicButtonComponent*

### StrokedButtonComponent
**Selector:** `cc-stroked-button`
**Usage:** Secondary actions with outline

*Same API as BasicButtonComponent*

### CopyButtonComponent
**Selector:** `cc-copy-button`
**Usage:** Copy to clipboard functionality

---

## Form Inputs

### TextInputComponent
**Selector:** `cc-text-input`

```typescript
@Input() labelText: string;
@Input() placeholder: string = '';
@Input() size: 'sm' | 'md' | 'lg' = 'lg';
@Input() hintText: string = null;
@Input() inputFormControl: AbstractControl;
@Input() name: string = '';
@Input() icon?: InputIcon;
@Input() cssClass: string = '';

@Output() isBlured: EventEmitter<boolean>;
```

```html
<cc-text-input
  labelText="Username"
  placeholder="Enter username"
  size="md"
  [inputFormControl]="form.get('username')">
</cc-text-input>
```

### PasswordInputComponent
**Selector:** `cc-password-input`
*Same API as TextInputComponent + show/hide toggle*

### EmailInputComponent
**Selector:** `cc-email-input`
*Same API as TextInputComponent + email validation*

### PhoneInputComponent
**Selector:** `cc-phone-input`
*Same API + country code selection*

### NumberInputComponent
**Selector:** `cc-number-input`
*Same API + numeric validation*

### DecimalNumberInputComponent
**Selector:** `cc-decimal-number-input`

### SearchInputComponent
**Selector:** `cc-search-input`
*Same API + search icon*

### UrlInputComponent
**Selector:** `cc-url-input`

### AutocompleteInputComponent
**Selector:** `cc-autocomplete-input`

---

## Selection Controls

### CheckboxComponent
**Selector:** `cc-checkbox`

```typescript
@Input() size: 'sm' | 'md' | 'lg' = 'md';
@Input() labelText?: string;
@Input() captionText?: string;
@Input() checkboxFormControl: AbstractControl;
@Input() isIndeterminate: boolean = false;

@Output() isIndeterminateChange: EventEmitter<boolean>;
```

```html
<cc-checkbox
  labelText="Accept terms"
  captionText="Required"
  size="md"
  [checkboxFormControl]="form.get('terms')">
</cc-checkbox>
```

### RadioButtonComponent
**Selector:** `cc-radio-button`

### RadioGroupComponent
**Selector:** `cc-radio-group`

```typescript
interface RadioButtonItem {
  id: string;
  label: string;
  disabled?: boolean;
}
```

### ToggleComponent
**Selector:** `cc-toggle`

```typescript
interface ToggleLabel {
  on: string;
  off: string;
}
```

---

## Dropdowns

### DropdownComponent
**Selector:** `cc-dropdown`

```typescript
interface DropdownItem {
  id: string;
  label: string;
  disabled?: boolean;
}

@Input() items: DropdownItem[];
@Input() labelText: string;
@Input() placeholder: string;
@Input() size: 'sm' | 'md' | 'lg' = 'md';
@Input() dropdownFormControl: AbstractControl;
```

### MultipleDropdownComponent
**Selector:** `cc-multiple-dropdown`

```typescript
interface MultipleDropdownOption {
  id: string;
  label: string;
  disabled?: boolean;
}
```

---

## Date & Time

### DatePickerComponent
**Selector:** `cc-date-picker`

```typescript
interface DatePickerErrorMessages {
  required?: string;
  minDate?: string;
  maxDate?: string;
  invalidDate?: string;
}

@Input() labelText: string;
@Input() minDate?: Date;
@Input() maxDate?: Date;
@Input() dateFormControl: AbstractControl;
@Input() errorMessages?: DatePickerErrorMessages;
```

### TimePickerComponent
**Selector:** `cc-time-picker`

---

## Text & Display

### TextAreaComponent
**Selector:** `cc-text-area`

```typescript
@Input() labelText: string;
@Input() placeholder: string;
@Input() rows: number = 4;
@Input() maxLength?: number;
@Input() textAreaFormControl: AbstractControl;
```

### BadgeComponent
**Selector:** `cc-badge`

```typescript
@Input() isReverted: boolean;
@Input() color: 'primary' | 'accent' | 'warn' | 'info' | 'success' | 'warning' | 'danger';
```

### ChipListComponent
**Selector:** `cc-chip-list`

```typescript
interface ChipItem {
  id: string;
  label: string;
  icon?: string;
  disabled?: boolean;
}
```

### ChipLinkComponent
**Selector:** `cc-chip-link`

### InputChipFormComponent
**Selector:** `cc-input-chip-form`

---

## Feedback

### AlertComponent
**Selector:** `cc-alert`

```typescript
enum AlertVariant {
  Generic = 'generic',
  Warn = 'warn',
  Info = 'info',
  Success = 'success',
  Error = 'error'
}

@Input() variant: AlertVariant = AlertVariant.Generic;
@Input() message: string;
@Input() dismissible: boolean = false;
```

```html
<cc-alert variant="success" message="Operation completed">
</cc-alert>
```

### AlertToastComponent
**Selector:** `cc-alert-toast`
*Use via AlertToastService*

```typescript
// Service usage
this.alertToastService.show({
  message: 'Success!',
  variant: AlertVariant.Success
});
```

### AlertNotificationComponent
**Selector:** `cc-alert-notification`
*Use via AlertNotificationService*

### SpinnerComponent
**Selector:** `cc-spinner`

---

## Dialogs & Modals

### DialogComponent
**Selector:** `cc-dialog`

```typescript
interface DialogInput {
  title?: string;
  message?: string;
  buttons?: DialogButtons[];
}

interface DialogResult {
  buttonId?: string;
  data?: any;
}

enum DialogType {
  Modal = 'modal',
  NonModal = 'nonModal',
  Dialog = 'dialog'
}

enum DialogButtons {
  Yes = 'yes',
  No = 'no',
  Ok = 'ok',
  Cancel = 'cancel',
  Confirm = 'confirm'
}
```

### ModalDialogComponent
**Selector:** `cc-modal-dialog`

```typescript
// Service usage
this.dialogService.open(MyDialogContent, {
  data: { title: 'Confirm' }
});
```

---

## Layout

### AccordionComponent
**Selector:** `cc-accordion`

```typescript
interface AccordionItem {
  id?: string;
  title: string;
  description: string;
  disabled?: boolean;
  expanded?: boolean;
  content: Type<unknown>;  // Component type
  formGroup?: UntypedFormGroup;
}

@Input() displayMode: 'default' | 'flat' = 'default';
@Input() accordionItems: AccordionItem[];
@Input() multi: boolean = false;

@Output() afterCollapse: EventEmitter<string>;
@Output() afterExpand: EventEmitter<string>;
@Output() opened: EventEmitter<string>;
@Output() closed: EventEmitter<string>;
```

### TabGroupComponent
**Selector:** `cc-tab-group`

```typescript
interface Tab {
  label: string;
  content: Type<unknown>;
  disabled?: boolean;
}
```

### TabGroupRoutedComponent
**Selector:** `cc-tab-group-routed`

```typescript
interface TabRouted {
  label: string;
  route: string;
  disabled?: boolean;
}
```

### StepperComponent
**Selector:** `cc-stepper`

```typescript
interface Step {
  id: string;
  label: string;
  completed: boolean;
  disabled?: boolean;
}
```

---

## Data Display

### TableComponent
**Selector:** `cc-table`

```typescript
interface EntitiesTableDataSourceConfig {
  // Configuration for data source
}

interface EntitiesTableDataSourceRequestParams {
  // API request parameters
}

interface BaseTableDataResponse<T> {
  data: T[];
  totalCount: number;
}
```

### ActionsMenuComponent
**Selector:** `cc-actions-menu`

### CustomizeColumnsMenuComponent
**Selector:** `cc-customize-columns-menu`

### PaginationComponent
**Selector:** `cc-pagination`

### BottomPaginationComponent
**Selector:** `cc-bottom-pagination`

---

## Upload

### UploadComponent
**Selector:** `cc-upload`

```typescript
interface RejectedFile {
  file: File;
  reason: RejectReason;
}

enum RejectReason {
  InvalidFileType = 'invalidFileType',
  FileTooLarge = 'fileTooLarge',
  InvalidCount = 'invalidCount'
}

@Input() accept: string[];
@Input() maxFileSize: number;
@Input() maxFiles: number;
@Input() multiple: boolean = false;

@Output() filesSelected: EventEmitter<File[]>;
@Output() filesRejected: EventEmitter<RejectedFile[]>;
```

### UploadPreviewComponent
**Selector:** `cc-upload-preview`

### UploadLoadingComponent
**Selector:** `cc-upload-loading`

---

## Filters

### FiltersPanelComponent
**Selector:** `cc-filters-panel`

```typescript
interface BaseFilterDefinition {
  fieldName: string;
  label: string;
  type: FilterFieldType;
  size?: FilterFieldSize;
}

interface SelectFilterDefinition extends BaseFilterDefinition {
  options: SelectOption[];
}

enum FilterFieldType {
  Text = 'text',
  Select = 'select',
  DateRange = 'dateRange',
  Number = 'number'
}

enum FilterFieldSize {
  Small = 'small',
  Medium = 'medium',
  Large = 'large'
}
```

### FiltersButtonControlsComponent
**Selector:** `cc-filters-button-controls`

### FilterFieldComponent
**Selector:** `cc-filter-field`

---

## Inline Editing

### TextInlineInputComponent
**Selector:** `cc-text-inline-input`

### NumberInlineInputComponent
**Selector:** `cc-number-inline-input`

### InlineInputChipFormComponent
**Selector:** `cc-inline-input-chip-form`

---

## Specialized

### SecuredFieldComponent
**Selector:** `cc-secured-field`
*For displaying sensitive data with masking*

### MessagePreviewComponent
**Selector:** `cc-message-preview`
*SMS/message preview display*

### TemplateTileComponent
**Selector:** `cc-template-tile`

```typescript
interface TemplateTileItem {
  id: string;
  title: string;
  description?: string;
  image?: string;
}

interface TemplateAction {
  id: string;
  label: string;
  icon?: string;
}
```

### ChartComponent
**Selector:** `cc-chart`

### ThemeProviderComponent
**Selector:** `cc-theme-provider`
*Wraps components in theme context*

---

## Directives

### InlineInputFocusDirective
### ResizeWatcherDirective
### ScrollDirective

---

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
