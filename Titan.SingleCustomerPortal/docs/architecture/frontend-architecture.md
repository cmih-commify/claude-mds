# Frontend Architecture (SPA)

Single Customer Portal Angular 20 SPA with Module Federation micro-frontend architecture.

## Project Structure

```
ui/scp-app/src/
├── app/
│   ├── core/                      # Core services, module federation
│   │   ├── module-federation/     # Federation service and configs
│   │   ├── app.service.ts         # App initialization
│   │   ├── security-service.ts    # Auth user caching
│   │   └── http-error.interceptor.ts
│   ├── layout/                    # Shell layout components
│   │   ├── layout.component.ts    # Main shell wrapper
│   │   ├── toolbar/               # Top navigation
│   │   └── leftbar-sections.service.ts
│   ├── billing/                   # Billing feature module
│   ├── home/                      # Dashboard module
│   ├── profile/                   # User profile
│   ├── my-account/                # Account settings
│   ├── messaging/                 # SMS/Email configuration
│   ├── sender-settings/           # Sender ID management
│   ├── receiving-settings/        # Auto-response, forwarding
│   ├── user-management/           # User administration
│   ├── general-settings/          # Global preferences
│   ├── insights/                  # Analytics (lazy-loaded)
│   ├── developer-tools/           # API tools (lazy-loaded)
│   ├── integrations/              # Third-party integrations
│   ├── utils/                     # Shared utilities
│   ├── material/                  # Material module config
│   ├── app.module.ts              # Root module
│   ├── app-routing.module.ts      # Route definitions
│   └── app.component.ts           # Root component
├── styles/                        # Global SCSS
│   ├── _variables.scss            # Design tokens
│   └── _themes.scss               # Material themes
├── assets/
│   ├── config.json                # Runtime configuration
│   └── module-federation.config.json
└── main.ts                        # Federation bootstrap
```

## Module Federation

### Native Federation Setup
Uses `@angular-architects/native-federation` for micro-frontend architecture.

### Bootstrap Process (main.ts)
1. Fetch `assets/config.json` for environment configuration
2. Check for tenant-specific module federation config URL
3. Fetch remote entry manifests
4. Call `initFederation(manifest)` with available remotes
5. Fallback mechanism: if initial federation fails, test each remote individually
6. Import `bootstrap.ts` to start Angular app

### Remote Applications

| Remote | Exposed Module | Port | Route Path |
|--------|---------------|------|------------|
| `message_hub` | `./message-builder` | 4201 | `/message-hub` |
| `reports` | `./reports` | 4230 | `/reports` |
| `contacts` | `./contacts` | 4240 | `/contacts` |
| `inbox` | `./inbox` | 4210 | `/conversations` |
| `template-manager` | `./template-manager` | 4220 | `/template-manager` |

### Dynamic Route Loading
```typescript
export const buildRoutes = (options: ModuleFederationConfig[]): Routes => {
    const lazyRoutes: Routes = options.map((o) => ({
        path: o.routePath,
        loadChildren: () =>
            loadRemoteModule(o.remoteName, o.exposedModule)
                .then((m) => m[o.ngModuleName]),
    }));
    layoutComponent.children!.unshift(...lazyRoutes);
    return routes;
};
```

## State Management

### Hybrid Approach
- **NgRx Store** - Root store configured with DevTools (minimal usage)
- **Service-Based State** - Most state via RxJS BehaviorSubject patterns
- **shareReplay** - Caching expensive operations

### Key State Services
- `AppService` - Initialization orchestration
- `SecurityService` - Auth user caching with shareReplay
- `ConfigLoaderService` - Tenant-specific configuration
- `LeftbarSectionsService` - Navigation state

### Observable Patterns
```typescript
// Caching pattern
private cache$: Observable<User> = this.authService.user$.pipe(
    filter(Boolean),
    distinctUntilChanged(),
    shareReplay(1)
);

// Cleanup pattern (Angular 16+)
observable$.pipe(
    takeUntilDestroyed(this.destroyRef)
).subscribe(...)
```

## Routing

### Route Guards
- `AuthGuard` - Auth0 standard authentication
- `AuthReadyGuard` - Waits for Auth0 token exchange
- `VerifiedAccountOnlyGuard` - Account verification check
- `OnlyAllowedRolesGuard` - Role-based access
- `UnsavedChangesGuard` - Warn before navigation with unsaved changes

### Main Routes
```
/                          → Home (dashboard)
/profile                   → Profile (VerifiedAccountOnlyGuard)
/my-account                → Account settings
/billing/*                 → Billing (wallet, subscriptions, tariffs)
/general-settings          → Global preferences
/sender-settings/*         → Sender ID, VMN management
/messaging/*               → SMS/Email settings
/receiving-settings/*      → Auto-response, forwarding
/insights/*                → Analytics (lazy-loaded)
/user-management           → User administration
/developer-tools           → API tools (lazy-loaded)
/integrations              → Third-party integrations
```

