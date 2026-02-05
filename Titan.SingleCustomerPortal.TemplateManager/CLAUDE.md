# TemplateManager

Module Federation remote for template management in the Single Customer Portal.

## Architecture Documentation

- [Backend Architecture (BFF)](docs/architecture/backend-architecture.md) - .NET 8 Core API
- [Frontend Architecture (SPA)](docs/architecture/frontend-architecture.md) - Angular 20 with Module Federation

## Coding Practices

Follow the global coding practices defined in the Shell app:
- [Backend Practices](../Titan.SingleCustomerPortal/sharp-mccarthy/docs/coding-practices/backend-practices.md)
- [Frontend Practices](../Titan.SingleCustomerPortal/sharp-mccarthy/docs/coding-practices/frontend-practices.md)

## Project Structure

```
├── bff/                    # .NET 8 Backend-for-Frontend
│   └── src/
│       ├── API/            # ASP.NET Core Web API
│       ├── Services/       # Business logic
│       ├── Esendex/        # RichContent integration
│       └── TemplateManager.Core/
│
├── ui/                     # Angular Frontend
│   └── scp-app/            # Angular 20 SPA
│
└── scripts/                # CI/CD pipelines
```

## Module Federation

- **Remote Name:** `template-manager`
- **Exposed Module:** `./template-manager`
- **Route Path:** `/template-manager`
- **Port:** 4220

## Quick Start

### Backend
```bash
cd bff/src/API
dotnet restore
dotnet run
```

### Frontend
```bash
cd ui/scp-app
npm install
npm start
```

## Common Commands

### Backend
| Command | Description |
|---------|-------------|
| `dotnet build` | Build solution |
| `dotnet test` | Run unit tests |
| `dotnet run` | Run API locally |

### Frontend
| Command | Description |
|---------|-------------|
| `npm start` | Dev server (localProxy) |
| `npm run devProxy` | Dev with dev backend |
| `npm test` | Run tests |
| `npm run lint` | ESLint check |

## Key Features

- Text template management (CRUD)
- RCS/Rich Card template support
- Template locking/unlocking
- Tag management
- Copy templates to multiple accounts
- Template library with thumbnails
- Template editor with preview
- Media upload support
- SMS character counting
- Encoding toggle (GSM/Unicode)

## Template Types

1. **Text Templates** - Simple SMS templates with variables
2. **Rich Card Templates** - RCS templates with media and buttons

## Key Technologies

### Backend
- .NET 8 Core
- Refit (HTTP clients)
- RichContent APIs (Esendex)
- Azure Table Storage
- FluentValidation

### Frontend
- Angular 20
- Native Federation
- RxJS (service-based state)
- Angular Material
- split-sms (character counting)
