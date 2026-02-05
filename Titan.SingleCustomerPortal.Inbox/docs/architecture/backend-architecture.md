# Inbox Backend Architecture (BFF)

Conversational messaging backend built with .NET 8 Core, featuring real-time SignalR communication.

## Project Structure

```
bff/src/
├── API/                    # HTTP API layer & Controllers
│   ├── Controllers/
│   │   ├── ConversationsController.cs
│   │   ├── MessagesController.cs
│   │   ├── ContactsController.cs
│   │   ├── ChannelsController.cs
│   │   ├── PresenceController.cs
│   │   ├── FileHostingController.cs
│   │   ├── TemplatesController.cs
│   │   └── TeamsController.cs
│   └── Extensions/
├── Business/               # Business logic layer
├── Data/                   # Data access layer (EF Core, Dapper)
├── Services/               # Core shared services
├── Common/                 # Shared models, constants
├── Communication/          # SignalR hub configuration
├── Esendex/                # External Esendex integration
├── Extensions/             # DI extensions
└── Tests/
```

## Architectural Patterns

### Clean Architecture with CQRS-inspired patterns
- **API Layer** → Receives HTTP requests, performs authorization
- **Business Layer** → Implements domain logic via services
- **Data Layer** → Entity Framework Core & Dapper for PostgreSQL
- **Common Layer** → Shared value objects, error constants

### Real-Time Communication
- **SignalR Hub** at `/api/inboxhub`
- User presence tracking
- Real-time message updates
- Conversation state synchronization

## API Structure

### Key Controllers

| Controller | Route | Purpose |
|------------|-------|---------|
| `ConversationsController` | `/api/v1/{accountReference}/conversations` | List, get, mark read/unread |
| `MessagesController` | `/api/v1/{accountReference}/messages` | Message CRUD |
| `ContactsController` | `/api/v1/{accountReference}/contacts` | Contact management |
| `ChannelsController` | `/api/v1/{accountReference}/channels` | Channel operations |
| `PresenceController` | `/api/v1/{accountReference}/presence` | User presence tracking |
| `FileHostingController` | `/api/v1/{accountReference}/hostfile` | File upload/hosting |
| `TemplatesController` | `/api/v1/{accountReference}/templates` | Template management |
| `TeamsController` | `/api/v1/{accountReference}/teams` | Team management |

### Conversations Endpoints
```
GET  /conversations                  - List conversations
GET  /conversations/{conversationId} - Get specific conversation
PATCH /conversations                 - Mark as read/unread
```

## Authentication & Authorization

### Multi-Tenant JWT Authentication
- Tenant-specific Auth0 settings
- Policy scheme for tenant resolution by hostname
- JWT token validation with custom claims

### Authorization
- `[RequiresAccountAccess]` - Account-level authorization
- `[TenantAndAccountCapabilityAuthorizationFilter]` - Capability: `ConversationsBasic`
- Tenant isolation via `ICurrentTenantConfigAccessor`

## Database

- **Type:** PostgreSQL
- **ORM:** Entity Framework Core 8.0.5 with Npgsql
- **Query:** Dapper for complex queries
- **Caching:** Redis

## External Service Integrations

| Service | Purpose |
|---------|---------|
| **Azure SignalR** | Real-time messaging |
| **Azure Service Bus** | Message queue ("read" queue) |
| **Azure Storage Blobs** | File hosting |
| **Azure Event Grid** | Conversation events publishing |
| **Azure Key Vault** | Secrets management |
| **Message Query API** | Message retrieval |
| **Accounts API** | User/account management |
| **RichContent Templates** | Template rendering |
| **Datadog** | APM monitoring |
| **Rapid7** | Security event collection |

## Dependency Injection

```csharp
services
    .AddConfigModels()
    .AddSupportingServices()
    .AddTimeServiceSupport()
    .AddDataAccessServices()
    .AddBusinessServices()
    .AddValidators()
    .AddAzureAppConfiguration()
    .AddAuthConfig()
    .AddEsendexConfig()
    .AddServiceBusServices()
    .AddSendingRulesServiceCommonConfig()
    .AddContactsServiceCommonConfig()
    .AddFeatureFlagging()
    .AddSignalRConfiguration();
```

## Middleware Pipeline

1. Swagger (development)
2. Unhandled Exception Middleware
3. Azure App Configuration refresh
4. CORS
5. Authentication
6. Authorization
7. Serilog Request Logging
8. SignalR Hub mapping (`/api/inboxhub`)
9. Health checks (`/health`)

## Configuration

### Key Settings
- `ConnectionStrings:ConversationsDb` - PostgreSQL connection
- `Redis` - Cache connection
- `ServiceBus` - Azure Service Bus
- `SignalR` - Azure SignalR connection
- `EventGrid` - Event publishing
- `MessageQueryApi` - Message retrieval
- `AccountsApi` - Account management
- `TenantConfiguration` - Multi-tenant Auth0

## Key Dependencies

- .NET 8.0
- Entity Framework Core 8.0.5 (Npgsql)
- Dapper
- Microsoft.AspNetCore.SignalR
- Azure.Messaging.ServiceBus
- RichContent.Templates.ClientLibrary
- Serilog
