# UI.Common

Shared Angular library for all micro-frontend applications in the Single Customer Portal ecosystem.

## Architecture Documentation

- [Library Architecture](docs/architecture/library-architecture.md) - Full documentation of provided utilities
- [Coding Practices](docs/coding-practices.md) - Contribution guidelines for this library

## Overview

This library provides common services, utilities, and patterns used across all Angular micro-frontends:
- Authentication services (Auth0 integration)
- HTTP interceptors (JWT, Correlation ID, Auth errors)
- Route guards (role-based, capability-based)
- Account/User/Tenant services
- Visibility directives
- Common models and interfaces
- Message encoding utilities
- Feature flagging

## Installation

```bash
npm install @commify/titan-scp-ui-common
```

## Quick Start

### Import Module
```typescript
import { SCPCommonModule } from '@commify/titan-scp-ui-common';

@NgModule({
  imports: [SCPCommonModule]
})
export class AppModule { }
```

### Use Services
```typescript
import {
  AuthService,
  AccountService,
  FederatedAccountService
} from '@commify/titan-scp-ui-common';

@Component({...})
export class MyComponent {
  constructor(
    private authService: AuthService,
    private accountService: AccountService,
    private federatedAccountService: FederatedAccountService
  ) {
    this.federatedAccountService.selectedAccount$.subscribe(account => {
      if (account.hasCapability(Capability.Api)) {
        // API capability enabled
      }
    });
  }
}
```

### Use Guards
```typescript
import {
  AdminOnlyGuard,
  OnlyAllowedRolesGuard,
  VerifiedAccountOnlyGuard
} from '@commify/titan-scp-ui-common';

const routes: Routes = [
  { path: 'admin', canActivate: [AdminOnlyGuard] },
  { path: 'settings', canActivate: [OnlyAllowedRolesGuard([
    UserAccountRole.Administrator,
    UserAccountRole.ContactManager
  ])] }
];
```

### Use Directives
```html
<div [scpVisibilityByRoleControl]="[UserAccountRole.Administrator]">
  Admin only
</div>

<div [scpVisibilityByCapabilityControl]="Capability.Api">
  API users only
</div>
```

## Key Components

| Component | Purpose |
|-----------|---------|
| `AuthService` | Authentication, token management |
| `AccountService` | Account selection, roles |
| `FederatedAccountService` | Combined account + settings |
| `TenantService` | Tenant data |
| `ConfigLoaderService` | Configuration loading |
| `JwtInterceptor` | Adds auth header |
| `CorrelationIdInterceptor` | Request tracing |
| `AdminOnlyGuard` | Admin-only routes |
| `OnlyAllowedRolesGuard` | Role-based routes |
| Visibility directives | Conditional rendering |

## When to Add Code Here

**DO Add:**
- Services used by 2+ micro-frontends
- HTTP interceptors
- Route guards
- Visibility directives
- Common interfaces/models
- Utility functions
- Enums and constants

**DO NOT Add:**
- Feature-specific components (use titan-scp-components)
- Feature-specific services
- Large UI components
- Module-specific state

## Common Patterns

### Observable State
```typescript
// Use shareReplay for cached HTTP
user$ = this.http.get('/user').pipe(shareReplay(1));

// Use BehaviorSubject for local state
private _state$ = new BehaviorSubject<State>(initial);
state$ = this._state$.asObservable();
```

### Modern Guards
```typescript
export const MyGuard: CanActivateFn = () => {
  const service = inject(MyService);
  return service.check();
};
```

### Cleanup
```typescript
// Use takeUntilDestroyed
constructor(private destroyRef: DestroyRef) {}

ngOnInit() {
  this.service.data$.pipe(
    takeUntilDestroyed(this.destroyRef)
  ).subscribe();
}
```
