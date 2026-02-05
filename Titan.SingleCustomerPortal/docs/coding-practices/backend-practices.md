# Backend Coding Practices (.NET 8 BFF)

**Applies to:** All SCP Module Federation apps (Shell, MessageHub, Inbox, Contacts, Reports, TemplateManager)

This document defines the coding standards and patterns that Claude agents must follow when creating or modifying backend code in any SCP application.

---

## Project Organization

### Standard Structure
```
bff/src/
├── API/
│   ├── Controllers/           # Thin API controllers
│   ├── Extensions/            # DI registration extensions
│   ├── Validators/            # FluentValidation validators
│   ├── Middleware/            # Custom middleware
│   └── Program.cs             # Application entry point
│
├── Services/
│   ├── {Feature}/
│   │   ├── {Feature}Service.cs
│   │   ├── I{Feature}Service.cs
│   │   └── Models/            # DTOs and domain models
│   └── Extensions/            # Service DI registration
│
└── Titan.*/                   # External API client projects
    ├── I{Api}Client.cs        # Refit interface
    ├── Models/                # API response models
    └── Extensions/            # Client DI registration
```

### Naming Conventions
| Type | Convention | Example |
|------|------------|---------|
| Controllers | `{Feature}Controller` | `AccountsController` |
| Services | `{Feature}Service` | `AccountsService` |
| Interfaces | `I{Name}` | `IAccountsService` |
| Validators | `{Request}Validator` | `CreateAccountRequestValidator` |
| DTOs | `{Action}{Entity}Request/Response` | `GetAccountResponse` |
| Extensions | `{Feature}Extensions` | `AccountsExtensions` |

---

## Controller Conventions

### Standard Controller Template
```csharp
[ApiController]
[Route("api/[controller]")]
[Authorize(AuthenticationSchemes = TenantJwtPolicy.SchemeName)]
public class FeatureController : ControllerBase
{
    private readonly IFeatureService _featureService;
    private readonly ILogger<FeatureController> _logger;

    public FeatureController(
        IFeatureService featureService,
        ILogger<FeatureController> logger)
    {
        _featureService = featureService;
        _logger = logger;
    }

    [HttpGet("{id}")]
    [RequiresAccountAccess]
    public async Task<ActionResult<FeatureResponse>> GetById(string id)
    {
        var result = await _featureService.GetByIdAsync(id);

        if (result.IsFailed)
        {
            return NotFound();
        }

        return Ok(result.Value);
    }
}
```

### Key Rules
1. **Inherit from `ControllerBase`** - Not `Controller` (no view support needed)
2. **Use `[ApiController]` attribute** - Enables automatic model validation
3. **Use `[RequiresAccountAccess]`** - Custom attribute for account-level authorization
4. **Keep controllers thin** - Delegate all business logic to services
5. **Use `ActionResult<T>`** - Enables proper OpenAPI documentation
6. **Constructor injection** - All dependencies via constructor

### Authorization
```csharp
// Standard tenant JWT authentication
[Authorize(AuthenticationSchemes = TenantJwtPolicy.SchemeName)]

// Account-level access check (validates user belongs to account)
[RequiresAccountAccess]

// Combined example
[HttpPost]
[RequiresAccountAccess]
public async Task<ActionResult<CreateResponse>> Create([FromBody] CreateRequest request)
```

---

## Service Layer Patterns

### Service Interface
```csharp
public interface IFeatureService
{
    Task<Result<FeatureDto>> GetByIdAsync(string id);
    Task<Result<IEnumerable<FeatureDto>>> GetAllAsync();
    Task<Result<FeatureDto>> CreateAsync(CreateFeatureRequest request);
    Task<Result> UpdateAsync(string id, UpdateFeatureRequest request);
    Task<Result> DeleteAsync(string id);
}
```

### Service Implementation
```csharp
public class FeatureService : IFeatureService
{
    private readonly IFeatureApiClient _apiClient;
    private readonly ILogger<FeatureService> _logger;

    public FeatureService(
        IFeatureApiClient apiClient,
        ILogger<FeatureService> logger)
    {
        _apiClient = apiClient;
        _logger = logger;
    }

    public async Task<Result<FeatureDto>> GetByIdAsync(string id)
    {
        try
        {
            var response = await _apiClient.GetByIdAsync(id);
            return Result.Ok(MapToDto(response));
        }
        catch (ApiException ex) when (ex.StatusCode == HttpStatusCode.NotFound)
        {
            return Result.Fail<FeatureDto>("Feature not found");
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Error retrieving feature {FeatureId}", id);
            return Result.Fail<FeatureDto>("An error occurred");
        }
    }
}
```

### Key Rules
1. **Return `Result<T>`** - Use FluentResults for all operations
2. **Interface-first** - Define interface before implementation
3. **Single responsibility** - One service per feature/domain
4. **Dependency injection** - All dependencies via constructor
5. **Structured logging** - Use ILogger with structured parameters

---

## Authorization & Authentication

