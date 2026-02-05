# Contacts Backend Architecture (BFF)

Contact management and opt-out handling backend built with .NET 8 Core.

## Project Structure

```
bff/src/
├── API/                          # ASP.NET Core Web API
│   ├── Controllers/
│   │   ├── ContactsController.cs
│   │   ├── GroupsController.cs
│   │   ├── OptOutsController.cs
│   │   ├── CustomFieldsController.cs
│   │   └── AccountContactsSettingsController.cs
│   ├── Extensions/
│   │   └── AuthConfigExtensions.cs
│   ├── Contacts/                 # Request/Response models
│   ├── Groups/                   # Request/Response models
│   └── UnhandledExceptionMiddleware.cs
├── Services/                     # Business logic (125 C# files)
│   ├── Contacts/                 # Contact CRUD
│   ├── Groups/                   # Group management
│   ├── CustomFields/             # Custom field operations
│   ├── OptOuts/                  # Opt-out management
│   ├── Common/                   # File parser, hash service
│   └── AccountContactsSettings/  # Account settings
├── Titan.OptOutsService/         # Dedicated opt-out service
├── API.UnitTests/
└── API.IntegrationTests/
```

## Architectural Patterns

### Layered Architecture
- Controllers → Services → External APIs
- Clear separation of concerns

### Dependency Injection
```csharp
services
    .AddAuthConfig()
    .AddCommonUtilsServiceConfig()
    .AddCommonAccountsAPIConfig()
    .AddHeartbeatConfig()
    .AddOptOutsServiceConfig()
    .AddCsvParserConfig()
    .AddUtilities()               // CSV file parser
    .AddFeatureFlagging()
    .AddPhoneNumberService()
    .AddLogger();
```

## API Structure

### Controllers

| Controller | Route | Purpose |
|------------|-------|---------|
| `ContactsController` | `/api/accounts/{accountReference}/contacts` | Contact CRUD, bulk import |
| `GroupsController` | `/api/accounts/{accountReference}/groups` | Group management |
| `OptOutsController` | `/api/accounts/{accountReference}/opt-outs` | Opt-out management |
| `CustomFieldsController` | `/api/accounts/{accountReference}/custom-fields` | Custom field config |
| `AccountContactsSettingsController` | `/api/accounts/{accountReference}/settings` | Account settings |

### Contacts Endpoints
```
POST   /contacts                           - Filter contacts
GET    /contacts/{id}                      - Get contact by ID
POST   /contacts (create)                  - Create contact
PUT    /contacts/{id}                      - Update contact
DELETE /contacts/{id}                      - Delete contact
POST   /contacts/bulk-file-content-preview - Preview import
POST   /contacts/bulk-file-content-validation - Validate import
POST   /contacts/bulk-import               - Execute bulk import
POST   /contacts/download                  - CSV export
```

### Groups Endpoints
```
POST   /groups                    - Query groups
GET    /groups                    - Get all groups
GET    /groups/{id}               - Get group by ID
POST   /groups (create)           - Create group
PUT    /groups/{id}               - Update group
DELETE /groups/{id}               - Delete group
PUT    /groups/{id}/contacts/add  - Add contacts to group
PUT    /groups/{id}/contacts/remove - Remove contacts
POST   /groups/download           - CSV export
```

### OptOuts Endpoints
```
GET    /opt-outs                          - Get all opt-outs
POST   /opt-outs/download                 - CSV export
POST   /opt-outs/bulk-file-content-preview - Preview import
POST   /opt-outs/bulk-import-validate     - Validate import
PUT    /opt-outs/bulk-import              - Execute import
PATCH  /opt-outs/bulk-delete              - Bulk delete
PATCH  /opt-outs/{id}/delete              - Single delete
POST   /opt-outs                          - Create opt-out
POST   /opt-outs/bulk-create              - Bulk create
```

## Authentication & Authorization

### Multi-Tenant JWT Authentication
- Tenant-specific Auth0 configuration
- Policy scheme for tenant resolution by hostname
- Azure Front Door support

### Authorization
- `[Authorize]` - JWT validation
- `[RequiresAccountAccess]` - Account-level access
- Roles: `Administrator`, `ContactManager`
- Read-only access for general users

## External Service Integrations

| Service | Purpose |
|---------|---------|
| **Accounts API** | User/account management |
| **OptOuts Service API** | Subscription opt-outs |
| **Azure App Configuration** | Dynamic configuration |
| **Datadog** | APM monitoring |
| **Rapid7** | Security events |
| **Azure Event Grid** | Heartbeat monitoring |

## Bulk Import

### CSV Parser Configuration
- Row limit: 100,000
- Preview before import
- Validation with error reporting
- Streaming processing

### Phone Number Validation
- Default dial code: 44 (UK)
- Feature flag: `AllowInvalidNumbers`
- Per-address subscription support

## Configuration

### Key Settings (appsettings.Local.json)
- `TenantConfiguration` - Multi-tenant Auth0
- `AccountsApi` - Account service endpoint
- `OptOutsServiceApi` - Opt-outs service
- `CsvParserService:RowLimit` - 100,000
- `DefaultPhoneNumberSettings:DialCode` - 44
- `FeatureFlagging` - AllowInvalidNumbers, PerAddressSubscription

## Key Dependencies

- .NET 8.0
- FluentValidation.AspNetCore 10.3.4
- Microsoft.AspNetCore.Authentication.JwtBearer 8.0.4
- Microsoft.Azure.AppConfiguration.AspNetCore 5.0.0
- Titan.SingleCustomerPortal.BFF.Common
