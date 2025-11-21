# Folder Structure

## Overview

This boilerplate uses a **feature-based folder structure** following **MVVM pattern** (without Clean Architecture layers). Each feature is self-contained with its Views, ViewModels, Services, and Models.

```
ProjectRoot/
├── Swift_MVVM_Boilerplate/              # Main app target
│   │
│   ├── App/                             # 🚀 Application entry point
│   │   ├── Swift_MVVM_BoilerplateApp.swift  # @main App struct
│   │   └── AppDelegate.swift            # (Optional) UIKit lifecycle
│   │
│   ├── Core/                            # 🔧 Core infrastructure & utilities
│   │   │
│   │   ├── Network/                     # Networking layer
│   │   │   ├── APIClient.swift          # Generic HTTP client
│   │   │   ├── Endpoint.swift           # Endpoint configuration
│   │   │   ├── HTTPMethod.swift         # HTTP methods enum
│   │   │   ├── NetworkError.swift       # Network error types
│   │   │   └── NetworkLogger.swift      # Request/response logging
│   │   │
│   │   ├── Storage/                     # Local data persistence
│   │   │   ├── UserDefaultsManager.swift    # UserDefaults wrapper
│   │   │   ├── KeychainManager.swift        # Keychain wrapper
│   │   │   └── TokenStore.swift             # Token management
│   │   │
│   │   ├── DI/                          # Dependency Injection
│   │   │   └── DIContainer.swift        # Service factory
│   │   │
│   │   └── Extensions/                  # Swift extensions
│   │       ├── String+Extension.swift
│   │       ├── View+Extension.swift
│   │       ├── Color+Extension.swift
│   │       ├── Date+Extension.swift
│   │       └── Array+Extension.swift
│   │
│   ├── Models/                          # 📦 Domain models & DTOs
│   │   │
│   │   ├── User.swift                   # Domain models
│   │   ├── Product.swift
│   │   ├── Order.swift
│   │   │
│   │   └── DTOs/                        # API response models
│   │       ├── LoginResponseDTO.swift
│   │       ├── UserDTO.swift
│   │       ├── ProductDTO.swift
│   │       └── ErrorResponseDTO.swift
│   │
│   ├── Services/                        # 🔌 Business logic & API integration
│   │   │
│   │   ├── AuthService.swift            # Authentication service
│   │   ├── UserService.swift            # User operations
│   │   ├── ProductService.swift         # Product operations
│   │   ├── OrderService.swift           # Order operations
│   │   │
│   │   └── Protocols/                   # Service protocols
│   │       ├── AuthServiceProtocol.swift
│   │       ├── UserServiceProtocol.swift
│   │       └── ProductServiceProtocol.swift
│   │
│   ├── Screens/                         # 📱 Feature modules (MVVM)
│   │   │
│   │   ├── Login/                       # 🔐 Login feature
│   │   │   ├── LoginViewController.swift # UIViewController
│   │   │   ├── LoginViewModel.swift     # ViewModel
│   │   │   └── Views/                   # Feature-specific views
│   │   │       ├── LoginButton.swift
│   │   │       └── LoginTextField.swift
│   │   │
│   │   ├── Home/                        # 🏠 Home feature
│   │   │   ├── HomeViewController.swift
│   │   │   ├── HomeViewModel.swift
│   │   │   └── Views/
│   │   │       ├── HomeHeaderView.swift
│   │   │       ├── HomeCardView.swift
│   │   │       └── HomeListCell.swift
│   │   │
│   │   ├── Profile/                     # 👤 Profile feature
│   │   │   ├── ProfileViewController.swift
│   │   │   ├── ProfileViewModel.swift
│   │   │   └── Views/
│   │   │       ├── ProfileAvatarView.swift
│   │   │       └── ProfileInfoCell.swift
│   │   │
│   │   ├── Settings/                    # ⚙️ Settings feature
│   │   │   ├── SettingsViewController.swift
│   │   │   ├── SettingsViewModel.swift
│   │   │   └── Views/
│   │   │       └── SettingsCell.swift
│   │   │
│   │   └── ProductList/                 # 📋 Product list feature
│   │       ├── ProductListViewController.swift
│   │       ├── ProductListViewModel.swift
│   │       └── Views/
│   │           ├── ProductCell.swift
│   │           └── ProductFilterView.swift
│   │
│   ├── Navigation/                      # 🧭 Navigation & routing
│   │   ├── Coordinator.swift            # App coordinator protocol
│   │   ├── AppCoordinator.swift         # Main app coordinator
│   │   └── Route.swift                  # Route definitions
│   │
│   ├── Theme/                           # 🎨 Design system
│   │   ├── Colors.swift                 # Color palette
│   │   ├── Fonts.swift                  # Typography
│   │   ├── Spacing.swift                # Spacing scale
│   │   ├── Shadows.swift                # Shadow styles
│   │   └── DesignSystem.swift           # Component styles
│   │
│   ├── Utilities/                       # 🛠️ Helper utilities
│   │   ├── Logger.swift                 # Logging utility
│   │   ├── Validators.swift             # Input validation
│   │   ├── DateFormatter+Extension.swift
│   │   ├── Constants.swift              # App constants
│   │   └── Helpers.swift                # General helpers
│   │
│   ├── Configuration/                   # ⚙️ App configuration
│   │   ├── Environment.swift            # Environment (Dev/Staging/Prod)
│   │   ├── Config.swift                 # Config management
│   │   └── BuildConfiguration.xcconfig
│   │
│   ├── Resources/                       # 📁 Resources
│   │   ├── Assets.xcassets/             # Images & colors
│   │   │   ├── AppIcon.appiconset/
│   │   │   ├── Colors/
│   │   │   └── Images/
│   │   ├── Fonts/                       # Custom fonts
│   │   ├── Storyboards/                 # Storyboards (if using)
│   │   │   ├── LaunchScreen.storyboard
│   │   │   └── Main.storyboard
│   │   ├── Localizable.strings          # Localization
│   │   └── Info.plist
│
├── Swift_MVVM_BoilerplateTests/        # 🧪 Unit tests
│   │
│   ├── ViewModelTests/                  # ViewModel tests
│   │   ├── LoginViewModelTests.swift
│   │   ├── HomeViewModelTests.swift
│   │   └── ProfileViewModelTests.swift
│   │
│   ├── ServiceTests/                    # Service tests
│   │   ├── AuthServiceTests.swift
│   │   ├── UserServiceTests.swift
│   │   └── ProductServiceTests.swift
│   │
│   ├── ModelTests/                      # Model tests
│   │   └── UserTests.swift
│   │
│   ├── UtilityTests/                    # Utility tests
│   │   └── ValidatorsTests.swift
│   │
│   └── Mocks/                           # Mock objects
│       ├── MockAPIClient.swift
│       ├── MockAuthService.swift
│       ├── MockUserService.swift
│       └── MockTokenStore.swift
│
├── Swift_MVVM_BoilerplateUITests/      # 🎭 UI tests
│   ├── LoginUITests.swift
│   ├── HomeUITests.swift
│   └── NavigationUITests.swift
│
├── docs/                                # 📚 Documentation
│   ├── ARCHITECTURE.md
│   ├── FOLDER_STRUCTURE.md
│   ├── NAMING_CONVENTIONS.md
│   ├── FEATURE_TEMPLATE.md
│   ├── DEPENDENCY_INJECTION.md
│   ├── CODE_STYLE.md
│   ├── TESTING.md
│   ├── NETWORKING.md
│   └── ONBOARDING.md
│
├── Scripts/                             # 🤖 Automation scripts
│   ├── bootstrap.sh                     # Setup script
│   └── generate_feature.sh              # Feature generator
│
└── .github/                             # 🤖 GitHub & AI config
    ├── copilot-instructions.md          # Copilot instructions
    └── prompts/                         # AI prompts
        ├── setup-project.prompt.md
        ├── generate-feature.prompt.md
        └── generate-login.prompt.md
```

