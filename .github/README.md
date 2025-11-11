# 🤖 GitHub Copilot Integration Guide

This boilerplate includes **GitHub Copilot prompt files** that automatically generate production-ready iOS code following MVVM + Clean Architecture patterns.

## 🎯 What This Enables

Instead of manually writing hundreds of lines of boilerplate code, you can:

1. **Copy** the `docs/` and `.github/` folders to your new project
2. **Open** in VS Code with GitHub Copilot
3. **Type** simple commands like: `/setup-project` or `/generate-login`
4. **Get** complete, production-ready code that follows all architecture patterns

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
├── ARCHITECTURE.md                  # Architecture patterns
├── FEATURE_TEMPLATE.md              # Complete Login example
├── NAMING_CONVENTIONS.md            # Naming rules
├── DEPENDENCY_INJECTION.md          # DI patterns
├── NETWORKING.md                    # API client
├── TESTING.md                       # Testing strategies
├── CODE_STYLE.md                    # Swift style guide
├── FOLDER_STRUCTURE.md              # Project layout
├── ONBOARDING.md                    # Developer guide
├── BOILERPLATE_OVERVIEW.md          # High-level summary
└── SCRIPTS.md                       # Automation scripts
```

---

## 🚀 Quick Start

### For New Projects

1. **Create new Xcode project**
   ```bash
   # In Xcode: File → New → Project → iOS App
   # Name: {{PROJECT_NAME}}, Interface: SwiftUI, Language: Swift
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
   - Core networking (APIClient)
   - DI container
   - Configuration management
   - Theme/Design tokens
   - Extensions
   - Scripts

5. **Generate Login screen**
   ```
   /generate-login
   ```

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

---

## 🎨 Available Prompts

### 1️⃣ setup-project.prompt.md
**Generates**: Complete project infrastructure

- APIClient with generic networking
- DIContainer for dependency injection
- Configuration (dev/staging/prod)
- Design tokens
- Extensions
- Scripts (bootstrap.sh)

**Usage**:
```
/setup-project
```

---

### 2️⃣ generate-login.prompt.md
**Generates**: Complete Login screen with auth

- Domain: User entity, LoginUseCase, AuthError
- Data: DTOs, Mapper, AuthRepository, AuthRemoteService
- Presentation: LoginViewModel, LoginView
- Token storage (Keychain)
- Form validation
- Unit tests

**Usage**:
```
/generate-login
```

---

### 3️⃣ generate-feature.prompt.md
**Generates**: Any custom feature

- All architecture layers (Domain/Data/Presentation)
- Protocol-based DI
- Error handling
- Tests with mocks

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
- `.github/copilot-instructions.md` (architecture rules)
- All files in `docs/` (patterns, examples, conventions)
- Prompt files in `.github/prompts/`

### 2. Prompt files guide generation

Each prompt file contains:
- What to generate (file structure, code templates)
- Success criteria (validation rules)
- References to documentation

### 3. Generated code follows patterns

Copilot generates code that:
- ✅ Follows MVVM + Clean Architecture
- ✅ Uses protocol-based DI
- ✅ Includes error handling
- ✅ Has no force unwraps
- ✅ Includes tests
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
| `ARCHITECTURE.md` | Understand overall architecture |
| `FEATURE_TEMPLATE.md` | See complete working example (Login) |
| `NAMING_CONVENTIONS.md` | Check naming rules |
| `DEPENDENCY_INJECTION.md` | Learn DI pattern |
| `NETWORKING.md` | API client usage |
| `TESTING.md` | Testing strategies |
| `CODE_STYLE.md` | Swift style rules |
| `ONBOARDING.md` | Step-by-step dev guide |

---

## 🌟 Benefits

### Traditional Approach
❌ Hours of boilerplate coding  
❌ Risk of inconsistent patterns  
❌ Manual test setup  
❌ Forgetting layers

### With Copilot Prompts
✅ Seconds to generate complete features  
✅ Consistent architecture patterns  
✅ Tests auto-generated  
✅ All layers included automatically

---

## 📦 What Gets Generated

When you use prompts, Copilot generates:

**Domain Layer**
- Entities (clean models)
- UseCase protocols
- UseCase implementations
- Domain-specific errors

**Data Layer**
- DTOs (API response models)
- Mappers (DTO → Entity)
- Service protocols
- Service implementations
- Repository protocols
- Repository implementations

**Presentation Layer**
- ViewModels (@MainActor, @Published)
- Views (SwiftUI with best practices)
- Loading/error states
- Form validation

**Supporting**
- DI registration
- Unit tests
- Mock objects
- Extensions (if needed)

---

## 🚀 Next Steps

1. **Copy** `docs/` and `.github/` to your new project
2. **Open** project in VS Code
3. **Use Copilot commands** (Cmd + I):
   - Start with `/setup-project`
   - Then `/generate-login`
   - Add features with `/generate-feature <FeatureName>`
4. **Read** `docs/FEATURE_TEMPLATE.md` for complete example
5. **See** `.github/copilot-instructions.md` for command details

---

**Happy coding with AI! 🤖✨**
