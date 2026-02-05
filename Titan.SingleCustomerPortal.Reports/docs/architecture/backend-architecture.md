# Reports Backend Architecture (BFF)

Message reporting and analytics backend built with .NET 8 Core.

## Project Structure

```
bff/src/
├── API/                          # ASP.NET Core Web API
│   ├── Controllers/
│   │   ├── SentItemsController.cs
│   │   ├── BulkSendController.cs
│   │   ├── ReceivedItemsController.cs
│   │   ├── ScheduledMessagesController.cs
│   │   └── ShortUrlController.cs
│   ├── AuthConfigExtensions.cs
│   └── Startup.cs
├── Services/                     # Business logic layer
│   ├── MessageQueryRepository.cs
│   ├── MessageQueryService.cs
│   ├── Mappers/
│   │   ├── MessageStoreMessageMapper.cs
│   │   ├── SentItemsMapper.cs
│   │   └── BulkSendMapper.cs
│   └── CsvFormatters/
├── Titan.MessageStoreAPI/        # Message store client (Refit)
├── Titan.Scheduled/              # Scheduled messages
├── API.UnitTests/
├── Services.UnitTests/
└── IntegrationTests/
```

## Architectural Patterns

### Layered Architecture
Controllers → Services/Repository → External API clients (Refit)

### Mapper Pattern
- `IMapper<TSource, TDest>` interface
- Dedicated mapper implementations for DTO transformations

### Repository Pattern
- `IMessageQueryRepository` interface
- Async enumerable support for streaming CSV generation

### Cursor-Based Pagination
- `CursorPaginatedResult<T>` for responses
- `ContinuationToken` and `PageSize` in requests
- No total count (MQS v2 constraint)

## API Structure

### Controllers

| Controller | Route | Purpose |
|------------|-------|---------|
| `SentItemsController` | `/api/accounts/{accountReference}/sent-items` | Outbound messages |
| `BulkSendController` | `/api/accounts/{accountReference}/bulk-send` | Bulk message requests |
| `ReceivedItemsController` | `/api/accounts/{accountReference}/received-items` | Inbound messages |
| `ScheduledMessagesController` | `/api/accounts/{accountReference}/scheduled` | Future messages |
| `ShortUrlController` | `/api/accounts/{accountReference}/short-url` | Short URL tracking |

### Sent Items Endpoints
```
POST /sent-items          - Load messages with filters
POST /sent-items/download - CSV export
```

### Bulk Send Endpoints
```
POST /bulk-send                              - List requests
POST /bulk-send/download                     - Export request messages
GET  /bulk-send/request/{requestId}          - Request details
POST /bulk-send/request/{requestId}/messages - Messages in request
```

## Authentication & Authorization

### Multi-Tenant JWT Authentication
- Dynamic tenant selection via `TenantConfiguration`
- Policy scheme resolves tenant from request Host header
- Fallback for Azure App Service domains

### Authorization
- `[Authorize]` - JWT validation required
- `[RequiresAccountAccess]` - Role validation (Administrator, Standard, Template)

## External Service Integrations

| Service | Purpose |
|---------|---------|
| **Message Store API (MQS v2)** | Message retrieval with cursor pagination |
| **Scheduled Messages Service** | Scheduled message data |
| **Short URL Service** | URL tracking data |
| **Azure App Configuration** | Dynamic configuration |

### Message Store API (Refit)
```csharp
interface IMessageQueryHttpClient {
    GET /v1/public/requests           - List requests with cursor
    GET /v1/public/messages           - List messages with cursor
    GET /v1/public/request/{id}/messages - Messages in request
    GET /v1/public/request/{id}       - Request details
}
```

## Dependency Injection

```csharp
services
    .AddAuthConfig()
    .AddMessageQueryService()      // IMessageQueryRepository, IMessageQueryService
    .AddRefitClient<IMessageQueryHttpClient>()
    .AddCsvFormatters()            // CsvFormatter<T>
    .AddUTF8Encoder()
    .AddHealthChecks()
    .AddSwagger()
    .AddCors()
    .AddAzureAppConfiguration();
```

## CSV Export

### Streaming Generation
- `IAsyncEnumerable` for memory-efficient streaming
- Generic `CsvFormatter<T>` for type-safe formatting
- UTF-8 encoding with BOM

## Configuration

### Key Settings
- `TenantConfiguration` - Multi-tenant Auth0
- `MessageQueryApi:BaseUrl` - MQS connection
- `MessageQueryApi:AzureApplicationIdUri` - Token scope
- `ScheduledApi` - Scheduled messages endpoint
- `CorsOrigins` - Allowed origins

## Key Dependencies

- .NET 8.0
- Refit.Newtonsoft.Json
- Microsoft.AspNetCore.Authentication.JwtBearer 8.0.4
- Microsoft.Azure.AppConfiguration.AspNetCore 5.0.0
- Titan.SingleCustomerPortal.BFF.Common
