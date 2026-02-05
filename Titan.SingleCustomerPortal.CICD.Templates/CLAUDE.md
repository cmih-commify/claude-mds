# CI/CD Templates

Azure DevOps YAML pipeline templates for building and deploying Single Customer Portal applications.

## Documentation

- [CI Pipeline](docs/ci-pipeline.md) - Build, test, and package applications
- [CD Pipeline](docs/cd-pipeline.md) - Deploy to Azure with blue/green strategy
- [Consuming Templates](docs/consuming-templates.md) - Add pipelines to new applications

## Templates

| Template | Purpose |
|----------|---------|
| `template-ci-pipeline.yaml` | Windows CI (primary) |
| `template-ci-pipeline-linux.yaml` | Linux CI variant |
| `template-cd-steps.yaml` | Standard CD deployment |
| `template-cd-steps-inbox.yaml` | Inbox-specific with Azure AppConfig |
| `template-rollback-steps.yaml` | Rollback to previous version |

## Quick Reference

### CI Pipeline Usage
```yaml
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
```

### CD Pipeline Usage
```yaml
- template: template-cd-steps.yaml@Templates
  parameters:
    region: UK
    environment: dev
    appName: $(appName)
    version: $(version)
    configsRepositoryName: Configs
    # ... other parameters
```

## Key Features

### CI Pipeline
- **Versioning:** GitVersion 5.x semantic versioning
- **Backend:** .NET 8 build with NuGet restore (myGet)
- **Frontend:** Angular 20 build with Node 22.x
- **Testing:** Unit tests + integration tests with coverage
- **Security:** SonarCloud + Veracode scanning
- **Artifacts:** Published to `deploy-sources`

### CD Pipeline
- **Blue/Green:** Alternating app0/app1 slots
- **Multi-Region:** UK and EU support
- **Config Management:** Token replacement (`#{key}#`)
- **Network:** Auto-managed ACLs for deployment
- **Rollback:** Version swap with index.html backup

## Token Pattern
```
#{appName.property}#

Examples:
#{shell.latestVersion}#      → 1.2.3+build.20240115.1
#{shell.latestAppDeploy}#    → app0
```

## Variable Groups

| Group | Purpose |
|-------|---------|
| `scp-{app}-variables` | App-specific constants |
| `rgl-{region}-{env}-scp` | Azure resource config |
| `environment-variables-{env}` | Environment settings |
| `pipeline-variables-{env}` | Version tracking |
