# Contacts Frontend Architecture (SPA)

Angular 20 Module Federation remote for contact and group management.

## Project Structure

```
ui/scp-app/src/
├── app/
│   ├── app.module.ts
│   ├── app-routing.module.ts
│   ├── contacts/                  # Feature module (EXPOSED)
│   │   ├── contacts.module.ts
│   │   ├── contacts-routing.module.ts
│   │   ├── contact-services/      # Business logic
│   │   ├── contacts-tab/          # Contact list & forms
│   │   │   ├── contacts-tab.module.ts
│   │   │   └── configs/
│   │   ├── groups-tab/            # Group management
│   │   │   └── groups-tab.module.ts
│   │   ├── opt-outs-tab/          # Opt-out management
│   │   │   └── opt-outs-tab.module.ts
│   │   ├── custom-fields-tab/     # Custom field config
│   │   │   └── custom-fields-tab.module.ts
│   │   ├── settings-tab/          # Account settings
│   │   │   └── settings-tab.module.ts
│   │   ├── import-contacts/       # Bulk import UI
│   │   ├── contacts-shared/       # Shared components
│   │   │   └── contacts-data-table/
│   │   ├── contacts-routed-tabs/  # Tab navigation
│   │   └── consts/                # Constants
│   ├── contacts-common/           # Shared config
│   │   ├── config.resolver.ts
│   │   ├── contacts-config.service.ts
│   │   └── translation.initializer.ts
│   └── material/
├── assets/
│   └── config.json
├── styles/
└── main.ts
```

## Module Federation

### Configuration
```javascript
name: 'contacts'

exposes: {
  './contacts': './src/app/contacts/contacts.module.ts'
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
- **Remote Name:** `contacts`
- **Exposed Module:** `./contacts`
- **Route Path:** `/contacts`
- **Port:** 4240

## Routing Structure

### Main Routes
```typescript
{
  path: '',
  redirectTo: 'contacts',
  pathMatch: 'full'
},
{
  path: 'contacts',
  component: ContactsComponent,
  children: [
    { path: 'contacts', loadChildren: () => ContactsTabModule },
    { path: 'groups', loadChildren: () => GroupsTabModule },
    { path: 'opt-outs', loadChildren: () => OptOutsTabModule },
    { path: 'custom-fields', loadChildren: () => CustomFieldsTabModule },  // Admin only
    { path: 'settings', loadChildren: () => SettingsTabModule },           // Admin only
    { path: 'import-contacts', component: ImportContactsComponent },
    { path: 'groups/:groupId/import-contacts', component: ImportContactsComponent }
  ]
}
```

### Guards
- `VerifiedAccountOnlyGuard` - Account verification
- `OnlyAllowedRolesGuard` - Role-based tab access

## Key Components

### Tab Components
1. `ContactsTabComponent` - Contact list with CRUD
2. `GroupsTabComponent` - Group management
3. `OptOutsTabComponent` - Opt-out management
4. `CustomFieldsTabComponent` - Custom field configuration
5. `SettingsTabComponent` - Account settings
6. `ImportContactsComponent` - Bulk import wizard

### Shared Components
- `ContactsDataTableComponent` - Reusable Material data table
  - Dynamic column configuration
  - Custom fields display
  - Sorting and pagination
  - Multi-select with selection model
  - Conditional row actions

## State Management

### Service-Based (RxJS)
- `ContactService` - Send message routing, contact limits
- `ContactsService` - Contact CRUD operations
- `CustomFieldsService` - Custom field state
- `ContactsTabFieldsConfigurationService` - Column configuration
- `ContactsTableDataSource` - Material datasource
- `ContactsGroupTableDataSource` - Group datasource
- `DownloadContactsService` - CSV export
- `ContactsTabFiltersService` - Filter persistence

### Observable Patterns
- `takeUntil()` for subscription cleanup
- Subject-based event emissions
- RxJS operators for transformations

## HTTP Interceptors

```typescript
HTTP_INTERCEPTORS: [
  CorrelationIdInterceptor,  // Request tracing
  JwtInterceptor             // Auth token injection
]
```

## Build Configuration

### Angular.json
- **Builder:** `@angular-architects/native-federation:build`
- **Port:** 4240 (SSL)
- **Host:** portal.local.esendex.com

### Configurations
- `localProxySsl` - Default local development
- `devProxySsl` - Dev environment
- `localProxy` - HTTP proxy

### Bundle Budgets
- Initial: 500KB warning / 2MB error
- Component styles: 7KB warning / 10KB error

## Key Dependencies

- Angular: 20.3.9
- Angular Material: 20.2.11
- RxJS: 7.8.0
- @commify/titan-scp-components: 5.0.5
- @commify/titan-scp-ui-common: 4.0.11
- @ngx-translate/core: 16.0.3
- @angular-architects/native-federation: 20.1.7

## Testing

- **Framework:** Karma + Jasmine
- **Pre-commit:** ESLint + Prettier
- **Pre-push:** Build + lint + tests
