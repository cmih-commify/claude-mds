# UI.Common Coding Practices

**Applies to:** Contributions to the `@commify/titan-scp-ui-common` shared Angular library

This document defines the standards for contributing code to the UI.Common library. For general frontend practices, see the [Global Frontend Practices](../../Titan.SingleCustomerPortal/sharp-mccarthy/docs/coding-practices/frontend-practices.md).

---

## When to Add Code to UI.Common

### DO Add
- Services used by **2 or more** micro-frontends
- HTTP interceptors (JWT, correlation, error handling)
- Route guards (role-based, capability-based)
- Visibility directives (show/hide based on permissions)
- Common interfaces and models
- Utility functions
- Enums and constants shared across apps
- Auth0 integration services

### DO NOT Add
- Feature-specific components (use `titan-scp-components` instead)
- Feature-specific services
- Large UI components with templates
- Module-specific state management
- App-specific configuration

### Decision Checklist
Before adding code to UI.Common:

- [ ] Is this used by 2+ micro-frontends?
- [ ] Is this a cross-cutting concern (auth, routing, HTTP)?
- [ ] Is this stable enough to be shared?
- [ ] Does this have no feature-specific dependencies?
- [ ] Is this NOT a visual component (use UI.Components for those)?

---

## Project Structure

```
projects/commify/titan-scp-ui-common/src/lib/
├── services/
│   ├── auth/
│   │   ├── auth.service.ts
│   │   └── auth.service.spec.ts
│   ├── account/
│   │   ├── account.service.ts
│   │   └── federated-account.service.ts
│   ├── tenant/
│   │   └── tenant.service.ts
│   ├── config/
│   │   └── config-loader.service.ts
│   └── feature-flags/
│       └── feature-flag.service.ts
│
├── interceptors/
│   ├── jwt.interceptor.ts
│   ├── correlation-id.interceptor.ts
│   └── auth-error.interceptor.ts
│
├── guards/
│   ├── admin-only.guard.ts
│   ├── only-allowed-roles.guard.ts
│   ├── verified-account-only.guard.ts
│   └── capability.guard.ts
│
├── directives/
│   ├── visibility-by-role.directive.ts
│   └── visibility-by-capability.directive.ts
│
├── models/
│   ├── account.model.ts
│   ├── user.model.ts
│   ├── tenant.model.ts
│   └── capability.enum.ts
│
├── utils/
│   ├── message-encoding.ts
│   └── validators.ts
│
├── scp-common.module.ts
└── public-api.ts
```

---

## Coding Standards

### Service Pattern

All services MUST follow the Angular service pattern with proper typing:

```typescript
@Injectable({ providedIn: 'root' })  // Singleton by default
export class FeatureService {
  private readonly http = inject(HttpClient);
  private readonly config = inject(ConfigService);

  // Private state with BehaviorSubject
  private readonly _state$ = new BehaviorSubject<FeatureState | null>(null);

  // Public read-only observable
  readonly state$ = this._state$.asObservable();

  // Computed observables
  readonly isEnabled$ = this.state$.pipe(
    map(state => state?.enabled ?? false)
  );

  // Async operations return Observable
  loadState(): Observable<FeatureState> {
    return this.http.get<FeatureState>(`${this.config.apiUrl}/state`).pipe(
      tap(state => this._state$.next(state)),
      catchError(this.handleError)
    );
  }

  private handleError(error: HttpErrorResponse): Observable<never> {
    console.error('Service error:', error);
    return throwError(() => error);
  }
}
```

### Route Guards

Use functional guards (Angular 15+):

```typescript
// Functional guard (preferred)
export const AdminOnlyGuard: CanActivateFn = () => {
  const accountService = inject(FederatedAccountService);
  const router = inject(Router);

  return accountService.selectedAccount$.pipe(
    take(1),
    map(account => {
      if (account.role === UserAccountRole.Administrator) {
        return true;
      }
      return router.createUrlTree(['/unauthorized']);
    })
  );
};

// Configurable guard factory
export const OnlyAllowedRolesGuard = (
  allowedRoles: UserAccountRole[]
): CanActivateFn => {
  return () => {
    const accountService = inject(FederatedAccountService);
    const router = inject(Router);

    return accountService.selectedAccount$.pipe(
      take(1),
      map(account => {
        if (allowedRoles.includes(account.role)) {
          return true;
        }
        return router.createUrlTree(['/unauthorized']);
      })
    );
  };
};

// Usage in routing
const routes: Routes = [
  {
    path: 'admin',
    canActivate: [AdminOnlyGuard],
    loadChildren: () => import('./admin/admin.module')
  },
  {
    path: 'settings',
    canActivate: [OnlyAllowedRolesGuard([
      UserAccountRole.Administrator,
      UserAccountRole.ContactManager
    ])],
    loadChildren: () => import('./settings/settings.module')
  }
];
```

### HTTP Interceptors

