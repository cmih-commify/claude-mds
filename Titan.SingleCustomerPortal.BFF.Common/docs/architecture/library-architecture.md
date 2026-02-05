# BFF.Common Library Architecture

Shared .NET library providing common utilities, services, and patterns for all Backend-for-Frontend projects.

## Overview

**Package:** `Titan.SingleCustomerPortal.BFF.Common`
**Framework:** .NET 8.0
**Published to:** MyGet (NuGet)

## Project Structure

```
Titan.SingleCustomerPortal.BFF.Common/
├── AccountsAPI/           # Accounts service integration
├── Attributes/            # Authorization attributes
├── Billing/               # Billing service integration
├── Common/                # Common DTOs and response models
├── Contacts/              # Contacts service integration
├── CsvParser/             # CSV parsing utilities
├── FeatureFlagging/       # Feature flag service
├── Heartbeat/             # Health check & event publishing
├── Logger/                # Common logger wrapper
├── Logging/               # Serilog configuration & middleware
├── Models/                # Domain models (Account, Tenant, User)
├── Originator/            # Originator service integration
├── PhoneNumber/           # Phone number configuration
├── SalesForce/            # Salesforce integration
├── SendingRules/          # Sending rules service integration
└── Utils/                 # HTTP helpers, middleware, extensions
```

## What This Library Provides

### 1. HTTP Client Abstraction

#### IApiClient<T> Interface
Generic HTTP client using Flurl with FluentResults pattern:
```csharp
public interface IApiClient<T> where T : IApiRequestFactory
{
    Task<Result<TResult>> GetAsync<TResult>(string url, ...);
    Task<Result<TResult>> PostAsync<TResult>(string url, object body, ...);
    Task<Result<TResult>> PutAsync<TResult>(string url, object body, ...);
    Task<Result<TResult>> PatchAsync<TResult>(string url, object body, ...);
    Task<Result> DeleteAsync(string url, ...);
}
```

#### Request Factory Pattern
```csharp
public interface IApiRequestFactory
{
    Task<IFlurlRequest> CreateRequestAsync();
}

public interface IRequestFactory
{
    Task<IFlurlRequest> CreateRequestAsync(
        string baseUrl,
        string azureApplicationIdUri,
        string cacheKey,
        Dictionary<string, string>? headers = null
    );
}
```

### 2. Authorization Attributes

#### [RequiresAccountAccess]
Verifies user has access to the specified account:
```csharp
[RequiresAccountAccess(permittedRoles: new[] {
    UserAccountRole.Administrator,
    UserAccountRole.Standard
})]
public async Task<IActionResult> GetData(string accountReference)
```

#### [TenantAndAccountCapabilityAuthorizationFilter]
Checks tenant and account capabilities:
```csharp
[TypeFilter(typeof(TenantAndAccountCapabilityAuthorizationFilter))]
public async Task<IActionResult> GetFeature()
```

### 3. Common Models

#### Domain Models
```csharp
// Account
Models/Account/
  - Account.cs
  - AccountType.cs
  - UserAccountRole.cs (Administrator, Standard, Developer, etc.)
  - ICommonAccountRepository.cs

// Tenant
Models/Tenant/
  - Tenant.cs
  - TenantSettings.cs
  - TenantLocale.cs
  - ICommonTenantRepository.cs
  - ICurrentTenantConfigAccessor.cs

// User
Models/User/
  - UserIdentifier.cs
  - ICurrentUserAccessor.cs
```

#### Response Models
```csharp
Common/
  - ApiResponse<T>           // Generic API response wrapper
  - ApiErrorResponse         // Error response with codes
  - PaginatedResult<T>       // Pagination wrapper
  - GenericError.cs          // Error model
```

### 4. Service Integration Clients

Pre-configured Refit clients for common services:

| Service | Interface | Purpose |
|---------|-----------|---------|
| Accounts API | `ICommonAccountsApiRequestFactory` | User/account management |
| Billing | `IBillingHttpClient` | Billing operations |
| Contacts | `IContactsHttpClient` | Contact queries |
| Originator | `IOriginatorHttpClient` | Sender ID validation |
| Sending Rules | `ISendingRulesHttpClient` | Sending rules |

### 5. Middleware Components

#### Security Headers Middleware
```csharp
// AddCommonHeadersMiddleware adds:
- Strict-Transport-Security
- Content-Security-Policy
- Referrer-Policy
- Feature-Policy
- X-Frame-Options: DENY
- X-Content-Type-Options: nosniff
```

#### Logging Middleware
```csharp
// LoggingEnricherMiddleware enriches logs with:
- UserId (from claims)
- ClientIP
- Correlation ID
```

#### HTTP Message Handlers
```csharp
- UserIdHeaderHandler      // Adds UserId header
- SubmittedAtHeaderHandler // Adds timestamp header
```

