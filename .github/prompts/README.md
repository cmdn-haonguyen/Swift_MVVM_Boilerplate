# GitHub Copilot Prompts - Usage Guide

This folder contains prompt files that help GitHub Copilot generate code following the boilerplate's architecture patterns.

## 📋 Available Prompts

### 1. setup-project.prompt.md
**Purpose**: Initialize a new iOS project with core infrastructure

**When to use**: Starting a brand new project

**What it generates**:
- Core networking layer (APIClient, Endpoint, NetworkError)
- DIContainer for dependency injection
- Configuration management
- Theme/DesignTokens
- Extensions
- Project structure (folders)
- Configuration files (.swiftlint.yml, .swiftformat)
- Scripts (bootstrap.sh)

**Usage**:
```
/setup-project
```

AI will auto-detect your project name from `.xcodeproj` file.

---

### 2. generate-login.prompt.md
**Purpose**: Generate a complete Login screen with authentication

**When to use**: Need a Login/Authentication screen

**What it generates**:
- Complete Login feature (all layers: Domain/Data/Presentation)
- Email & password validation
- Loading states and error handling
- Token storage (Keychain)
- Unit tests for all components
- DI registration

**Usage**:
```
/generate-login
```

AI will use the auto-detected project name.

---

### 3. generate-feature.prompt.md
**Purpose**: Generate any custom feature following the architecture

**When to use**: Creating new features (Profile, Settings, Dashboard, etc.)

**What it generates**:
- Domain layer (Entity, UseCase, Errors)
- Data layer (DTO, Mapper, Service, Repository)
- Presentation layer (ViewModel, View)
- DI registration
- Unit tests with mocks

**Usage - Simple**:
```
/generate-feature Profile
```

**Usage - With Requirements** (Recommended):
```
/generate-feature Profile

Requirements:
- API: GET /api/v1/user/profile
- Display: name, email, avatar, bio, joinDate
- Actions: Edit profile, Change avatar, Logout
- Validation: Name required (2-50 chars), Email format
```

**Usage - Detailed**:
```
/generate-feature ShoppingCart

## API Endpoints
1. GET /api/v1/cart - Fetch cart items
2. POST /api/v1/cart/items - Add item
3. PUT /api/v1/cart/items/{id} - Update quantity
4. DELETE /api/v1/cart/items/{id} - Remove item

## Display Requirements
- List of cart items with image, name, price, quantity
- Total price calculation
- Empty state message
- Loading indicator

## User Actions
- Increase/decrease quantity
- Remove item (swipe to delete)
- Clear all items
- Proceed to checkout

## Business Rules
- Min quantity: 1, Max: 99
- Auto-remove if quantity = 0
- Debounce quantity changes (500ms)

## Validations
- Product must exist
- Stock available check
- Price must be > 0
```

AI will generate complete feature with all layers automatically based on your requirements.

---

## 🚀 How to Use in VS Code

### Prerequisites
1. **VS Code** with **GitHub Copilot** extension installed
2. This boilerplate's `docs/` and `.github/` folders in your project
3. Active Copilot subscription

### Step-by-Step

#### 1. Open Copilot Chat
- Press `Cmd + I` (Mac) or `Ctrl + I` (Windows)
- Or click the Copilot chat icon in the sidebar

#### 2. Reference Documentation
GitHub Copilot automatically reads:
- `.github/copilot-instructions.md` (global instructions)
- All files in `docs/` folder (architecture, patterns, examples)
- Prompt files in `.github/prompts/`

#### 3. Use Prompts

**For setup**:
```
/setup-project
```

**For Login screen**:
```
/generate-login
```

**For custom feature**:

Option 1 - Simple (AI will ask for details):
```
/generate-feature Profile
```

Option 2 - With Requirements (Recommended):
```
/generate-feature Profile

Requirements:
- API: GET /api/v1/user/profile
- Display: name, email, avatar, bio
- Actions: Edit profile, Logout
- Validation: Name required, Email format
```

Option 3 - Detailed Specification:
```
/generate-feature ShoppingCart

## API Endpoints
- GET /api/v1/cart
- POST /api/v1/cart/items
- PUT /api/v1/cart/items/{id}
- DELETE /api/v1/cart/items/{id}

## UI Requirements
- Cart item list (image, name, price, quantity)
- Total price display
- Empty state

## Actions
- Update quantity, Remove item, Checkout

## Business Rules
- Min qty: 1, Max: 99
- Auto-remove if qty = 0
```

#### 4. Review & Apply
- Copilot will generate code in chat
- Review the generated files
- Click "Apply" or copy code to your project
- Verify it compiles and follows patterns

---

## 📖 Prompt Structure

Each prompt file follows this structure:

```markdown
---
title: Prompt Title
description: What it does
---

# Prompt Name

## Prerequisites
What you need before using this prompt

## Instructions
Step-by-step what to generate

## Example Usage
Sample prompts

## Success Criteria
How to verify the generated code

## References
Links to relevant documentation
```

---

## 💡 Tips for Best Results

### 1. Provide Clear Requirements
```
❌ Bad: 
/generate-feature Profile

✅ Good:
/generate-feature Profile

Requirements:
- API: GET /api/v1/user/profile
- Display: name, email, avatar, bio
- Actions: Edit, Logout
- Validation: Name (2-50 chars), Email format
```

### 2. Specify API Details
```
✅ Include HTTP method and full path:
API: GET /api/v1/products?page={page}&limit={limit}

✅ For multiple endpoints:
APIs:
- GET /api/v1/tasks (list)
- POST /api/v1/tasks (create)
- PUT /api/v1/tasks/{id} (update)
- DELETE /api/v1/tasks/{id} (delete)
```

