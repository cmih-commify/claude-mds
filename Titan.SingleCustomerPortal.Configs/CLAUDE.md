# SCP Configs

Configuration repository for Single Customer Portal applications across all regions and environments.

## Documentation

- [Configuration Structure](docs/configuration-structure.md) - Repository organization and tokens
- [UI Config Reference](docs/ui-config-reference.md) - Angular config.json properties
- [BFF Config Reference](docs/bff-config-reference.md) - .NET appsettings.json properties
- [Adding New Config](docs/adding-new-config.md) - Step-by-step guides

## Repository Structure

```
{REGION}/{ENVIRONMENT}/{APP}/{bff|ui}/config.json
```

### Regions
- `UK/` - United Kingdom
- `EU/` - European Union

### Environments
| Region | Development | Testing | Production |
|--------|-------------|---------|------------|
| UK | `dev/` | `test/` | `prod/` |
| EU | `dev/` | `tst/` | `prd/` |

### Applications
- `shell` - Main orchestrator
- `inbox` - Conversations module
- `contacts` - Contact management
- `message-hub` - Message composition
- `reports` - Reporting/analytics
- `template-manager` - Template management

## Configuration Types

| File | Purpose |
|------|---------|
| `ui/config.json` | Angular runtime configuration |
| `bff/appsettings.json` | .NET backend configuration |
| `module-federation.config.json` | Module Federation remotes |

## Token Pattern

```
#{appName.property}#
```

### Available Tokens
| Token | Description |
|-------|-------------|
| `#{shell.latestVersion}#` | Build version |
| `#{shell.latestAppDeploy}#` | Deployment slot (app0/app1) |
| `#{inbox.latestVersion}#` | Inbox version |
| `#{contacts.latestVersion}#` | Contacts version |
| `#{message-hub.latestVersion}#` | Message Hub version |
| `#{reports.latestVersion}#` | Reports version |
| `#{template-manager.latestVersion}#` | Template Manager version |

## Quick Examples

### UI Config Token Usage
```json
{
  "shellBffUrl": "/#{shell.latestAppDeploy}#-shell/api",
  "baseUri": "/shell/#{shell.latestVersion}#"
}
```

### BFF Tenant Config
```json
{
  "TenantConfiguration": {
    "portal.tf-dev.esendex.co.uk": {
      "Code": "esendex-uk",
      "Auth0": {
        "Authority": "https://auth-dev.esendex.co.uk"
      }
    }
  }
}
```

### Module Federation Remote
```json
{
  "remoteName": "inbox",
  "remoteEntry": "/inbox/#{inbox.latestVersion}#/remoteEntry.json"
}
```

## Environment Differences

| Setting | Dev | Test | Prod |
|---------|-----|------|------|
| Analytics | Off | Partial | Full |
| DataDog Env | `dev` | `test` | `uk-prod` |
| Stripe Keys | Test | Test | Live |
| Env Label | `"Dev"` | `"Test"` | `""` |

## Adding Configuration

See [Adding New Config](docs/adding-new-config.md) for:
- Adding a new application
- Adding a new tenant
- Adding a new environment
- Adding feature flags