### 6. Extension Methods (DI Registration)

All services follow consistent extension pattern:
```csharp
services
    .AddCommonAccountsAPIConfig(configuration)
    .AddBillingServiceCommonConfig(configuration)
    .AddContactsServiceCommonConfig(configuration)
    .AddOriginatorServiceCommonConfig(configuration)
    .AddSendingRulesServiceCommonConfig(configuration)
    .AddCommonUtilsServiceConfig(configuration)
    .AddHeartbeatConfig(configuration)
    .AddFeatureFlagging(configuration)
    .AddCsvParserConfig(configuration)
    .AddLogger(configuration);
```

### 7. Mapper Pattern

Generic mapper interface for DTO transformations:
```csharp
public interface IMapper<out TResult, in TFrom>
{
    TResult MapFrom(TFrom src);
}
```

### 8. CSV Parser

```csharp
public interface ICsvParserService
{
    // Row limit validation
    // Column validation
    // File format validation
    // Encoding detection
}

// Custom exceptions:
- CsvParserException
- DuplicateHeaderException
- TooManyRowsException
- UnsupportedFileExtensionException
- ColumnMismatchException
```

### 9. Feature Flagging

```csharp
public interface IFeatureFlaggingService
{
    List<FeatureFlag> FeatureFlags { get; }
    bool IsFeatureDisabledFor(string featureName, string featureDisabledFor);
    bool IsFeatureEnabled(string featureName);
}
```

### 10. Logging

```csharp
public interface ICommonLogger<T>
{
    void LogError(Exception? ex, string message, params object?[] args);
    void LogWarning(Exception? ex, string message, params object?[] args);
    void LogInformation(Exception? ex, string message, params object?[] args);
    void LogDebug(Exception? ex, string message, params object?[] args);
}
```

### 11. Correlation ID Service

```csharp
public interface ICorrelationIdService
{
    string GetCorrelationId();  // From header or generates new
}
```

### 12. Salesforce Integration

```csharp
public interface ISalesForceService
{
    Task CreateCaseAsync(CustomSalesForceCase sfCase, string accountReference);
}
```

## Key Dependencies

- `Flurl.Http` 3.2.4 - HTTP client
- `Refit` - Declarative HTTP clients
- `FluentResults` 3.15.2 - Result pattern
- `Serilog` - Structured logging
- `CsvHelper` 31.0.4 - CSV parsing
- `Azure.Messaging.EventGrid` - Event publishing
- `LazyCache.AspNetCore` - Caching
- `NetCoreForce.Client` - Salesforce

## Established Patterns

### 1. Result Pattern
All service methods return `Result<T>` or `Result`:
```csharp
public async Task<Result<Account>> GetAccountAsync(string reference)
{
    // Returns Result.Ok(account) or Result.Fail(error)
}
```

### 2. Settings Pattern
Each service has corresponding settings class:
```csharp
public class AccountsApiSettings
{
    public string BaseUrl { get; set; }
    public string AzureApplicationIdUri { get; set; }
}
```

### 3. Repository Pattern
Common repository interfaces for data access:
```csharp
public interface ICommonAccountRepository
{
    Task<Account> GetAccountAsync(string reference);
}
```

### 4. Azure AD Authentication
Consistent token management:
```csharp
// Settings contain AzureApplicationIdUri
// TokenRetrievalService gets bearer tokens
// Tokens cached using configuration-based key
```

---

## What Should Be Added Here

### DO Add:
- **Cross-cutting utilities** used by 2+ BFF projects
- **Common service clients** for shared external APIs
- **Authorization attributes** and filters
- **Middleware components** (security, logging, etc.)
- **Common DTOs** and response models
- **Mapper interfaces** and base implementations
- **Configuration settings** classes
- **Extension methods** for DI registration
- **Common exceptions** and error handling
- **Validation helpers** (FluentValidation rules)

### DO NOT Add:
- **Feature-specific logic** (belongs in individual BFFs)
- **UI-related code** (belongs in UI.Common)
- **Database models** (keep in specific services)
- **Business rules** specific to one feature
- **API controllers** (belong in BFF projects)

## Future Development Recommendations

1. **Retry Policies** - Add Polly integration for circuit breaker/retry
2. **Rate Limiting** - Consistent rate limiting helpers
3. **API Versioning** - Centralized versioning strategy
4. **Request/Response Logging** - Structured logging for API calls
5. **Distributed Caching** - Redis abstraction
6. **Event Publishing** - Base event bus abstraction
7. **Telemetry** - Application Insights helpers
8. **Pagination Helper** - Utility for paginated requests
9. **Validation** - Shared FluentValidation setup
10. **Exception Mapping** - Centralized exception to response mapping