### 3. List All Display Fields
```
✅ Display: title, description, price, image, rating, stock, category
✅ Include data types if needed: price (Double), stock (Int), inStock (Bool)
```

### 4. Describe User Actions
```
✅ Actions:
- Tap to view details
- Pull to refresh
- Swipe to delete
- Add to favorites
- Share
```

### 5. Define Business Rules
```
✅ Business Rules:
- Min order: $10
- Max items: 50
- Free shipping if total > $50
- Tax rate: 10%
```

### 6. Include Validation Rules
```
✅ Validations:
- Email: Valid format, required
- Password: Min 8 chars, 1 uppercase, 1 number
- Phone: 10 digits, numeric only
- Age: 18-100
```

### 7. All Layers Generated Automatically
```
/generate-feature Profile

Requirements:
- API: GET /api/profile
- Display: name, email
```

Automatically generates:
- ✅ Domain: Entity, UseCase, Errors
- ✅ Data: DTO, Mapper, Repository, Service
- ✅ Presentation: ViewModel, View
- ✅ Tests: Unit tests with mocks
- ✅ DI: Registration in DIContainer

### 8. Common Use Cases

**Read-Only Display:**
```
/generate-feature UserProfile

Requirements:
- API: GET /api/user/{id}
- Display: avatar, name, email, bio, joinDate
- Actions: None (read-only)
```

**Form with Validation:**
```
/generate-feature RegisterUser

Requirements:
- API: POST /api/auth/register
- Fields: email, password, confirmPassword, fullName
- Validations:
  * Email: Valid format
  * Password: Min 8 chars, 1 uppercase, 1 number
  * ConfirmPassword: Must match password
  * FullName: Required, 2-50 chars
- Actions: Register, Cancel
```

**List with Pagination:**
```
/generate-feature PostList

Requirements:
- API: GET /api/posts?page={page}&limit=20
- Display per item: title, author, date, thumbnail
- Actions: Pull to refresh, Load more, Tap to view, Search
- Pagination: Page-based, 20 items per page
```

**CRUD Operations:**
```
/generate-feature TaskManager

Requirements:
- APIs:
  * GET /api/tasks (list)
  * POST /api/tasks (create)
  * PUT /api/tasks/{id} (update)
  * DELETE /api/tasks/{id} (delete)
- Display: title, description, dueDate, priority, isCompleted
- Actions: Add, Edit, Delete, Mark complete, Filter
- Validations: Title required, Due date must be future
```

**Local Storage Only:**
```
/generate-feature AppSettings

Requirements:
- No API (use UserDefaults)
- Settings: Theme (light/dark), Language (en/vi), Notifications (on/off)
- Actions: Save, Reset to defaults
- Storage: UserDefaults keys: "app.theme", "app.language"
```

### 9. Verify Generated Code
After generation, check:
- [ ] All layers created (Domain/Data/Presentation)
- [ ] Protocols used for DI
- [ ] Error handling included
- [ ] No force unwraps
- [ ] Tests generated
- [ ] Follows naming conventions
- [ ] API endpoints match requirements
- [ ] All fields displayed correctly
- [ ] Validations implemented
- [ ] Actions work as expected

---

## 🔄 Workflow Example

### Starting a New Project

1. **Create Xcode project**
   ```bash
   # Create new iOS App project in Xcode
   ```

2. **Copy boilerplate docs**
   ```bash
   cp -r /path/to/boilerplate/docs /path/to/new-project/
   cp -r /path/to/boilerplate/.github /path/to/new-project/
   ```

3. **Open in VS Code**
   ```bash
   code /path/to/new-project/
   ```

4. **Generate core infrastructure**
   ```
   Copilot Chat (Cmd + I): /setup-project
   ```

5. **Generate Login screen**
   ```
   Copilot Chat: /generate-login
   ```

6. **Generate additional features**
   ```
   Copilot Chat: /generate-feature Home
   ```

7. **Build and test**
   ```bash
   # Open in Xcode
   xed .
   
   # Build: Cmd + B
   # Test: Cmd + U
   ```

---

## 🐛 Troubleshooting

### Copilot not reading documentation
**Solution**: Make sure files are in correct locations:
- `.github/copilot-instructions.md` (root level)
- `.github/prompts/*.md`
- `docs/*.md`

### Generated code doesn't follow patterns
**Solution**: Commands automatically read all documentation. Just use:
```
/generate-feature Profile
```

The command automatically follows patterns from `docs/FEATURE_TEMPLATE.md`.

### Missing imports or errors
**Solution**:
1. Make sure core infrastructure is created first:
   ```
   /setup-project
   ```
2. Then generate features:
   ```
   /generate-login
   ```

### Code not testable
**Solution**: Commands automatically generate testable code with protocols and mocks. No additional configuration needed.

---

## 📚 Additional Resources

- **Real-world examples**: `.github/FEATURE_EXAMPLES.md` - 10+ copy-paste ready examples
- **Architecture patterns**: `docs/ARCHITECTURE.md`
- **Complete example**: `docs/FEATURE_TEMPLATE.md`
- **Naming rules**: `docs/NAMING_CONVENTIONS.md`
- **Testing guide**: `docs/TESTING.md`
- **Onboarding**: `docs/ONBOARDING.md`

---

## 🤝 Contributing

To add new prompts:

1. Create `.md` file in `.github/prompts/`
2. Follow existing prompt structure
3. Include clear examples
4. Reference relevant docs
5. Test with Copilot
6. Update this README

---

**Happy coding with AI assistance! 🚀**
