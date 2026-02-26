# Star Wars Explorer

A Flutter application built with **Clean Architecture** and the **Repository Pattern**, featuring dual API sources, dual local storage backends, and offline-first data strategy.

## Architecture

```
┌──────────────────────────────────────────────────────┐
│                    PRESENTATION                       │
│   CharacterCubit  →  emit states  →  UI rebuild       │
└────────────────────────┬─────────────────────────────┘
                         │
┌────────────────────────▼─────────────────────────────┐
│                      DOMAIN                           │
│   Use Cases: GetCharacters, GetCharacterDetail,       │
│              SearchCharacters, ToggleFavorite,         │
│              GetFavorites                              │
└────────────────────────┬─────────────────────────────┘
                         │
┌────────────────────────▼─────────────────────────────┐
│               CharacterRepositoryImpl                 │
│          Decides where to fetch data from             │
│                                                       │
│    Online?  ──Yes──►  Fetch from Remote (API)         │
│       │                + Cache to Local storage        │
│      No                                               │
│       └──────────►  Read from Local (Cache)           │
└──────────┬───────────────────────────┬───────────────┘
           │                           │
     ┌─────▼─────┐              ┌─────▼──────┐
     │  REMOTE   │              │   LOCAL    │
     │ Dual API  │              │ Dual Store │
     └─────┬─────┘              └─────┬──────┘
      ┌────┴────┐                ┌────┴────┐
      │         │                │         │
      ▼         ▼                ▼         ▼
   swapi.dev  swapi.info       Hive    SharedPrefs
   (primary)  (fallback)     (primary)  (fallback)
```

## Project Structure

```
lib/
├── main.dart
├── injection_container.dart          # Dependency injection (get_it)
│
├── core/
│   ├── error/
│   │   ├── exceptions.dart           # Data layer exceptions
│   │   └── failures.dart             # Domain layer failures (Either pattern)
│   ├── network/
│   │   └── network_info.dart         # Connectivity checker
│   └── usecases/
│       └── usecase.dart              # Base UseCase<Type, Params>
│
└── features/
    └── characters/
        ├── data/
        │   ├── datasources/
        │   │   ├── character_remote_data_source.dart    # Remote interface
        │   │   ├── swapi_dev_remote_data_source.dart    # swapi.dev implementation
        │   │   ├── swapi_info_remote_data_source.dart   # swapi.info implementation
        │   │   ├── dual_api_remote_data_source.dart     # Dual API strategy
        │   │   ├── character_local_data_source.dart     # Local interface
        │   │   ├── hive_local_data_source.dart          # Hive implementation
        │   │   ├── shared_prefs_local_data_source.dart  # SharedPreferences implementation
        │   │   └── dual_local_data_source.dart          # Dual storage strategy
        │   ├── models/
        │   │   └── character_model.dart                 # DTO with JSON serialization
        │   └── repositories/
        │       └── character_repository_impl.dart       # Repository implementation
        ├── domain/
        │   ├── entities/
        │   │   └── character.dart                       # Pure domain entity
        │   ├── repositories/
        │   │   └── character_repository.dart            # Repository contract
        │   └── usecases/
        │       ├── get_characters.dart
        │       ├── get_character_detail.dart
        │       ├── search_characters.dart
        │       ├── toggle_favorite.dart
        │       └── get_favorites.dart
        └── presentation/
            ├── cubit/
            │   ├── character_cubit.dart                 # State management
            │   └── character_state.dart                 # UI states
            ├── pages/
            │   ├── character_list_page.dart
            │   └── character_detail_page.dart
            └── widgets/
                ├── character_card.dart
                └── character_search_delegate.dart
```

## Dual API Sources

The app uses two Star Wars APIs with the **Strategy Pattern** via `DualApiRemoteDataSource`:

| API | Role | Base URL |
|-----|------|----------|
| swapi.dev | Primary | `https://swapi.dev/api` |
| swapi.info | Fallback | `https://swapi.info/api` |

