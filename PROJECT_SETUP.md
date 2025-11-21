# Swift_MVVM_Boilerplate - Project Setup Complete ✅

## Project Overview

This is a **Simple MVVM UIKit Boilerplate** project following a 3-layer architecture:
- **View** (ViewController) → **ViewModel** → **Service**

## 📁 Project Structure

```
Swift_MVVM_Boilerplate/
├── Core/
│   ├── DI/
│   │   └── DIContainer.swift          # ViewModel factory
│   ├── Network/
│   │   ├── APIClient.swift            # Singleton network client
│   │   ├── Endpoint.swift             # Request configuration
│   │   ├── NetworkError.swift         # Typed network errors
│   │   └── AnyEncodable.swift         # Encoding helper
│   └── Security/
│       └── TokenStore.swift           # Singleton Keychain manager
├── Screens/                           # Feature screens (ViewControllers + ViewModels)
├── Models/                            # Domain models
│   └── DTOs/                          # Data Transfer Objects
├── Services/                          # Business logic + API calls
│   └── Protocols/                     # Service protocols for testing
├── Navigation/
│   └── RootCoordinatorView.swift     # Main navigation coordinator
├── Theme/
│   └── DesignTokens.swift            # Design system (colors, spacing, typography)
├── Configurations/
│   └── Configuration.swift           # Environment-based config
└── Extensions/
    └── UIView+Extension.swift        # UIKit helpers
```

## 🎯 Architecture Principles

### Simple MVVM (3 Layers Only)
```
ViewController (UIKit)
  ↓ observes via Combine
ViewModel (@Published properties)
  ↓ calls
Service (validation + API + mapping + business logic)
  ↓ uses
APIClient.shared (singleton)
```

### Key Patterns
- ✅ **Singleton Infrastructure**: `APIClient.shared`, `TokenStore.shared`
- ✅ **Protocol-Based Services**: All services have protocols for testing
- ✅ **Dependency Injection**: ViewModels receive services via initializer
- ✅ **Async/Await**: Modern concurrency throughout
- ✅ **Combine**: Reactive state management in ViewModels
- ✅ **@MainActor**: All ViewModels marked for main thread safety

## 🚀 Getting Started

### 1. Run Bootstrap Script
```bash
./Scripts/bootstrap.sh
```

This will install:
- Homebrew (if needed)
- SwiftLint (code linting)
- SwiftFormat (code formatting)

### 2. Open Project
```bash
open Swift_MVVM_Boilerplate.xcodeproj
```

### 3. Build & Run
- Select your target device/simulator
- Press `Cmd + B` to build
- Press `Cmd + R` to run

## 📝 Generated Files

### Core Infrastructure
- ✅ `Core/Network/APIClient.swift` - Singleton for all API calls
- ✅ `Core/Network/Endpoint.swift` - Request configuration struct
- ✅ `Core/Network/NetworkError.swift` - Typed error handling
- ✅ `Core/Network/AnyEncodable.swift` - Generic encoding helper
- ✅ `Core/DI/DIContainer.swift` - ViewModel factory pattern
- ✅ `Core/Security/TokenStore.swift` - Keychain-based token storage
- ✅ `Configurations/Configuration.swift` - Environment config (DEV/STG/PROD)
- ✅ `Theme/DesignTokens.swift` - Design system tokens
- ✅ `Extensions/UIView+Extension.swift` - UIKit helper methods
- ✅ `Navigation/RootCoordinatorView.swift` - Root navigation

### Configuration Files
- ✅ `.swiftlint.yml` - Linting rules
- ✅ `.swiftformat` - Formatting rules
- ✅ `Scripts/bootstrap.sh` - Development setup script

## 🔧 Configuration

### API Base URL
Update in `Configurations/Configuration.swift`:
```swift
static var apiBaseURL: String {
    switch current {
    case .development:
        return "https://api-dev.yourapp.com"  // ← Update this
    case .staging:
        return "https://api-staging.yourapp.com"
    case .production:
        return "https://api.yourapp.com"
    }
}
```

