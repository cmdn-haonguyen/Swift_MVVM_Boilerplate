# 🤖 GitHub Copilot Integration Guide

This boilerplate includes **GitHub Copilot prompt files** that automatically generate production-ready iOS code following **Simple MVVM Architecture** (3 layers: ViewController → ViewModel → Service).

## 🎯 What This Enables

Instead of manually writing hundreds of lines of boilerplate code, you can:

1. **Copy** the `docs/` and `.github/` folders to your new project
2. **Open** in VS Code with GitHub Copilot
3. **Type** simple commands like: `/setup-project` or `/generate-login`
4. **Get** complete, production-ready code with simple MVVM (only 3 layers, no Clean Architecture)

---

## 📁 File Structure

```
.github/
├── copilot-instructions.md          # Global instructions for Copilot
└── prompts/
    ├── README.md                    # Prompt usage guide
    ├── setup-project.prompt.md             # Initialize new project
    ├── generate-login.prompt.md            # Generate Login screen
    └── generate-feature.prompt.md          # Generate custom features

docs/
├── ARCHITECTURE.md                  # Simple 3-layer MVVM architecture
├── ONBOARDING.md                    # Complete feature creation guide (PRIMARY)
├── NAMING_CONVENTIONS.md            # Naming rules
├── DEPENDENCY_INJECTION.md          # DI patterns (ViewModel creation only)
├── NETWORKING.md                    # APIClient.shared singleton
├── TESTING.md                       # Testing ViewModels and Services
├── CODE_STYLE.md                    # Swift style guide
├── BOILERPLATE_OVERVIEW.md          # High-level summary
└── SCRIPTS.md                       # Automation scripts
```

---

## 🚀 Quick Start

### For New Projects

1. **Create new Xcode project**
   ```bash
   # In Xcode: File → New → Project → iOS App
   # Name: {{PROJECT_NAME}}, Interface: Storyboard, Language: Swift
   ```

2. **Copy boilerplate documentation**
   ```bash
   cp -r /path/to/boilerplate/docs /path/to/{{PROJECT_NAME}}/
   cp -r /path/to/boilerplate/.github /path/to/{{PROJECT_NAME}}/
   ```

3. **Open in VS Code**
   ```bash
   code /path/to/{{PROJECT_NAME}}/
   ```

4. **Use Copilot commands to generate code**
   
   Open Copilot Chat (`Cmd + I`) and run:
   
   ```
   /setup-project
   ```
   
   This generates:
   - Core networking (APIClient.shared singleton)
   - DI container (creates ViewModels only)
   - TokenStore.shared (singleton)
   - Configuration management
   - Theme/Design tokens
   - Extensions
   - Scripts
   - Folder structure (Screens/, Models/, Services/)

5. **Generate Login screen**
   ```
   /generate-login
   ```
   Creates: LoginViewController, LoginViewModel, AuthService (only 3 layers)

6. **Generate more features**
   
   Simple:
   ```
   /generate-feature Profile
   ```
   
   With requirements (better):
   ```
   /generate-feature Profile
   
   Requirements:
   - API: GET /api/v1/user/profile
   - Display: name, email, avatar, bio
   - Actions: Edit, Logout
   ```
   
   Generates only 3 layers: View, ViewModel, Service (no UseCase, no Repository)

---

## 🎨 Available Prompts

### 1️⃣ setup-project.prompt.md
**Generates**: Complete project infrastructure (Simple MVVM)

- APIClient.shared (singleton, no protocol)
- DIContainer (creates ViewModels only)
- TokenStore.shared (singleton)
- Configuration (dev/staging/prod)
- Design tokens
- Extensions
- Scripts (bootstrap.sh)
- Folder structure: Screens/, Models/, Services/

**Usage**:
```
/setup-project
```

---

### 2️⃣ generate-login.prompt.md
**Generates**: Complete Login screen with auth (3 layers only)

- Models: User, AuthError
- DTOs: LoginRequestDTO, LoginResponseDTO
- Service: AuthService (handles validation + API + mapping + token storage)
- ViewModel: LoginViewModel (injects AuthService)
- View: LoginView
- Unit tests (ViewModel + Service)

**Usage**:
```
/generate-login
```

---

### 3️⃣ generate-feature.prompt.md
**Generates**: Any custom feature (Simple MVVM - 3 layers)

- Model layer (domain models + DTOs)
- Service layer (protocol + implementation with all logic)
- Presentation layer (ViewModel + View)
- Tests with MockService

**Usage - Simple**:
```
/generate-feature Settings
```

