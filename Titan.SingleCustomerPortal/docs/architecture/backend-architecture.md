# Backend Architecture (BFF)

Single Customer Portal Backend-for-Frontend built with .NET 8 Core.

## Project Structure

```
bff/src/
├── API/                           # Main ASP.NET Core Web API
│   ├── Controllers/               # REST API endpoints
│   ├── UnhandledExceptionMiddleware.cs
│   ├── Startup.cs                 # DI and middleware configuration
│   └── appsettings.*.json         # Environment configurations
├── Services/                      # Core business logic layer
│   ├── *Repository.cs             # Data access abstractions
│   ├── *Service.cs                # Business services
│   └── *Mapper.cs                 # Model mappers
├── Titan.AccountsAPI/             # Accounts API client integration
├── Titan.BillingAPI/              # Billing API client integration
├── Titan.GatewayAPI/              # Gateway API client integration
├── Titan.OriginatorService/       # Sender ID management
├── Titan.SendingRulesService/     # Sending rules management
├── Titan.AutoResponseService/     # Auto-response configuration
├── Titan.Common/                  # Shared utilities and models
├── Gateway/                       # Local gateway management
├── Superset/                      # Analytics/BI integration
└── *.UnitTests/                   # Test projects
```

## Architectural Patterns

### Clean Architecture
Controllers → Services → Repositories → HTTP Clients (Refit)

### Repository Pattern
Interface-implementation pairs abstracting data access:
- `IAccountRepository` / `AccountRepository`
- `IBillingAccountRepository` / `BillingAccountRepository`
- `IAutoResponseRepository` / `AutoResponseRepository`

### HTTP-Based Data Access
No traditional database - all data fetched via Refit HTTP clients to downstream microservices.

## API Structure

### Key Controllers

| Controller | Base Route | Purpose |
|------------|------------|---------|
| `AccountController` | `/api/accounts/{accountReference}` | Account management |
| `BillingController` | `/api/accounts/{accountReference}/billing` | Billing operations |
| `ApiKeysController` | `/api/accounts/{accountReference}/api-keys` | API key management |
| `UserController` | `/api/user` | Current user operations |
| `UserManagementController` | `/api/accounts/{accountReference}/users` | User administration |
| `AutoResponseController` | `/api/{accountReference}/autoresponse` | Auto-response config |
| `SenderController` | `/api/accounts/{accountReference}/senders` | Sender ID management |
| `ForwardingRulesController` | `/api/accounts/{accountReference}/forwarding-rules` | Forwarding rules |

### Controller Locations
- `bff/src/API/Controllers/AccountController.cs`
- `bff/src/API/Controllers/Billing/BillingController.cs`
- `bff/src/API/Controllers/ApiKeysController.cs`
- `bff/src/API/Controllers/AutoResponseController.cs`

## Dependency Injection

### Extension Method Pattern
All services configured via `AddXxxConfig` extension methods in `Startup.cs`:

```csharp
services
    .AddAuthConfig(_configuration)
    .AddAccountsAPIConfig(_configuration)
    .AddBillingAPIConfig(_configuration)
    .AddGatewayApiConfig(_configuration)
    .AddOriginatorServiceCommonConfig(_configuration)
    .AddSendingRulesServiceConfig(_configuration)
    .AddAutoResponseServices(_configuration)
    .AddSupersetApiConfig(_configuration);
```

### Refit Client Registration
HTTP clients registered with Azure AD token authentication:

```csharp
services.AddRefitClient<IBillingHttpClient>(services => {
    var tokenService = services.GetRequiredService<ITokenRetrievalService>();
    return new RefitSettings() {
        AuthorizationHeaderValueGetter = (rq, ct) =>
            tokenService.GetToken(configuration["BillingApi:AzureApplicationIdUri"]!)
    };
})
.ConfigureHttpClient((s, c) => {
    c.BaseAddress = new Uri(configuration["BillingApi:BaseUrl"]!);
});
```

## Authentication

### Multi-Tenant JWT Authentication
Policy-based scheme selecting tenant by request host:

```csharp
builder.AddPolicyScheme("tenantSelector", "tenantSelector", options => {
    options.ForwardDefaultSelector = context => {
        return context.Request.Host.Host; // Tenant resolved by host
    };
});
```

### Tenant Configuration
Each tenant has dedicated Auth0 settings in `appsettings.*.json`:

```json
"TenantConfiguration": {
    "portal.local.esendex.com": {
        "Code": "esendex-uk",
        "Brand": "esendex",
        "Auth0": {
            "Authority": "https://auth-tst.esendex.co.uk",
            "Audience": "https://..."
        }
    }
}
```

## Authorization

### Roles
- `UserAccountRole.Administrator`
- `UserAccountRole.Standard`
- `UserAccountRole.Developer`
- `UserAccountRole.Ecommerce`

### Custom Attributes
- `[RequiresAccountAccess(permittedRoles: ...)]` - Role-based access
- `[TypeFilter(typeof(TenantAndAccountCapabilityAuthorizationFilter))]` - Capability-based

## External Integrations

| Service | Purpose | Auth Method |
|---------|---------|-------------|
| Accounts API | User/account management | Azure AD |
| Billing API | Payments, subscriptions, tariffs | Azure AD |
| Gateway API | API keys, SMPP, email-to-SMS | User ID header |
| Originator Service | Sender ID registration | Azure AD |
| Sending Rules Service | Sending rule management | Azure AD |
| Auto Response Service | Auto-response configuration | Azure AD |
| Superset | Analytics dashboards | Basic auth |
| SalesForce | CRM integration | OAuth 2.0 |
| Kong API Gateway | API gateway management | Token-based |

## Middleware Pipeline

Configured in `Startup.cs`:

1. Swagger (development)
2. `UnhandledExceptionMiddleware` - Exception handling with structured error responses
3. `AddCommonHeadersMiddleware` - Common header injection
4. Forwarded Headers - Proxy support
5. Azure App Configuration refresh
6. CORS
7. Authentication
8. Authorization
9. Serilog Request Logging
10. Header Propagation - Forward headers to downstream services
11. Health checks (`/health`)

### Exception Handling
`UnhandledExceptionMiddleware` handles:
- `DocumentsValidationException` → 400 Bad Request
- `HttpRequestException` → Preserves status code or 500
- Generic exceptions → 500 Internal Server Error

## Configuration Files

### appsettings.Local.json Structure
- `AzureAppConfig` - Azure App Configuration connection
- `CorsOrigins` - Allowed CORS origins
- `TenantConfiguration` - Multi-tenant Auth0 settings
- `AccountsApi`, `BillingApi`, `GatewayApi`, `OriginatorApi` - Service endpoints
- `FeatureFlagging` - Feature toggles
- `Serilog` - Logging configuration
- `DatadogSettings` - Monitoring
- `SalesForceAppConfig` - CRM integration

### Directory.Build.props
```xml
<NetVersion>net8.0</NetVersion>
<Nullable>enable</Nullable>
```

## Testing

- Unit tests: `bff/src/*.UnitTests/` projects
- Integration tests: `bff/src/API.IntegrationTests/`
- Test utilities: `bff/src/Tests.Tools/`

## Key Dependencies

- `Microsoft.AspNetCore.Authentication.JwtBearer` 8.0.4
- `FluentValidation.AspNetCore` 10.3.4
- `Refit` - Declarative HTTP clients
- `Swashbuckle.AspNetCore` 6.1.4 - Swagger/OpenAPI
- `Microsoft.Azure.AppConfiguration.AspNetCore` 5.0.0