```typescript
@Injectable()
export class JwtInterceptor implements HttpInterceptor {
  private readonly authService = inject(AuthService);

  intercept(
    request: HttpRequest<unknown>,
    next: HttpHandler
  ): Observable<HttpEvent<unknown>> {
    return this.authService.token$.pipe(
      take(1),
      switchMap(token => {
        if (token && this.shouldAddToken(request)) {
          request = request.clone({
            setHeaders: {
              Authorization: `Bearer ${token}`
            }
          });
        }
        return next.handle(request);
      })
    );
  }

  private shouldAddToken(request: HttpRequest<unknown>): boolean {
    // Add logic to determine if token should be added
    return request.url.includes('/api/');
  }
}

// Registration (in module)
@NgModule({
  providers: [
    {
      provide: HTTP_INTERCEPTORS,
      useClass: JwtInterceptor,
      multi: true
    }
  ]
})
export class SCPCommonModule { }
```

### Structural Directives

```typescript
@Directive({
  selector: '[scpVisibilityByRoleControl]'
})
export class VisibilityByRoleDirective implements OnInit, OnDestroy {
  private readonly destroyRef = inject(DestroyRef);
  private readonly templateRef = inject(TemplateRef<unknown>);
  private readonly viewContainer = inject(ViewContainerRef);
  private readonly accountService = inject(FederatedAccountService);

  private hasView = false;

  @Input() scpVisibilityByRoleControl: UserAccountRole[] = [];

  ngOnInit(): void {
    this.accountService.selectedAccount$.pipe(
      takeUntilDestroyed(this.destroyRef)
    ).subscribe(account => {
      this.updateView(account);
    });
  }

  private updateView(account: Account): void {
    const shouldShow = this.scpVisibilityByRoleControl.includes(account.role);

    if (shouldShow && !this.hasView) {
      this.viewContainer.createEmbeddedView(this.templateRef);
      this.hasView = true;
    } else if (!shouldShow && this.hasView) {
      this.viewContainer.clear();
      this.hasView = false;
    }
  }
}
```

---

## Module Export Pattern

### SCPCommonModule

```typescript
@NgModule({
  declarations: [
    VisibilityByRoleDirective,
    VisibilityByCapabilityDirective
  ],
  imports: [
    CommonModule,
    HttpClientModule
  ],
  exports: [
    // Directives
    VisibilityByRoleDirective,
    VisibilityByCapabilityDirective
  ],
  providers: [
    // Interceptors
    {
      provide: HTTP_INTERCEPTORS,
      useClass: JwtInterceptor,
      multi: true
    },
    {
      provide: HTTP_INTERCEPTORS,
      useClass: CorrelationIdInterceptor,
      multi: true
    }
  ]
})
export class SCPCommonModule {
  static forRoot(config: SCPCommonConfig): ModuleWithProviders<SCPCommonModule> {
    return {
      ngModule: SCPCommonModule,
      providers: [
        { provide: SCP_COMMON_CONFIG, useValue: config }
      ]
    };
  }
}
```

### Public API (public-api.ts)

```typescript
// Services
export * from './lib/services/auth/auth.service';
export * from './lib/services/account/account.service';
export * from './lib/services/account/federated-account.service';
export * from './lib/services/tenant/tenant.service';
export * from './lib/services/config/config-loader.service';

// Guards
export * from './lib/guards/admin-only.guard';
export * from './lib/guards/only-allowed-roles.guard';
export * from './lib/guards/verified-account-only.guard';
export * from './lib/guards/capability.guard';

// Directives
export * from './lib/directives/visibility-by-role.directive';
export * from './lib/directives/visibility-by-capability.directive';

// Models
export * from './lib/models/account.model';
export * from './lib/models/user.model';
export * from './lib/models/tenant.model';
export * from './lib/models/capability.enum';

// Utils
export * from './lib/utils/message-encoding';

// Module
export * from './lib/scp-common.module';
```

---

## Testing Requirements

### Service Tests

```typescript
describe('FederatedAccountService', () => {
  let service: FederatedAccountService;
  let httpMock: HttpTestingController;

  beforeEach(() => {
    TestBed.configureTestingModule({
      imports: [HttpClientTestingModule],
      providers: [
        FederatedAccountService,
        { provide: ConfigService, useValue: { apiUrl: '/api' } }
      ]
    });

    service = TestBed.inject(FederatedAccountService);
    httpMock = TestBed.inject(HttpTestingController);
  });

  afterEach(() => {
    httpMock.verify();
  });

  it('should load account', () => {
    const mockAccount = { id: '1', name: 'Test', role: UserAccountRole.Administrator };

    service.loadAccount('1').subscribe(account => {
      expect(account).toEqual(mockAccount);
    });

    const req = httpMock.expectOne('/api/accounts/1');
    expect(req.request.method).toBe('GET');
    req.flush(mockAccount);
  });

  it('should emit account on selectedAccount$', (done) => {
    const mockAccount = { id: '1', name: 'Test', role: UserAccountRole.User };

    service.selectAccount(mockAccount);

    service.selectedAccount$.subscribe(account => {
      expect(account).toEqual(mockAccount);
      done();
    });
  });
});
```

