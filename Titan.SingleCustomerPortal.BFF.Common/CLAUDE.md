# BFF.Common

Shared .NET library for all Backend-for-Frontend projects in the Single Customer Portal ecosystem.

## Architecture Documentation

- [Library Architecture](docs/architecture/library-architecture.md) - Full documentation of provided utilities
- [Coding Practices](docs/coding-practices.md) - Contribution guidelines for this library

## Overview

This library provides common utilities, services, and patterns used across all BFF projects:
- HTTP client abstractions (Flurl + FluentResults)
- Authorization attributes and filters
- Common models and DTOs
- Service integration clients (Accounts, Billing, Contacts, etc.)
- Middleware components
- Logging and correlation
- CSV parsing
- Feature flagging
- Salesforce integration

## Installation

```xml
<PackageReference Include="Titan.SingleCustomerPortal.BFF.Common" Version="1.0.x" />
```

## Quick Start

### Register Services
```csharp
services
    .AddCommonAccountsAPIConfig(configuration)
    .AddCommonUtilsServiceConfig(configuration)
    .AddHeartbeatConfig(configuration)
    .AddFeatureFlagging(configuration)
    .AddLogger(configuration);
```

### Use Authorization
```csharp
[RequiresAccountAccess(permittedRoles: new[] { UserAccountRole.Administrator })]
public async Task<IActionResult> GetData(string accountReference)
```

### Use HTTP Client
```csharp
public class MyService
{
    private readonly IApiClient<IMyRequestFactory> _client;

    public async Task<Result<Data>> GetDataAsync()
    {
        return await _client.GetAsync<Data>("/endpoint");
    }
}
```

## Key Components

| Component | Purpose |
|-----------|---------|
| `IApiClient<T>` | Generic HTTP client with Result pattern |
| `[RequiresAccountAccess]` | Account-level authorization |
| `[TenantAndAccountCapabilityAuthorizationFilter]` | Capability-based auth |
| `ICommonLogger<T>` | Logging wrapper |
| `IFeatureFlaggingService` | Feature flags |
| `ICsvParserService` | CSV parsing |
| `ICorrelationIdService` | Request correlation |
| `AddCommonHeadersMiddleware` | Security headers |

## When to Add Code Here

**DO Add:**
- Utilities used by 2+ BFF projects
- Common service clients
- Authorization helpers
- Middleware components
- Common DTOs and models
- Extension methods for DI

**DO NOT Add:**
- Feature-specific logic
- UI code
- Business rules for one feature
- API controllers
