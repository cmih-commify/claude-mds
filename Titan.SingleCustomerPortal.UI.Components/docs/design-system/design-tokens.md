# Design Tokens

Complete design token reference for the Single Customer Portal Design System.

## Color Palette

### Primary Colors (Esendex - Teal)

| Token | Value | Usage |
|-------|-------|-------|
| `--primary-color-100` | `#086565` | Darkest primary |
| `--primary-color-200` | `#108c8c` | Dark primary |
| `--primary-color-300` | `#1bb0b0` | **Main primary** |
| `--primary-color-400` | `#41c4c4` | Light primary |
| `--primary-color-500` | `#66d4d4` | Lighter primary |
| `--primary-color-600` | `#ace6e6` | Very light primary |
| `--primary-color-700` | `#e6fafa` | Lightest primary |

### Secondary Colors (Esendex - Purple)

| Token | Value | Usage |
|-------|-------|-------|
| `--secondary-color-100` | `#220732` | Darkest secondary |
| `--secondary-color-200` | `#320d49` | Dark secondary |
| `--secondary-color-300` | `#42145f` | **Main secondary** |
| `--secondary-color-400` | `#71458c` | Light secondary |
| `--secondary-color-500` | `#a989be` | Lighter secondary |
| `--secondary-color-600` | `#cbb6d9` | Very light secondary |
| `--secondary-color-700` | `#f6f2f9` | Lightest secondary |
| `--secondary-color-800` | `#5433B2` | Accent purple |
| `--secondary-color-900` | `#472F9E` | Deep purple |

### Semantic Colors

| Token | Value | Usage |
|-------|-------|-------|
| `$info` | `#0053b8` | Information states |
| `$success` | `#008055` | Success states |
| `$warning` | `#f9c439` | Warning states |
| `$danger` | `#b80001` | Error/danger states |

### Grey Scale

| Token | Value | Usage |
|-------|-------|-------|
| `$grey-1` | `#1a1a1a` | Darkest grey (text) |
| `$grey-2` | `#333333` | Dark grey |
| `$grey-3` | `#666666` | Medium grey |
| `$grey-4` | `#999999` | Light grey |
| `$grey-5` | `#cccccc` | Lighter grey |
| `$grey-6` | `#e6e6e6` | Very light grey |
| `$grey-7` | `#f5f5f5` | Background grey |

### TextAnywhere Theme (Alternative Brand)

| Token | Value |
|-------|-------|
| Primary | `#fc2369` (Pink) |
| Secondary | `#241c54` (Purple) |

---

## Typography

### Font Family
```scss
$font-family: 'Open Sans', 'Helvetica Neue', sans-serif;
```

### Typography Scale

| Level | Size | Weight | Letter Spacing | Usage |
|-------|------|--------|----------------|-------|
| Headline 1 | `7rem` | 700 | -0.35rem | Hero titles |
| Headline 2 | `3.5rem` | 700 | -0.07rem | Page titles |
| Headline 3 | `2.8125rem` | 700 | -0.01375rem | Section titles |
| Headline 4 | `2.125rem` | 700 | 0 | Subsection titles |
| Headline 5 | `1.5rem` | 700 | 0 | Card titles |
| Headline 6 | `1.25rem` | 700 | -0.01375rem | Small titles |
| Subtitle 1 | `1.125rem` | 700 | 0 | Large labels |
| Subtitle 2 | `1rem` | 600 | 0 | Labels |
| Body 1 | `1rem` | 400 | 0 | Default body text |
| Body 2 | `1rem` | 600 | 0 | Emphasized body |
| Body Small | `0.875rem` | 400/600 | 0 | Smaller text |
| Caption | `0.75rem` | 400 | 0 | Captions |
| Caption 1 | `0.6875rem` | 400 | 0 | Small captions |
| Caption 2 | `0.625rem` | 400 | 0 | Smallest text |
| Button | `0.875rem` | 600 | 0 | Button text |
| Button Small | `0.75rem` | 600 | 0 | Small buttons |
| Button Large | `1rem` | 600 | 0 | Large buttons |
| Input Medium | `0.875rem` | 400 | 0 | Input text |
| Input Small | `0.75rem` | 400 | 0 | Small input text |

---

## Spacing

### Base Unit
```scss
$spacer: 1rem; // 16px
```

### Spacing Scale

