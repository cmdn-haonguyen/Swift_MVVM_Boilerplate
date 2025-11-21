# Quick Command Reference

Simple commands for GitHub Copilot to generate code.

## 🎮 Commands

```bash
/setup-project          # Setup project infrastructure
/generate-login         # Generate login screen
/generate-feature Name  # Generate any feature
```

## 🔍 Auto-Detection

AI automatically detects your project name from:
1. `*.xcodeproj` file
2. Parent folder name
3. Asks if unclear

## 📝 Examples

### Simple Usage
```bash
# In VS Code Copilot Chat (Cmd + I):

/setup-project                 # Detects "MyApp" from MyApp.xcodeproj
/generate-login                # Uses "MyApp" namespace
/generate-feature Profile      # AI will ask for details
/generate-feature Settings     # AI will ask for details
```

### With Requirements (Better Results)
```bash
/generate-feature Profile

Requirements:
- API: GET /api/v1/user/profile
- Display: name, email, avatar, bio, phone
- Actions: Edit profile, Change avatar, Logout
- Validation: Name (2-50 chars), Email format, Phone (10 digits)
```

### Complex Feature Example
```bash
/generate-feature ShoppingCart

## API Endpoints
- GET /api/v1/cart - Fetch cart
- POST /api/v1/cart/items - Add item
- PUT /api/v1/cart/items/{id} - Update quantity
- DELETE /api/v1/cart/items/{id} - Remove item

## Display
- Cart items: image, name, price, quantity, subtotal
- Total price
- Empty state: "Your cart is empty"

## Actions
- Increase/decrease quantity
- Remove item (swipe to delete)
- Clear all
- Checkout

## Business Rules
- Min quantity: 1, Max: 99
- Auto-remove if quantity = 0
- Debounce updates: 500ms

## Validations
- Product must exist
- Stock available
- Price > 0
```

## ✨ What Gets Generated

### `/setup-project`
- Core/Network/APIClient.swift (singleton)
- Core/DI/DIContainer.swift (creates ViewModels only)
- Core/Storage/TokenStore.swift (singleton)
- Configurations/
- Theme/ (UIKit design tokens)
- Scripts/
- .swiftlint.yml
- Folder structure: Screens/, Models/, Services/

### `/generate-login`
- Models/ (User, LoginRequestDTO, LoginResponseDTO, AuthError)
- Services/ (AuthServiceProtocol, AuthService)
- Screens/Login/ (LoginViewController, LoginViewModel)
- Tests with mocks (ViewModel 90%+, Service 85%+)

### `/generate-feature <Name>`
**Basic Usage:**
- Same structure as Login
- Customized for your feature
- Only 3 layers + tests

**With Requirements (Recommended):**
```bash
/generate-feature Profile

Requirements:
- API: GET /api/v1/user/profile
- Display: name, email, avatar, bio
- Actions: Edit profile, Logout
- Validation: Name required (2-50 chars)
```

**What Gets Generated (Simple MVVM - 3 Layers Only):**
- Models: Entity + DTOs + Errors
- Services: ServiceProtocol + Service (handles validation + API + mapping)
- Screens: ViewController + ViewModel with UIKit/Combine
- Tests: ViewModel (90%+) and Service (85%+) with mocks
- DI: ViewModel creation only

## 🚀 Quick Start

```bash
# 1. Create Xcode project
# 2. Copy docs/ and .github/ to your project
# 3. Open in VS Code
# 4. Use commands in Copilot Chat (Cmd + I)

/setup-project
/generate-login
/generate-feature Profile
```

## 📚 More Info

- **[.github/FEATURE_EXAMPLES.md](.github/FEATURE_EXAMPLES.md)** - 10+ real-world examples (MUST READ!)
- **[.github/README.md](.github/README.md)** - Full Copilot guide
- **[.github/copilot-instructions.md](.github/copilot-instructions.md)** - Command details
- **[docs/FEATURE_TEMPLATE.md](docs/FEATURE_TEMPLATE.md)** - Complete Login example

---

**That's it!** No configuration needed. Just use the commands. 🎉
