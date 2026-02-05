# BFF Configuration Reference

Complete reference for .NET `appsettings.json` files used by Backend-for-Frontend services.

## File Location
```
{REGION}/{ENVIRONMENT}/{APP}/bff/appsettings.json
```

---

## Core Settings

### CORS
```json
{
  "CorsOrigins": [
    "https://portal.local.esendex.com:4200",
    "https://portal.tf-dev.esendex.co.uk"
  ]
}
```

### Azure App Configuration
```json
{
  "AzureAppConfig": {
    "Endpoint": "https://appcs-scp-dev-uk-xxxxx.azconfig.io",
    "UseAzureAppConfig": true
  }
}
```

---

## Authentication

### Tenant Configuration (Multi-Tenant Auth0)

```json
{
  "TenantConfiguration": {
    "portal.tf-dev.esendex.co.uk": {
      "Code": "esendex-uk",
      "Brand": "esendex",
      "Auth0": {
        "Authority": "https://auth-dev.esendex.co.uk",
        "Audience": "https://commify-titan-scp-bff-dev-uksouth.azurewebsites.net/"
      },
      "Currency": "GBP",
      "Culture": "en-gb",
      "TimeZone": "GMT",
      "BigLogoUrl": "https://cdn.example.com/logo.png",
      "SmallLogoUrl": "https://cdn.example.com/logo-small.png",
      "PrimaryColor100": "#086565",
      "PrimaryColor300": "#1bb0b0",
      "SecondaryColor300": "#42145f",
      "Links": {
        "Privacy": "https://www.esendex.co.uk/privacy",
        "Cookies": "https://www.esendex.co.uk/cookies",
        "Terms": "https://www.esendex.co.uk/terms",
        "Support": "https://www.esendex.co.uk/support",
        "Contact": "https://www.esendex.co.uk/contact"
      },
      "SupportEmail": "support@esendex.com",
      "SupportPhoneNumber": "+44 115 911 8888",
      "SalesEmail": "sales@esendex.com",
      "SalesPhoneNumber": "+44 115 911 8889",
      "StripePublishableKey": "pk_test_xxxxx"
    }
  }
}
```

### Tenant Properties

| Property | Description |
|----------|-------------|
| `Code` | Tenant identifier code |
| `Brand` | Brand name |
| `Auth0.Authority` | Auth0 issuer URL |
| `Auth0.Audience` | Auth0 API audience |
| `Currency` | ISO currency code |
| `Culture` | Locale code |
| `TimeZone` | Time zone identifier |
| `*LogoUrl` | Branding logo URLs |
| `*Color*` | Brand color palette |
| `Links.*` | Legal/support page URLs |
| `*Email`, `*PhoneNumber` | Contact information |
| `StripePublishableKey` | Stripe public key |

---

## API Integrations

### Accounts API
```json
{
  "AccountsApi": {
    "BaseUrl": "https://accounts-api-dev.example.com",
    "AzureApplicationIdUri": "api://accounts-api-dev"
  }
}
```

### Billing API
```json
{
  "BillingApi": {
    "BaseUrl": "https://billing-api-dev.example.com",
    "AzureApplicationIdUri": "api://billing-api-dev"
  }
}
```

### Common API Settings

| Service | Config Key | Purpose |
|---------|------------|---------|
| Accounts | `AccountsApi` | User/account management |
| Billing | `BillingApi` | Payments, subscriptions |
| Gateway | `GatewayApi` | API keys, SMPP |
| Kong | `KongApi` | API gateway management |
| Admin | `AdminApi` | Administrative functions |
| Auto Response | `AutoResponseServiceApi` | Auto-response rules |
| Sending Rules | `SendingRulesServiceApi` | Sending rules |
| Originator | `OriginatorApi` | Sender ID management |
| Sender ID | `SenderIdService` | Sender registration |
| Superset | `SupersetApi` | Analytics dashboards |
| Message Query | `MessageQueryApi` | Message retrieval |
| Message Acceptance | `MessageAcceptanceApi` | Message dispatch |
| Scheduling | `SchedulingApi` | Scheduled messages |
| Short URL | `ShortUrlApi` | URL shortening |
| Templates | `TemplatesApi` | Template management |
| OptOuts | `OptOutsServiceApi` | Opt-out management |

