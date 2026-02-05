# Inbox

Module Federation remote for conversational messaging in the Single Customer Portal.

## Architecture Documentation

- [Backend Architecture (BFF)](docs/architecture/backend-architecture.md) - .NET 8 Core API with SignalR
- [Frontend Architecture (SPA)](docs/architecture/frontend-architecture.md) - Angular 20 with NgRx

## Coding Practices

Follow the global coding practices defined in the Shell app:
- [Backend Practices](../Titan.SingleCustomerPortal/sharp-mccarthy/docs/coding-practices/backend-practices.md)
- [Frontend Practices](../Titan.SingleCustomerPortal/sharp-mccarthy/docs/coding-practices/frontend-practices.md)

**Note:** Inbox uses NgRx for state management (unlike other apps that use service-based state). See the frontend architecture doc for Inbox-specific NgRx patterns.

## Project Structure

```
├── bff/                    # .NET 8 Backend-for-Frontend
│   └── src/
│       ├── API/            # ASP.NET Core Web API
│       ├── Business/       # Business logic
│       ├── Data/           # EF Core + Dapper
│       ├── Communication/  # SignalR hub
│       └── Esendex/        # External integrations
│
├── ui/                     # Angular Frontend
│   └── scp-app/            # Angular 20 SPA
│
└── scripts/                # CI/CD pipelines
```

## Module Federation

- **Remote Name:** `inbox`
- **Exposed Module:** `./inbox`
- **Route Path:** `/conversations`
- **Port:** 4210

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
| `npm start` | Dev server |
| `npm run devProxy` | Dev with dev backend |
| `npm test` | Run tests |
| `npm run lint` | ESLint check |

## Key Features

- Real-time messaging via SignalR
- Conversation list with filtering
- Message threads with rich content
- User presence tracking
- Team assignment
- Contact information panel
- Custom fields support
- File attachments
- Template support
- Adaptive cards rendering

## Key Technologies

### Backend
- .NET 8 Core
- Entity Framework Core (PostgreSQL)
- Dapper
- SignalR (Azure SignalR)
- Azure Service Bus
- Redis caching

### Frontend
- Angular 20
- NgRx (state management)
- Native Federation
- @microsoft/signalr
- Angular Material
- Adaptive Cards
