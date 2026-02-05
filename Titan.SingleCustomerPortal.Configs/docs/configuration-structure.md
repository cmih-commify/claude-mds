# Configuration Structure

Organization and token patterns for the Single Customer Portal configuration repository.

## Repository Structure

```
Titan.SingleCustomerPortal.Configs/
├── UK/                              # United Kingdom region
│   ├── dev/                         # Development environment
│   │   ├── shell/
│   │   │   ├── bff/
│   │   │   │   └── appsettings.json
│   │   │   └── ui/
│   │   │       └── config.json
│   │   ├── inbox/
│   │   ├── contacts/
│   │   ├── message-hub/
│   │   ├── reports/
│   │   ├── template-manager/
│   │   └── module-federation.config.json
│   ├── test/                        # Testing environment
│   │   └── ... (same structure)
│   └── prod/                        # Production environment
│       └── ... (same structure)
│
└── EU/                              # European Union region
    ├── dev/
    ├── tst/                         # (abbreviated)
    └── prd/                         # (abbreviated)
```

---

## Naming Conventions

### Regions
| Region | Folder | Description |
|--------|--------|-------------|
| UK | `UK/` | United Kingdom (primary) |
| EU | `EU/` | European Union |

### Environments
| Environment | UK Folder | EU Folder | Description |
|-------------|-----------|-----------|-------------|
| Development | `dev/` | `dev/` | Development testing |
| Testing | `test/` | `tst/` | QA/UAT |
| Production | `prod/` | `prd/` | Live environment |

### Applications
| App Name | Description |
|----------|-------------|
| `shell` | Main orchestrator/shell application |
| `inbox` | Conversation/messaging module |
| `contacts` | Contact management module |
| `message-hub` | Message composition module |
| `reports` | Reporting and analytics module |
| `template-manager` | Template management module |

---

## File Types

### BFF Configuration (`bff/appsettings.json`)
.NET Core configuration for Backend-for-Frontend services.

See [BFF Config Reference](bff-config-reference.md) for full property documentation.

### UI Configuration (`ui/config.json`)
Angular runtime configuration for frontend applications.

See [UI Config Reference](ui-config-reference.md) for full property documentation.

### Module Federation (`module-federation.config.json`)
Shared configuration for Angular Module Federation remotes.

```json
[
  {
    "remoteName": "message_hub",
    "exposedModule": "./message-builder",
    "remoteEntry": "/message-hub/#{message-hub.latestVersion}#/remoteEntry.json",
    "routePath": "message-hub",
    "ngModuleName": "MessageBuilderModule",
    "configUrl": "/message-hub/#{message-hub.latestVersion}#/assets/config.json"
  }
]
```

---

## Token Replacement

### Token Format
```
#{app.property}#
```

### Available Tokens

| Token | Description | Example Value |
|-------|-------------|---------------|
| `#{shell.latestVersion}#` | Shell build version | `1.2.3+build.20240115.1` |
| `#{shell.latestAppDeploy}#` | Shell deployment slot | `app0` or `app1` |
| `#{inbox.latestVersion}#` | Inbox build version | `1.0.5+build.20240115.2` |
| `#{inbox.latestAppDeploy}#` | Inbox deployment slot | `app0` or `app1` |
| `#{contacts.latestVersion}#` | Contacts build version | `2.1.0+build.20240115.1` |
| `#{contacts.latestAppDeploy}#` | Contacts deployment slot | `app0` or `app1` |
| `#{message-hub.latestVersion}#` | Message Hub version | `1.3.2+build.20240115.1` |
| `#{message-hub.latestAppDeploy}#` | Message Hub slot | `app0` or `app1` |
| `#{reports.latestVersion}#` | Reports version | `1.1.0+build.20240115.1` |
| `#{reports.latestAppDeploy}#` | Reports deployment slot | `app0` or `app1` |
| `#{template-manager.latestVersion}#` | Template Manager version | `1.0.1+build.20240115.1` |
| `#{template-manager.latestAppDeploy}#` | Template Manager slot | `app0` or `app1` |

### Token Usage Examples

**BFF URL Path:**
```json
"shellBffUrl": "/#{shell.latestAppDeploy}#-shell/api"
```
Resolved: `/app0-shell/api`

**UI Assets Path:**
```json
"baseUri": "/shell/#{shell.latestVersion}#"
```
Resolved: `/shell/1.2.3+build.20240115.1`

**Module Federation Remote:**
```json
"remoteEntry": "/inbox/#{inbox.latestVersion}#/remoteEntry.json"
```
Resolved: `/inbox/1.0.5+build.20240115.2/remoteEntry.json`

---

## Environment Differences

### Development (dev)
- Analytics: Disabled
- DataDog: `"environment": "dev"`
- Stripe: Test keys (`pk_test_*`)
- Auth0: Dev domains (`auth-dev.*`)
- Environment Label: `"Dev"`

### Testing (test/tst)
- Analytics: Partially enabled
- DataDog: `"environment": "test"` or `"uat"`
- Stripe: Test keys
- Auth0: Test domains
- Environment Label: `"Test"` or `"Staging"`

### Production (prod/prd)
- Analytics: Fully enabled (GA, GTM, Pendo)
- DataDog: `"environment": "uk-prod"` or `"eu-prod"`
- Stripe: Live keys (`pk_live_*`)
- Auth0: Production domains
- Environment Label: `""` (empty)

---

## Multi-Tenant Configuration

Both UI and BFF configs support multiple tenants per environment:

### UI Tenant Array
```json
"tenantConfiguration": [
  {
    "key": "portal.tf-dev.esendex.co.uk",
    "auth0": {
      "domain": "auth-dev.esendex.co.uk",
      "clientId": "xxxxxxxxxxxxx"
    },
    "config": {
      "culture": "en-gb",
      "currency": "GBP"
    }
  },
  {
    "key": "portal.dev.textbomb.co.uk",
    "auth0": { ... },
    "config": { ... }
  }
]
```

### BFF Tenant Dictionary
```json
"TenantConfiguration": {
  "portal.tf-dev.esendex.co.uk": {
    "Code": "esendex-uk",
    "Brand": "esendex",
    "Auth0": {
      "Authority": "https://auth-dev.esendex.co.uk",
      "Audience": "https://..."
    }
  }
}
```

---

## Secrets Handling

### Placeholder Pattern
Sensitive values use angle bracket placeholders:
```json
"ApiKey": "<dev-api-key>",
"Password": "<user-password>"
```

These are replaced at deployment time from Azure Key Vault or variable groups.

### Azure AppConfig Integration
```json
"AzureAppConfig": {
  "Endpoint": "https://appcs-scp-dev-uk-xxxxx.azconfig.io",
  "UseAzureAppConfig": true
}
```

When `UseAzureAppConfig: true`, secrets are fetched from Azure App Configuration at runtime.

---

## File Counts

| Region | Environments | Apps | Config Types | Total Files |
|--------|--------------|------|--------------|-------------|
| UK | 3 | 6 | 2 + 1 shared | 39 |
| EU | 3 | 6 | 2 + 1 shared | 39 |
| **Total** | | | | **78** |