**Usage - With Requirements** (Recommended):
```
/generate-feature Profile

Requirements:
- API: GET /api/v1/user/profile
- Display: name, email, avatar, bio
- Actions: Edit, Logout
- Validation: Name (2-50 chars), Email format
```

**Usage - Detailed**:
```
/generate-feature ShoppingCart

## API Endpoints
- GET /api/v1/cart
- POST /api/v1/cart/items
- PUT /api/v1/cart/items/{id}
- DELETE /api/v1/cart/items/{id}

## Display
- Items: image, name, price, quantity
- Total price calculation

## Actions
- Update quantity, Remove item, Checkout

## Business Rules
- Min qty: 1, Max: 99
- Auto-remove if qty = 0
```

**More Examples**: See [.github/prompts/generate-feature.prompt.md](.github/prompts/generate-feature.prompt.md) for 6+ detailed examples

---

## 📚 How It Works

### 1. Copilot reads documentation automatically

When you reference `@workspace`, Copilot reads:
- `.github/copilot-instructions.md` (Simple MVVM architecture rules)
- All files in `docs/` (patterns, examples, conventions)
- Prompt files in `.github/prompts/`

### 2. Prompt files guide generation

Each prompt file contains:
- What to generate (file structure, code templates)
- Success criteria (validation rules)
- References to documentation

### 3. Generated code follows patterns

Copilot generates code that:
- ✅ Follows Simple MVVM (only 3 layers: View → ViewModel → Service)
- ✅ Uses protocol-based Services for testing
- ✅ Uses singletons for infrastructure (APIClient.shared, TokenStore.shared)
- ✅ Includes error handling
- ✅ Has no force unwraps
- ✅ Includes tests (ViewModel 90%+, Service 85%+)
- ✅ Follows naming conventions

---

## 💡 Example Workflow

### Creating a new app from scratch

```bash
# 1. Create Xcode project
# (In Xcode: New → iOS App → {{PROJECT_NAME}})

# 2. Copy boilerplate
cd {{PROJECT_NAME}}
cp -r ~/path/to/boilerplate/docs .
cp -r ~/path/to/boilerplate/.github .

# 3. Open in VS Code
code .

# 4. Generate infrastructure (Copilot Chat: Cmd + I)
/setup-project

# 5. Generate Login
/generate-login

# 6. Generate Home feature
/generate-feature Home

# 7. Build in Xcode
xed .
# Press Cmd + B to build
```

---

## 🎯 Best Practices

### ✅ Do

1. **Provide clear requirements**
   ```
   ✅ Good:
   /generate-feature Profile
   
   Requirements:
   - API: GET /api/v1/user/profile
   - Display: name, email, avatar, bio, phone
   - Actions: Edit profile, Change avatar, Logout
   - Validation: Name (2-50 chars), Email format, Phone (10 digits)
   
   ❌ Bad (too vague):
   /generate-feature Profile
   (No requirements provided - AI will ask for details)
   ```

2. **Specify API details**
   ```
   ✅ Good:
   API: GET /api/v1/products?page={page}&limit={limit}
   
   ✅ For multiple endpoints:
   APIs:
   - GET /api/v1/tasks (list all)
   - POST /api/v1/tasks (create new)
   - PUT /api/v1/tasks/{id} (update)
   - DELETE /api/v1/tasks/{id} (delete)
   ```

3. **Use structured format for complex features**
   ```
   ✅ /generate-feature ShoppingCart
   
   ## API Endpoints
   - GET /api/v1/cart
   - POST /api/v1/cart/items
   - PUT /api/v1/cart/items/{id}
   - DELETE /api/v1/cart/items/{id}
   
   ## Display
   - Items: image, name, price, quantity, subtotal
   - Total price
   - Empty state message
   
   ## Actions
   - Increase/decrease quantity
   - Remove item (swipe to delete)
   - Clear all items
   - Proceed to checkout
   
   ## Business Rules
   - Min quantity: 1, Max: 99
   - Auto-remove if quantity = 0
   - Debounce quantity updates: 500ms
   - Calculate total = sum(price × quantity)
   
   ## Validations
   - Product must exist in inventory
   - Stock availability check
   - Price must be > 0
   ```

3. **Let AI auto-detect project name**
   ```
   ✅ /setup-project         # AI detects from .xcodeproj
   ✅ /generate-login        # Uses detected project name
   ```

4. **Verify generated code**
   - Check all layers exist
   - Protocols used for DI
   - Error handling present
   - Tests included

### ❌ Don't

1. **Be vague**
   ```
   ❌ "Create a feature"
   ```