---

## Logging (Serilog)

```json
{
  "Serilog": {
    "MinimumLevel": {
      "Default": "Information",
      "Override": {
        "Microsoft": "Warning",
        "Microsoft.Hosting.Lifetime": "Information",
        "System": "Warning"
      }
    },
    "WriteTo": [
      { "Name": "Console" },
      {
        "Name": "File",
        "Args": {
          "path": "logs/app-.log",
          "rollingInterval": "Day"
        }
      }
    ],
    "Enrich": ["FromLogContext", "WithMachineName"]
  }
}
```

---

## Monitoring (DataDog)

```json
{
  "DatadogSettings": {
    "ServiceName": "scp-shell-bff",
    "Environment": "dev",
    "Version": "1.0.0",
    "AgentHost": "localhost",
    "AgentPort": 8126
  }
}
```

---

## Feature Flags

```json
{
  "FeatureFlagging": [
    {
      "FeatureName": "RCS",
      "DisabledFor": ["DE", "AU"]
    },
    {
      "FeatureName": "Voice",
      "DisabledFor": []
    }
  ]
}
```

| Property | Description |
|----------|-------------|
| `FeatureName` | Feature identifier |
| `DisabledFor` | List of tenant codes where disabled |

---

## Connection Strings

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Server=...;Database=...;",
    "Redis": "redis-cache.example.com:6380,ssl=True"
  }
}
```

---

## Event Grid / Service Bus

```json
{
  "EventGrid": {
    "Endpoint": "https://eventgrid-topic.example.com/api/events",
    "AccessKey": "<access-key>"
  },
  "ServiceBus": {
    "ConnectionString": "Endpoint=sb://...",
    "QueueName": "scp-events"
  }
}
```

---

## Salesforce Integration

```json
{
  "SalesForce": {
    "LoginUrl": "https://login.salesforce.com",
    "ClientId": "<client-id>",
    "ClientSecret": "<client-secret>",
    "Username": "<username>",
    "Password": "<password>",
    "SecurityToken": "<security-token>"
  }
}
```

---

## Rapid7 (Security Events)

```json
{
  "Rapid7": {
    "EventHubConnectionString": "Endpoint=sb://...",
    "EventHubName": "security-events"
  }
}
```

---

## Application Insights

```json
{
  "ApplicationInsights": {
    "ConnectionString": "InstrumentationKey=xxx;..."
  }
}
```

---

## Full Example

```json
{
  "CorsOrigins": [
    "https://portal.tf-dev.esendex.co.uk"
  ],
  "AzureAppConfig": {
    "Endpoint": "https://appcs-scp-dev-uk-xxxxx.azconfig.io",
    "UseAzureAppConfig": true
  },
  "TenantConfiguration": {
    "portal.tf-dev.esendex.co.uk": {
      "Code": "esendex-uk",
      "Brand": "esendex",
      "Auth0": {
        "Authority": "https://auth-dev.esendex.co.uk",
        "Audience": "https://xxx.azurewebsites.net/"
      },
      "Currency": "GBP",
      "Culture": "en-gb"
    }
  },
  "AccountsApi": {
    "BaseUrl": "https://accounts-api-dev.example.com",
    "AzureApplicationIdUri": "api://accounts-api-dev"
  },
  "BillingApi": {
    "BaseUrl": "https://billing-api-dev.example.com",
    "AzureApplicationIdUri": "api://billing-api-dev"
  },
  "Serilog": {
    "MinimumLevel": {
      "Default": "Information"
    }
  },
  "DatadogSettings": {
    "ServiceName": "scp-shell-bff",
    "Environment": "dev"
  },
  "FeatureFlagging": []
}
```

---

## Environment-Specific Values

| Setting | Dev | Test | Prod |
|---------|-----|------|------|
| Auth0 Domain | `auth-dev.*` | `auth-test.*` or `auth.*` | `auth.*` |
| DataDog Env | `dev` | `test`/`uat` | `uk-prod`/`eu-prod` |
| Stripe Key | `pk_test_*` | `pk_test_*` | `pk_live_*` |
| Log Level | `Debug` | `Information` | `Warning` |
| API URLs | `-dev-` suffix | `-test-` suffix | Production URLs |
