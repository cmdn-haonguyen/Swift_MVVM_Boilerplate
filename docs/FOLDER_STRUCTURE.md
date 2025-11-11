# Folder Structure

Below is a generalized folder layout adjusted to this project.

```
ProjectRoot
 ├─ Swift_MVVM_Boilerplate/              # Main app target
 │   ├─ AppState/                          # Global app-level state & managers
 │   ├─ Configurations/                    # Environment & .xcconfig files
 │   ├─ Extensions/                        # Reusable Swift extensions
 │   ├─ Model/                             # Domain model helpers & extensions
 │   ├─ Modules/                           # Feature modules (Presentation/Domain/Data separated)
 │   │   ├─ Login/                         # Example: Login feature
 │   │   │   ├─ Presentation/              # Views & ViewModels
 │   │   │   ├─ Domain/                    # UseCases & Entities
 │   │   │   └─ Data/                      # Repositories, Services, DTOs, Mappers
 │   │   └─ <OtherFeature>/
 │   ├─ Routing/                           # Routes & navigation helpers
 │   ├─ Theme/                             # Design tokens, colors, typography
 │   ├─ UseCase/                           # Use case definitions + impl
 │   ├─ 3rdParty/                          # Third-party integrated code (e.g., SwiftUIRouter)
 │   ├─ Assets.xcassets/                   # Image and color assets
 │   ├─ boilerplate_mvvm_swiftuiApp.swift  # App entry (SwiftUI App struct)
 │   └─ Info.plist                         # Target info plist
 ├─ Repository/                            # Separate data layer module (e.g., networking, DAO)
 │   ├─ Repository.swift / .h              # Public facade for Repository module
 │   ├─ Api/                               # API endpoints & client abstractions
 │   ├─ Dao/                               # Persistence (CoreData, file, keychain, etc.)
 │   ├─ Model/                             # Data transfer objects (DTO) & raw models
 │   ├─ Configurations/                    # Module-specific configs
 │   └─ Extension/                         # Module-specific extensions
 ├─ Swift_MVVM_BoilerplateTests/         # Unit tests for app target
 ├─ Swift_MVVM_BoilerplateUITests/       # UI / snapshot / integration tests
 ├─ docs/                                  # Documentation (this set of .md files)
 └─ Scripts/                               # Automation scripts (bootstrap, generate feature)
```

## Guidelines
- Each feature inside `Modules/` should own its Presentation, Domain, and Data code (in subfolders).
- Cross-cutting utilities belong in `Extensions/` or specialized shared folders.
- Third-party embedded code stays in `3rdParty/` to isolate updates.
- Repository module can be compiled separately (improves layering & testability).

## Why This Layout
- Encourages separation of concerns.
- Straight path for new contributors to find feature logic.
- Scales as additional features/modules are added.

## Recommended Future Folders
- `Analytics/` for instrumentation wrappers.
- `Security/` for encryption, key mgmt.
- `Offline/` for sync and conflict resolution logic.
