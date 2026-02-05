# UI Configuration Reference

Complete reference for Angular `config.json` files used by frontend applications.

## File Location
```
{REGION}/{ENVIRONMENT}/{APP}/ui/config.json
```

---

## Core Properties

| Property | Type | Description |
|----------|------|-------------|
| `production` | boolean | Production mode flag (usually `true` in all envs) |
| `environmentLabel` | string | Display label ("Dev", "Test", or "" for prod) |

---

## API Endpoints

### BFF URLs (Backend-for-Frontend)

| Property | Description | Token Pattern |
|----------|-------------|---------------|
| `shellBffUrl` | Shell API endpoint | `/#{shell.latestAppDeploy}#-shell/api` |
| `inboxBffUrl` | Inbox API endpoint | `/#{inbox.latestAppDeploy}#-inbox/api` |
| `contactsBffUrl` | Contacts API endpoint | `/#{contacts.latestAppDeploy}#-contacts/api` |
| `messageHubBffUrl` | Message Hub API endpoint | `/#{message-hub.latestAppDeploy}#-message-hub/api` |
| `reportsBffUrl` | Reports API endpoint | `/#{reports.latestAppDeploy}#-reports/api` |
| `templateManagerBffUrl` | Template Manager API endpoint | `/#{template-manager.latestAppDeploy}#-template-manager/api` |

**Example:**
```json
{
  "shellBffUrl": "/#{shell.latestAppDeploy}#-shell/api",
  "inboxBffUrl": "/#{inbox.latestAppDeploy}#-inbox/api"
}
```

---

## Module Federation

| Property | Description |
|----------|-------------|
| `baseUri` | Base path for static assets |
| `moduleFederationConfigUrl` | URL to module federation config |

**Example:**
```json
{
  "baseUri": "/shell/#{shell.latestVersion}#",
  "moduleFederationConfigUrl": "/shell/#{shell.latestVersion}#/assets/module-federation.config.json"
}
```

---

## Internationalization

| Property | Description |
|----------|-------------|
| `commonTranslationsUri` | Path to i18n translation files |

**Example:**
```json
{
  "commonTranslationsUri": "/shell/#{shell.latestVersion}#/assets/i18n"
}
```

---

## Analytics & Monitoring

### Google Analytics

| Property | Description | Environments |
|----------|-------------|--------------|
| `googleAnalyticsTrackingId` | GA tracking ID | prod only |
| `googleOptimizeTrackingId` | Google Optimize ID | prod only |
| `googleTagManagerContainerId` | GTM container | prod only |

**Example:**
```json
{
  "googleAnalyticsTrackingId": "UA-XXXXXXXX-X",
  "googleTagManagerContainerId": "GTM-XXXXXXX"
}
```

### Pendo

| Property | Description |
|----------|-------------|
| `pendoApiKey` | Pendo product analytics key |

### DataDog RUM

| Property | Description |
|----------|-------------|
| `dataDogRum.applicationId` | DataDog application ID |
| `dataDogRum.clientToken` | DataDog client token |
| `dataDogRum.site` | DataDog site (`datadoghq.eu`) |
| `dataDogRum.service` | Service name |
| `dataDogRum.env` | Environment label |
| `dataDogRum.version` | App version (use token) |

**Example:**
```json
{
  "dataDogRum": {
    "applicationId": "xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx",
    "clientToken": "pubxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx",
    "site": "datadoghq.eu",
    "service": "scp-shell",
    "env": "dev",
    "version": "#{shell.latestVersion}#"
  }
}
```

---

## Application Settings

| Property | Type | Description |
|----------|------|-------------|
| `refreshBalancePeriodSeconds` | number | Balance refresh interval |

---

## Superset Dashboards

| Property | Description |
|----------|-------------|
| `superset.baseUrl` | Superset instance URL |
| `superset.dashboards` | Dashboard slug mappings |

**Example:**
```json
{
  "superset": {
    "baseUrl": "https://superset.tf-dev.esendex.co.uk",
    "dashboards": {
      "overview": "overview-dashboard",
      "sms": "sms-analytics"
    }
  }
}
```

---

## Tenant Configuration

Array of tenant-specific settings resolved by hostname:

```json
{
  "tenantConfiguration": [
    {
      "key": "portal.tf-dev.esendex.co.uk",
      "auth0": {
        "domain": "auth-dev.esendex.co.uk",
        "clientId": "T0G84evN6iKgFwyccKV0RJzPWiSlJywZ",
        "audience": "https://commify-titan-scp-bff-dev-uksouth.azurewebsites.net/"
      },
      "config": {
        "culture": "en-gb",
        "currency": "GBP",
        "stripePublicKey": "pk_test_xxxxxxxxxx",
        "loginUrl": "https://portal.tf-dev.esendex.co.uk",
        "supportEmail": "support@esendex.com",
        "supportPhoneNumber": "+44 115 911 8888",
        "privacyUrl": "https://www.esendex.co.uk/privacy",
        "cookiesUrl": "https://www.esendex.co.uk/cookies",
        "termsAndConditionsUrl": "https://www.esendex.co.uk/terms"
      }
    }
  ]
}
```

### Tenant Auth0 Settings

| Property | Description |
|----------|-------------|
| `domain` | Auth0 tenant domain |
| `clientId` | Auth0 application client ID |
| `audience` | Auth0 API audience |

### Tenant Config Settings

| Property | Description |
|----------|-------------|
| `culture` | Locale code (e.g., `en-gb`, `de-de`) |
| `currency` | Currency code (e.g., `GBP`, `EUR`) |
| `stripePublicKey` | Stripe publishable key |
| `loginUrl` | Login redirect URL |
| `supportEmail` | Support email address |
| `supportPhoneNumber` | Support phone number |
| `privacyUrl` | Privacy policy link |
| `cookiesUrl` | Cookie policy link |
| `termsAndConditionsUrl` | Terms link |

---

## Full Example

```json
{
  "production": true,
  "environmentLabel": "Dev",
  "shellBffUrl": "/#{shell.latestAppDeploy}#-shell/api",
  "inboxBffUrl": "/#{inbox.latestAppDeploy}#-inbox/api",
  "contactsBffUrl": "/#{contacts.latestAppDeploy}#-contacts/api",
  "messageHubBffUrl": "/#{message-hub.latestAppDeploy}#-message-hub/api",
  "reportsBffUrl": "/#{reports.latestAppDeploy}#-reports/api",
  "templateManagerBffUrl": "/#{template-manager.latestAppDeploy}#-template-manager/api",
  "baseUri": "/shell/#{shell.latestVersion}#",
  "moduleFederationConfigUrl": "/shell/#{shell.latestVersion}#/assets/module-federation.config.json",
  "commonTranslationsUri": "/shell/#{shell.latestVersion}#/assets/i18n",
  "refreshBalancePeriodSeconds": 60,
  "dataDogRum": {
    "applicationId": "xxx",
    "clientToken": "pubxxx",
    "site": "datadoghq.eu",
    "service": "scp-shell",
    "env": "dev",
    "version": "#{shell.latestVersion}#"
  },
  "superset": {
    "baseUrl": "https://superset.tf-dev.esendex.co.uk",
    "dashboards": {}
  },
  "tenantConfiguration": [
    {
      "key": "portal.tf-dev.esendex.co.uk",
      "auth0": {
        "domain": "auth-dev.esendex.co.uk",
        "clientId": "xxxxx",
        "audience": "https://xxx.azurewebsites.net/"
      },
      "config": {
        "culture": "en-gb",
        "currency": "GBP",
        "stripePublicKey": "pk_test_xxx"
      }
    }
  ]
}
```
