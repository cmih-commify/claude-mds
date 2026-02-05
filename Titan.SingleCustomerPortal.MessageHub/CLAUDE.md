# MessageHub

Module Federation remote for message composition and sending in the Single Customer Portal.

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
│       └── Titan.*/        # External service integrations
│
├── ui/                     # Angular Frontend
│   └── scp-app/            # Angular 20 SPA
│
└── scripts/                # CI/CD pipelines
```

## Module Federation

- **Remote Name:** `message_hub`
- **Exposed Module:** `./message-builder`
- **Route Path:** `/message-hub`
- **Port:** 4201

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
| `npm start` | Dev server (localProxySsl) |
| `npm run devProxy` | Dev server with dev backend |
| `npm test` | Run tests |
| `npm run lint` | ESLint check |
| `npm run build` | Production build |

## Key Features

- Simple SMS/Text message sending
- Dynamic messages with variables
- Bulk message sending
- Scheduled messages
- Throttled sends
- Voice messages
- URL shortening
- Template selection
- Recipient management (contacts, groups)
- Cost estimation

## Key Technologies

### Backend
- .NET 8 Core
- Refit (HTTP clients)
- FluentValidation
- Auth0 JWT

### Frontend
- Angular 20
- Native Federation
- RxJS (service-based state)
- Angular Material
