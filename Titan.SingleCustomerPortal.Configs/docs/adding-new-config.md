# Adding New Configuration

Step-by-step guide for adding configuration for a new application or modifying existing configurations.

## Adding a New Application

### Step 1: Create Folder Structure

Create folders for all regions and environments:

```bash
# UK Region
mkdir -p UK/dev/your-app-name/bff
mkdir -p UK/dev/your-app-name/ui
mkdir -p UK/test/your-app-name/bff
mkdir -p UK/test/your-app-name/ui
mkdir -p UK/prod/your-app-name/bff
mkdir -p UK/prod/your-app-name/ui

# EU Region
mkdir -p EU/dev/your-app-name/bff
mkdir -p EU/dev/your-app-name/ui
mkdir -p EU/tst/your-app-name/bff
mkdir -p EU/tst/your-app-name/ui
mkdir -p EU/prd/your-app-name/bff
mkdir -p EU/prd/your-app-name/ui
```

### Step 2: Create UI Configuration

Create `ui/config.json` for each environment:

```json
{
  "production": true,
  "environmentLabel": "Dev",
  "yourAppBffUrl": "/#{your-app-name.latestAppDeploy}#-your-app-name/api",
  "shellBffUrl": "/#{shell.latestAppDeploy}#-shell/api",
  "baseUri": "/your-app-name/#{your-app-name.latestVersion}#",
  "commonTranslationsUri": "/your-app-name/#{your-app-name.latestVersion}#/assets/i18n",
  "dataDogRum": {
    "applicationId": "YOUR_DATADOG_APP_ID",
    "clientToken": "YOUR_DATADOG_CLIENT_TOKEN",
    "site": "datadoghq.eu",
    "service": "scp-your-app-name",
    "env": "dev",
    "version": "#{your-app-name.latestVersion}#"
  },
  "tenantConfiguration": [
    {
      "key": "portal.tf-dev.esendex.co.uk",
      "auth0": {
        "domain": "auth-dev.esendex.co.uk",
        "clientId": "YOUR_AUTH0_CLIENT_ID",
        "audience": "YOUR_AUTH0_AUDIENCE"
      },
      "config": {
        "culture": "en-gb",
        "currency": "GBP"
      }
    }
  ]
}
```

### Step 3: Create BFF Configuration

Create `bff/appsettings.json` for each environment:

```json
{
  "CorsOrigins": [
    "https://portal.local.esendex.com:4200",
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
        "Audience": "YOUR_AUTH0_AUDIENCE"
      },
      "Currency": "GBP",
      "Culture": "en-gb"
    }
  },
  "Serilog": {
    "MinimumLevel": {
      "Default": "Information"
    }
  },
  "DatadogSettings": {
    "ServiceName": "scp-your-app-name-bff",
    "Environment": "dev"
  },
  "FeatureFlagging": []
}
```

### Step 4: Add to Module Federation (if applicable)

If your app is a Module Federation remote, update `module-federation.config.json` in each environment:

```json
[
  // ... existing modules
  {
    "remoteName": "your_app_name",
    "exposedModule": "./your-module",
    "remoteEntry": "/your-app-name/#{your-app-name.latestVersion}#/remoteEntry.json",
    "routePath": "your-route-path",
    "ngModuleName": "YourModuleModule",
    "configUrl": "/your-app-name/#{your-app-name.latestVersion}#/assets/config.json"
  }
]
```

### Step 5: Create Pipeline Variables

In Azure DevOps, add to `pipeline-variables-{env}` groups:

```
your-app-name.latestVersion = 0.0.1
your-app-name.rollbackVersion = 0.0.0
your-app-name.latestAppDeploy = app0
```

---

## Adding a New Tenant

### Step 1: Update UI Config

Add tenant to `tenantConfiguration` array in each environment's `ui/config.json`:

```json
{
  "tenantConfiguration": [
    // ... existing tenants
    {
      "key": "portal.new-tenant.com",
      "auth0": {
        "domain": "auth-dev.new-tenant.com",
        "clientId": "NEW_CLIENT_ID",
        "audience": "NEW_AUDIENCE"
      },
      "config": {
        "culture": "en-gb",
        "currency": "GBP",
        "stripePublicKey": "pk_test_xxx",
        "loginUrl": "https://portal.new-tenant.com",
        "supportEmail": "support@new-tenant.com",
        "supportPhoneNumber": "+44 xxx xxx xxxx"
      }
    }
  ]
}
```