2. **Skip documentation**
   ```
   ❌ Not copying docs/ folder to new project
   ```

3. **Generate partial features**
   ```
   ❌ "Just generate the ViewModel"
   ```

---

## 🔧 Customization

### Adding Your Own Prompts

1. Create new `.md` file in `.github/prompts/`
2. Follow this structure:

```markdown
---
title: Your Prompt Title
description: What it does
---

# Prompt Name

## Prerequisites
What's needed before using this

## Instructions
Step-by-step generation guide

## Example Usage
Sample prompts

## Success Criteria
How to verify results

## References
Links to docs
```

3. Test with Copilot
4. Update `.github/prompts/README.md`

---

## 🐛 Troubleshooting

### Copilot not reading docs

**Problem**: Generated code doesn't follow patterns

**Solution**: Use the commands which automatically read all documentation:
```
/generate-feature Profile
```

### Missing imports

**Problem**: Code has compilation errors

**Solution**: Make sure core infrastructure exists first:
```
/setup-project
```

### Generated code missing layers

**Solution**: The commands automatically generate all layers. Just use:
```
/generate-feature Profile
```

All layers (Domain, Data, Presentation) and tests are generated automatically.

---

## 📖 Documentation Guide

| Document | When to Use |
|----------|-------------|
| `ARCHITECTURE.md` | Understand Simple 3-layer MVVM |
| `ONBOARDING.md` | **PRIMARY**: Complete feature creation guide |
| `NAMING_CONVENTIONS.md` | Check naming rules |
| `DEPENDENCY_INJECTION.md` | Learn DI pattern (ViewModel creation only) |
| `NETWORKING.md` | APIClient.shared singleton usage |
| `TESTING.md` | Testing ViewModels and Services |
| `CODE_STYLE.md` | Swift style rules |
| `BOILERPLATE_OVERVIEW.md` | High-level summary |

---

## 🌟 Benefits

### Traditional Clean Architecture
❌ Hours of boilerplate coding  
❌ 5+ layers (UseCase, Repository, Mapper, etc.)
❌ Risk of inconsistent patterns  
❌ Over-engineering for simple apps

### With Simple MVVM + Copilot Prompts
✅ Seconds to generate complete features  
✅ Only 3 layers (View, ViewModel, Service)
✅ Consistent architecture patterns  
✅ Tests auto-generated (90%+ ViewModel, 85%+ Service)
✅ Less boilerplate, more productivity

---

## 📦 What Gets Generated (Simple MVVM - Only 3 Layers)

When you use prompts, Copilot generates:

**Model Layer** (`Models/`)
- Domain models (clean, business-focused)
- DTOs (API response models in `Models/DTOs/`)
- Domain-specific errors

**Service Layer** (`Services/`)
- Service protocols (`Services/Protocols/`)
- Service implementations (handle validation + API calls + DTO mapping + business logic)
- Uses APIClient.shared singleton (not injected)

**Presentation Layer** (`Screens/`)
- ViewModels (@MainActor, @Published, inject Service)
- Views (SwiftUI with best practices)
- Loading/error states
- Form validation
- Optional UI components in `Components/` subfolder

**Supporting**
- DI registration (ViewModel creation only in DIContainer)
- Unit tests (ViewModel + Service)
- Mock objects (MockService)
- Extensions (if needed)

**Not Generated** (Simple MVVM doesn't need these):
- ❌ UseCase layer
- ❌ Repository layer
- ❌ Separate Mapper classes (mapping done inline in Service)

---

## 🚀 Next Steps

1. **Copy** `docs/` and `.github/` to your new project
2. **Open** project in VS Code
3. **Use Copilot commands** (Cmd + I):
   - Start with `/setup-project` (generates infrastructure)
   - Then `/generate-login` (creates Login with 3 layers)
   - Add features with `/generate-feature <FeatureName>` (only 3 layers)
4. **Read** `docs/ONBOARDING.md` for complete feature creation guide
5. **See** `.github/copilot-instructions.md` for command details

## 🎯 Key Points

- ✅ **Simple MVVM**: Only 3 layers (View → ViewModel → Service)
- ✅ **No Clean Architecture**: No UseCase, Repository, or Mapper layers
- ✅ **Singletons**: APIClient.shared, TokenStore.shared (not injected)
- ✅ **Service handles everything**: validation + API calls + DTO mapping + business logic
- ✅ **DI for testing**: Services have protocols, ViewModels inject Services
- ✅ **High test coverage**: ViewModel 90%+, Service 85%+

---

**Happy coding with Simple MVVM + AI! 🤖✨**
