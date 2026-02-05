# TemplateManager Frontend Architecture (SPA)

Angular 20 Module Federation remote for template management with text and RCS support.

## Project Structure

```
ui/scp-app/src/
├── app/
│   ├── app.module.ts
│   ├── app-routing.module.ts
│   ├── app.service.ts             # App initialization
│   ├── template-manager/          # Feature module (EXPOSED)
│   │   ├── template-manager.module.ts
│   │   ├── template-manager-routing.module.ts
│   │   ├── common/
│   │   │   ├── config/
│   │   │   │   └── config.service.ts
│   │   │   └── services/
│   │   │       ├── templates.http.service.ts
│   │   │       ├── tags.http.service.ts
│   │   │       ├── feature-flags.http.service.ts
│   │   │       └── permissions.service.ts
│   │   └── modules/
│   │       ├── shared/
│   │       │   └── shared.module.ts
│   │       ├── template-library/
│   │       │   ├── template-library.module.ts
│   │       │   ├── layout/
│   │       │   ├── thumbnails/
│   │       │   └── services/
│   │       └── template-editor/
│   │           ├── template-editor.module.ts
│   │           ├── text-editor/
│   │           └── rich-card-editor/
│   └── shared/                    # App-level shared
├── assets/
│   └── config.json
├── styles/
└── main.ts
```

## Module Federation

### Configuration
```javascript
name: 'template-manager'

exposes: {
  './template-manager': './src/app/template-manager/template-manager.module.ts'
}

shared: {
  '@angular/*': { singleton: true, strictVersion: true },
  'rxjs': { singleton: true, strictVersion: true },
  '@ngx-translate/core': { singleton: true, strictVersion: false }
}

externals: [
  '@commify/titan-scp-components',
  '@commify/titan-scp-ui-common'
]
```

### Integration with Shell
- **Remote Name:** `template-manager`
- **Exposed Module:** `./template-manager`
- **Route Path:** `/template-manager`
- **Port:** 4220

## Routing Structure

### Main Routes
```typescript
{
  path: '',
  redirectTo: 'template-library',
  pathMatch: 'full'
},
{
  path: 'template-library',
  loadChildren: () => TemplateLibraryModule
},
{
  path: 'template-editor',
  loadChildren: () => TemplateEditorModule
}
```

### Guards & Resolvers
- `VerifiedAccountOnlyGuard` - Account verification
- `ConfigResolver` - Pre-loads configuration

## Key Modules

### TemplateLibraryModule
Template listing and management:
- `LayoutComponent` - Main layout
- `TemplateLibraryComponent` - Template grid
- Thumbnail components (Text, RichCard, Media, File)
- Template actions menu
- Sorting dropdown

#### Services
- `TemplatesHttpService` - API calls
- `DeleteModalService` - Delete confirmation
- `CreateTemplateModalService` - Creation wizard
- `TagModalService` - Tag management
- `TemplateLockingService` - Lock/unlock
- `CopyToAccountsModalService` - Cross-account copy
- `FeatureFlagsControlService` - Feature availability

### TemplateEditorModule
Template editing:
- Text editor components
- Rich card editor/builder/settings
- Buttons input
- Media upload
- Unsaved changes modal
- Form toggle
- Message textarea

## Configuration Service

### TemplateManagerConfigService
```typescript
// Loads from two sources:
// 1. CDN Config: /assets/config.json
// 2. Backend Config: {baseUrl}/clientSideConfiguration

interface Configuration {
  templateManagerBffUrl: string
  assetsUrl: string
  shellBffUrl: string
  inboxBffUrl: string
  // Multi-region support
  // Support/sales contacts per region
  // Feature flags
}
```

### Injection Tokens
- `CONFIG` - Full configuration object
- `ASSETS_URL` - Assets URL

## HTTP Services

### TemplatesHttpService
```typescript
getTemplatesMetadata(options)           // List with pagination
getTextTemplate(accountRef, templateId) // Fetch single
createTextTemplate(accountRef, request) // Create new
updateTextTemplate(accountRef, request) // Update existing
saveRichCardTemplate(accountRef, request) // RCS templates
deleteTemplate(accountRef, templateId)
saveTemplateTags(accountRef, templateId, tags)
lockTemplate(accountRef, templateId)
unlockTemplate(accountRef, templateId)
copyTemplateToDifferentAccounts(templateId, accountRef, destinations)
```

## State Management

### Service-Based (RxJS)
No NgRx - uses HTTP services with RxJS observables:
- Direct HTTP calls for operations
- Component-level state
- Service caching where needed

## Build Configuration

### Angular.json
- **Builder:** `@angular-architects/native-federation:build`
- **Port:** 4220 (SSL)
- **Host:** portal.local.esendex.com

### Configurations
- `localProxy` - Local backend
- `devProxy` - Dev environment
- `localProxySsl` / `devProxySsl` - With SSL certificates

### Bundle Budgets
- Initial: 500KB warning / 1MB error
- Source maps disabled in production

### TypeScript Path Aliases
```json
{
  "@template-manager/*": "src/app/template-manager/*",
  "@template-editor/*": "template-editor module",
  "@template-library/*": "template-library module"
}
```

## Shared Module

### Components
- Account selector
- Spinner
- Menu text
- Textarea
- Encoding toggle

### Exports
- Material module
- Translation module
- Form modules
- Shared components

## i18n

### Translation Setup
- `@ngx-translate/core` + `@ngx-translate/http-loader`
- Module-level isolated namespace
- `isolate: true, extend: false`
- `TranslationInitializer` via factory

## Key Dependencies

- Angular: 20.3.9
- Angular Material: 20.2.11
- RxJS: 7.8.0
- moment: 2.30.0
- split-sms: 0.1.7
- @commify/titan-scp-components: 5.0.1
- @commify/titan-scp-ui-common: 4.0.0
- @ngx-translate/core: 16.0.3
- @angular-architects/native-federation: 20.1.7

## Testing

- **Unit:** Karma + Jasmine
- **E2E:** Cypress
- **Pre-commit:** ESLint + Prettier (Husky)
