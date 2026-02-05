# UI.Common Library Architecture

Shared Angular library providing common services, utilities, and components for all micro-frontend applications.

## Overview

**Package:** `@commify/titan-scp-ui-common`
**Framework:** Angular 20.3.9
**Published to:** MyGet (npm)

## Project Structure

```
src/lib/
├── classes/                    # Domain classes
├── components/                 # Shared UI components
├── constants/                  # Application constants
├── directives/                 # Custom Angular directives
├── enums/                      # TypeScript enums
├── guards/                     # Route guards
├── interceptors/               # HTTP interceptors
├── interfaces/                 # TypeScript interfaces
├── pipes/                      # Custom Angular pipes
├── services/                   # Core services (27 services)
├── utils/                      # Utility functions
└── testing/                    # Testing utilities
```

## What This Library Provides

### 1. Core Services

#### Authentication (AuthService)
```typescript
// Key methods:
signIn(signInModel): Observable<unknown>
refreshToken(): Observable<unknown>
isAuthenticated(): Promise<boolean>
signOut(): void
redirectToLogin(returnUrl): void

// Features:
- Token storage in localStorage
- Auto-refresh every 9 minutes
- Retry logic on connection errors
```

#### Configuration (ConfigLoaderService)
```typescript
// Loads from assets/config.json
// Filters tenant config by hostname
// Provides singleton configuration

interface CommonConfiguration {
  production: boolean;
  clientId: string;
  shellBffUrl: string;
  moduleFederationConfigUrl: string;
  googleAnalyticsTrackingId: string;
  pendoApiKey: string;
  // ...
}
```

#### User & Account Services
```typescript
// UserService - User information
user$: Observable<User>
getUserInfo(): Observable<User>

// AccountService - Account management
selectedAccount$: Observable<UserAccount>
selectedAccount: UserAccount  // getter/setter with persistence
hasUserAccountRole(account, role): boolean
hasRoleOnCurrentAccount(role): boolean

// FederatedAccountService - Combined account + settings
selectedAccount$: Observable<FederatedAccount>
// Merges UserAccount + AccountSettings
```

#### Tenant Service
```typescript
// TenantService
tenant$: Observable<Tenant>
// Fetches from shellBffUrl/tenant
// Caches tenant information
```

### 2. HTTP Interceptors

#### JwtInterceptor
```typescript
// Adds Authorization: Bearer {token} to all requests
// Uses StorageService to retrieve token
```

#### CorrelationIdInterceptor
```typescript
// Adds X-Correlation-ID header (GUID)
// Enables request tracing across services
```

#### AuthenticationErrorInterceptor
```typescript
// Catches 401 responses
// Redirects to login page
// Excludes /auth/signIn endpoints
```

### 3. Route Guards

| Guard | Purpose | Pattern |
|-------|---------|---------|
| `AuthGuard` | Checks authentication | Legacy |
| `AdminOnlyGuard` | Administrator role only | CanActivateFn |
| `VerifiedAccountOnlyGuard` | Verified accounts only | CanActivateFn |
| `OnlyAllowedRolesGuard` | Configurable roles | Factory function |
| `UnsavedChangesGuard` | Prevents navigation with unsaved changes | CanDeactivateFn |

```typescript
// Usage examples:
{ path: 'admin', canActivate: [AdminOnlyGuard] }

{ path: 'settings', canActivate: [OnlyAllowedRolesGuard([
    UserAccountRole.Administrator,
    UserAccountRole.ContactManager
  ])]
}

{ path: 'form', canDeactivate: [UnsavedChangesGuard] }
```

### 4. Directives (Access Control)

#### VisibilityByRoleControlDirective
```html
<div [scpVisibilityByRoleControl]="[UserAccountRole.Administrator]">
  Admin only content
</div>
```

#### VisibilityByCapabilityControlDirective
```html
<div [scpVisibilityByCapabilityControl]="Capability.Api">
  API capability content
</div>
```

#### VisibilityByFeatureFlagControlDirective
```html
<div [scpVisibilityByFeatureFlagControl]="'newFeature'">
  Feature flagged content
</div>
```

### 5. Common Models & Interfaces

#### User Models
```typescript
interface User {
  id: string;
  accounts: UserAccount[];
  tenantCode: string;
  emailAddress: string;
  auth0Id: string;
  blocked: boolean;
  pending: boolean;
  timezone: string;
}

interface UserAccount {
  reference: string;
  label: string;
  userRoles: UserAccountRole[];
  inheritedRoles: UserAccountRole[];
  type: AccountType;
  formattedAccountName: string;
  parentAccountReference?: string;
}
```

#### Account Settings
```typescript
interface AccountSettings {
  availableChannels: MessageChannel[];
  approvedSenderIds: Originator[];
  defaultDialCode: string;
  capabilities: Capability[];
  verificationStatus: AccountVerifyStatus;
  billingType: AccountBillingType;
  // ...
}
```

#### FederatedAccount Class
```typescript
class FederatedAccount implements UserAccount, AccountSettings {
  // Combines both interfaces
  hasCapability(capability: Capability): boolean
  hasRole(role: UserAccountRole): boolean
}
```

### 6. Enums

#### User Roles
```typescript
enum UserAccountRole {
  Administrator = 'administrator',
  Developer = 'developer',
  Ecommerce = 'ecommerce',
  Standard = 'standard',
  Template = 'template',
  ContactManager = 'contact_manager',
}
```

