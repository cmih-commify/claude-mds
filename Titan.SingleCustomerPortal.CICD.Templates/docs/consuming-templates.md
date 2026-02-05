# Consuming CI/CD Templates

Guide for adding CI/CD pipelines to new Single Customer Portal applications.

## Prerequisites

1. Application has standard structure:
   - `bff/src/` - .NET Backend-for-Frontend
   - `ui/scp-app/` - Angular frontend
   - `scripts/` - Pipeline files

2. Required files exist:
   - `scripts/GitVersion.yml`
   - `nuget.config`

3. Access to:
   - GitHub `esendex` organization
   - Azure DevOps project
   - MyGet NuGet feed

---

## Step 1: Create CI Pipeline

### File: `scripts/ci-pipeline.yaml`

```yaml
trigger:
  branches:
    include:
      - main
      - releases/*
  paths:
    exclude:
      - '**/*.md'

pr:
  branches:
    include:
      - main
  paths:
    exclude:
      - '**/*.md'

resources:
  repositories:
    - repository: Templates
      type: github
      endpoint: esendex (1)
      name: esendex/Titan.SingleCustomerPortal.CICD.Templates

stages:
- template: template-ci-pipeline.yaml@Templates
  parameters:
    bffSolutionFolder: 'bff/src'
    bffProjectToPublish: 'bff/src/API/API.csproj'
    uiFolder: 'ui/scp-app'
    appName: your-app-name
    forcePublish: false
    useSonarCloud: true
    bffSonarProjectKey: 'esendex_Titan.YourApp_BFF'
    bffSonarProjectName: 'esendex_Titan.YourApp_BFF'
    uiSonarProjectKey: 'esendex_Titan.YourApp_UI'
    uiSonarProjectName: 'esendex_Titan.YourApp_UI'
```

---

## Step 2: Create CD Pipeline

### File: `scripts/cd-pipeline.yaml`

```yaml
trigger: none

resources:
  repositories:
    - repository: Configs
      type: github
      endpoint: esendex (1)
      name: esendex/Titan.SingleCustomerPortal.Configs

    - repository: Templates
      type: github
      endpoint: esendex (1)
      name: esendex/Titan.SingleCustomerPortal.CICD.Templates

    - repository: tasks
      type: git
      name: "Titan Framework Shared/templates"

  pipelines:
    - pipeline: YourAppCI
      source: 'Titan.SCP.YourApp CI'
      branch: main
      trigger:
        branches:
          include:
            - refs/heads/main

variables:
  - group: scp-your-app-variables
  - name: version
    value: $(resources.pipeline.YourAppCI.runName)
  - name: appName
    value: your-app-name

stages:
# DEV Stage
- stage: Dev
  variables:
    - group: rgl-uksouth-dev-scp
    - group: environment-variables-dev
    - group: pipeline-variables-dev
    - name: appGroupName
      value: rg-scp-dev-us-xxxxx

  jobs:
    - deployment: Deploy_to_DEV
      timeoutInMinutes: 15
      pool:
        vmImage: windows-latest
      environment: dev
      strategy:
        runOnce:
          deploy:
            steps:
              # Determine slot
              - powershell: |
                  $lastDeploy = "$(your-app-name.latestAppDeploy)"
                  if ($lastDeploy -eq "app0") {
                    Write-Host "##vso[task.setvariable variable=lastDeployApp]app1"
                  } else {
                    Write-Host "##vso[task.setvariable variable=lastDeployApp]app0"
                  }
                displayName: 'Determine deployment slot'

              # Deploy
              - template: template-cd-steps.yaml@Templates
                parameters:
                  region: UK
                  environment: dev
                  appName: $(appName)
                  version: $(version)
                  configsRepositoryName: Configs
                  CIPipelineSourceIdentifier: YourAppCI
                  assetsStorageName: $(assetsStorageName)
                  appGroupName: $(appGroupName)
                  azureSubscriptionId: $(subscription)
                  azureServiceConnectionName: 'Titan SCP DEV UK'
                  automationUser: $(automation_user)
                  automationPassword: $(automation_password)
                  lastDeployApp: $(lastDeployApp)
                  webAppNames0:
                    - 'app-yourapp-app0-scp-dev-us-xxxxx'
                  webAppNames1:
                    - 'app-yourapp-app1-scp-dev-us-xxxxx'

              # Update version variable
              - powershell: |
                  az pipelines variable-group variable update \
                    --group-id $(groupId) \
                    --name "$(appName).latestAppDeploy" \
                    --value "$(lastDeployApp)"
                displayName: 'Update deployment slot variable'

# TEST Stage (with approval)
- stage: Test
  dependsOn: Dev
  condition: succeeded()
  # ... similar structure

# PROD Stage (with approval)
- stage: Prod
  dependsOn: Test
  condition: succeeded()
  # ... similar structure
```

