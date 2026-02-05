# CD Pipeline Documentation

Continuous Deployment pipeline templates for deploying Single Customer Portal applications to Azure.

## Templates

| Template | Purpose |
|----------|---------|
| `template-cd-steps.yaml` | Standard deployment steps |
| `template-cd-steps-inbox.yaml` | Inbox-specific with Azure AppConfig |
| `template-rollback-steps.yaml` | Rollback to previous version |

---

## Deployment Architecture

### Blue/Green Deployment

The pipeline uses blue/green deployment with two slots:
- **app0** - Blue slot
- **app1** - Green slot

```
Deploy to inactive slot → Verify → Swap traffic
```

**Slot Tracking:**
- `$(appName).latestAppDeploy` - Currently active slot (app0 or app1)
- Pipeline deploys to the **inactive** slot
- After deployment, variable is updated to new active slot

### Multi-Region Support

| Region | Environments |
|--------|--------------|
| UK | dev, test, prod |
| EU | dev, tst, prd |

---

## CD Steps Template Parameters

### Required Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `region` | string | Deployment region (UK/EU) |
| `environment` | string | Target environment (dev/test/prod) |
| `version` | string | Build version to deploy |
| `configsRepositoryName` | string | Configs repo reference name |
| `CIPipelineSourceIdentifier` | string | CI pipeline artifact source |
| `appName` | string | Application identifier |
| `webAppNames0` | object | App Service names for slot 0 |
| `webAppNames1` | object | App Service names for slot 1 |
| `assetsStorageName` | string | Blob storage for static assets |
| `appGroupName` | string | Azure resource group |
| `azureSubscriptionId` | string | Azure subscription ID |
| `azureServiceConnectionName` | string | Azure service connection |
| `automationUser` | string | Service principal username |
| `automationPassword` | string | Service principal password |
| `lastDeployApp` | string | Previously deployed slot |

### Optional Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `CIArtifactName` | string | `deploy-sources` | Artifact name |
| `usingAppNameInUIPath` | boolean | `true` | Include app name in UI path |
| `tenant` | string | - | Tenant identifier |

---

## Deployment Flow

### 1. Slot Selection
```yaml
# Determine inactive slot
if lastDeployApp == 'app0':
  deployTo = 'app1'
else:
  deployTo = 'app0'
```

### 2. Network Configuration
- Authenticate Azure service principal
- Get hosted agent IP address
- Add App Service ACLs (allow pipeline IP)
- Add Storage Account ACLs (allow pipeline IP)

### 3. Artifact Download
```yaml
# Download from CI pipeline
Source: $(CIPipelineSourceIdentifier)
Artifact: output.zip
Extract to: $(Pipeline.Workspace)/artifacts
```

### 4. Configuration Management

**Token Replacement:**
```yaml
# Pattern: #{TokenName}#
# Source: $(Pipeline.Workspace)/scp-configs/$(region)/$(environment)/
# Targets: config.json, appsettings.json
```

**Files Processed:**
- `$(appName)/ui/config.json` → UI configuration
- `$(appName)/bff/appsettings.json` → BFF configuration
- `module-federation.config.json` → Module Federation config

### 5. BFF Deployment

```yaml
# Copy configs to BFF folder
# Archive to bff.zip
# Deploy to inactive App Service slot

Task: AzureRmWebAppDeployment@4
Package: bff.zip
Slot: $(inactiveSlot)
```

### 6. UI Deployment

```yaml
# Copy UI configs to assets folder
# Backup index.html to backup/
# Delete index.html (prevent serving during upload)
# Upload to Blob storage ($web container)
# Restore index.html last

Container: $web
Overwrite: true
```

### 7. Network Cleanup
- Remove App Service ACLs
- Remove Storage Account ACLs
- Logout service principal

---

## Rollback Template

### Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `environment` | string | Target environment |
| `configsRepositoryName` | string | Configs repo reference |
| `appName` | string | Application identifier |

### Rollback Flow

1. **Version Swap:**
   - Swap `latestVersion` ↔ `rollbackVersion` in variable group
   - Update `lastDeployApp` to previous slot

2. **UI Rollback:**
   - Download previous `index.html` from backup
   - Upload to Blob root

3. **CDN Purge:**
   - Clear cache for `index.html`
   - Clear app route cache

4. **Variable Group Update:**
   - Uses Azure DevOps REST API
   - Requires `AZURE_DEVOPS_EXT_PAT`

---

## Variable Groups

### Application Variables
```yaml
# Group: scp-$(appName)-variables
CIArtifactName: deploy-sources
assetsStorageName: stscpdevus
automation_user: <service-principal>
automation_password: <secret>
```

### Environment Variables
```yaml
# Group: rgl-$(region)-$(env)-scp
subscription: <azure-subscription-id>
# ... resource names
```

### Version Tracking
```yaml
# Group: pipeline-variables-$(env)
$(appName).latestVersion: 1.2.3+build.20240115.1
$(appName).rollbackVersion: 1.2.2+build.20240114.1
$(appName).latestAppDeploy: app0
```

---

## Inbox-Specific Template

The `template-cd-steps-inbox.yaml` includes Azure AppConfiguration integration:

### Additional Parameter
| Parameter | Type | Description |
|-----------|------|-------------|
| `azureAppConfigName` | string | Azure AppConfiguration instance |

### Additional Steps

```powershell
# Update active instance
az appconfig kv set --name "$(azureAppConfigName)" \
  --key "Inbox:ActiveInstanceSettings:ActiveInstance" \
  --value $instanceName --yes

# Increment sentinel for cache invalidation
az appconfig kv set --name "$(azureAppConfigName)" \
  --key "Sentinel" \
  --value $newSentinelValue --yes
```

---

## Service Connections

| Connection | Type | Purpose |
|------------|------|---------|
| `Titan SCP DEV UK` | Azure | Dev UK subscription |
| `Titan SCP TEST UK` | Azure | Test UK subscription |
| `Titan SCP PROD UK` | Azure | Prod UK subscription |
| `Titan SCP DEV EU` | Azure | Dev EU subscription |
| `Titan SCP PRD EU` | Azure | Prod EU subscription |

---

## Troubleshooting

### Deployment Fails at ACL Step
- Verify service principal has Network Contributor role
- Check App Service firewall settings

### Config Token Not Replaced
- Verify token format: `#{tokenName}#`
- Check variable exists in pipeline variables

### Blob Upload Fails
- Verify storage account ACLs updated
- Check container exists (`$web`)

### Rollback Fails
- Verify `rollbackVersion` variable exists
- Check backup/index.html exists in storage
