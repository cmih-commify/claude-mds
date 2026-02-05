# Frontend Coding Practices (Angular 20)

**Applies to:** All SCP Module Federation apps (Shell, MessageHub, Inbox, Contacts, Reports, TemplateManager)

This document defines the coding standards and patterns that Claude agents must follow when creating or modifying frontend code in any SCP application.

---

## Project Organization

### Standard Structure
```
ui/scp-app/
├── src/
│   ├── app/
│   │   ├── core/                    # Singleton services, guards, interceptors
│   │   │   ├── services/
│   │   │   ├── guards/
│   │   │   ├── interceptors/
│   │   │   └── core.module.ts
│   │   │
│   │   ├── shared/                  # Shared components, pipes, directives
│   │   │   ├── components/
│   │   │   ├── pipes/
│   │   │   ├── directives/
│   │   │   └── shared.module.ts
│   │   │
│   │   ├── features/                # Feature modules (lazy-loaded)
│   │   │   └── {feature}/
│   │   │       ├── components/
│   │   │       ├── services/
│   │   │       ├── models/
│   │   │       ├── {feature}.module.ts
│   │   │       └── {feature}-routing.module.ts
│   │   │
│   │   ├── app.component.ts
│   │   ├── app.module.ts
│   │   └── app-routing.module.ts
│   │
│   ├── assets/
│   │   ├── config.json              # Runtime configuration
│   │   └── i18n/                    # Translation files
│   │
│   └── environments/
│       ├── environment.ts
│       └── environment.prod.ts
```

### Naming Conventions
| Type | Convention | Example |
|------|------------|---------|
| Components | `{feature-name}.component.ts` | `account-list.component.ts` |
| Services | `{feature-name}.service.ts` | `account.service.ts` |
| Modules | `{feature-name}.module.ts` | `accounts.module.ts` |
| Models | `{model-name}.model.ts` | `account.model.ts` |
| Guards | `{guard-name}.guard.ts` | `auth.guard.ts` |
| Pipes | `{pipe-name}.pipe.ts` | `currency-format.pipe.ts` |
| Directives | `{directive-name}.directive.ts` | `highlight.directive.ts` |

---

## Component Creation

### Standard Component Template
```typescript
import { Component, OnInit, ChangeDetectionStrategy, inject, DestroyRef, Input, Output, EventEmitter } from '@angular/core';
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';

@Component({
  selector: 'scp-feature-name',  // ALWAYS use scp- prefix
  templateUrl: './feature-name.component.html',
  styleUrls: ['./feature-name.component.scss'],
  changeDetection: ChangeDetectionStrategy.OnPush  // REQUIRED
})
export class FeatureNameComponent implements OnInit {
  private readonly destroyRef = inject(DestroyRef);
  private readonly featureService = inject(FeatureService);

  @Input() inputData: FeatureModel;
  @Output() actionTriggered = new EventEmitter<string>();

  data$ = this.featureService.data$;

  ngOnInit(): void {
    this.featureService.loadData().pipe(
      takeUntilDestroyed(this.destroyRef)
    ).subscribe();
  }

  onAction(id: string): void {
    this.actionTriggered.emit(id);
  }
}
```

### Key Rules

1. **Selector prefix: `scp-`** - All component selectors MUST start with `scp-`
2. **OnPush change detection** - ALWAYS use `ChangeDetectionStrategy.OnPush`
3. **Use `inject()` function** - Preferred over constructor injection for new code
4. **Readonly injected services** - When injecting services (or other dependencies) that are not reassigned, declare them `readonly`
5. **Use `takeUntilDestroyed()` with `DestroyRef`** - For unsubscribing on destroy; inject `DestroyRef` and pass it to `takeUntilDestroyed(this.destroyRef)`
6. **Separate template files** - Use `templateUrl` for templates > 3 lines
7. **Separate style files** - Use `styleUrls` for component styles

### Component Selector Examples
```typescript
// CORRECT
selector: 'scp-account-list'
selector: 'scp-message-composer'
selector: 'scp-contact-details'

// INCORRECT - DO NOT USE
selector: 'account-list'      // Missing prefix
selector: 'app-account-list'  // Wrong prefix
selector: 'AccountList'       // Not kebab-case
```

---

## Change Detection

### OnPush Strategy (MANDATORY)
```typescript
@Component({
  selector: 'scp-feature',
  changeDetection: ChangeDetectionStrategy.OnPush  // ALWAYS REQUIRED
})
```