---

## Step 3: Create Variable Groups

### In Azure DevOps Library:

**1. Application Variables** (`scp-your-app-variables`)
```
CIArtifactName = deploy-sources
assetsStorageName = stscpdevus
automation_user = <service-principal-id>
automation_password = <secret> (mark as secret)
```

**2. Version Variables** (add to existing `pipeline-variables-{env}`)
```
your-app-name.latestVersion = 0.0.1
your-app-name.rollbackVersion = 0.0.0
your-app-name.latestAppDeploy = app0
```

---

## Step 4: Add Configurations

### In Configs Repository:

Create config files for each environment:

```
UK/
├── dev/
│   └── your-app-name/
│       ├── bff/
│       │   └── appsettings.json
│       └── ui/
│           └── config.json
├── test/
│   └── your-app-name/
│       └── ...
└── prod/
    └── your-app-name/
        └── ...
```

See [Configuration Structure](../../Titan.SingleCustomerPortal.Configs/docs/configuration-structure.md) for details.

---

## Step 5: Register Pipelines in Azure DevOps

1. Go to Azure DevOps → Pipelines → New Pipeline
2. Select GitHub as source
3. Select your repository
4. Choose "Existing Azure Pipelines YAML file"
5. Select `scripts/ci-pipeline.yaml`
6. Save and run

Repeat for CD pipeline.

---

## Step 6: Configure Environments

In Azure DevOps → Environments:

1. Create environments: `dev`, `test`, `prod`
2. Add approval checks for `test` and `prod`
3. Configure environment-specific variable groups

---

## Module Federation Integration

If your app is a module federation remote, update `module-federation.config.json` in Configs repo:

```json
[
  // ... existing modules
  {
    "remoteName": "your_app",
    "exposedModule": "./your-module",
    "remoteEntry": "/your-app-name/#{your-app-name.latestVersion}#/remoteEntry.json",
    "routePath": "your-route-path",
    "ngModuleName": "YourModuleModule",
    "configUrl": "/your-app-name/#{your-app-name.latestVersion}#/assets/config.json"
  }
]
```

---

## Checklist

- [ ] CI pipeline file created
- [ ] CD pipeline file created
- [ ] GitVersion.yml configured
- [ ] nuget.config present
- [ ] Variable groups created
- [ ] Config files added to Configs repo
- [ ] Pipelines registered in Azure DevOps
- [ ] Environments configured with approvals
- [ ] Module Federation config updated (if applicable)
- [ ] SonarCloud projects created (if using)
- [ ] Azure resources provisioned (App Services, Storage)

---

## Common Customizations

### Skip Frontend Build
```yaml
parameters:
  runLintStep: false
  runFrontEndTests: false
  uiFolder: ''  # Empty to skip
```

### Force Artifact Publishing
```yaml
parameters:
  forcePublish: true
```

### Linux Build Agent
Use `template-ci-pipeline-linux.yaml` instead:
```yaml
- template: template-ci-pipeline-linux.yaml@Templates
```

### Multiple App Services
```yaml
webAppNames0:
  - 'app-yourapp-app0-region1'
  - 'app-yourapp-app0-region2'
webAppNames1:
  - 'app-yourapp-app1-region1'
  - 'app-yourapp-app1-region2'
```