### Available Strategies (`ApiStrategy`)

| Strategy | Behavior |
|----------|----------|
| `fallback` (default) | Try swapi.dev first; if it fails, try swapi.info |
| `race` | Fire both requests concurrently; return whichever responds first |
| `primaryOnly` | Always use swapi.dev |
| `secondaryOnly` | Always use swapi.info |

## Dual Local Storage

The app uses two local storage backends with the **Strategy Pattern** via `DualLocalDataSource`:

| Storage | Type | Best For |
|---------|------|----------|
| Hive | NoSQL database | Structured data, large datasets |
| SharedPreferences | Key-value store | Small data, simple reads |

### Available Strategies (`StorageStrategy`)

| Strategy | Behavior |
|----------|----------|
| `selective` (default) | Hive for character data, SharedPreferences for favorites |
| `hiveFirst` | Hive as primary, SharedPreferences as fallback |
| `sharedPrefsFirst` | SharedPreferences as primary, Hive as fallback |

In `selective` mode:
- **Writes** go to **both** backends simultaneously for redundancy
- **Reads** try the primary source first; fall back on failure
- **Favorites** are stored in SharedPreferences

## Data Flow

### Online — Fresh Data

```
1. User opens app → fetchCharacters()
2. Repository checks internet → connected
3. Check cache validity (1-hour TTL) → expired or empty
4. DualApi → try swapi.dev
5. swapi.dev responds OK → character list received
6. Cache data to both Hive and SharedPreferences
7. Return data → Cubit emits CharacterListLoaded
8. UI renders the list
```

### Online — Cache Hit

```
1. User opens app → fetchCharacters()
2. Repository checks internet → connected
3. Check cache validity → still valid (< 1 hour)
4. Return cached data directly (skip API call)
```

### Offline

```
1. User opens app → fetchCharacters()
2. Repository checks internet → no connection
3. Read cache from Hive (primary)
4. If Hive fails → read from SharedPreferences (fallback)
5. If no cache exists → return NetworkFailure
6. UI shows cached data or error message
```

## Error Handling

The app uses the **Either pattern** (`dartz` package) to handle errors functionally:

```
Data Sources throw Exceptions (ServerException, CacheException)
        ↓ caught by Repository
Repository converts to Failures (ServerFailure, CacheFailure, NetworkFailure)
        ↓ returned as Either<Failure, T>
Use Cases pass through Either
        ↓ fold() in Cubit
Cubit emits CharacterError state or success state
        ↓
UI renders error or data
```

## Key Design Patterns

| Pattern | Where | Purpose |
|---------|-------|---------|
| Clean Architecture | Entire app | Separation of concerns, testability |
| Repository Pattern | Data layer | Abstract data source details from domain |
| Strategy Pattern | DualApi, DualLocal | Pluggable API and storage strategies |
| Dependency Injection | `injection_container.dart` | Loose coupling via get_it service locator |
| Either (Functional) | Domain/Data boundary | Error handling without exceptions |
| Cubit (BLoC) | Presentation | Reactive state management |

## Tech Stack

| Category | Package |
|----------|---------|
| State Management | `flutter_bloc` |
| Dependency Injection | `get_it` |
| Networking | `dio` |
| Connectivity | `internet_connection_checker` |
| Local Storage | `hive`, `hive_flutter`, `shared_preferences` |
| Functional Programming | `dartz` |
| Equality | `equatable` |
| UI | `cached_network_image`, `shimmer`, `google_fonts` |
| Testing | `bloc_test`, `mocktail` |

## Getting Started

```bash
# Install dependencies
flutter pub get

# Run code generation (Hive adapters if needed)
dart run build_runner build --delete-conflicting-outputs

# Run the app
flutter run

# Run tests
flutter test
```

### macOS

If running on macOS, ensure network entitlements are enabled in both `macos/Runner/DebugProfile.entitlements` and `macos/Runner/Release.entitlements`:

```xml
<key>com.apple.security.network.client</key>
<true/>
```