### Working with OnPush

1. **Use async pipe** - Automatically triggers change detection
2. **Use new control flow syntax** - Prefer `@if`, `@for`, `@switch` over `*ngIf`, `*ngFor`, `*ngSwitch`

```html
<!-- PREFERRED: new control flow (Angular 17+) -->
@if (data$ | async; as data) {
  <div>{{ data.name }}</div>
}

<!-- AVOID in new code: legacy structural directives -->
<div *ngIf="data$ | async as data">{{ data.name }}</div>
```

3. **Immutable data** - Always create new references for arrays/objects
```typescript
// CORRECT - Creates new array reference
this.items = [...this.items, newItem];

// INCORRECT - Mutates existing array
this.items.push(newItem);  // Won't trigger change detection
```

4. **Manual trigger when needed** - Inject ChangeDetectorRef
```typescript
private readonly cdr = inject(ChangeDetectorRef);

updateData(): void {
  this.data = newData;
  this.cdr.markForCheck();  // Trigger change detection
}
```

---

## State Management

### Service-Based State (Primary Pattern)
```typescript
@Injectable({ providedIn: 'root' })
export class FeatureStateService {
  private readonly _items$ = new BehaviorSubject<FeatureItem[]>([]);
  private readonly _loading$ = new BehaviorSubject<boolean>(false);
  private readonly _error$ = new BehaviorSubject<string | null>(null);

  // Public observables (read-only)
  readonly items$ = this._items$.asObservable();
  readonly loading$ = this._loading$.asObservable();
  readonly error$ = this._error$.asObservable();

  // Computed state
  readonly hasItems$ = this.items$.pipe(
    map(items => items.length > 0)
  );

  // Actions
  loadItems(): void {
    this._loading$.next(true);
    this._error$.next(null);

    this.api.getItems().pipe(
      tap(items => this._items$.next(items)),
      catchError(error => {
        this._error$.next(error.message);
        return EMPTY;
      }),
      finalize(() => this._loading$.next(false))
    ).subscribe();
  }

  addItem(item: FeatureItem): void {
    const current = this._items$.getValue();
    this._items$.next([...current, item]);
  }

  removeItem(id: string): void {
    const current = this._items$.getValue();
    this._items$.next(current.filter(x => x.id !== id));
  }
}
```

### Reactive Forms (Typed Forms)

Always use **typed** reactive forms; never use untyped `FormGroup`, `FormControl`, or `FormArray`.

```typescript
// CORRECT - Typed forms
interface MyFormValue {
  name: string;
  email: string;
}
form = new FormGroup<{ name: FormControl<string>; email: FormControl<string> }>({
  name: new FormControl('', { nonNullable: true }),
  email: new FormControl('', { nonNullable: true }),
});

// INCORRECT - Untyped forms
form = new FormGroup({
  name: new FormControl(''),
  email: new FormControl(''),
});
```

When using `FormBuilder`, use `FormBuilder` with explicit types or `NonNullableFormBuilder` so that controls are typed.

### Key State Management Rules
1. **BehaviorSubject for state** - Has initial value, emits current on subscribe
2. **Private subjects, public observables** - Encapsulate state mutations
3. **Immutable updates** - Always create new references
4. **Use `asObservable()`** - Prevent external mutations
5. **Computed observables** - Derive state with operators

---

## HTTP Services

### Service Structure
```typescript
@Injectable({ providedIn: 'root' })
export class FeatureApiService {
  private readonly http = inject(HttpClient);
  private readonly config = inject(ConfigService);

  private get baseUrl(): string {
    return this.config.featureBffUrl;
  }

  getItems(): Observable<FeatureItem[]> {
    return this.http.get<FeatureItem[]>(`${this.baseUrl}/items`).pipe(
      catchError(this.handleError)
    );
  }

  getItemById(id: string): Observable<FeatureItem> {
    return this.http.get<FeatureItem>(`${this.baseUrl}/items/${id}`).pipe(
      catchError(this.handleError)
    );
  }

  createItem(request: CreateItemRequest): Observable<FeatureItem> {
    return this.http.post<FeatureItem>(`${this.baseUrl}/items`, request).pipe(
      catchError(this.handleError)
    );
  }

  updateItem(id: string, request: UpdateItemRequest): Observable<FeatureItem> {
    return this.http.put<FeatureItem>(`${this.baseUrl}/items/${id}`, request).pipe(
      catchError(this.handleError)
    );
  }

  deleteItem(id: string): Observable<void> {
    return this.http.delete<void>(`${this.baseUrl}/items/${id}`).pipe(
      catchError(this.handleError)
    );
  }

  private handleError(error: HttpErrorResponse): Observable<never> {
    console.error('API Error:', error);
    return throwError(() => error);
  }
}
```