### Build Configurations
Add build flags in Xcode:
- DEV: `-DDEV`
- STG: `-DSTG`
- PROD: (default, no flag)

## 📚 Next Steps

### Generate Login Screen
```bash
# Use GitHub Copilot command
/generate-login
```

This will create:
- `LoginViewController.swift`
- `LoginViewModel.swift`
- `AuthService.swift` + `AuthServiceProtocol.swift`
- `User.swift` (domain model)
- `LoginResponseDTO.swift`
- Unit tests

### Generate Custom Feature
```bash
# Use GitHub Copilot command
/generate-feature <FeatureName>

# Example:
/generate-feature ProductList
```

This will create all layers for your feature following the Simple MVVM pattern.

## 🧪 Testing

### Run Tests
```bash
# Command line
xcodebuild test -scheme Swift_MVVM_Boilerplate

# Or in Xcode
Cmd + U
```

### Test Coverage Goals
- ViewModels: 90%+ coverage
- Services: 85%+ coverage
- Views: Manual testing

## 📖 Documentation

Read the following guides for detailed information:

1. **[ARCHITECTURE.md](docs/ARCHITECTURE.md)** - Simple MVVM architecture overview
2. **[ONBOARDING.md](docs/ONBOARDING.md)** - Complete feature creation guide
3. **[NAMING_CONVENTIONS.md](docs/NAMING_CONVENTIONS.md)** - File and class naming
4. **[DEPENDENCY_INJECTION.md](docs/DEPENDENCY_INJECTION.md)** - DI pattern
5. **[NETWORKING.md](docs/NETWORKING.md)** - APIClient usage
6. **[TESTING.md](docs/TESTING.md)** - Testing guidelines
7. **[CODE_STYLE.md](docs/CODE_STYLE.md)** - Swift style guide

## 🎨 Design System

### Using Design Tokens
```swift
// Colors
view.backgroundColor = DesignTokens.Colors.background
label.textColor = DesignTokens.Colors.text

// Spacing
stackView.spacing = DesignTokens.Spacing.md

// Typography
label.font = DesignTokens.Typography.headline

// Corner Radius
button.layer.cornerRadius = DesignTokens.CornerRadius.medium

// Shadows
view.applyShadow(DesignTokens.Shadow.medium)
```

## 🛠️ Development Tools

### SwiftLint
```bash
# Run manually
swiftlint

# Auto-fix
swiftlint --fix
```

### SwiftFormat
```bash
# Format all files
swiftformat .

# Check only
swiftformat --lint .
```

## 🚫 Common Mistakes to Avoid

1. ❌ Creating UseCase or Repository layers (not in Simple MVVM)
2. ❌ Injecting APIClient into Services (use `APIClient.shared`)
3. ❌ Using concrete types instead of protocols for Services
4. ❌ Forgetting `@MainActor` on ViewModels
5. ❌ Using force unwrap `!` (use guard/if let)
6. ❌ Exposing DTOs to ViewModels (map in Service layer)
7. ❌ Skipping error handling
8. ❌ Not writing unit tests

## 📦 Dependencies

This boilerplate uses **native iOS frameworks only**:
- Foundation
- UIKit
- Combine
- SwiftUI (for navigation coordinator)
- Security (Keychain)

No third-party dependencies! 🎉

## 🤝 Contributing

When adding new features:
1. Follow the Simple MVVM pattern (3 layers only)
2. Use protocol-based Services
3. Register ViewModels in DIContainer
4. Write unit tests (90%+ for ViewModels, 85%+ for Services)
5. Use design tokens from Theme/
6. Follow naming conventions

## 📄 License

[Add your license here]

---

**Project Setup Complete!** 🎉

Ready to build your first feature? Use `/generate-login` or `/generate-feature <Name>` commands!