#### Capabilities (27 capabilities)
```typescript
enum Capability {
  SmsInbound = 'sms_inbound',
  SmsOutbound = 'sms_outbound',
  Rcs = 'rcs',
  Whatsapp = 'whatsapp',
  Voice = 'voice_outbound_text_to_speech',
  API = 'api',
  Conversations = 'conversations_2_way_messaging',
  Templates = 'templates',
  // ...
}
```

### 7. Utilities

```typescript
// GUID generation
Guid.generate(): string

// Message length validation
MessageLengthValidator: ValidatorFn

// URL shortening
replaceToBeShortenedUrlsWithPlaceholder(text): string

// Message length calculation
getActualMessageLength(text, encoding): number
```

### 8. Constants

```typescript
// Character encoding
GSM_CODE_POINTS         // Valid GSM 7-bit characters
GSM_EXTENDED_CHARACTERS // Extended GSM set
UNICODE_GSM_SUBSTITUTIONS // Unicode to GSM mappings

// Configuration
PLATFORM_TYPE_CONFIG    // Platform host mappings
COUNTRY_CODES           // Phone country codes
ALL_LANGUAGES           // Supported languages

// Message limits
PLATFORM_COUNT_CHARACTERS
EncodingConfig
MessagePartConfig
```

### 9. Pipes

#### UnicodeToAsciiPipe
```html
{{ text | unicodeToAscii:true }}
<!-- Converts Unicode to GSM characters -->
```

### 10. Shared Components

#### UnsavedChangesModalComponent
```typescript
// Warns about unsaved changes
// Use with UnsavedChangesGuard
// Implements IDetectChangesFormContainer
```

#### ContactSalesDialogueComponent
```typescript
// Sales contact dialog
// Integrates with Salesforce
```

## Service List (27 Services)

| Service | Purpose |
|---------|---------|
| `AuthService` | Authentication, tokens |
| `ConfigLoaderService` | Configuration loading |
| `UserService` | User information |
| `AccountService` | Account management |
| `TenantService` | Tenant data |
| `FederatedAccountService` | Combined account + settings |
| `AccountSettingsService` | Account settings (cached) |
| `AccountSelectorService` | Multi-account selection |
| `PlatformService` | Platform detection |
| `FeatureFlagsService` | Feature flags |
| `BalanceService` | Prepay balance |
| `MessagePartService` | Message encoding/length |
| `CultureService` | Language/locale |
| `StorageService` | localStorage wrapper |
| `WindowService` | Browser window access |
| `LoaderService` | Loading state |
| `BillingAccountService` | Billing operations |
| `LanguagesService` | Language config |
| `CookieUtilsService` | Cookie utilities |
| `ConfigMapperService` | Config mapping |
| `AccountAlertService` | Account alerts |
| `SalesForceService` | Salesforce integration |
| `PaidForPriorityService` | Priority messaging |
| `OriginatorSettingsService` | Sender settings |
| `InvalidNumbersPolicyService` | Phone validation |
| `TranslationHttpLoaderService` | i18n loading |
| `ContactSalesLauncherService` | Sales dialog |

## Established Patterns

### 1. Singleton Services
```typescript
@Injectable({ providedIn: 'root' })
export class MyService { }
```

### 2. Observable Streams with shareReplay
```typescript
user$ = this.http.get<User>('/user').pipe(
  shareReplay(1)
);
```

### 3. BehaviorSubject for State
```typescript
private _selectedAccount$ = new BehaviorSubject<UserAccount>(null);
selectedAccount$ = this._selectedAccount$.asObservable();
```

### 4. Modern Guards (CanActivateFn)
```typescript
export const MyGuard: CanActivateFn = () => {
  const service = inject(MyService);
  return service.check$.pipe(map(result => !!result));
};
```

### 5. Guard Factories
```typescript
export function RoleGuard(roles: UserAccountRole[]): CanActivateFn {
  return () => {
    const service = inject(FederatedAccountService);
    return service.selectedAccount$.pipe(
      map(account => roles.some(r => account.hasRole(r)))
    );
  };
}
```

---

## What Should Be Added Here

### DO Add:
- **Services** used by 2+ micro-frontends
- **HTTP interceptors** for cross-cutting concerns
- **Route guards** for common access patterns
- **Directives** for visibility/access control
- **Common models/interfaces** shared across apps
- **Enums** for shared constants
- **Pipes** for common transformations
- **Utility functions** used widely
- **Constants** (character sets, configs, etc.)

### DO NOT Add:
- **Feature-specific components** (use titan-scp-components)
- **Feature-specific services** (keep in micro-frontend)
- **Backend logic** (belongs in BFF.Common)
- **Large UI components** (use component library)
- **Module-specific state** (keep in micro-frontend)

## Future Development Recommendations

1. **Error Handling Service** - Centralized error handling/display
2. **Notification Service** - Toast/snackbar abstraction
3. **Analytics Service** - Unified analytics tracking
4. **Permission Service** - Complex permission checking
5. **Theme Service** - Dynamic theming support
6. **Offline Support** - Service worker helpers
7. **Form Utilities** - Common form patterns
8. **Date/Time Utilities** - Timezone-aware helpers
9. **Validation Utilities** - Common validators
10. **Testing Utilities** - More testing helpers
