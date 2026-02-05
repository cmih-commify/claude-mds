# Contacts

Module Federation remote for contact and group management in the Single Customer Portal.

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
│       └── Titan.OptOutsService/
│
├── ui/                     # Angular Frontend
│   └── scp-app/            # Angular 20 SPA
│
└── scripts/                # CI/CD pipelines
```

## Module Federation

- **Remote Name:** `contacts`
- **Exposed Module:** `./contacts`
- **Route Path:** `/contacts`
- **Port:** 4240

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

- Contact management (CRUD)
- Group management
- Opt-out management
- Custom fields configuration
- Bulk import from CSV (up to 100,000 rows)
- CSV export
- Phone number validation
- Account-level settings
- Role-based access (Admin, ContactManager)

## Tabs

1. **Contacts** - Contact list with filtering, sorting, CRUD
2. **Groups** - Group management with contact assignment
3. **Opt-Outs** - Subscription opt-out management
4. **Custom Fields** - Custom field configuration (Admin only)
5. **Settings** - Account contact settings (Admin only)

## Key Technologies

### Backend
- .NET 8 Core
- FluentValidation
- CSV parsing with streaming
- Auth0 JWT

### Frontend
- Angular 20
- Native Federation
- RxJS (service-based state)
- Angular Material
- Reusable data table component