### Key HTTP Rules
1. **Return `Observable<T>`** - Never subscribe in services
2. **Use `catchError`** - Handle errors at service level
3. **Get URLs from ConfigService** - Never hardcode URLs
4. **Type responses** - Always specify generic type
5. **Centralized error handling** - Use shared error handler

---

## Subscription Management

### Using takeUntilDestroyed (Preferred)
```typescript
export class FeatureComponent implements OnInit {
  private readonly destroyRef = inject(DestroyRef);

  ngOnInit(): void {
    this.service.data$.pipe(
      takeUntilDestroyed(this.destroyRef)
    ).subscribe(data => {
      // Handle data
    });
  }
}
```

### Alternative: takeUntil with Subject
```typescript
export class FeatureComponent implements OnInit, OnDestroy {
  private readonly destroy$ = new Subject<void>();

  ngOnInit(): void {
    this.service.data$.pipe(
      takeUntil(this.destroy$)
    ).subscribe(data => {
      // Handle data
    });
  }

  ngOnDestroy(): void {
    this.destroy$.next();
    this.destroy$.complete();
  }
}
```

### Async Pipe (Best for Templates)
```html
<!-- PREFERRED: new control flow + async pipe -->
@if (items$ | async; as items) {
  @for (item of items; track item.id) {
    <div>{{ item.name }}</div>
  }
}

<!-- With loading and error states: use @if / @else or combine streams in component -->
@if (loading$ | async) {
  <scp-loading></scp-loading>
} @else if (items$ | async; as items) {
  <!-- Content with items -->
}
```

### Key Subscription Rules
1. **Always unsubscribe** - Use one of the patterns above
2. **Prefer async pipe** - Automatic lifecycle management
3. **Use `takeUntilDestroyed`** - For imperative subscriptions
4. **Never leave dangling subscriptions** - Memory leaks

---

## Module Organization

### NgModule-Based (Current Standard)
```typescript
@NgModule({
  declarations: [
    FeatureComponent,
    FeatureListComponent,
    FeatureDetailComponent
  ],
  imports: [
    CommonModule,
    FeatureRoutingModule,
    SharedModule,
    // UI Components library
    CcButtonModule,
    CcInputModule
  ],
  providers: [
    FeatureStateService
  ]
})
export class FeatureModule { }
```

### Feature Module Rules
1. **One module per feature** - Encapsulate related components
2. **Lazy load feature modules** - For better performance
3. **Import SharedModule** - For common components/pipes
4. **Feature-specific services** - Provide in feature module
5. **Prefer standalone components** - Use standalone components for new code. When modifying existing module-based code, stay consistent with the current pattern.

### Routing Module
```typescript
const routes: Routes = [
  {
    path: '',
    component: FeatureComponent,
    children: [
      { path: '', component: FeatureListComponent },
      { path: ':id', component: FeatureDetailComponent }
    ]
  }
];

@NgModule({
  imports: [RouterModule.forChild(routes)],
  exports: [RouterModule]
})
export class FeatureRoutingModule { }
```

---

## Testing Standards

### Component Test Structure
```typescript
describe('FeatureComponent', () => {
  let component: FeatureComponent;
  let fixture: ComponentFixture<FeatureComponent>;
  let mockFeatureService: jasmine.SpyObj<FeatureService>;

  beforeEach(async () => {
    mockFeatureService = jasmine.createSpyObj('FeatureService', ['loadData'], {
      data$: of([{ id: '1', name: 'Test' }])
    });

    await TestBed.configureTestingModule({
      declarations: [FeatureComponent],
      imports: [CommonModule],
      providers: [
        { provide: FeatureService, useValue: mockFeatureService }
      ]
    }).compileComponents();

    fixture = TestBed.createComponent(FeatureComponent);
    component = fixture.componentInstance;
    fixture.detectChanges();
  });

  it('should create', () => {
    expect(component).toBeTruthy();
  });

  it('should load data on init', () => {
    expect(mockFeatureService.loadData).toHaveBeenCalled();
  });

  it('should display items', () => {
    const items = fixture.nativeElement.querySelectorAll('.item');
    expect(items.length).toBe(1);
  });

  it('should emit event on action', () => {
    spyOn(component.actionTriggered, 'emit');
    component.onAction('123');
    expect(component.actionTriggered.emit).toHaveBeenCalledWith('123');
  });
});
```

