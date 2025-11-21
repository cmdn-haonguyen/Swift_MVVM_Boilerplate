# iOS MVVM UIKit Boilerplate

A production-ready iOS app template using **MVVM architecture**, built with **UIKit** and modern **async/await** patterns.

---

## 🎯 What Is This?

This boilerplate provides a structured, scalable foundation for iOS apps, eliminating boilerplate setup and enforcing best practices from day one.

### Key Features
- ✅ **Simple MVVM Architecture** (ViewController → ViewModel → Service)
- ✅ **Protocol-based Dependency Injection** for testability
- ✅ **Async/Await** networking with generic API client
- ✅ **UIKit** with Combine for reactive binding
- ✅ **Comprehensive testing** examples (Unit, Integration, UI)
- ✅ **Feature-based screens** for easy scaling
- ✅ **Complete Login screen example** ready to copy

---

## 🏗️ Architecture

```
┌─────────────────────────────────────────┐
│    View (UIViewController)              │
│    User Interface & Interactions        │
└──────────────┬──────────────────────────┘
               │ Combine bindings
               │ User Actions
┌──────────────▼──────────────────────────┐
│      ViewModel (@Published)             │
│   Presentation Logic & State            │
│        @Published properties            │
└──────────────┬──────────────────────────┘
               │ Protocol calls
┌──────────────▼──────────────────────────┐
│           Service Layer                 │
│  AuthService, UserService, etc.         │
│  Business Logic + API calls             │
└──────────────┬──────────────────────────┘
               │ Network requests
┌──────────────▼──────────────────────────┐
│          APIClient                      │
│    Generic networking layer             │
└─────────────────────────────────────────┘
```

**Simple MVVM**: Only 3 main layers - ViewController, ViewModel, and Service. Perfect for small to medium projects.

**Read more**: [ARCHITECTURE.md](./ARCHITECTURE.md)

---

## 📁 Project Structure

```
Swift_MVVM_Boilerplate/
├── App/                  # App entry point
├── Screens/              # Feature screens
│   ├── Login/            # Example: Login feature
│   │   ├── LoginViewController.swift
│   │   ├── LoginViewModel.swift
│   │   └── Views/        # Feature-specific custom views
│   ├── Home/
│   └── Profile/
├── Models/               # Domain models & DTOs
│   ├── User.swift
│   └── DTOs/
├── Services/             # Business logic & API calls
│   ├── AuthService.swift
│   └── Protocols/
├── Core/
│   ├── DI/               # Dependency injection
│   ├── Network/          # API client
│   ├── Storage/          # UserDefaults, Keychain
│   └── Extensions/       # Utilities
├── Navigation/           # Coordinator pattern
├── Theme/                # Design system
└── docs/                 # Documentation
```

**Simpler structure**: Features organized by screens, not by layers.

**Read more**: [FOLDER_STRUCTURE.md](./FOLDER_STRUCTURE.md)

---

## 🚀 Quick Start

### 1. Clone & Setup
```bash
git clone <repository-url>
cd Swift_MVVM_Boilerplate
./Scripts/bootstrap.sh  # Install SwiftLint, SwiftFormat (optional)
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

- ✅ Simple MVVM layers (View → ViewModel → Service)
- ✅ Form validation (email format, password length)
- ✅ Error handling with user-friendly messages
- ✅ Loading states
- ✅ Secure token storage (Keychain)
- ✅ Unit tests for ViewModel and Service

**See**: [FEATURE_TEMPLATE.md](./FEATURE_TEMPLATE.md) for complete code.

---

## 🔧 Technologies

- **Language**: Swift 5.9+
- **UI Framework**: UIKit
- **Minimum iOS**: 15.0
- **Concurrency**: async/await
- **Networking**: URLSession (generic APIClient)
- **Architecture**: Simple MVVM (ViewController → ViewModel → Service)
- **Reactive Binding**: Combine framework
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

1. **Simple but scalable** - MVVM without over-engineering
2. **Complete working example** (Login screen) with all components
3. **Copy-paste ready templates** - just search & replace "Login" with your feature name
4. **Production-ready patterns** - not just "hello world" examples
5. **Comprehensive testing** - shows how to test ViewModels and Services
6. **Clear documentation** - AI agents can read and replicate the structure
7. **Fast to understand** - New developers can be productive in hours, not days

---

**Ready to build?** Start with [ONBOARDING.md](./ONBOARDING.md) 🚀