### Multi-Tenant JWT
```csharp
// In Program.cs or extension method
services.AddAuthentication()
    .AddJwtBearer(TenantJwtPolicy.SchemeName, options =>
    {
        // Configured per tenant via TenantConfiguration
    });
```

### RequiresAccountAccess Attribute
```csharp
// Applied to controller actions that need account-level access
[RequiresAccountAccess]
public async Task<ActionResult<Response>> Action()
{
    // User's account access is validated before this executes
}
```

### Accessing Current User
```csharp
// Get current user's account reference from claims
var accountReference = User.FindFirst("account_reference")?.Value;

// Get tenant code from claims
var tenantCode = User.FindFirst("tenant_code")?.Value;
```

---

## Validation (FluentValidation)

### Validator Structure
```csharp
public class CreateFeatureRequestValidator : AbstractValidator<CreateFeatureRequest>
{
    public CreateFeatureRequestValidator()
    {
        RuleFor(x => x.Name)
            .NotEmpty()
            .WithMessage("Name is required")
            .MaximumLength(100)
            .WithMessage("Name cannot exceed 100 characters");

        RuleFor(x => x.Email)
            .NotEmpty()
            .EmailAddress()
            .WithMessage("Valid email is required");

        RuleFor(x => x.PhoneNumber)
            .Must(BeValidPhoneNumber)
            .When(x => !string.IsNullOrEmpty(x.PhoneNumber))
            .WithMessage("Invalid phone number format");
    }

    private bool BeValidPhoneNumber(string phoneNumber)
    {
        // Custom validation logic
        return Regex.IsMatch(phoneNumber, @"^\+?[1-9]\d{1,14}$");
    }
}
```

### Registration
```csharp
// In DI configuration
services.AddValidatorsFromAssemblyContaining<CreateFeatureRequestValidator>();
```

### Key Rules
1. **One validator per request DTO**
2. **Use fluent syntax** - Chain validation rules
3. **Custom error messages** - Always provide meaningful messages
4. **Conditional validation** - Use `.When()` for optional fields
5. **Register from assembly** - Auto-discover validators

---

## HTTP Clients (Refit)

### Interface Definition
```csharp
public interface IFeatureApiClient
{
    [Get("/api/features/{id}")]
    Task<FeatureResponse> GetByIdAsync(string id);

    [Get("/api/features")]
    Task<IEnumerable<FeatureResponse>> GetAllAsync([Query] GetFeaturesRequest request);

    [Post("/api/features")]
    Task<FeatureResponse> CreateAsync([Body] CreateFeatureRequest request);

    [Put("/api/features/{id}")]
    Task UpdateAsync(string id, [Body] UpdateFeatureRequest request);

    [Delete("/api/features/{id}")]
    Task DeleteAsync(string id);
}
```

### Registration
```csharp
public static class FeatureApiExtensions
{
    public static IServiceCollection AddFeatureApi(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        var settings = configuration.GetSection("FeatureApi").Get<FeatureApiSettings>();

        services.AddRefitClient<IFeatureApiClient>()
            .ConfigureHttpClient(c => c.BaseAddress = new Uri(settings.BaseUrl))
            .AddHttpMessageHandler<TokenHandler>();

        return services;
    }
}
```

### Key Rules
1. **Interface-based** - Define all API calls as interface methods
2. **Use attributes** - `[Get]`, `[Post]`, `[Put]`, `[Delete]`, `[Body]`, `[Query]`
3. **Extension method registration** - `services.AddRefitClient<T>()`
4. **Token handling** - Use `TokenHandler` for API-to-API authentication
5. **Separate project** - Each external API in its own `Titan.*` project

---

## Error Handling (FluentResults)

### Result Pattern Usage
```csharp
// Success with value
return Result.Ok(value);

// Success without value
return Result.Ok();

// Failure with error message
return Result.Fail("Error message");

// Failure with typed error
return Result.Fail(new NotFoundError("Feature not found"));

// Failure with multiple errors
return Result.Fail(new List<IError> { error1, error2 });
```

### Controller Error Handling
```csharp
[HttpGet("{id}")]
public async Task<ActionResult<FeatureDto>> GetById(string id)
{
    var result = await _service.GetByIdAsync(id);

    if (result.IsFailed)
    {
        if (result.HasError<NotFoundError>())
        {
            return NotFound(result.Errors.First().Message);
        }

        if (result.HasError<ValidationError>())
        {
            return BadRequest(result.Errors.Select(e => e.Message));
        }

        return StatusCode(500, "An error occurred");
    }

    return Ok(result.Value);
}
```

### Custom Error Types
```csharp
public class NotFoundError : Error
{
    public NotFoundError(string message) : base(message) { }
}

public class ValidationError : Error
{
    public ValidationError(string message) : base(message) { }
}
```

---

## Dependency Injection

### Extension Method Pattern
```csharp
// In Extensions/FeatureExtensions.cs
public static class FeatureExtensions
{
    public static IServiceCollection AddFeatureServices(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        // Register services
        services.AddScoped<IFeatureService, FeatureService>();

        // Register validators
        services.AddValidatorsFromAssemblyContaining<CreateFeatureRequestValidator>();

        // Register HTTP clients
        services.AddFeatureApi(configuration);

        return services;
    }
}
```