---

## 📁 Folder Descriptions

### **App/** - Application Entry Point
- **Purpose**: App lifecycle and initialization
- **Contains**: Main app struct, app delegate
- **Example**: `Swift_MVVM_BoilerplateApp.swift`

### **Core/** - Core Infrastructure
Central place for reusable infrastructure code.

#### **Core/Network/** - Networking Layer
- Generic HTTP client (`APIClient`)
- Endpoint configuration
- Network error handling
- Request/response logging

#### **Core/Storage/** - Local Storage
- UserDefaults wrapper
- Keychain management
- Token storage
- Cache management

#### **Core/DI/** - Dependency Injection
- `DIContainer` for service creation
- Factory methods for ViewModels
- Dependency resolution

#### **Core/Extensions/** - Swift Extensions
- String utilities (validation, formatting)
- View modifiers
- Color extensions
- Date helpers

### **Models/** - Data Models
- **Domain Models**: Clean, UI-ready structures (`User`, `Product`)
- **DTOs**: API response structures (`UserDTO`, `LoginResponseDTO`)
- Keep models simple and immutable

### **Services/** - Business Logic & API Layer
- Each service handles one domain (Auth, User, Product)
- Protocol-based for testability
- Makes API calls via APIClient
- Transforms DTOs to domain models
- **Example**: `AuthService`, `UserService`