### Route Structure
```typescript
{
    path: '',
    component: LayoutComponent,
    canActivate: [AuthGuard, AuthReadyGuard],
    children: [
        // Feature routes
        // Federated remote routes injected dynamically
    ]
}
```

## Component Architecture

### Patterns
- **Container/Presentational** - Separation of state and display logic
- **OnPush Change Detection** - Performance optimization
- **DestroyRef Cleanup** - Modern Angular 16+ subscription management

### Component Responsibilities

| Level | Pattern | Examples |
|-------|---------|----------|
| Presentational | Pure display, input/output | TileComponent, QuickLinksComponent |
| Container | State management, service calls | BillingComponent, WalletComponent |
| Layout | Shell, navigation | LayoutComponent, ToolbarComponent |
| Page | Route-level orchestration | ProfileComponent, MyAccountComponent |

## HTTP Communication

### Interceptor Chain
```typescript
// Order matters
CorrelationIdInterceptor      // Add correlation ID header
AuthenticationErrorInterceptor // Handle auth errors (from scp-ui-common)
HttpErrorInterceptor          // Custom error handling with toasts
AuthHttpInterceptor           // Auth0 token injection
```

### HttpErrorInterceptor Behavior
- **5xx errors** - Show correlation ID for support
- **403 Forbidden** - Redirect to reactivate account
- **400 Bad Request** - Show validation error with support contact

### API Service Pattern
```typescript
@Injectable()
export class BillingService {
    public getBillingDetails(): Observable<BillingDetailsModel> {
        const accountRef = this.accountService.selectedAccount?.reference;
        const baseUrl = this.configService.configuration.shellBffUrl;
        return this.http.get<BillingDetailsModel>(
            `${baseUrl}/accounts/${accountRef}/billing/details`
        );
    }
}
```

## Styling

### Architecture
- **SCSS** with Angular Material theming system
- **Component-level theme mixins** for consistent theming
- **CSS custom properties** via Material Design tokens

### Global Styles Structure
```scss
// styles.scss
@use "@angular/material" as mat;
@import "styles/themes";
@import "./app/layout/layout.component.theme.scss";
// ... component theme imports

@mixin custom-component-theming($theme) {
    @include layout($theme);
    @include toolbar-help($theme);
    // ... all component theming
}

.esendex {
    @include mat.all-component-themes($custom-light-theme);
    @include custom-component-theming($custom-light-theme);
}
```

### Style Paths (angular.json)
```json
"stylePreprocessorOptions": {
    "includePaths": [
        "src/",
        "src/styles",
        "node_modules/@commify/"
    ]
}
```

## Testing

### Framework
Karma + Jasmine

### Configuration (karma.conf.js)
- Chrome browser
- Coverage reporters: Cobertura (CI/CD), HTML, LCOV, text-summary
- Jasmine HTML reporter

### Coverage Output
```
coverage/
├── cobertura/    # CI/CD integration
├── html/         # Browser viewing
└── lcov/         # Coverage tools
```

## Build Configuration

### Builder Stack
```
@angular-architects/native-federation:build
    └── @angular/build:application (esbuild)
```

### Build Budgets
- Initial bundle: 500KB warning / 1MB error
- Component styles: 15KB warning / 21KB error

### Serve Configurations
```bash
npm start              # localProxySsl (default)
npm run localProxy     # HTTP local proxy
npm run devProxy       # Dev environment proxy
npm run localProxySsl  # Local with SSL
npm run devProxySsl    # Dev with SSL
```

### Proxy Files
- `proxy.local.esendex.config.json` - Local backend
- `proxy.dev.esendex.config.json` - Dev environment

## Shared Libraries

### External Packages
- `@commify/titan-scp-ui-common` - ConfigLoaderService, UserService, AccountService, TenantService
- `@commify/titan-scp-components` - Reusable UI components
- `@ngx-translate/core` - i18n translation
- `@ng-matero/extensions` - Material extensions

## Key Dependencies

- Angular: 20.3.9
- TypeScript: 5.9.0
- RxJS: 7.8.0
- NgRx: 20.0.0
- Auth0: 2.2.1
- Material Design: 20.2.11
- Stripe: 7.9.0
- Superset UI: 0.3.0

## Code Quality

### ESLint Rules
- Component prefix: `scp-` (element)
- Directive prefix: `scp` (attribute)
- No explicit `any` (error)
- Extends: airbnb-typescript, prettier, @angular-eslint

### Pre-commit Hooks (Husky)
- Pre-commit: lint-staged (ESLint + Prettier)
- Pre-push: Build + lint + test coverage