### Step 2: Update BFF Config

Add tenant to `TenantConfiguration` in each environment's `bff/appsettings.json`:

```json
{
  "TenantConfiguration": {
    // ... existing tenants
    "portal.new-tenant.com": {
      "Code": "new-tenant",
      "Brand": "new-tenant",
      "Auth0": {
        "Authority": "https://auth-dev.new-tenant.com",
        "Audience": "NEW_AUDIENCE"
      },
      "Currency": "GBP",
      "Culture": "en-gb",
      "BigLogoUrl": "https://cdn.example.com/new-tenant-logo.png",
      "SmallLogoUrl": "https://cdn.example.com/new-tenant-logo-small.png",
      "PrimaryColor300": "#1bb0b0",
      "SecondaryColor300": "#42145f",
      "Links": {
        "Privacy": "https://new-tenant.com/privacy",
        "Terms": "https://new-tenant.com/terms"
      }
    }
  }
}
```

### Step 3: Update CORS Origins

Add new tenant domain to CORS:

```json
{
  "CorsOrigins": [
    // ... existing origins
    "https://portal.new-tenant.com"
  ]
}
```

---

## Adding a New Environment

### Step 1: Copy Existing Environment

```bash
# Example: Adding staging
cp -r UK/dev UK/staging
```

### Step 2: Update Environment-Specific Values

For each config file, update:

- `environmentLabel`: `"Staging"`
- `dataDogRum.env`: `"staging"`
- API URLs with environment suffix
- Auth0 domains
- Azure resource endpoints

### Step 3: Create Variable Groups

In Azure DevOps:
1. Create `environment-variables-staging`
2. Create `pipeline-variables-staging`
3. Add app version variables

### Step 4: Update CD Pipeline

Add new stage to `cd-pipeline.yaml`:

```yaml
- stage: Staging
  dependsOn: Dev
  variables:
    - group: rgl-uksouth-staging-scp
    - group: environment-variables-staging
    - group: pipeline-variables-staging
  # ... deployment jobs
```

---

## Adding New API Integration

### Step 1: Add to BFF Config

```json
{
  "NewServiceApi": {
    "BaseUrl": "https://new-service-dev.example.com",
    "AzureApplicationIdUri": "api://new-service-dev"
  }
}
```

### Step 2: Update Per Environment

| Environment | Base URL Pattern |
|-------------|------------------|
| dev | `*-dev.*` |
| test | `*-test.*` or `*-uat.*` |
| prod | Production URL (no suffix) |

---

## Adding Feature Flags

```json
{
  "FeatureFlagging": [
    {
      "FeatureName": "NewFeature",
      "DisabledFor": []
    }
  ]
}
```

To disable for specific tenants:
```json
{
  "FeatureName": "NewFeature",
  "DisabledFor": ["tenant-code-1", "tenant-code-2"]
}
```

---

## Checklist

### New Application
- [ ] Created folder structure for all regions/environments
- [ ] Created UI config.json files
- [ ] Created BFF appsettings.json files
- [ ] Updated module-federation.config.json (if applicable)
- [ ] Created pipeline variables
- [ ] Tested token replacement

### New Tenant
- [ ] Added to UI tenantConfiguration array
- [ ] Added to BFF TenantConfiguration dictionary
- [ ] Added domain to CORS origins
- [ ] Configured Auth0 application
- [ ] Added branding assets

### New Environment
- [ ] Copied config files from similar environment
- [ ] Updated all environment-specific values
- [ ] Created Azure DevOps variable groups
- [ ] Updated CD pipeline stages

---

## Common Mistakes

1. **Forgetting EU region** - Always update both UK and EU
2. **Wrong token format** - Use `#{app.property}#` not `${app.property}`
3. **Missing CORS origin** - Add new domains to CorsOrigins array
4. **Inconsistent tenant keys** - Domain in UI `key` must match BFF dictionary key
5. **Wrong environment abbreviation** - EU uses `tst`/`prd`, not `test`/`prod`
