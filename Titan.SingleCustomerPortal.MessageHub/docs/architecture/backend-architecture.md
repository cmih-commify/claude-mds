# MessageHub Backend Architecture (BFF)

Message composition and sending backend built with .NET 8 Core.

## Project Structure

```
bff/src/
├── API/                          # Main ASP.NET Core Web API
│   ├── Controllers/
│   │   ├── Messages/
│   │   │   ├── MessagesController.cs
│   │   │   └── ShortUrlController.cs
│   │   ├── AttachmentController.cs
│   │   ├── BillingController.cs
│   │   ├── ChannelsController.cs
│   │   ├── ContactsController.cs
│   │   ├── DraftController.cs
│   │   ├── GroupsController.cs
│   │   ├── OtpController.cs
│   │   ├── RecipientsController.cs
│   │   ├── ScheduledController.cs
│   │   ├── SendingRulesController.cs
│   │   ├── TemplatesController.cs
│   │   ├── ThrottledController.cs
│   │   ├── TrialController.cs
│   │   └── Originator/
│   ├── Authorization/
│   │   └── TemplateIdValidationFilter.cs
│   └── Extensions/
├── Services/                     # Business logic layer
│   ├── Message/
│   │   ├── MessageAcceptance/    # Dispatch logic
│   │   ├── MessageQuery/         # Message retrieval
│   │   ├── Scheduling/           # Scheduled messages
│   │   ├── Throttle/             # Throttled sends
│   │   ├── Draft/                # Draft management
│   │   └── Common/
│   ├── Attachment/
│   ├── Billing/
│   ├── Contacts/
│   ├── Groups/
│   ├── Originator/
│   ├── Recipients/
│   ├── Sender/
│   ├── SendingRules/
│   └── Templates/
├── Titan.MessageAcceptanceAPI/   # Message dispatch service
├── Titan.MessageQuery/           # Message retrieval service
├── Titan.Scheduling/             # Scheduled message service
├── Titan.ShortUrl/               # URL shortening service
├── Titan.Templates/              # Template management
├── Titan.OriginatorService/      # Sender ID service
├── Titan.SendingRulesService/    # Sending rules
├── Titan.OptOuts/                # Opt-out management
├── Titan.Contacts/               # Contacts service
├── Titan.Groups/                 # Groups service
├── Titan.BillingAPI/             # Billing/cost estimation
└── Tests/
```

## Architectural Patterns

### Modular Microservices Design
- Each domain is a separate project
- Services expose interfaces (e.g., `IMessageAcceptanceService`, `ISchedulingService`)
- Clear separation between API controllers and business logic

### Dependency Injection
Extension methods in `Startup.cs`:
```csharp
services
    .AddAuthConfig()
    .AddMessageAcceptanceAPIConfig()
    .AddSchedulingService()
    .AddSendingRulesServiceConfig()
    .AddShortUrlApiConfig()
    .AddTemplatesConfig()
    .AddOriginatorServiceConfig()
    .AddOptOutsService()
    .AddBillingService()
    .AddMessageQueryService()
    .AddSalesForce()
    .AddPhoneNumberService();
```

## API Structure

### Key Controllers

| Controller | Route | Purpose |
|------------|-------|---------|
| `MessagesController` | `/api/accounts/{accountReference}/messages` | Send messages (simple, dynamic, bulk) |
| `ScheduledController` | `/api/accounts/{accountReference}/scheduled` | Scheduled message management |
| `ThrottledController` | `/api/accounts/{accountReference}/throttle` | Throttled send management |
| `DraftController` | `/api/accounts/{accountReference}/drafts` | Draft management |
| `TemplatesController` | `/api/accounts/{accountReference}/templates` | Template operations |
| `RecipientsController` | `/api/accounts/{accountReference}/recipients` | Recipient management |
| `GroupsController` | `/api/accounts/{accountReference}/groups` | Group management |
| `ContactsController` | `/api/accounts/{accountReference}/contacts` | Contact operations |
| `AttachmentController` | `/api/accounts/{accountReference}/attachments` | File attachments |
| `OriginatorController` | `/api/accounts/{accountReference}/originators` | Sender ID management |

### Messages Endpoints
```
POST /messages              - Send simple message (text/SMS)
POST /messages/dynamic      - Send dynamic message (with variables)
PATCH /messages/estimate    - Estimate throttle costs
POST /messages/throttle/draft - Save throttled send draft
POST /messages/previous     - Query previous messages
```

## Authentication & Authorization

### Multi-Tenant JWT Authentication
- Policy scheme routing by hostname
- Auth0 integration per tenant
- Fallback for Azure AppService domains

### Authorization Filters
- `[RequiresAccountAccess]` - Account-level access control
- `[ServiceFilter(typeof(TemplateIdValidationFilter))]` - Template role validation
- Roles: `Administrator`, `Standard`, `Developer`, `Template`

## External Service Integrations

| Service | Purpose |
|---------|---------|
| **Accounts API** | User/account management |
| **Message Acceptance** | Message dispatch |
| **Message Query** | Message retrieval |
| **Scheduling** | Scheduled sends |
| **Sending Rules** | Rule validation |
| **Short URL** | URL shortening |
| **Templates** | Template management |
| **Originator** | Sender ID validation |
| **OptOuts** | Opt-out checks |
| **Billing** | Cost estimation |
| **SalesForce** | CRM integration |

## Middleware Pipeline

1. Swagger (development)
2. UnhandledExceptionMiddleware
3. Forwarded Headers
4. Azure App Configuration refresh
5. CORS
6. Authentication
7. Authorization
8. Serilog Request Logging
9. Header Propagation
10. Health checks (`/health`)

## Configuration

### Key Settings (appsettings.Local.json)
- `TenantConfiguration` - Multi-tenant Auth0 settings
- `MessageAcceptanceApi` - Message dispatch endpoint
- `MessageQueryApi` - Message retrieval endpoint
- `SchedulingApi` - Scheduling service
- `SendingRulesServiceApi` - Sending rules
- `ShortUrlApi` - URL shortening
- `TemplatesApi` - Templates service
- `OriginatorApi` - Originator service
- `OptOutsApi` - Opt-outs service
- `BillingApi` - Billing service

## Logging & Monitoring

- **Serilog** - Console and File output
- **Datadog** - APM integration
- **Health Checks** - `/health` endpoint
- **Heartbeat** - Event Grid health signals

## Key Dependencies

- .NET 8.0
- FluentValidation.AspNetCore 10.3.4
- Microsoft.AspNetCore.Authentication.JwtBearer 8.0.4
- Microsoft.Azure.AppConfiguration.AspNetCore 5.0.0
- Refit (HTTP clients)
- Titan.SingleCustomerPortal.BFF.Common
