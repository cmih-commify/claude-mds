# BFF.Common Coding Practices

**Applies to:** Contributions to the `Titan.SingleCustomerPortal.BFF.Common` shared library

This document defines the standards for contributing code to the BFF.Common library. For general backend practices, see the [Global Backend Practices](../../Titan.SingleCustomerPortal/sharp-mccarthy/docs/coding-practices/backend-practices.md).

---

## When to Add Code to BFF.Common

### DO Add
- Utilities used by **2 or more** BFF projects
- Common HTTP client abstractions
- Authorization attributes and filters
- Middleware components
- Service integration clients (Accounts API, Billing API, etc.)
- Common DTOs shared across projects
- Extension methods for DI registration
- Logging wrappers and correlation services

### DO NOT Add
- Feature-specific business logic
- Code used by only one BFF project
- UI/frontend code
- API controllers
- Application-specific configuration

### Decision Checklist
Before adding code to BFF.Common:

- [ ] Is this used by 2+ BFF projects?
- [ ] Is this a cross-cutting concern?
- [ ] Is this stable enough to be shared?
- [ ] Does this have no feature-specific dependencies?

---

## Project Structure

```
Titan.SingleCustomerPortal.BFF.Common/
├── Authorization/
│   ├── Attributes/           # [RequiresAccountAccess], etc.
│   ├── Filters/              # Authorization filters
│   └── Handlers/             # Auth handlers
│
├── Clients/
│   ├── IApiClient.cs         # Generic HTTP client interface
│   ├── ApiClient.cs          # Implementation
│   └── RequestFactories/     # Request factory interfaces
│
├── Extensions/
│   ├── ServiceCollectionExtensions.cs
│   └── {Feature}Extensions.cs
│
├── Middleware/
│   ├── CorrelationIdMiddleware.cs
│   └── CommonHeadersMiddleware.cs
│
├── Models/
│   ├── Common/               # Shared DTOs
│   └── Responses/            # Common response types
│
├── Services/
│   ├── Logging/
│   │   ├── ICommonLogger.cs
│   │   └── CommonLogger.cs
│   ├── FeatureFlags/
│   │   ├── IFeatureFlaggingService.cs
│   │   └── FeatureFlaggingService.cs
│   └── Correlation/
│
└── Integration/
    ├── Accounts/             # Accounts API client
    ├── Billing/              # Billing API client
    └── Contacts/             # Contacts API client
```

---

## Coding Standards

### Interface-First Design

All public functionality MUST have an interface:

```csharp
// CORRECT - Interface defined
public interface IFeatureFlaggingService
{
    bool IsFeatureEnabled(string featureName, string tenantCode);
    Task<IEnumerable<FeatureFlag>> GetAllFlagsAsync();
}

public class FeatureFlaggingService : IFeatureFlaggingService
{
    // Implementation
}

// INCORRECT - No interface
public class FeatureFlaggingService  // Missing interface
{
    public bool IsFeatureEnabled(string featureName, string tenantCode) { }
}
```

### Extension Method Pattern for DI

All services MUST be registered via extension methods:

```csharp
public static class FeatureFlaggingExtensions
{
    public static IServiceCollection AddFeatureFlagging(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        services.Configure<FeatureFlaggingOptions>(
            configuration.GetSection("FeatureFlagging"));

        services.AddScoped<IFeatureFlaggingService, FeatureFlaggingService>();

        return services;
    }
}
```

### Use FluentResults for All Operations

All service methods that can fail MUST return `Result<T>`:

```csharp
public interface IDataService
{
    // CORRECT - Returns Result<T>
    Task<Result<Data>> GetDataAsync(string id);
    Task<Result> UpdateDataAsync(string id, UpdateRequest request);
    Task<Result<IEnumerable<Data>>> GetAllAsync();

    // INCORRECT - Returns raw type
    Task<Data> GetDataAsync(string id);  // No error handling
}
```

### Authorization Attributes

When creating authorization attributes:

```csharp
[AttributeUsage(AttributeTargets.Method | AttributeTargets.Class, AllowMultiple = false)]
public class RequiresAccountAccessAttribute : TypeFilterAttribute
{
    public RequiresAccountAccessAttribute(
        string accountReferenceParameterName = "accountReference",
        UserAccountRole[]? permittedRoles = null)
        : base(typeof(RequiresAccountAccessFilter))
    {
        Arguments = new object[]
        {
            accountReferenceParameterName,
            permittedRoles ?? Array.Empty<UserAccountRole>()
        };
    }
}
```

Key rules:
1. **Use `TypeFilterAttribute`** - Enables DI in filters
2. **Provide sensible defaults** - Minimize required parameters
3. **Support method and class targets**
4. **Document usage in XML comments**

### HTTP Client Pattern

```csharp
public interface IApiClient<TRequestFactory>
{
    Task<Result<T>> GetAsync<T>(string endpoint, CancellationToken ct = default);
    Task<Result<T>> PostAsync<T>(string endpoint, object body, CancellationToken ct = default);
    Task<Result<T>> PutAsync<T>(string endpoint, object body, CancellationToken ct = default);
    Task<Result> DeleteAsync(string endpoint, CancellationToken ct = default);
}

// Usage in consuming projects
public class AccountsService
{
    private readonly IApiClient<IAccountsRequestFactory> _client;

    public async Task<Result<Account>> GetAccountAsync(string accountRef)
    {
        return await _client.GetAsync<Account>($"/accounts/{accountRef}");
    }
}
```

---

