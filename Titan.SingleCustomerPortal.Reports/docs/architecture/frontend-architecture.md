# Reports Frontend Architecture (SPA)

Angular 20 Module Federation remote for message reporting and analytics.

## Project Structure

```
ui/scp-app/src/
├── app/
│   ├── app.module.ts
│   ├── app-routing.module.ts
│   ├── material/
│   │   └── material.module.ts
│   ├── reports/                   # Feature module (EXPOSED)
│   │   ├── reports.module.ts
│   │   ├── reports-routing.module.ts
│   │   ├── sent-items/
│   │   │   ├── sent-items.component.ts
│   │   │   ├── configs/
│   │   │   └── services/
│   │   ├── bulk-sent-items/
│   │   │   ├── bulk-sent-items.component.ts
│   │   │   ├── configs/
│   │   │   └── services/
│   │   ├── received-items/
│   │   ├── scheduled/
│   │   ├── short-url-requests/
│   │   ├── reports-tab/
│   │   │   ├── data-table.component.ts
│   │   │   └── table-generic-cell/
│   │   ├── request-details-modal/
│   │   ├── common/
│   │   │   ├── configs/filters/
│   │   │   └── model/
│   │   ├── consts/
│   │   └── models/
│   └── reports-common/
│       ├── reports-common.module.ts
│       ├── reports-config.service.ts
│       ├── config.resolver.ts
│       ├── message-mapper.service.ts
│       ├── download-report.service.ts
│       └── translation.initializer.ts
├── assets/
│   └── config.json
├── styles/
└── main.ts
```

## Module Federation

### Configuration
```javascript
name: 'reports'

exposes: {
  './reports': './src/app/reports/reports.module.ts'
}

shared: {
  '@angular/*': { singleton: true, strictVersion: true },
  'rxjs': { singleton: true, strictVersion: true },
  '@ngx-translate/core': { singleton: true, strictVersion: false }
}

externals: [
  '@commify/titan-scp-components',
  '@commify/titan-scp-ui-common'
]
```

### Integration with Shell
- **Remote Name:** `reports`
- **Exposed Module:** `./reports`
- **Route Path:** `/reports`
- **Port:** 4230

## Routing Structure

### Reports Routes
```typescript
{
  path: '',
  component: ReportsComponent,
  children: [
    { path: 'bulk-send', component: BulkSentItemsComponent },
    { path: 'sent-messages', component: SentItemsComponent },
    { path: 'short-url-requests', component: ShortUrlRequestsTabComponent },
    { path: 'received-items', component: ReceivedItemsComponent },
    { path: 'scheduled', component: ScheduledComponent }
  ]
}
```

### Guards & Resolvers
- `VerifiedAccountOnlyGuard` - Account verification
- `ConfigResolver` - Pre-loads configuration

## Key Components

### Report Tabs (6 total)
1. `SentItemsComponent` - Outbound messages
2. `BulkSentItemsComponent` - Bulk message requests
3. `ReceivedItemsComponent` - Inbound messages
4. `ScheduledComponent` - Future messages
5. `ShortUrlRequestsTabComponent` - Short URL tracking
6. `InboxComponent` - (Suppressed, moved to MessageHub)

### Shared Components
- `ReportsComponent` - Main container with tabs
- `ReportsTabComponent` - Generic table container
- `DataTableComponent` - Reusable data table with cursor pagination
- `TableGenericCellComponent` - Dynamic cell rendering
- `StatusSummaryModalComponent` - Status breakdown
- `RequestDetailsModalComponent` - Bulk send request details

## State Management

### Service-Based (No NgRx)
Each feature uses dedicated data services:
- `SentItemsDataService`
- `BulkSentItemsDataService`
- `ReceivedItemsDataService`

### Data Service Pattern
```typescript
interface BaseTableDataService<T> {
  loadData(params): Observable<BaseTableDataResponse<T>>
  download(): Observable<Blob>
  dataSourceConfig: EntitiesTableDataSourceConfig
}
```

### Pagination
- Cursor-based pagination from backend
- `cursorPaginationInfo$` observable for UI

## HTTP Services

### ReportsConfigService
- Loads `reportsBffUrl` from config
- Cached configuration

### Feature Data Services
- Extract filters from params
- POST to BFF API
- Map response via mapper
- Return with pagination info

### API Pattern
```
POST {baseUrl}/api/accounts/{accountRef}/sent-items
Body: { status, startDate, endDate, source, page, pageSize, sortBy, msisdn, channel }
```

## Build Configuration

### Angular.json
- **Builder:** `@angular-architects/native-federation:build`
- **Port:** 4230 (SSL)
- **Host:** portal.local.esendex.com

### Configurations
- `localProxySsl` - Default local development
- `localProxy2` - Alternative (port 4231)
- `devProxy` / `devProxySsl` - Dev environment

### Bundle Budgets
- Initial: 500KB warning / 2MB error
- Component styles: 5KB warning / 8KB error

## Key Dependencies

- Angular: 20.3.9
- Angular Material: 20.2.11
- RxJS: 7.8.0
- NGX Charts: 20.1.0 (d3 visualizations)
- moment: 2.30.0
- @commify/titan-scp-components: 5.0.3
- @commify/titan-scp-ui-common: 4.0.2
- @angular-architects/native-federation: 20.1.7

## i18n

### Translation Setup
- `@ngx-translate/core` + `@ngx-translate/http-loader`
- Module-level isolated namespace
- `isolate: true, extend: false`
