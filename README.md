A production-ready iOS boilerplate with **Simple MVVM Architecture** (3 layers), **UIKit**, and **GitHub Copilot integration** for automated code generation.


## 🎯 What Makes This Special?

1. ✅ **Simple 3-Layer MVVM** - ViewController → ViewModel → Service (no Clean Architecture complexity)
2. ✅ **AI Commands with Auto-Detection** - Type `/setup-project` and AI detects your project name from `.xcodeproj`
3. ✅ **No Manual Configuration** - No need to replace "YourApp" or "PROJECT_NAME" placeholders
4. ✅ **Complete Documentation** (`docs/`) - AI reads and follows all patterns
5. ✅ **Production-Ready Examples** - Working Login flow with UIKit in `docs/ONBOARDING.md`
6. ✅ **Copy-Paste Ready** - Copy `docs/` and `.github/` to any project

---

## 🚀 Quick Start

### Option 1: Use AI Commands (Recommended) ⚡

```bash
# 1. Create new Xcode project
# File → New → Project → iOS App → Name: "MyAwesomeApp"

# 2. Copy template to your project
cd MyAwesomeApp
cp -r /path/to/boilerplate/docs .
cp -r /path/to/boilerplate/.github .

# 3. Open in VS Code with GitHub Copilot
code .

# 4. Use simple commands in Copilot Chat (Cmd + I):
/setup-project          # ✨ AI auto-detects "MyAwesomeApp"
/generate-login         # ✨ Generates complete login (3 layers: ViewController, ViewModel, Service)
/generate-feature Profile  # ✨ Generates Profile feature (only 3 layers)
```

**That's it!** No manual configuration needed. AI detects project name and generates production-ready code with simple MVVM architecture.

---

### Option 2: Use This Boilerplate Directly

```bash
git clone <repository-url>
cd Swift_MVVM_Boilerplate
./Scripts/bootstrap.sh
open Swift_MVVM_Boilerplate.xcworkspace
```

---

## 🎮 Available Commands

| Command | What It Does | Auto-Detect |
|---------|--------------|-------------|
| `/setup-project` | Generates project structure (Core, DI, Screens/, Models/, Services/) | ✅ Yes |
| `/generate-login` | Creates login with 3 layers (ViewController, ViewModel, Service) + tests | ✅ Yes |
| `/generate-feature <name>` | Generates feature with simple MVVM (no UseCase/Repository) | ✅ Yes |

---

## 🔍 How Auto-Detection Works

```
📁 MyAwesomeApp/
   └── MyAwesomeApp.xcodeproj
   
Command: /setup-project
AI: "Detected project name: MyAwesomeApp" ✅

Generated files automatically use:
- class AppDelegate: UIResponder, UIApplicationDelegate
- @testable import MyAwesomeApp
- Namespace: MyAwesomeApp

Architecture: Simple MVVM (3 layers only)
- Screens/Login/LoginViewController.swift
- Screens/Login/LoginViewModel.swift
- Services/AuthService.swift
```

**No manual find-replace needed!** 🎉

---

## ⚡ Example Workflow

```bash
# Day 1: Create Xcode project
# Name: "YourApp"

# Day 2: Copy template & open VS Code
cd YourApp
cp -r ../Swift_MVVM_Boilerplate/docs .
cp -r ../Swift_MVVM_Boilerplate/.github .
code .

# Day 3: Generate code with Copilot Chat
/setup-project          # AI: "Detected YourApp" ✅
/generate-login         # Creates login (ViewController, ViewModel, Service)
/generate-feature Tasks # Creates tasks feature (3 layers only)

# Day 4: Build and ship! 🚀
```

## 📚 Documentation

Complete documentation in `docs/`:
- **[ARCHITECTURE.md](docs/ARCHITECTURE.md)** - Simple 3-layer MVVM architecture
- **[ONBOARDING.md](docs/ONBOARDING.md)** - Complete feature creation guide (PRIMARY REFERENCE)
- **[NAMING_CONVENTIONS.md](docs/NAMING_CONVENTIONS.md)** - Naming rules
- **[DEPENDENCY_INJECTION.md](docs/DEPENDENCY_INJECTION.md)** - DI patterns (ViewModel creation only)
- **[NETWORKING.md](docs/NETWORKING.md)** - APIClient.shared singleton pattern
- **[TESTING.md](docs/TESTING.md)** - Testing ViewModels and Services
- **[CODE_STYLE.md](docs/CODE_STYLE.md)** - Swift style guidelines
- **[BOILERPLATE_OVERVIEW.md](docs/BOILERPLATE_OVERVIEW.md)** - High-level summary

## 🤖 GitHub Copilot Integration

This boilerplate includes prompt files for automated code generation:

- **[setup-project.prompt.md](.github/prompts/setup-project.prompt.md)** - Initialize new project
- **[generate-login.prompt.md](.github/prompts/generate-login.prompt.md)** - Generate Login screen
- **[generate-feature.prompt.md](.github/prompts/generate-feature.prompt.md)** - Generate custom features

See **[.github/README.md](.github/README.md)** for complete guide.