| Level | Value | Pixels | Usage |
|-------|-------|--------|-------|
| 0 | `0` | 0px | No spacing |
| 1 | `$spacer * 0.25` | 4px | Tight spacing |
| 2 | `$spacer * 0.5` | 8px | Small spacing |
| 3 | `$spacer` | 16px | Default spacing |
| 4 | `$spacer * 1.5` | 24px | Medium spacing |
| 5 | `$spacer * 2` | 32px | Large spacing |
| 6 | `$spacer * 2.5` | 40px | Extra large |
| 7 | `$spacer * 3` | 48px | XXL spacing |
| 8 | `$spacer * 4` | 64px | Section spacing |
| 9 | `$spacer * 5` | 80px | Large section |
| 10 | `$spacer * 6` | 96px | XL section |
| 11 | `$spacer * 8` | 128px | Page spacing |

### Utility Classes
```scss
// Margin
.m-{0-11}   // All sides
.mt-{0-11}  // Top
.mr-{0-11}  // Right
.mb-{0-11}  // Bottom
.ml-{0-11}  // Left
.mx-{0-11}  // Horizontal (left + right)
.my-{0-11}  // Vertical (top + bottom)

// Padding
.p-{0-11}   // All sides
.pt-{0-11}  // Top
.pr-{0-11}  // Right
.pb-{0-11}  // Bottom
.pl-{0-11}  // Left
.px-{0-11}  // Horizontal
.py-{0-11}  // Vertical

// Gap (flexbox/grid)
.gap-{0-11}
```

---

## Component Sizing

### Size Tokens

| Size | Height | Padding | Usage |
|------|--------|---------|-------|
| `sm` | 32px (2rem) | 8px 12px | Compact UI |
| `md` | 48px (3rem) | 14px 16px | Default |
| `lg` | 56px (3.5rem) | 16px 20px | Prominent UI |

---

## Border & Radius

| Token | Value | Usage |
|-------|-------|-------|
| `$border-radius-0` | `0` | No radius |
| `$border-radius-1` | `4px` | Subtle radius |
| `$border-radius-2` | `8px` | Standard radius |

---

## Shadows

### Modern Shadows (Recommended)

| Token | Value | Usage |
|-------|-------|-------|
| `$shadow-new-1` | `0px 4px 12px rgba(0,0,0,0.08)` | Subtle elevation |
| `$shadow-new-2` | `0px 8px 16px rgba(0,0,0,0.1)` | Cards |
| `$shadow-new-3` | `0px 12px 24px rgba(0,0,0,0.15)` | Dropdowns |
| `$shadow-new-4` | `0px 16px 32px rgba(0,0,0,0.18)` | Modals |
| `$shadow-new-5` | `0px 20px 40px rgba(0,0,0,0.2)` | Dialogs |

### Legacy Shadows

| Token | Usage |
|-------|-------|
| `$shadow-100` | Level 1 |
| `$shadow-200` | Level 2 |
| `$shadow-300` | Level 3 |
| `$shadow-400` | Level 4 |
| `$shadow-500` | Level 5 |
| `$shadow-600` | Level 6 |

---

## Breakpoints

| Name | Value | Usage |
|------|-------|-------|
| xs | `<576px` | Mobile |
| sm | `≥576px` | Small devices |
| md | `≥768px` | Tablets |
| lg | `≥992px` | Desktops |
| xl | `≥1200px` | Large desktops |
| xxl | `≥1400px` | Extra large |

---

## Z-Index Scale

| Usage | Value |
|-------|-------|
| Dropdown | 1000 |
| Sticky | 1020 |
| Fixed | 1030 |
| Modal backdrop | 1040 |
| Modal | 1050 |
| Popover | 1060 |
| Tooltip | 1070 |
| Toast | 1080 |

---

## Transitions

| Token | Value | Usage |
|-------|-------|-------|
| Default | `all 0.15s ease-in` | Standard transition |
| Fast | `all 0.1s ease-in` | Quick feedback |
| Slow | `all 0.3s ease-in-out` | Smooth animations |

---

## Usage in Code

### SCSS Variables
```scss
@import "~@commify/titan-scp-components/assets/variables";
@import "~@commify/titan-scp-components/assets/typography";
@import "~@commify/titan-scp-components/assets/spacing";

.my-component {
  padding: map-get($spacers, 3);  // 16px
  border-radius: $border-radius-1;
  box-shadow: $shadow-new-2;
}
```

### CSS Custom Properties
```css
.my-element {
  color: var(--primary-color-300);
  background: var(--secondary-color-700);
}
```
