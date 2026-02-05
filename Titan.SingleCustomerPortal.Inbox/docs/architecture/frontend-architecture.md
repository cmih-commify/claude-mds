# Inbox Frontend Architecture (SPA)

Angular 20 Module Federation remote for conversational messaging with real-time updates.

## Project Structure

```
ui/scp-app/src/
├── app/
│   ├── core/                      # Singleton services, models
│   │   ├── services/
│   │   │   └── blob-storage.service.ts
│   │   ├── signalr/
│   │   │   └── signalr.service.ts
│   │   └── config/
│   │       └── config.service.ts
│   ├── inbox/                     # Feature module (EXPOSED)
│   │   ├── inbox.module.ts
│   │   ├── inbox-routing.module.ts
│   │   ├── components/            # Reusable components
│   │   │   ├── conversation-nugget/
│   │   │   ├── messages-input/
│   │   │   ├── sender-dropdown/
│   │   │   ├── compose-modal/
│   │   │   ├── attachment-menu/
│   │   │   └── bubble-components/
│   │   ├── containers/            # Smart components
│   │   │   ├── main-layout/
│   │   │   ├── controls-pane/
│   │   │   ├── conversation-list/
│   │   │   ├── thread-view-pane/
│   │   │   ├── messages-thread/
│   │   │   ├── contact-pane/
│   │   │   └── inbox-settings/
│   │   ├── services/              # HTTP services
│   │   ├── state/                 # NgRx store
│   │   │   ├── actions/
│   │   │   ├── reducers/
│   │   │   └── effects/
│   │   └── models/
│   ├── shared/                    # Shared utilities
│   └── testing/                   # Test utilities
├── assets/
├── styles/
├── main.ts                        # Federation bootstrap
└── bootstrap.ts                   # Angular bootstrap
```

## Module Federation

### Configuration
```javascript
name: 'inbox'

exposes: {
  './inbox': './src/app/inbox/inbox.module.ts'
}

shared: {
  '@angular/*': { singleton: true, strictVersion: true },
  'rxjs': { singleton: true, strictVersion: true },
  '@ngrx/*': { singleton: true, strictVersion: true },
  '@ngx-translate/core': { singleton: true, strictVersion: false }
}

externals: [
  '@commify/titan-scp-components',
  '@commify/titan-scp-ui-common'
]
```

### Integration with Shell
- **Remote Name:** `inbox`
- **Exposed Module:** `./inbox`
- **Route Path:** `/conversations`
- **Port:** 4210

## State Management (NgRx)

### Store Structure
```typescript
{
  conversationList: ConversationListState,
  messageThread: MessageThreadState,
  sessionInfo: SessionInfoState,
  userPresence: UserPresenceState
}
```

### Actions
- `conversation.actions.ts` - Load, search, select, close
- `message-thread.actions.ts` - Message operations
- `session.actions.ts` - Session management
- `signalR.actions.ts` - Real-time updates
- `user-presence.actions.ts` - Presence tracking
- `inbox-settings.actions.ts` - Settings

### Effects
- `conversation.effects.ts` - API interactions
- `message-thread.effects.ts` - Message operations
- `session.effects.ts` - Session initialization
- `signalR.effects.ts` - Real-time SignalR events
- `user-presence.effects.ts` - Presence updates

## Real-Time Communication

### SignalR Service
```typescript
// Core SignalR integration
SignalRService {
  connect(hubUrl: string)
  on(event: string, callback: Function)
  invoke(method: string, ...args: any[])
  disconnect()
}
```

### Real-Time Features
- New message notifications
- Conversation state updates
- User presence tracking
- Typing indicators

## Key Components

### Containers (Smart Components)
- `MainLayoutComponent` - Layout wrapper
- `ControlsPaneComponent` - Control panel
- `ConversationListComponent` - Conversation list
- `ThreadViewPaneComponent` - Thread view
- `MessagesThreadComponent` - Message display
- `ContactPaneComponent` - Contact info
- `InboxSettingsComponent` - Settings

### Message Bubbles
- `TextBubbleComponent` - Text messages
- `MediaBubbleComponent` - Images/videos
- `AttachmentBubbleComponent` - Files
- `RichCardBubbleComponent` - Adaptive cards
- `CompoundBubbleComponent` - Complex layouts

## HTTP Services

- `ConversationHttpService` - Conversation CRUD
- `MessagesHttpService` - Message operations
- `OriginatorHttpService` - Sender management
- `TeamsHttpService` - Team operations
- `ContactsHttpService` - Contact queries
- `CustomFieldsHttpService` - Custom fields
- `InboxSettingsHttpService` - User settings
- `UserPresenceHttpService` - Presence tracking
- `TemplatesHttpService` - Templates
- `BlobStorageService` - File uploads

## Routing

```typescript
{
  path: '',
  redirectTo: 'inbox',
  pathMatch: 'full'
},
{
  path: 'inbox',
  loadChildren: () => InboxModule,
  data: { configUrl: '/assets/config.json' }
}
```

## Build Configuration

### Angular.json
- **Builder:** `@angular-architects/native-federation:build`
- **Port:** 4210 (SSL)
- **Host:** portal.local.esendex.com

### Bundle Budgets
- Initial: 500KB warning / 1MB error
- Component styles: 8KB warning

## Key Dependencies

- Angular: 20.3.9
- Angular Material: 20.2.11
- @ngrx/store: 20.0.0
- @ngrx/effects: 20.0.0
- @microsoft/signalr: 8.0.0
- RxJS: 7.8.0
- adaptivecards: 2.11.0
- linkifyjs: 4.3.2
- moment: 2.30.0
- @commify/titan-scp-components: 5.0.1
- @commify/titan-scp-ui-common: 4.0.0

## Testing

- **Framework:** Karma + Jasmine
- **Mocking:** ng-mocks 14.13.1
- **Coverage:** Cobertura, HTML, LCOV
