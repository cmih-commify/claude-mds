# CI Pipeline Documentation

Continuous Integration pipeline templates for building, testing, and packaging Single Customer Portal applications.

## Templates

| Template | Pool | Purpose |
|----------|------|---------|
| `template-ci-pipeline.yaml` | Windows 2022 | Primary CI pipeline |
| `template-ci-pipeline-linux.yaml` | Ubuntu Latest | Linux variant |

## Pipeline Parameters

### Required Parameters

| Parameter | Type | Description |
|-----------|------|-------------|
| `bffSolutionFolder` | string | Path to .NET BFF solution (e.g., `bff/src`) |
| `bffProjectToPublish` | string | Main BFF project path (e.g., `bff/src/API/API.csproj`) |
| `uiFolder` | string | Angular UI folder (e.g., `ui/scp-app`) |
| `appName` | string | Application identifier (e.g., `shell`, `inbox`) |

### Optional Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `runLintStep` | boolean | `true` | Execute ESLint on Angular project |
| `runCodeCoverageSteps` | boolean | `true` | Generate and publish coverage reports |
| `runFrontEndTests` | boolean | `true` | Run Angular unit tests |
| `runIntegrationTests` | boolean | `true` | Run .NET integration tests |
| `forcePublish` | boolean | `false` | Force artifact publishing regardless of branch |
| `usingAppNameInUIPath` | boolean | `true` | Include app name in UI versioned paths |

### Security Scanning Parameters

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `useSonarCloud` | boolean | `false` | Enable SonarCloud analysis |
| `uiSonarProjectKey` | string | - | SonarCloud UI project key |
| `uiSonarProjectName` | string | - | SonarCloud UI project name |
| `bffSonarProjectKey` | string | - | SonarCloud BFF project key |
| `bffSonarProjectName` | string | - | SonarCloud BFF project name |
| `useVeracode` | boolean | `false` | Enable Veracode SAST/SCA |

---

## Pipeline Stages

### 1. Version Management

Uses GitVersion 5.x for semantic versioning:

```yaml
# Reads from scripts/GitVersion.yml
Version Format: $(GitVersion.MajorMinorPatch)+build.$(currentDate).$(revision)
Example: 1.2.3+build.20240115.1
```

### 2. Backend Build (.NET 8)

**Steps:**
1. **NuGet Restore** - From `nuget.config` (myGetEsendex feed)
2. **Build Solution** - Release configuration
3. **Delete Configs** - Remove `appsettings.json`, `appsettings.*.json`
4. **Unit Tests** - XPlat Code Coverage (OpenCover format)
5. **Integration Tests** - With code coverage (optional)
6. **SonarCloud Analysis** - If enabled

**Output:**
```
output/bff/$(appName)/$(Build.BuildNumber)/$(Build.BuildNumber).zip
```

### 3. Frontend Build (Angular 20)

**Steps:**
1. **Install Node** - Version 22.21.x
2. **Install Angular CLI** - Version 20.3.8
3. **NPM Install** - From myGet endpoint
4. **ESLint Check** - If `runLintStep: true`
5. **Production Build** - With base-href versioning
6. **Delete Configs** - Remove `config.json`, `module-federation.config.json`
7. **Validate Translations** - JSON file validation
8. **Karma Tests** - ChromeHeadless with coverage

**Build Command:**
```bash
ng build -- --configuration=production --base-href "$(appUIPathPart)/$(Build.BuildNumber)/"
```

**Output:**
```
output/ui/$(appName)/$(Build.BuildNumber)/
  ├── index.html
  ├── main.js
  ├── remoteEntry.json
  └── assets/
```

### 4. Code Coverage

Aggregates coverage from both .NET and Angular:

- **ReportGenerator** - Installed globally
- **Input Formats:**
  - .NET: OpenCover XML
  - Angular: LCOV
- **Output Format:** Cobertura
- **Publishing:** Azure DevOps Code Coverage

### 5. Artifact Publishing

**Conditions:**
- Branch: `main`, `master`, or `releases/*`
- Or `forcePublish: true`

**Artifact Structure:**
```
deploy-sources (artifact name)
└── output.zip
    ├── bff/
    │   └── $(appName)/
    │       └── $(Build.BuildNumber)/
    │           └── $(Build.BuildNumber).zip
    └── ui/
        └── $(appName)/
            └── $(Build.BuildNumber)/
                ├── index.html
                ├── main.js
                └── assets/
```

### 6. Security Scanning

#### SonarCloud
```yaml
# Prepare → Analyze → Publish
- Projects: BFF and UI separately
- Quality Gate: Enforced
```

#### Veracode
```yaml
# Pipeline scan (pre-scan) + full upload
- BFF Profile: Titan.Scp.$(appName)
- UI Profile: Titan.Scp.$(appName)_UI
```

### 7. Git Tagging

On successful build:
- Tags repository with semantic version
- Pushes tag to origin

---

## Required Configuration Files

### scripts/GitVersion.yml
```yaml
mode: ContinuousDeployment
branches:
  main:
    regex: ^main$
    tag: ''
  release:
    regex: ^releases?[/-]
    tag: rc
```

### nuget.config
```xml
<configuration>
  <packageSources>
    <add key="nuget.org" value="https://api.nuget.org/v3/index.json" />
    <add key="myGetEsendex" value="https://www.myget.org/F/esendex/api/v3/index.json" />
  </packageSources>
</configuration>
```

---

## Environment Variables

| Variable | Source | Description |
|----------|--------|-------------|
| `Build.BuildNumber` | Pipeline | Semantic version |
| `System.DefaultWorkingDirectory` | Pipeline | Workspace root |
| `appUIPathPart` | Computed | UI path segment |

---

## Service Connections Required

| Connection | Type | Purpose |
|------------|------|---------|
| `esendex (1)` | GitHub | Repository access |
| `SonarCloud` | SonarCloud | Code analysis |
| `Veracode` | Veracode | Security scanning |
| `myGetEsendex` | NuGet Feed | Package restore |

---

## Troubleshooting

### Common Issues

**NuGet Restore Fails:**
- Check myGet feed credentials
- Verify nuget.config exists

**Angular Build Fails:**
- Ensure Node version matches (22.21.x)
- Check npm registry configuration

**Code Coverage Missing:**
- Verify test projects generate coverage
- Check ReportGenerator installation

**Artifact Not Published:**
- Confirm branch matches publish conditions
- Use `forcePublish: true` for testing