### Service Test Structure
```typescript
describe('FeatureService', () => {
  let service: FeatureService;
  let httpMock: HttpTestingController;

  beforeEach(() => {
    TestBed.configureTestingModule({
      imports: [HttpClientTestingModule],
      providers: [
        FeatureService,
        { provide: ConfigService, useValue: { featureBffUrl: '/api' } }
      ]
    });

    service = TestBed.inject(FeatureService);
    httpMock = TestBed.inject(HttpTestingController);
  });

  afterEach(() => {
    httpMock.verify();
  });

  it('should fetch items', () => {
    const mockItems = [{ id: '1', name: 'Test' }];

    service.getItems().subscribe(items => {
      expect(items).toEqual(mockItems);
    });

    const req = httpMock.expectOne('/api/items');
    expect(req.request.method).toBe('GET');
    req.flush(mockItems);
  });
});
```

### Testing Rules
1. **Spec file per component** - When creating a new Angular component, always add a `*.spec.ts` file and include at least one test that ensures the component creates (`it('should create', () => { expect(component).toBeTruthy(); });`).
2. **Use Karma + Jasmine** - Standard test framework
3. **Mock dependencies** - Use `jasmine.createSpyObj()`
4. **Test behavior, not implementation**
5. **Test async operations** - Use `fakeAsync`/`tick` or `done`
6. **Verify HTTP calls** - Use `HttpTestingController`

---

## ESLint Compliance

### Rules to Follow
```json
{
  "rules": {
    "@typescript-eslint/no-explicit-any": "error",
    "@angular-eslint/prefer-on-push-component-change-detection": "error",
    "@angular-eslint/component-selector": ["error", {
      "type": "element",
      "prefix": "scp",
      "style": "kebab-case"
    }]
  }
}
```

### Common Violations to Avoid
```typescript
// INCORRECT - Explicit any
function process(data: any) { }

// CORRECT - Proper typing
function process(data: FeatureData) { }

// INCORRECT - Missing OnPush
@Component({ selector: 'scp-feature' })

// CORRECT - With OnPush
@Component({
  selector: 'scp-feature',
  changeDetection: ChangeDetectionStrategy.OnPush
})

// INCORRECT - Wrong prefix
@Component({ selector: 'app-feature' })

// CORRECT - scp- prefix
@Component({ selector: 'scp-feature' })
```

---

## General Principles

- **Keep it simple** - Prefer straightforward solutions over clever or complex ones.
- **Minimal changes** - Generate or change code only when it serves a clear purpose; avoid unnecessary edits.
- **Be pragmatic** - When uncertain, say so; prefer conservative, realistic choices over optimistic assumptions.

---

## Quick Reference

### Creating a New Feature

1. **Create feature folder** in `src/app/features/{feature}/`
2. **Create feature module** - `{feature}.module.ts`
3. **Create routing module** - `{feature}-routing.module.ts`
4. **Create components** with `scp-` prefix and OnPush
5. **Create services** - API service and state service
6. **Create models** - TypeScript interfaces
7. **Add lazy loading** in `app-routing.module.ts`
8. **Write tests** - Component and service tests

### Common Patterns Checklist

- [ ] Component uses `scp-` selector prefix
- [ ] Component uses `ChangeDetectionStrategy.OnPush`
- [ ] Injected services/dependencies are `readonly` when not reassigned
- [ ] Subscriptions use `takeUntilDestroyed(this.destroyRef)` or async pipe
- [ ] New templates use `@if` / `@for` / `@switch` where applicable
- [ ] Reactive forms are typed (`FormGroup<T>`, `FormControl<T>`)
- [ ] Services return `Observable<T>`
- [ ] HTTP URLs come from ConfigService
- [ ] State uses BehaviorSubject pattern
- [ ] No explicit `any` types
- [ ] New components have a spec file with at least a "should create" test
- [ ] Unit tests exist for components and services

### Common Mistakes to Avoid

1. **Missing selector prefix** - Always use `scp-`
2. **Missing OnPush** - Always add change detection strategy
3. **Subscribing in services** - Return Observable, subscribe in component
4. **Dangling subscriptions** - Always clean up
5. **Mutating state** - Create new references for arrays/objects
6. **Hardcoded URLs** - Use ConfigService
7. **Using `any` type** - Define proper interfaces