### Registration in Program.cs
```csharp
var builder = WebApplication.CreateBuilder(args);

// Add feature services
builder.Services.AddFeatureServices(builder.Configuration);
builder.Services.AddAnotherFeatureServices(builder.Configuration);

var app = builder.Build();
```

### Key Rules
1. **Extension methods** - One `Add{Feature}` method per feature area
2. **IServiceCollection return** - Enable method chaining
3. **Accept IConfiguration** - For settings/options
4. **Scoped lifetime** - Default for services (per-request)
5. **Logical grouping** - Related services in same extension

---

## Logging Standards

### Structured Logging
```csharp
public class FeatureService : IFeatureService
{
    private readonly ILogger<FeatureService> _logger;

    public async Task<Result<FeatureDto>> GetByIdAsync(string id)
    {
        _logger.LogInformation("Retrieving feature {FeatureId}", id);

        try
        {
            var feature = await _repository.GetByIdAsync(id);
            _logger.LogInformation("Successfully retrieved feature {FeatureId}", id);
            return Result.Ok(feature);
        }
        catch (Exception ex)
        {
            _logger.LogError(ex, "Failed to retrieve feature {FeatureId}", id);
            return Result.Fail("Failed to retrieve feature");
        }
    }
}
```

### Log Levels
| Level | Usage |
|-------|-------|
| `Trace` | Detailed debugging (disabled in prod) |
| `Debug` | Development debugging |
| `Information` | Normal operations, key events |
| `Warning` | Unexpected but handled conditions |
| `Error` | Errors requiring investigation |
| `Critical` | Application failures |

### Key Rules
1. **Use structured logging** - Pass parameters, not string concatenation
2. **Include correlation IDs** - Via Serilog enrichment
3. **Log boundaries** - Log at service entry/exit for key operations
4. **Don't log PII** - Mask sensitive data
5. **Use appropriate levels** - Information for normal flow, Error for exceptions

---

## Testing Guidelines

### Unit Test Structure
```csharp
public class FeatureServiceTests
{
    private readonly Mock<IFeatureApiClient> _mockApiClient;
    private readonly Mock<ILogger<FeatureService>> _mockLogger;
    private readonly FeatureService _sut;

    public FeatureServiceTests()
    {
        _mockApiClient = new Mock<IFeatureApiClient>();
        _mockLogger = new Mock<ILogger<FeatureService>>();
        _sut = new FeatureService(_mockApiClient.Object, _mockLogger.Object);
    }

    [Fact]
    public async Task GetByIdAsync_WhenFeatureExists_ReturnsSuccess()
    {
        // Arrange
        var featureId = "test-id";
        var expectedFeature = new FeatureResponse { Id = featureId };
        _mockApiClient
            .Setup(x => x.GetByIdAsync(featureId))
            .ReturnsAsync(expectedFeature);

        // Act
        var result = await _sut.GetByIdAsync(featureId);

        // Assert
        result.IsSuccess.Should().BeTrue();
        result.Value.Id.Should().Be(featureId);
    }

    [Fact]
    public async Task GetByIdAsync_WhenNotFound_ReturnsFailure()
    {
        // Arrange
        var featureId = "non-existent";
        _mockApiClient
            .Setup(x => x.GetByIdAsync(featureId))
            .ThrowsAsync(new ApiException(null, null, null, HttpStatusCode.NotFound));

        // Act
        var result = await _sut.GetByIdAsync(featureId);

        // Assert
        result.IsFailed.Should().BeTrue();
    }
}
```

### Key Testing Rules
1. **Use xUnit** - Standard test framework
2. **Use Moq** - For mocking dependencies
3. **Use FluentAssertions** - For readable assertions
4. **AAA pattern** - Arrange, Act, Assert
5. **Test both success and failure paths**
6. **Name tests descriptively** - `Method_Scenario_ExpectedResult`

---

## Quick Reference

### Creating a New Feature

1. **Create Service Interface** in `Services/{Feature}/I{Feature}Service.cs`
2. **Create Service Implementation** in `Services/{Feature}/{Feature}Service.cs`
3. **Create Request/Response DTOs** in `Services/{Feature}/Models/`
4. **Create Validators** in `API/Validators/{Request}Validator.cs`
5. **Create Controller** in `API/Controllers/{Feature}Controller.cs`
6. **Create DI Extension** in `Services/Extensions/{Feature}Extensions.cs`
7. **Register in Program.cs** - `services.Add{Feature}Services(configuration)`
8. **Write Unit Tests** in test project

### Common Mistakes to Avoid

1. **Business logic in controllers** - Move to services
2. **Missing `[RequiresAccountAccess]`** - Required for account-scoped endpoints
3. **Not using `Result<T>`** - Always wrap service returns
4. **String concatenation in logs** - Use structured parameters
5. **Missing validators** - All request DTOs need validators
6. **Tight coupling** - Use interfaces for testability