## Versioning Guidelines

### Semantic Versioning

Follow semantic versioning (MAJOR.MINOR.PATCH):

| Change Type | Version Bump | Example |
|-------------|--------------|---------|
| Breaking change | MAJOR | Removing method, changing signature |
| New feature (backward compatible) | MINOR | Adding new method |
| Bug fix | PATCH | Fixing existing behavior |

### Breaking Changes

**Avoid breaking changes whenever possible.** When necessary:

1. **Mark old code as `[Obsolete]`** first
2. **Provide migration path** in obsolete message
3. **Wait one release cycle** before removal
4. **Document in CHANGELOG**

```csharp
[Obsolete("Use GetDataAsync(string id, CancellationToken ct) instead. Will be removed in v3.0.")]
public Task<Result<Data>> GetDataAsync(string id)
{
    return GetDataAsync(id, CancellationToken.None);
}

// New overload
public Task<Result<Data>> GetDataAsync(string id, CancellationToken ct = default)
{
    // Implementation
}
```

### Adding New Features

1. **Create interface first**
2. **Add extension method for registration**
3. **Write unit tests**
4. **Document with XML comments**
5. **Update library README if significant**

---

## Testing Requirements

### Test Coverage Requirements

- **All public interfaces** must have tests
- **All authorization attributes** must have tests
- **All extension methods** must have registration tests
- **Target 80%+ code coverage**

### Test Structure

```csharp
public class FeatureFlaggingServiceTests
{
    private readonly Mock<IOptions<FeatureFlaggingOptions>> _mockOptions;
    private readonly FeatureFlaggingService _sut;

    public FeatureFlaggingServiceTests()
    {
        _mockOptions = new Mock<IOptions<FeatureFlaggingOptions>>();
        _mockOptions.Setup(x => x.Value).Returns(new FeatureFlaggingOptions
        {
            Flags = new List<FeatureFlag>
            {
                new() { FeatureName = "TestFeature", DisabledFor = new[] { "tenant-1" } }
            }
        });

        _sut = new FeatureFlaggingService(_mockOptions.Object);
    }

    [Fact]
    public void IsFeatureEnabled_WhenFeatureExists_ReturnsTrue()
    {
        // Arrange
        var featureName = "TestFeature";
        var tenantCode = "tenant-2";

        // Act
        var result = _sut.IsFeatureEnabled(featureName, tenantCode);

        // Assert
        result.Should().BeTrue();
    }

    [Fact]
    public void IsFeatureEnabled_WhenDisabledForTenant_ReturnsFalse()
    {
        // Arrange
        var featureName = "TestFeature";
        var tenantCode = "tenant-1";

        // Act
        var result = _sut.IsFeatureEnabled(featureName, tenantCode);

        // Assert
        result.Should().BeFalse();
    }
}
```

### Extension Method Registration Tests

```csharp
public class ServiceCollectionExtensionsTests
{
    [Fact]
    public void AddFeatureFlagging_RegistersService()
    {
        // Arrange
        var services = new ServiceCollection();
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string>
            {
                ["FeatureFlagging:Flags:0:FeatureName"] = "Test"
            })
            .Build();

        // Act
        services.AddFeatureFlagging(configuration);
        var provider = services.BuildServiceProvider();

        // Assert
        var service = provider.GetService<IFeatureFlaggingService>();
        service.Should().NotBeNull();
        service.Should().BeOfType<FeatureFlaggingService>();
    }
}
```

---

## Documentation Standards

### XML Comments Required

All public APIs MUST have XML documentation:

```csharp
/// <summary>
/// Checks if a feature is enabled for the specified tenant.
/// </summary>
/// <param name="featureName">The name of the feature to check.</param>
/// <param name="tenantCode">The tenant code to check against disabled tenants.</param>
/// <returns>True if the feature is enabled for the tenant; otherwise, false.</returns>
/// <remarks>
/// Features are enabled by default unless explicitly disabled for a tenant.
/// If the feature doesn't exist, returns true (fail-open behavior).
/// </remarks>
/// <example>
/// <code>
/// var isEnabled = _featureFlaggingService.IsFeatureEnabled("RCS", "esendex-uk");
/// if (isEnabled)
/// {
///     // Show RCS feature
/// }
/// </code>
/// </example>
public bool IsFeatureEnabled(string featureName, string tenantCode);
```

### README Updates

When adding significant features:
1. Update the library's `CLAUDE.md`
2. Add usage example in Quick Start section
3. Update Key Components table

---

## Quick Reference

### Adding a New Service

1. **Create interface** in appropriate folder
2. **Create implementation**
3. **Create extension method** for DI
4. **Write unit tests** (80%+ coverage)
5. **Add XML documentation**
6. **Update CLAUDE.md** if significant

### Adding a New Authorization Attribute

1. **Create attribute class** inheriting `TypeFilterAttribute`
2. **Create filter class** implementing `IAsyncActionFilter`
3. **Write tests** for all authorization scenarios
4. **Document usage** in XML comments

### Adding a New API Client

1. **Create request factory interface** in `Clients/RequestFactories/`
2. **Create client extension method**
3. **Configure base URL and authentication**
4. **Write integration tests**
5. **Document in library README**

### Checklist Before PR

- [ ] Interface defined for all public functionality
- [ ] Extension method created for DI registration
- [ ] Unit tests written (80%+ coverage)
- [ ] XML documentation added
- [ ] No breaking changes (or properly documented)
- [ ] CLAUDE.md updated if significant change
