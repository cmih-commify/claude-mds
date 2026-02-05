# MessageHub Frontend Architecture (SPA)

Angular 20 Module Federation remote for message composition and sending.

## Project Structure

```
ui/scp-app/src/
├── app/
│   ├── app.module.ts              # Root module
│   ├── app-routing.module.ts      # Root routing
│   ├── app.component.ts           # Root component
│   ├── app.service.ts             # App initialization
│   ├── material/                  # Material imports
│   ├── message-hub-common/        # Shared config & services
│   │   ├── message-hub-common.module.ts
│   │   ├── message-hub-config.service.ts
│   │   └── config.resolver.ts
│   ├── message-builder/           # Main feature module (EXPOSED)
│   │   ├── message-builder.module.ts
│   │   ├── message-builder-routing.module.ts
│   │   ├── components/
│   │   │   ├── compose/
│   │   │   ├── recipients/
│   │   │   ├── scheduling/
│   │   │   ├── attachment-modal/
│   │   │   ├── template-selection-modal/
│   │   │   ├── save-as-template-modal/
│   │   │   └── address-book-modal/
│   │   └── services/
│   └── common/                    # Shared testing utilities
├── assets/
│   └── config.json
├── styles/
├── main.ts                        # Federation bootstrap
├── bootstrap.ts                   # Angular bootstrap
└── polyfills.ts
```

## Module Federation

### Configuration (federation.config.js)
```javascript
name: 'message_hub'

exposes: {
  './message-builder': './src/app/message-builder/message-builder.module.ts'
}

shared: {
  '@angular/core': { singleton: true, strictVersion: true },
  '@angular/common': { singleton: true, strictVersion: true },
  '@angular/router': { singleton: true, strictVersion: true },
  // ... other Angular packages
  'rxjs': { singleton: true, strictVersion: true },
  '@ngx-translate/core': { singleton: true, strictVersion: false }
}

externals: [
  '@commify/titan-scp-components',
  '@commify/titan-scp-ui-common'
]
```

### Integration with Shell
- **Remote Name:** `message_hub`
- **Exposed Module:** `./message-builder`
- **Route Path:** `/message-hub`
- **Port:** 4201 (SSL)

## Key Modules

### MessageBuilderModule
Main feature module with 22+ components:
- `MessageBuilderComponent` - Main container
- `ComposeComponent` - Message composition
- `RecipientsComponent` - Recipient selection
- `SchedulingComponent` - Schedule/throttle options
- `AttachmentModalComponent` - File attachments
- `TemplateSelectionModalComponent` - Template picker
- `SaveAsTemplateModalComponent` - Save as template
- `AddressBookModalComponent` - Contact selection
- `ActiveAndScheduledComponent` - Scheduled/throttled messages

### Services (25+)
- **Message Services:** SimpleMessageService, BulkMessageService, DynamicMessageService
- **Voice Services:** VoiceSimpleMessageService, VoiceBulkMessageService, VoiceDynamicMessageService
- **Credit Services:** CreditsStrategyService, BulkCreditsService, SimpleCreditsService
- **Domain Services:** TemplatesService, OriginatorService, RecipientsService, GroupsService
- **Features:** AttachmentService, EncodingService, SendingRulesService, UrlShorteningDataService

## Routing Structure

### App Routing
```typescript
{
  path: '',
  redirectTo: 'send-message',
  pathMatch: 'full'
},
{
  path: 'send-message',
  loadChildren: () => MessageBuilderModule,
  canActivate: [VerifiedAccountOnlyGuard]
}
```

### Message Builder Routing
```
/send-message              → MessageBuilderComponent
/confirmation              → ConfirmationComponent
/add-recipients            → AddRecipientsComponent
/active-and-scheduled      → ActiveAndScheduledComponent
  ├── /scheduled-sends     → ScheduledComponent
  └── /throttled           → ThrottledComponent
```

## State Management

### Service-Based State (RxJS)
No NgRx - uses service-based state management:
- `MessageComposeStateService` - Message composition state
- `SelectedChannelService` - Communication channel state
- `ThrottledDataService` - Throttled send state
- `UrlShorteningDataService` - URL shortening state
- `TrialDataService` - Trial feature state

### Observable Patterns
- BehaviorSubject for component state
- shareReplay for caching
- takeUntilDestroyed for cleanup

## HTTP Communication

### Interceptors
```typescript
HTTP_INTERCEPTORS: [
  CorrelationIdInterceptor,  // Request tracing
  JwtInterceptor             // Auth token injection
]
```

### API Communication
- Base URL from `MessageHubConfigService`
- Pattern: `POST {baseUrl}/api/accounts/{accountReference}/{endpoint}`

## Build Configuration

### Angular.json
- **Builder:** `@angular-architects/native-federation:build`
- **Port:** 4201 (SSL)
- **Host:** portal.local.esendex.com

### Configurations
- `localProxy` - Local backend
- `devProxy` - Dev environment
- `localProxySsl` / `devProxySsl` - With SSL certificates

### Bundle Budgets
- Initial: 500KB warning / 2MB error
- Component styles: 9KB warning / 14KB error

## Testing

- **Framework:** Karma + Jasmine
- **Test Entry:** `src/test.ts`
- **Specs:** `.spec.ts` files in component directories

## Key Dependencies

- Angular: 20.3.9
- Angular Material: 20.2.11
- RxJS: 7.8.0
- @angular-architects/native-federation: 20.1.7
- @commify/titan-scp-components: 5.0.5
- @commify/titan-scp-ui-common: 4.0.10
- @ngx-translate/core: 16.0.3

## Code Quality

- ESLint with TypeScript support
- Prettier formatting
- Husky pre-commit hooks
- lint-staged for staged files
