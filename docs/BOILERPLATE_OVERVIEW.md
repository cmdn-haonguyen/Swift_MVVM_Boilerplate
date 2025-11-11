# iOS MVVM SwiftUI Boilerplate

A production-ready iOS app template using **MVVM architecture** with **Clean Architecture principles**, built with **SwiftUI** and modern **async/await** patterns.

---

## 🎯 What Is This?

This boilerplate provides a structured, scalable foundation for iOS apps, eliminating boilerplate setup and enforcing best practices from day one.

### Key Features
- ✅ **MVVM + Clean Architecture** (Presentation → Domain → Data)
- ✅ **Protocol-based Dependency Injection** for testability
- ✅ **Async/Await** networking with generic API client
- ✅ **SwiftUI** with modern state management
- ✅ **Comprehensive testing** examples (Unit, Integration, UI)
- ✅ **Feature-based modules** for easy scaling
- ✅ **Complete Login screen example** ready to copy

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────┐
│               Presentation Layer                │
│    (SwiftUI Views + ViewModels)                │
└────────────────┬────────────────────────────────┘
                 │ Protocols
┌────────────────▼────────────────────────────────┐
│                Domain Layer                     │
│     (UseCases + Entities + Business Logic)     │
└────────────────┬────────────────────────────────┘
                 │ Protocols
┌────────────────▼────────────────────────────────┐
│                 Data Layer                      │
│  (Repositories + Services + DTOs + Mappers)    │
└─────────────────────────────────────────────────┘
```

**Read more**: [ARCHITECTURE.md](./ARCHITECTURE.md)

---

## 📁 Project Structure

```
Swift_MVVM_Boilerplate/
├── Modules/              # Feature modules
│   └── Login/            # Example: Login feature
│       ├── Presentation/ # Views & ViewModels
│       ├── Domain/       # UseCases & Entities
│       └── Data/         # Repositories & Services
├── Core/
│   ├── DI/               # Dependency injection
│   ├── Network/          # API client
│   └── Extensions/       # Utilities
├── Navigation/           # Routing
├── Theme/                # Design system
└── docs/                 # Documentation
```

**Read more**: [FOLDER_STRUCTURE.md](./FOLDER_STRUCTURE.md)

---

## 🚀 Quick Start

### 1. Clone & Setup
```bash
git clone <repository-url>
cd Swift_MVVM_Boilerplate
./Scripts/bootstrap.sh  # Install SwiftLint, SwiftFormat
```

### 2. Open Project
```bash
open Swift_MVVM_Boilerplate.xcworkspace
```

### 3. Build & Run
- Select target: `Swift_MVVM_Boilerplate`
- Select device: iPhone 15 Simulator
- Press `Cmd + R`

### 4. Create Your First Feature
Follow the step-by-step guide in [ONBOARDING.md](./ONBOARDING.md) to create a Login screen or any other feature.

---

## 📖 Documentation

| Document | Purpose |
|----------|---------|
| [ARCHITECTURE.md](./ARCHITECTURE.md) | Architecture patterns & principles |
| [FOLDER_STRUCTURE.md](./FOLDER_STRUCTURE.md) | Project layout explanation |
| [FEATURE_TEMPLATE.md](./FEATURE_TEMPLATE.md) | **Complete Login screen example** (copy-paste ready) |
| [DEPENDENCY_INJECTION.md](./DEPENDENCY_INJECTION.md) | DI container setup |
| [NETWORKING.md](./NETWORKING.md) | API client design |
| [TESTING.md](./TESTING.md) | Testing strategies & examples |
| [CODE_STYLE.md](./CODE_STYLE.md) | Swift style guide |
| [NAMING_CONVENTIONS.md](./NAMING_CONVENTIONS.md) | Naming rules |
| [ONBOARDING.md](./ONBOARDING.md) | Developer onboarding guide |
| [SCRIPTS.md](./SCRIPTS.md) | Automation scripts |

---

## 🧪 Testing

```bash
# Run all tests
xcodebuild test -scheme Swift_MVVM_Boilerplate -destination 'platform=iOS Simulator,name=iPhone 15'

# Or in Xcode
Cmd + U
```

**Coverage**: Unit tests for ViewModels, UseCases, Repositories + Integration tests + UI tests.

**Read more**: [TESTING.md](./TESTING.md)

---

## 🛠️ Code Quality Tools

### SwiftLint
```bash
swiftlint          # Check issues
swiftlint --fix    # Auto-fix
```

### SwiftFormat
```bash
swiftformat .      # Format all files
```

**Configuration**: See `.swiftlint.yml` and `.swiftformat` files.

**Read more**: [CODE_STYLE.md](./CODE_STYLE.md)

---

## 🎨 Example: Login Feature

This boilerplate includes a **complete Login screen** implementation:

- ✅ Full MVVM layers (View → ViewModel → UseCase → Repository → Service)
- ✅ Form validation (email format, password length)
- ✅ Error handling with user-friendly messages
- ✅ Loading states
- ✅ Secure token storage (Keychain)
- ✅ Unit tests for all layers

**See**: [FEATURE_TEMPLATE.md](./FEATURE_TEMPLATE.md) for complete code.

---

## 🔧 Technologies

- **Language**: Swift 5.9+
- **UI Framework**: SwiftUI
- **Minimum iOS**: 15.0
- **Concurrency**: async/await
- **Networking**: URLSession (generic APIClient)
- **Architecture**: MVVM + Clean Architecture
- **Dependency Injection**: Protocol-based factory pattern
- **Testing**: XCTest

---

## 📝 License

[Your License Here - e.g., MIT]

---

## 🤝 Contributing

1. Read [CODE_STYLE.md](./CODE_STYLE.md)
2. Create a feature branch
3. Follow the feature template structure
4. Write tests for new code
5. Run SwiftLint before committing
6. Submit a pull request

---

## 📞 Support

- **Issues**: Create a GitHub issue
- **Documentation**: Check `docs/` folder
- **Questions**: [Your team's communication channel]

---

## 🌟 What Makes This Boilerplate Special?

Unlike other templates, this boilerplate provides:

1. **Complete working example** (Login screen) with all layers implemented
2. **Copy-paste ready templates** - just search & replace "Login" with your feature name
3. **Production-ready patterns** - not just "hello world" examples
4. **Comprehensive testing** - shows how to test every layer
5. **Clear documentation** - AI agents can read and replicate the structure

---

**Ready to build?** Start with [ONBOARDING.md](./ONBOARDING.md) 🚀
