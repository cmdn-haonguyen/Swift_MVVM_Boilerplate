A production-ready iOS boilerplate with **MVVM + Clean Architecture**, **SwiftUI**, and **GitHub Copilot integration** for automated code generation.


## 🎯 What Makes This Special?

1. ✅ **AI Commands with Auto-Detection** - Type `/setup-project` and AI detects your project name from `.xcodeproj`
2. ✅ **No Manual Configuration** - No need to replace "YourApp" or "PROJECT_NAME" placeholders
3. ✅ **Complete Documentation** (`docs/`) - AI reads and follows all patterns
4. ✅ **Production-Ready Examples** - Working Login flow in `docs/FEATURE_TEMPLATE.md`
5. ✅ **Copy-Paste Ready** - Copy `docs/` and `.github/` to any project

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
/generate-login         # ✨ Generates complete login flow
/generate-feature Profile  # ✨ Generates Profile feature
```

**That's it!** No manual configuration needed. AI detects project name and generates production-ready code.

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
| `/setup-project` | Generates complete project structure (Core, DI, Config, Theme) | ✅ Yes |
| `/generate-login` | Creates login screen with all layers + tests | ✅ Yes |
| `/generate-feature <name>` | Generates custom feature (e.g., Profile, Settings) | ✅ Yes |

---

## 🔍 How Auto-Detection Works

```
📁 MyAwesomeApp/
   └── MyAwesomeApp.xcodeproj
   
Command: /setup-project
AI: "Detected project name: MyAwesomeApp" ✅

Generated files automatically use:
- struct MyAwesomeAppApp: App
- @testable import MyAwesomeApp
- Namespace: MyAwesomeApp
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
/generate-login         # Creates login module
/generate-feature Tasks # Creates tasks module

# Day 4: Build and ship! 🚀
```

## 📚 Documentation

Complete documentation in `docs/`:
- **[ARCHITECTURE.md](docs/ARCHITECTURE.md)** - Architecture overview
- **[FEATURE_TEMPLATE.md](docs/FEATURE_TEMPLATE.md)** - Complete Login example (PRIMARY REFERENCE)
- **[NAMING_CONVENTIONS.md](docs/NAMING_CONVENTIONS.md)** - Naming rules
- **[DEPENDENCY_INJECTION.md](docs/DEPENDENCY_INJECTION.md)** - DI patterns
- **[NETWORKING.md](docs/NETWORKING.md)** - API client
- **[TESTING.md](docs/TESTING.md)** - Testing strategies
- **[ONBOARDING.md](docs/ONBOARDING.md)** - Developer guide

## 🤖 GitHub Copilot Integration

This boilerplate includes prompt files for automated code generation:

- **[setup-project.prompt.md](.github/prompts/setup-project.prompt.md)** - Initialize new project
- **[generate-login.prompt.md](.github/prompts/generate-login.prompt.md)** - Generate Login screen
- **[generate-feature.prompt.md](.github/prompts/generate-feature.prompt.md)** - Generate custom features

See **[.github/README.md](.github/README.md)** for complete guide.