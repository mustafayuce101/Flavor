# Flavor

A topic-based community discussion platform built as an **OrchardCore CMS module** (.NET 8) with a native **SwiftUI iOS** client. Users browse and participate in categorized discussion threads, vote on entries, track trending topics, and message each other — all backed by a fully moderated, permission-aware headless API.

---

## Table of Contents

- [Architecture Overview](#architecture-overview)
- [Features](#features)
- [Tech Stack](#tech-stack)
- [Project Structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Getting Started](#getting-started)
  - [Backend Setup](#backend-setup)
  - [iOS Setup](#ios-setup)
- [API Reference](#api-reference)
- [Permissions & Roles](#permissions--roles)
- [Moderation System](#moderation-system)
- [Admin Panel](#admin-panel)
- [Development Notes](#development-notes)
- [Contributing](#contributing)
- [License](#license)

---

## Architecture Overview

```
┌──────────────────────────────────────────────────────────────┐
│                      Flavor iOS App                          │
│  Home (feed)     Trending       Create Topic                 │
│  Topic Detail    Messages       Profile                      │
└──────────────────────┬───────────────────────────────────────┘
                       │ HTTPS / Bearer Token (Api scheme)
                       ▼
┌──────────────────────────────────────────────────────────────┐
│           OrchardCore CMS — Discussions Module               │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐   │
│  │               REST API  /api/discussions             │   │
│  │  GET  /categories          Anonymous                 │   │
│  │  GET  /topics              Anonymous (paginated)     │   │
│  │  GET  /topics/{id}         Anonymous (+ entries)     │   │
│  │  POST /topics              Authenticated             │   │
│  │  POST /entries             Authenticated             │   │
│  │  PUT  /entries/{id}/vote   Authenticated             │   │
│  │  GET  /trending            Anonymous                 │   │
│  │  GET  /user/{id}/entries   Anonymous                 │   │
│  └──────────────────────────────────────────────────────┘   │
│                                                              │
│  Content Parts: TopicPart · EntryPart · CategoryPart         │
│  Handlers:      TopicPartHandler · EntryPartHandler          │
│  Drivers:       3 Display Drivers (admin UI rendering)       │
│  Indexes:       TopicPartIndex · EntryPartIndex              │
│  Permissions:   5-tier RBAC (Anonymous → Administrator)      │
└──────────────────────┬───────────────────────────────────────┘
                       │
                       ▼
          YesSql (SQLite dev / SQL Server prod)
          OrchardCore Admin UI (/admin)
```

---

## Features

### Readers (Anonymous)
- Browse all published discussion categories
- List and search topics within any category
- Read full topic threads with sequentially numbered entries (#1, #2, #3…)
- Discover trending topics ranked by engagement
- View all entries authored by a specific user

### Participants (Authenticated)
- Create new topics with a first entry in one request
- Add entries to open topics
- Upvote or downvote individual entries
- Direct message other users
- Manage personal profile

### Moderators
- Flag, hide, or remove entries via `ModerationStatus` workflow
- Close topics to prevent new entries (`IsOpen = false`)
- Full admin panel with topic and entry management

### Administrators
- Full CMS control: create / edit / unpublish / delete categories, topics, entries
- Manage users and role assignments
- Audit trail — every content change is version-tracked by OrchardCore
- Navigation menu integration in admin panel

---

## Tech Stack

| Layer | Technology |
|---|---|
| Backend framework | ASP.NET Core 8 + OrchardCore CMS |
| CMS module pattern | OrchardCore Content Parts + Display Drivers |
| Database | YesSql with SQLite (development) or SQL Server / PostgreSQL (production) |
| Authentication | OrchardCore `Api` Bearer token scheme |
| Authorization | OrchardCore Permissions framework (RBAC) |
| Audit trail | OrchardCore content versioning (built-in) |
| iOS minimum | iOS 17+ |
| iOS framework | SwiftUI + Observation (`@Observable`) |
| iOS state | `AppStore` (single source of truth) |

---

## Project Structure

```
Flavor/
├── Backend/
│   └── OrchardCore.Discussions/       # OrchardCore CMS module
│       ├── Models/
│       │   ├── TopicPart.cs           # Topic content part + ModerationStatus enum
│       │   ├── EntryPart.cs           # Entry content part (body, votes, entry number)
│       │   └── CategoryPart.cs        # Category content part (icon, color, sort order)
│       ├── Indexing/
│       │   ├── TopicPartIndex.cs      # YesSql index for fast topic queries
│       │   └── EntryPartIndex.cs      # YesSql index for entry queries
│       ├── Handlers/
│       │   ├── TopicPartHandler.cs    # Pre/post publish hooks for topics
│       │   └── EntryPartHandler.cs    # Pre/post publish hooks for entries
│       ├── Drivers/
│       │   ├── TopicPartDisplayDriver.cs   # Admin form rendering for topics
│       │   ├── EntryPartDisplayDriver.cs   # Admin form rendering for entries
│       │   └── CategoryPartDisplayDriver.cs# Admin form rendering for categories
│       ├── ViewModels/
│       │   ├── TopicPartViewModel.cs
│       │   ├── EntryPartViewModel.cs
│       │   └── CategoryPartViewModel.cs
│       ├── Controllers/
│       │   └── AdminController.cs     # CMS admin CRUD views
│       ├── Views/
│       │   ├── Admin/
│       │   │   ├── Index.cshtml       # Topics list in admin
│       │   │   └── Entries.cshtml     # Entries list in admin
│       │   ├── TopicPart_Edit.cshtml
│       │   ├── EntryPart_Edit.cshtml
│       │   └── CategoryPart_Edit.cshtml
│       ├── Endpoints/
│       │   └── DiscussionEndpoints.cs # All REST API routes + DTOs
│       ├── Permissions.cs             # 5-tier RBAC permission definitions
│       ├── AdminMenu.cs               # Injects module into CMS admin navigation
│       ├── Migrations.cs              # Content type schema definitions
│       ├── Manifest.cs                # OrchardCore module manifest
│       └── Startup.cs                 # DI registrations
└── iOS/
    ├── Flavor.xcodeproj
    └── Flavor/
        ├── FlavorApp.swift            # App entry + ContentView (TabView)
        ├── AppStore.swift             # @Observable global state store
        ├── APIClient.swift            # HTTP client (live API)
        ├── Models.swift               # Codable data models
        ├── MockData.swift             # Offline development data
        ├── HomeView.swift             # Category + topic feed
        ├── TopicDetailView.swift      # Thread view with entries
        ├── TrendingView.swift         # Trending topics list
        ├── CreateTopicView.swift      # New topic form
        ├── CreateEntryView.swift      # Reply form
        ├── MessagesListView.swift     # Direct messages
        └── ProfileView.swift          # User profile + settings
```

---

## Prerequisites

### Backend
- [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0)
- An existing OrchardCore host project (the module is dropped in as a dependency)

### iOS
- macOS 13 (Ventura) or later
- Xcode 15 or later
- iOS 17+ simulator or physical device

---

## Getting Started

### Backend Setup

`OrchardCore.Discussions` is an OrchardCore module. To run it, add it to an OrchardCore host project:

**1. Add the module as a project reference in your host `.csproj`:**

```xml
<ProjectReference Include="../OrchardCore.Discussions/OrchardCore.Discussions.csproj" />
```

**2. Enable the module in your OrchardCore setup recipe or via the admin panel.**

**3. Run the host:**

```bash
dotnet run --project YourHost.csproj
```

The module registers its endpoints automatically. API base: `/api/discussions`

> For a standalone development setup, add the module to a new OrchardCore application using the `OrchardCore.Application.Cms.Targets` package as the host.

---

### iOS Setup

1. Open `iOS/Flavor.xcodeproj` in Xcode.
2. Select a simulator or connected device (iOS 17+).
3. To point the app at a running backend, update the base URL in `APIClient.swift`:

```swift
private let baseURL = "http://localhost:5000/api/discussions"
```

4. Press **Run** (`⌘R`).

The app uses `MockData.swift` by default for offline development. To switch to live data, replace the mock store initialization in `AppStore.swift` with the `APIClient` implementation.

---

## API Reference

All endpoints are prefixed with `/api/discussions`.

### Categories

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| `GET` | `/categories` | Anonymous | List all published categories |

**Response:**
```json
{
  "categories": [
    { "id": "...", "name": "Technology", "icon": "cpu", "colorHex": "007AFF", "sortOrder": 1, "topicCount": 42 }
  ]
}
```

---

### Topics

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| `GET` | `/topics` | Anonymous | List topics (`?categoryId=`, `?page=`, `?pageSize=`) |
| `GET` | `/topics/{id}` | Anonymous | Get topic detail with all entries |
| `POST` | `/topics` | Bearer | Create topic with first entry |
| `GET` | `/trending` | Anonymous | Top topics by entry count |

**Create topic request body:**
```json
{
  "title": "Best practices for SwiftUI navigation",
  "categoryId": "<category-content-item-id>",
  "firstEntryBody": "I've been exploring NavigationStack and..."
}
```

---

### Entries

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| `POST` | `/entries` | Bearer | Add entry to a topic |
| `PUT` | `/entries/{id}/vote` | Bearer | Vote on an entry |

**Create entry request body:**
```json
{
  "topicId": "<topic-content-item-id>",
  "body": "Great point — I'd also add that..."
}
```

**Vote request body:**
```json
{ "isUpvote": true }
```

---

### User

| Method | Endpoint | Auth | Description |
|---|---|---|---|
| `GET` | `/user/{author}/entries` | Anonymous | List entries by a specific author |

---

## Permissions & Roles

The module defines a 5-tier permission hierarchy managed through OrchardCore's built-in permissions framework:

| Role | Permissions |
|---|---|
| **Anonymous** | ViewDiscussions |
| **Authenticated** | ViewDiscussions + CreateTopics + CreateEntries |
| **Moderator** | All Authenticated + ModerateEntries |
| **Editor** | All Authenticated + ModerateEntries |
| **Administrator** | ManageDiscussions (full control) |

Permissions are enforced both in the REST API (via `IAuthorizationService`) and in the CMS admin UI (via OrchardCore's standard permission checks).

---

## Moderation System

Each Topic and Entry has a `ModerationStatus` field with the following states:

| Status | Value | Description |
|---|---|---|
| `Draft` | 0 | Not yet published |
| `Published` | 1 | Visible to all users |
| `Flagged` | 2 | Reported, under review |
| `Hidden` | 3 | Hidden from public view |
| `Removed` | 4 | Permanently removed |

The API returns only `Published` content. Moderators and admins can update status via the CMS admin panel. Topics can also be closed (`IsOpen = false`) to prevent new entries while remaining readable.

---

## Admin Panel

The module integrates with OrchardCore's admin UI at `/admin`:

- **Discussions → Topics** — List, edit, unpublish, or delete any topic
- **Discussions → Entries** — Manage entries across all topics with moderation controls
- **Content Types** — `DiscussionCategory`, `DiscussionTopic`, `DiscussionEntry` content types available in the standard content editor

All content changes are automatically version-tracked by OrchardCore's audit trail.

---

## Development Notes

**Using mock data (iOS)**

`MockData.swift` provides pre-seeded categories, topics, and entries for simulator testing without a running backend. To use it, ensure `AppStore` is initialized with the mock data source (default behavior).

**Entry numbering**

Entries are automatically assigned sequential numbers per topic (`#1`, `#2`, `#3`...) by `EntryPartHandler`. This count is denormalized on `TopicPart.EntryCount` for efficient list rendering.

**View count tracking**

`TopicPart.ViewCount` is incremented by `TopicPartHandler` on each content item retrieval. This feeds the trending algorithm, which ranks topics by `EntryCount` descending.

**Content type migrations**

`Migrations.cs` defines all content types and their parts. Migrations run automatically at startup — no manual commands required.

**Adding the module to a new OrchardCore host**

See the [OrchardCore documentation](https://docs.orchardcore.net) for setting up a host application. The minimum required packages are `OrchardCore.Application.Cms.Targets` and a database provider (`OrchardCore.Data.YesSql`).

---

## Contributing

1. Fork the repository and create a feature branch from `main`.
2. Follow OrchardCore module conventions (Content Parts, Display Drivers, Handlers).
3. Ensure the module builds cleanly against the OrchardCore framework.
4. Open a pull request with a clear description and any relevant issue references.

---

## License

This project is licensed under the [MIT License](../LICENSE).
