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
│   │   │   ├── LoginView.swift          # SwiftUI View
│   │   │   ├── LoginViewModel.swift     # ViewModel
│   │   │   └── Components/              # Feature-specific components
│   │   │       ├── LoginButton.swift
│   │   │       └── LoginTextField.swift
│   │   │
│   │   ├── Home/                        # 🏠 Home feature
│   │   │   ├── HomeView.swift
│   │   │   ├── HomeViewModel.swift
│   │   │   └── Components/
│   │   │       ├── HomeHeader.swift
│   │   │       ├── HomeCard.swift
│   │   │       └── HomeList.swift
│   │   │
│   │   ├── Profile/                     # 👤 Profile feature
│   │   │   ├── ProfileView.swift
│   │   │   ├── ProfileViewModel.swift
│   │   │   └── Components/
│   │   │       ├── ProfileAvatar.swift
│   │   │       └── ProfileInfoRow.swift
│   │   │
│   │   ├── Settings/                    # ⚙️ Settings feature
│   │   │   ├── SettingsView.swift
│   │   │   ├── SettingsViewModel.swift
│   │   │   └── Components/
│   │   │       └── SettingsRow.swift
│   │   │
│   │   └── ProductList/                 # 📋 Product list feature
│   │       ├── ProductListView.swift
│   │       ├── ProductListViewModel.swift
│   │       └── Components/
│   │           ├── ProductCard.swift
│   │           └── ProductFilterBar.swift
│   │
│   ├── Navigation/                      # 🧭 Navigation & routing
│   │   ├── Router.swift                 # App router/coordinator
│   │   ├── Route.swift                  # Route definitions
│   │   └── RootView.swift               # Root navigation container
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
│   │   ├── Localizable.strings          # Localization
│   │   └── Info.plist
│   │
│   └── Preview Content/                 # 🔍 SwiftUI previews
│       └── Preview Assets.xcassets/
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
- **View**: SwiftUI view file
- **ViewModel**: State management and presentation logic
- **Components/**: Feature-specific reusable components

**Benefits**:
- Easy to find all code related to a feature
- Easy to add/remove features
- Clear ownership

### **Navigation/** - Routing
- Centralized navigation logic
- Route definitions
- Deep linking support
- Tab bar / navigation stack management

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
| New screen | `Screens/<FeatureName>/` | `Screens/Login/LoginView.swift` |
| ViewModel | Same folder as View | `Screens/Login/LoginViewModel.swift` |
| Reusable component (feature-specific) | `Screens/<Feature>/Components/` | `Screens/Login/Components/LoginButton.swift` |
| Reusable component (global) | `Theme/Components/` | `Theme/Components/PrimaryButton.swift` |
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
| View | `<Feature>View.swift` | `LoginView.swift` |
| ViewModel | `<Feature>ViewModel.swift` | `LoginViewModel.swift` |
| Service | `<Domain>Service.swift` | `AuthService.swift` |
| Protocol | `<Name>Protocol.swift` | `AuthServiceProtocol.swift` |
| Model | `<Entity>.swift` | `User.swift` |
| DTO | `<Entity>DTO.swift` | `LoginResponseDTO.swift` |
| Component | `<Feature><Component>.swift` | `LoginButton.swift` |
| Extension | `<Type>+<Purpose>.swift` | `String+Validation.swift` |
| Test | `<TypeName>Tests.swift` | `LoginViewModelTests.swift` |
| Mock | `Mock<Name>.swift` | `MockAuthService.swift` |

### **Feature Module Structure**

When creating a new feature, follow this structure:

```
Screens/MyFeature/
├── MyFeatureView.swift           # Main view
├── MyFeatureViewModel.swift      # ViewModel
└── Components/                   # Optional: feature-specific components
    ├── MyFeatureHeader.swift
    ├── MyFeatureCard.swift
    └── MyFeatureButton.swift
```

### **Shared vs Feature-Specific Components**

**Use `Screens/<Feature>/Components/`** when:
- Component is only used in this feature
- Component has feature-specific logic
- Component is tightly coupled to feature

**Use `Theme/Components/` or create `Components/`** when:
- Component is used across multiple features
- Component is generic (Button, Card, TextField)
- Component is part of design system

---

## 🎯 Why This Structure?

### **Benefits**

✅ **Easy Navigation**: Find any feature in `Screens/` folder
✅ **Clear Separation**: View, ViewModel, Service layers are obvious
✅ **Scalability**: Add new features without touching existing code
✅ **Testability**: Each layer can be tested independently
✅ **Team Friendly**: Clear where to put new code
✅ **Maintainability**: Easy to refactor or remove features

### **Comparison with Clean Architecture**

| Aspect | Simple MVVM | Clean Architecture |
|--------|-------------|-------------------|
| **Folder Depth** | 2-3 levels | 4-5 levels |
| **Learning Curve** | Easy | Medium-Hard |
| **Feature Folder** | `Screens/Login/` | `Modules/Login/Presentation/Domain/Data/` |
| **Business Logic** | In Service | In UseCase |
| **Data Layer** | Service → APIClient | Repository → Service → APIClient |
| **Best For** | Small-Medium apps | Large, complex apps |

---

## 🔄 Migration Path

### From Simple MVVM to Clean Architecture

If your app grows and needs Clean Architecture:

1. **Add Domain layer**:
   ```
   Modules/Login/
   ├── Domain/
   │   ├── Entities/
   │   └── UseCases/
   ```

2. **Add Data layer**:
   ```
   Modules/Login/
   ├── Data/
   │   ├── Repositories/
   │   ├── Services/
   │   └── DTOs/
   ```

3. **Refactor**:
   - Move business logic: Service → UseCase
   - Add Repository between UseCase and Service
   - Separate DTOs from domain models

---

## 📝 Example: Adding a New Feature

### Scenario: Add "ProductDetail" feature

**Step 1: Create folder structure**
```bash
mkdir -p Swift_MVVM_Boilerplate/Screens/ProductDetail/Components
```

**Step 2: Create files**
```
Screens/ProductDetail/
├── ProductDetailView.swift
├── ProductDetailViewModel.swift
└── Components/
    ├── ProductImageGallery.swift
    ├── ProductInfoCard.swift
    └── AddToCartButton.swift
```

**Step 3: Create model (if needed)**
```swift
// Models/Product.swift
struct Product: Identifiable {
    let id: String
    let name: String
    let price: Double
    let description: String
    let images: [URL]
}
```

**Step 4: Create service (if needed)**
```swift
// Services/ProductService.swift
protocol ProductServiceProtocol {
    func getProduct(id: String) async throws -> Product
}

final class ProductService: ProductServiceProtocol {
    // Implementation
}
```

**Step 5: Register in DI**
```swift
// Core/DI/DIContainer.swift
func makeProductDetailViewModel(productId: String) -> ProductDetailViewModel {
    ProductDetailViewModel(
        productId: productId,
        productService: productService
    )
}
```

Done! ✅

---

## 🚀 Recommended Future Additions

As your app grows, consider adding:

- **`Analytics/`** - Analytics tracking
- **`Security/`** - Encryption, biometrics
- **`Offline/`** - Offline sync logic
- **`Components/`** - Shared UI components (if many)
- **`Modules/`** - If transitioning to Clean Architecture

---

**See also**:
- [ARCHITECTURE.md](./ARCHITECTURE.md) - Architecture principles
- [NAMING_CONVENTIONS.md](./NAMING_CONVENTIONS.md) - Naming rules
- [FEATURE_TEMPLATE.md](./FEATURE_TEMPLATE.md) - Feature example