### Guard Tests

```typescript
describe('AdminOnlyGuard', () => {
  let guard: CanActivateFn;
  let accountService: jasmine.SpyObj<FederatedAccountService>;
  let router: jasmine.SpyObj<Router>;

  beforeEach(() => {
    accountService = jasmine.createSpyObj('FederatedAccountService', [], {
      selectedAccount$: new BehaviorSubject({ role: UserAccountRole.Administrator })
    });

    router = jasmine.createSpyObj('Router', ['createUrlTree']);

    TestBed.configureTestingModule({
      providers: [
        { provide: FederatedAccountService, useValue: accountService },
        { provide: Router, useValue: router }
      ]
    });

    guard = AdminOnlyGuard;
  });

  it('should allow admin users', (done) => {
    const result$ = TestBed.runInInjectionContext(() =>
      guard({} as ActivatedRouteSnapshot, {} as RouterStateSnapshot)
    ) as Observable<boolean>;

    result$.subscribe(result => {
      expect(result).toBeTrue();
      done();
    });
  });

  it('should redirect non-admin users', (done) => {
    (accountService.selectedAccount$ as BehaviorSubject<any>).next({
      role: UserAccountRole.User
    });

    router.createUrlTree.and.returnValue({} as UrlTree);

    const result$ = TestBed.runInInjectionContext(() =>
      guard({} as ActivatedRouteSnapshot, {} as RouterStateSnapshot)
    ) as Observable<UrlTree>;

    result$.subscribe(result => {
      expect(router.createUrlTree).toHaveBeenCalledWith(['/unauthorized']);
      done();
    });
  });
});
```

### Directive Tests

```typescript
@Component({
  template: `
    <div *scpVisibilityByRoleControl="allowedRoles">
      Visible Content
    </div>
  `
})
class TestHostComponent {
  allowedRoles = [UserAccountRole.Administrator];
}

describe('VisibilityByRoleDirective', () => {
  let fixture: ComponentFixture<TestHostComponent>;
  let accountService: BehaviorSubject<Account>;

  beforeEach(() => {
    accountService = new BehaviorSubject({ role: UserAccountRole.Administrator } as Account);

    TestBed.configureTestingModule({
      declarations: [TestHostComponent, VisibilityByRoleDirective],
      providers: [
        { provide: FederatedAccountService, useValue: { selectedAccount$: accountService } }
      ]
    });

    fixture = TestBed.createComponent(TestHostComponent);
    fixture.detectChanges();
  });

  it('should show content for allowed role', () => {
    const content = fixture.nativeElement.textContent;
    expect(content).toContain('Visible Content');
  });

  it('should hide content for disallowed role', () => {
    accountService.next({ role: UserAccountRole.User } as Account);
    fixture.detectChanges();

    const content = fixture.nativeElement.textContent;
    expect(content).not.toContain('Visible Content');
  });
});
```

---

## Versioning Guidelines

### Semantic Versioning

| Change Type | Version Bump | Example |
|-------------|--------------|---------|
| Breaking change | MAJOR | Removing service, changing interface |
| New feature | MINOR | Adding new guard, directive |
| Bug fix | PATCH | Fixing interceptor behavior |

### Breaking Changes

1. **Mark deprecated first** with `@deprecated` JSDoc
2. **Provide migration guide** in deprecation message
3. **Wait one release** before removal
4. **Update CHANGELOG**

```typescript
/**
 * @deprecated Use `FederatedAccountService` instead. Will be removed in v3.0.
 * Migration: Replace `AccountService` with `FederatedAccountService` and update method calls.
 */
@Injectable({ providedIn: 'root' })
export class AccountService {
  // Old implementation
}
```

---

## Quick Reference

### Adding a New Service

1. **Create service file** in appropriate folder
2. **Use `@Injectable({ providedIn: 'root' })`** for singletons
3. **Add to `public-api.ts`** exports
4. **Write unit tests**
5. **Document in CLAUDE.md** if significant

### Adding a New Guard

1. **Create functional guard** (CanActivateFn)
2. **Use `inject()`** for dependencies
3. **Return `Observable<boolean | UrlTree>`**
4. **Add to `public-api.ts`**
5. **Write unit tests**

### Adding a New Directive

1. **Create directive file** in `directives/`
2. **Use `inject()`** pattern
3. **Add to `SCPCommonModule` declarations and exports**
4. **Add to `public-api.ts`**
5. **Write unit tests with host component**

### Checklist Before PR

- [ ] Uses `inject()` pattern for dependencies
- [ ] Uses `takeUntilDestroyed()` for subscriptions
- [ ] Exported in `public-api.ts`
- [ ] Added to module declarations/exports (if directive/pipe)
- [ ] Unit tests written
- [ ] JSDoc documentation added
- [ ] No breaking changes (or properly documented)
- [ ] CLAUDE.md updated if significant change
