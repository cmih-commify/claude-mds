# TemplateManager Backend Architecture (BFF)

Template management backend built with .NET 8 Core, integrating with RichContent APIs.

## Project Structure

```
bff/src/
├── API/                          # ASP.NET Core Web API
│   ├── Controllers/
│   │   ├── TemplatesController.cs
│   │   ├── TagsController.cs
│   │   ├── FeatureFlagsController.cs
│   │   └── ClientSideConfigurationController.cs
│   ├── Models/
│   │   └── Templates/
│   │       ├── TemplatesRequest.cs
│   │       ├── TextTemplateViewModel.cs
│   │       ├── RichCardTemplateViewModel.cs
│   │       ├── SaveTextTemplateRequest.cs
│   │       └── SaveRichCardTemplateRequest.cs
│   ├── Validators/               # FluentValidation
│   ├── Extensions/
│   │   ├── ServiceCollectionExtensions.cs
│   │   └── Configuration/
│   │       ├── AuthConfiguration.cs
│   │       └── ServicesConfiguration.cs
│   ├── Services/
│   │   └── TemplatesApiClient.cs
│   └── TemplateManagerConfiguration.cs
├── Services/                     # Business logic
│   └── HttpClients/
│       └── ITemplatesHttpClient.cs  # Refit interface
├── Esendex/                      # RichContent integration
│   └── Services/
│       └── EsendexAccountService.cs
├── TemplateManager.Core/         # Domain models
├── IntegrationTests/
├── Services.UnitTests/
└── TestHelpers/
```

## Architectural Patterns

### Layered Architecture
Controllers → Services → HTTP Clients (Refit) → External APIs

### Dependency Injection
```csharp
services
    .AddRefitClient<ITemplatesHttpClient>()  // Templates API
    .AddScoped<ITemplatesApiClient, TemplatesApiClient>()
    .AddEsendexConfig()
    .AddFeatureFlagging()
    .AddCors()
    .AddFluentValidation()
    .AddSerilogEnrichers()
    .AddAzureAppConfiguration()
    .AddMemoryCache();
```

## API Structure

### Controllers

| Controller | Route | Purpose |
|------------|-------|---------|
| `TemplatesController` | `/api/{accountReference}/templates` | Template CRUD, locking, copying |
| `TagsController` | `/api/{accountReference}/tags` | Tag management |
| `FeatureFlagsController` | `/api/{accountReference}/feature-flags` | Feature flag retrieval |
| `ClientSideConfigurationController` | `/api/clientSideConfiguration` | Frontend configuration |

### Templates Endpoints
```
GET    /templates                    - List templates (paginated, filtered)
GET    /templates/{templateId}       - Get single template
POST   /templates/save/text          - Create/update text template
POST   /templates/save/rich-card     - Create/update RCS template
DELETE /templates/{templateId}       - Delete template
PATCH  /templates/{templateId}/lock  - Lock template
PATCH  /templates/{templateId}/unlock - Unlock template
PATCH  /templates/{templateId}/tags  - Save template tags
POST   /templates/{templateId}/copy  - Copy to multiple accounts
```

## Authentication & Authorization

### Multi-Tenant JWT Authentication
- Policy scheme for tenant resolution by hostname
- Auth0 integration per tenant
- Azure Front Door support

### Authorization
- `[Authorize]` - JWT validation
- `[RequiresAccountAccess]` - Account-level access
- `[TenantAndAccountCapabilityAuthorizationFilter]` - Templates capability

## External Service Integrations

| Service | Purpose |
|---------|---------|
| **RichContent Templates API** | Template CRUD operations |
| **RichContent Domain** | Domain models |
| **RichContent Gateway** | Gateway client |
| **RichContent Analytics** | Analytics client |
| **Azure App Configuration** | Dynamic configuration |
| **Azure Key Vault** | Secrets management |
| **Azure Table Storage** | Data persistence |

### Templates API (Refit)
```csharp
interface ITemplatesHttpClient {
    GET  /api/v1/tenant/{tenantCode}/account/{accountRef}/templates
    POST /api/v1/tenant/{tenantCode}/account/{accountRef}/templates
    // ... CRUD operations
}
```

## Middleware Pipeline

1. Azure App Configuration middleware
2. Swagger/OpenAPI documentation
3. Unhandled exception middleware
4. CORS
5. Authentication
6. Authorization
7. Serilog request logging
8. Health checks (`/health`)
9. Header propagation

## Configuration

### TemplateManagerConfiguration
```csharp
class TemplateManagerConfiguration {
    string Environment
    string EsendexInternalBaseURL
    string RichContentSecret
    string ChatStorageConnectionString
}
```

### Key Settings
- `TenantConfiguration` - Multi-tenant Auth0
- `TemplatesApi:BaseUrl` - Templates API endpoint
- `TemplatesApi:AzureApplicationIdUri` - Token scope
- `EsendexInternalBaseURL` - Esendex services
- `RichContentSecret` - API secret

## RichContent Integration

### Packages
- `RichContent.Domain` v1.0.342
- `RichContent.Templates.ClientLibrary` v2.0.205
- `RichContent.Gateway.ClientLibrary` v3.1.112
- `RichContent.Analytics.ClientLibrary` v1.2.181

### EsendexAccountService
- Retrieves user accounts from common repository
- Filters by X-Source header

## Key Dependencies

- .NET 8.0
- Azure.Data.Tables 12.5.0
- Azure.Identity 1.12.0
- Microsoft.AspNetCore.Authentication.JwtBearer 8.0.4
- Microsoft.AspNetCore.HeaderPropagation 8.0.4
- Microsoft.Azure.AppConfiguration.AspNetCore 5.0.0
- Refit (HTTP clients)
- FluentValidation
- Swashbuckle.AspNetCore 6.1.4
