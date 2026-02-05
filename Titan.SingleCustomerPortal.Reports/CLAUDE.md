# Reports

Module Federation remote for message reporting and analytics in the Single Customer Portal.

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
│       ├── Services/       # Business logic + mappers
│       ├── Titan.MessageStoreAPI/  # MQS client
│       └── Titan.Scheduled/        # Scheduled messages
│
├── ui/                     # Angular Frontend
│   └── scp-app/            # Angular 20 SPA
│
└── scripts/                # CI/CD pipelines
```

## Module Federation

- **Remote Name:** `reports`
- **Exposed Module:** `./reports`
- **Route Path:** `/reports`
- **Port:** 4230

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
| `npm run devProxy` | Dev with dev backend |
| `npm test` | Run tests |
| `npm run lint` | ESLint check |

## Key Features

- Sent messages report with filtering
- Bulk send request tracking
- Received messages report
- Scheduled messages view
- Short URL request tracking
- CSV export for all reports
- Cursor-based pagination
- Status summary breakdowns

## Report Tabs

1. **Sent Messages** - Outbound message history
2. **Bulk Send** - Bulk request tracking with message details
3. **Received Items** - Inbound message history
4. **Scheduled** - Future scheduled messages
5. **Short URL Requests** - URL shortening analytics

## Key Technologies

### Backend
- .NET 8 Core
- Refit (HTTP clients)
- Cursor-based pagination (MQS v2)
- CSV streaming export

### Frontend
- Angular 20
- Native Federation
- NGX Charts (d3)
- RxJS (service-based state)
- Angular Material