### **Screens/** - Feature Modules
Each feature has its own folder with:
- **ViewController**: UIViewController for the screen
- **ViewModel**: State management and presentation logic
- **Views/**: Feature-specific custom UIViews and cells

**Benefits**:
- Easy to find all code related to a feature
- Easy to add/remove features
- Clear ownership

### **Navigation/** - Routing (Coordinator Pattern)
- Centralized navigation logic using Coordinator pattern
- Route definitions
- Deep linking support
- UINavigationController management
- Tab bar coordination

### **Theme/** - Design System
- Color palette
- Typography (fonts, sizes, weights)
- Spacing scale
- Shadows and effects
- Reusable component styles

### **Utilities/** - Helpers
- Logging
- Validators (email, password, phone)
- Date formatters
- Constants
- General helper functions

### **Configuration/** - App Config
- Environment management (Dev/Staging/Prod)
- Feature flags
- API base URLs
- Build configurations

### **Resources/** - Assets
- Images and icons
- Custom fonts
- Localization files
- Info.plist

---

## 📐 Guidelines

### **When to Create a New Folder**
✅ **Create new feature folder** when:
- Adding a new screen/feature
- Feature has >1 file (View + ViewModel)
- Feature has reusable components

✅ **Create new service** when:
- Handling a new domain (e.g., PaymentService)
- Need different API endpoints

❌ **Don't create folders** for:
- Single utility functions (add to existing Utilities/)
- One-off extensions (add to Extensions/)
- Temporary code

### **File Placement Rules**

| What | Where | Example |
|------|-------|---------|
| New screen | `Screens/<FeatureName>/` | `Screens/Login/LoginViewController.swift` |
| ViewModel | Same folder as ViewController | `Screens/Login/LoginViewModel.swift` |
| Reusable view (feature-specific) | `Screens/<Feature>/Views/` | `Screens/Login/Views/LoginButton.swift` |
| Reusable view (global) | `Theme/Components/` | `Theme/Components/PrimaryButton.swift` |
| Domain model | `Models/` | `Models/User.swift` |
| DTO | `Models/DTOs/` | `Models/DTOs/UserDTO.swift` |
| Service | `Services/` | `Services/AuthService.swift` |
| Service protocol | `Services/Protocols/` | `Services/Protocols/AuthServiceProtocol.swift` |
| Extension | `Core/Extensions/` | `Core/Extensions/String+Validation.swift` |
| Utility | `Utilities/` | `Utilities/Validators.swift` |
| Network code | `Core/Network/` | `Core/Network/APIClient.swift` |
| Storage code | `Core/Storage/` | `Core/Storage/KeychainManager.swift` |

### **Naming Conventions**

| Type | Pattern | Example |
|------|---------|---------|
| ViewController | `<Feature>ViewController.swift` | `LoginViewController.swift` |
| ViewModel | `<Feature>ViewModel.swift` | `LoginViewModel.swift` |
| Service | `<Domain>Service.swift` | `AuthService.swift` |
| Protocol | `<Name>Protocol.swift` | `AuthServiceProtocol.swift` |
| Model | `<Entity>.swift` | `User.swift` |
| DTO | `<Entity>DTO.swift` | `LoginResponseDTO.swift` |
| Custom View | `<Feature><Component>View.swift` | `LoginButtonView.swift` |
| Table/Collection Cell | `<Feature>Cell.swift` | `ProductCell.swift` |
| Extension | `<Type>+<Purpose>.swift` | `String+Validation.swift` |
| Test | `<TypeName>Tests.swift` | `LoginViewModelTests.swift` |
| Mock | `Mock<Name>.swift` | `MockAuthService.swift` |

### **Feature Module Structure**

When creating a new feature, follow this structure:

```
Screens/MyFeature/
├── MyFeatureViewController.swift # Main view controller
├── MyFeatureViewModel.swift      # ViewModel
└── Views/                        # Optional: feature-specific views
    ├── MyFeatureHeaderView.swift
    ├── MyFeatureCardView.swift
    ├── MyFeatureCell.swift
    └── MyFeatureButton.swift
```

### **Shared vs Feature-Specific Views**

**Use `Screens/<Feature>/Views/`** when:
- View is only used in this feature
- View has feature-specific logic
- View is tightly coupled to feature
- Custom UITableViewCell or UICollectionViewCell for this feature

**Use `Theme/Components/` or create `Components/`** when:
- View is used across multiple features
- View is generic (Button, Card, TextField)
- View is part of design system
- Reusable UIView subclasses

---
