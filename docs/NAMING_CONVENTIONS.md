# Naming Conventions

Consistent naming improves readability, maintainability, and enables automated code generation.

---

## 📋 Component Naming Patterns

| Component | Pattern | Example | Folder |
|-----------|---------|---------|--------|
| **ViewController** | `<Feature>ViewController` | `LoginViewController.swift` | `Screens/Login/` |
| **ViewModel** | `<Feature>ViewModel` | `LoginViewModel.swift` | `Screens/Login/` |
| **Service** | `<Domain>Service` | `AuthService.swift` | `Services/` |
| **Service Protocol** | `<Domain>ServiceProtocol` | `AuthServiceProtocol.swift` | `Services/Protocols/` |
| **Model (Domain)** | `<Entity>` | `User.swift` | `Models/` |
| **DTO** | `<Entity>DTO` | `UserDTO.swift`, `LoginResponseDTO.swift` | `Models/DTOs/` |
| **Protocol** | `<Name>Protocol` | `TokenStoreProtocol.swift` | Same as implementation |
| **Coordinator** | `<Feature>Coordinator` | `AppCoordinator.swift` | `Navigation/` |
| **Custom View** | `<Feature><Component>View` | `LoginButton.swift`, `HomeCardView.swift` | `Screens/<Feature>/Views/` |
| **Cell** | `<Feature>Cell` | `ProductCell.swift`, `UserCell.swift` | `Screens/<Feature>/Views/` |
| **Extension** | `<Type>+<Purpose>` | `String+Validation.swift` | `Core/Extensions/` |
| **Tests** | `<TypeName>Tests` | `LoginViewModelTests.swift` | `Tests/ViewModelTests/` |
| **Mock** | `Mock<Name>` | `MockAuthService.swift` | `Tests/Mocks/` |
| **Error** | `<Domain>Error` | `AuthError`, `NetworkError` | Same as related code |
| **Utility** | `<Purpose>` | `Validators.swift`, `Logger.swift` | `Utilities/` |

---

## 🎯 Naming Rules by Component Type

### **1. ViewControllers**

**Pattern**: `<Feature>ViewController.swift`

```swift
// ✅ Good
LoginViewController.swift
HomeViewController.swift
ProfileViewController.swift
ProductListViewController.swift
ProductDetailViewController.swift

// ❌ Bad
Login.swift                      // Missing "ViewController" suffix
LoginVC.swift                    // Don't abbreviate
LoginScreen.swift                // Use "ViewController" not "Screen"
UserProfileViewController.swift  // Too long, simplify to ProfileViewController
```

**For custom views/components**:
```swift
// Feature-specific custom views
LoginButton.swift                // In Screens/Login/Views/
HomeHeaderView.swift             // In Screens/Home/Views/
ProfileAvatarView.swift          // In Screens/Profile/Views/
ProductCell.swift                // Table/Collection view cells

// Global reusable components
PrimaryButton.swift              // In Theme/Components/
LoadingView.swift                // In Theme/Components/
```

---

### **2. ViewModels**

**Pattern**: `<Feature>ViewModel.swift`

```swift
// ✅ Good
LoginViewModel.swift
HomeViewModel.swift
ProfileViewModel.swift
ProductListViewModel.swift
ProductDetailViewModel.swift

// ❌ Bad
LoginVM.swift                 // Don't abbreviate
LoginViewModelImpl.swift      // No "Impl" suffix needed
Login_ViewModel.swift         // No underscores
```

**Class Declaration**:
```swift
// ✅ Good
@MainActor
final class LoginViewModel {
    // ...
}

// ❌ Bad
class LoginViewModel {  // Missing @MainActor and final
}
```

---

### **3. Services**

**Pattern**: `<Domain>Service.swift`

```swift
// ✅ Good
AuthService.swift             // Authentication operations
UserService.swift             // User operations
ProductService.swift          // Product operations
OrderService.swift            // Order operations
PaymentService.swift          // Payment operations

// ❌ Bad
AuthenticationService.swift   // Too verbose
UserManager.swift             // Use "Service" not "Manager"
ProductAPI.swift              // Use "Service" not "API"
Auth.swift                    // Too vague
```

**Protocol Declaration**:
```swift
// ✅ Good
protocol AuthServiceProtocol {
    func login(email: String, password: String) async throws -> User
    func logout() async throws
}

final class AuthService: AuthServiceProtocol {
    // Implementation
}

// ❌ Bad
protocol IAuthService { }      // No "I" prefix
protocol AuthServiceInterface { }  // Use "Protocol" suffix
```

---

### **4. Models**

#### **Domain Models** (UI-friendly)
**Pattern**: `<Entity>.swift`

```swift
// ✅ Good
User.swift
Product.swift
Order.swift
Address.swift

// ❌ Bad
UserModel.swift              // No "Model" suffix
UserEntity.swift             // No "Entity" suffix (unless separating from DTO)
user.swift                   // Wrong case
```

**Struct Declaration**:
```swift
// ✅ Good
struct User: Identifiable, Codable {
    let id: String
    let email: String
    let name: String
    let avatarURL: String?
}

// ❌ Bad
class User {                 // Prefer struct for models
    var id: String           // Prefer let for immutability
}
```

#### **DTOs** (API response models)
**Pattern**: `<Entity>DTO.swift` or `<Action><Entity>DTO.swift`

```swift
// ✅ Good
UserDTO.swift                    // Generic user DTO
LoginResponseDTO.swift           // Login-specific response
ProductListResponseDTO.swift     // Product list response
CreateOrderRequestDTO.swift      // Order creation request
ErrorResponseDTO.swift           // Error response

// ❌ Bad
UserResponse.swift               // Use DTO suffix
LoginData.swift                  // Use DTO suffix
User_DTO.swift                   // No underscores
```

**DTO Examples**:
```swift
// ✅ Good - API response DTO
struct LoginResponseDTO: Codable {
    let token: String
    let user: UserDTO
    let expiresAt: String
    
    enum CodingKeys: String, CodingKey {
        case token
        case user
        case expiresAt = "expires_at"
    }
}

struct UserDTO: Codable {
    let id: String
    let email: String
    let name: String
    let avatarURL: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case email
        case name
        case avatarURL = "avatar_url"
    }
}
```

---

### **5. Protocols**

**Pattern**: `<Name>Protocol.swift`

```swift
// ✅ Good
AuthServiceProtocol.swift
UserServiceProtocol.swift
TokenStoreProtocol.swift
APIClientProtocol.swift

// ❌ Bad
IAuthService.swift               // No "I" prefix (C# style)
AuthServiceInterface.swift       // Use "Protocol" not "Interface"
AuthServiceContract.swift        // Use "Protocol" not "Contract"
```

**When to use Protocol suffix**:
- Always use for service protocols: `AuthServiceProtocol`
- Optional for capability protocols: `Fetchable`, `Cacheable` (no suffix)
- Always use when name might conflict: `StorageProtocol` vs `Storage` class

---

### **6. Extensions**

**Pattern**: `<Type>+<Purpose>.swift`

```swift
// ✅ Good
String+Validation.swift          // String validation methods
View+Extension.swift             // General View extensions
Color+Theme.swift                // Color theme extensions
Date+Formatting.swift            // Date formatting methods
Array+SafeAccess.swift           // Safe array access

// ❌ Bad
StringExtension.swift            // Use + notation
StringUtils.swift                // Use Extension pattern
Helpers.swift                    // Too generic
```

**Extension Content**:
```swift
// ✅ Good - String+Validation.swift
extension String {
    var isValidEmail: Bool {
        // Implementation
    }
    
    var isValidPassword: Bool {
        // Implementation
    }
}
```

---

### **7. Errors**

**Pattern**: `<Domain>Error` enum

```swift
// ✅ Good
enum AuthError: Error {
    case invalidCredentials
    case sessionExpired
    case accountLocked
    case network(Error)
}

enum NetworkError: Error {
    case noConnection
    case timeout
    case invalidResponse
    case serverError(Int)
}

enum ValidationError: Error {
    case invalidEmail
    case passwordTooShort
    case requiredFieldMissing(String)
}

// ❌ Bad
enum LoginError { }              // Too specific, use AuthError
enum Errors { }                  // Too generic
class AuthError { }              // Use enum, not class
```

**With LocalizedError**:
```swift
// ✅ Good
extension AuthError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "Invalid email or password"
        case .sessionExpired:
            return "Your session has expired"
        case .accountLocked:
            return "Your account has been locked"
        case .network(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
```

---

### **8. Tests**

**Pattern**: `<TypeName>Tests.swift`

```swift
// ✅ Good
LoginViewModelTests.swift
AuthServiceTests.swift
UserTests.swift
ValidatorsTests.swift

// ❌ Bad
TestLoginViewModel.swift         // "Tests" suffix, not prefix
LoginViewModel_Tests.swift       // No underscores
LoginViewModelTest.swift         // Use plural "Tests"
```

**Test Class Naming**:
```swift
// ✅ Good
final class LoginViewModelTests: XCTestCase {
    func testLoginSuccess() { }
    func testLoginFailure_InvalidCredentials() { }
    func testLoginFailure_NetworkError() { }
}

// ❌ Bad
class LoginTests { }             // Not specific enough
final class TestLogin: XCTestCase { }  // Wrong format
```

---

### **9. Mocks**

**Pattern**: `Mock<Name>.swift`

```swift
// ✅ Good
MockAuthService.swift
MockAPIClient.swift
MockUserService.swift
MockTokenStore.swift

// ❌ Bad
AuthServiceMock.swift            // Prefix "Mock", don't suffix
FakeAuthService.swift            // Use "Mock", not "Fake"
AuthServiceStub.swift            // Use "Mock", not "Stub"
```

**Mock Implementation**:
```swift
// ✅ Good
final class MockAuthService: AuthServiceProtocol {
    var loginResult: Result<User, Error>?
    var loginCallCount = 0
    
    func login(email: String, password: String) async throws -> User {
        loginCallCount += 1
        
        switch loginResult {
        case .success(let user):
            return user
        case .failure(let error):
            throw error
        case .none:
            throw AuthError.unknown
        }
    }
}
```

---

## 🎨 Swift Naming Guidelines

### **Type Naming**

```swift
// ✅ Good - PascalCase for types
struct User { }
class LoginViewModel { }
enum AuthError { }
protocol AuthServiceProtocol { }

// ❌ Bad
struct user { }                  // Must start with capital
class loginViewModel { }         // PascalCase required
enum auth_error { }              // No underscores
```

### **Variable & Property Naming**

```swift
// ✅ Good - camelCase
var email: String
var isLoading: Bool
var errorMessage: String?
var userList: [User]
var apiClient: APIClient

// ❌ Bad
var Email: String                // Must start lowercase
var is_loading: Bool             // No underscores
var error_message: String?       // camelCase required
```

### **Function & Method Naming**

```swift
// ✅ Good - camelCase, descriptive verbs
func login() async
func fetchUser(id: String) async throws -> User
func updateProfile(name: String) async
func deleteAccount() async
func validateEmail(_ email: String) -> Bool

// ❌ Bad
func Login() async               // Must start lowercase
func get_user() async            // No underscores
func update() async              // Too vague
func doLogin() async             // No "do" prefix
```

### **Boolean Properties**

**Pattern**: Use `is`, `has`, `should`, `can` prefixes

```swift
// ✅ Good
var isLoading: Bool
var isLoggedIn: Bool
var hasError: Bool
var shouldShowAlert: Bool
var canSubmit: Bool
var isEmailValid: Bool

// ❌ Bad
var loading: Bool                // Use "is" prefix
var loggedIn: Bool               // Use "is" prefix
var error: Bool                  // Use "has" prefix
var valid: Bool                  // Use "is" prefix
```

### **Computed Properties**

```swift
// ✅ Good
var isLoginEnabled: Bool {
    !email.isEmpty && !password.isEmpty && !isLoading
}

var isFormValid: Bool {
    isEmailValid && isPasswordValid
}

var fullName: String {
    "\(firstName) \(lastName)"
}

// ❌ Bad
func isLoginEnabled() -> Bool { }  // Use computed property, not method
var loginEnabled: Bool { }         // Use "is" prefix for booleans
```

---

## 📦 File Organization Guidelines

### **One Primary Type Per File**

```swift
// ✅ Good - User.swift
struct User: Identifiable {
    let id: String
    let email: String
}

// ✅ Good - Simple extension in same file
extension User {
    var displayName: String {
        email.components(separatedBy: "@").first ?? email
    }
}

// ❌ Bad - Multiple unrelated types in one file
struct User { }
struct Product { }               // Should be in separate file
struct Order { }                 // Should be in separate file
```

### **When to Split Files**

✅ **Split when**:
- File exceeds ~200-300 lines
- Mixing unrelated concerns
- Extensions become large (move to separate file)

```swift
// Large ViewModel - Split into extensions

// LoginViewModel.swift (main)
@MainActor
final class LoginViewModel: ObservableObject {
    // Core properties and init
}

// LoginViewModel+Actions.swift
extension LoginViewModel {
    func login() async { }
    func forgotPassword() async { }
}

// LoginViewModel+Validation.swift
extension LoginViewModel {
    var isEmailValid: Bool { }
    var isPasswordValid: Bool { }
}
```

---

## 🧩 Async/Await Method Naming

**Pattern**: Use clear action verbs

```swift
// ✅ Good
func login() async throws -> User
func fetch() async throws -> [Product]
func load() async
func refresh() async
func save() async throws
func delete() async throws
func update(name: String) async throws

// ❌ Bad
func loginUser() async           // Redundant "User"
func doLogin() async             // No "do" prefix
func loginAsync() async          // No "Async" suffix (already obvious)
func performLogin() async        // No "perform" prefix
```

---

## 📝 ViewModel Published Properties

**Pattern**: Clear intention with appropriate prefixes

```swift
// ✅ Good
@Published var email = ""
@Published var password = ""
@Published private(set) var isLoading = false
@Published private(set) var errorMessage: String?
@Published private(set) var user: User?
@Published private(set) var products: [Product] = []

// Computed properties for derived state
var isLoginEnabled: Bool {
    !email.isEmpty && !password.isEmpty && !isLoading
}

var isFormValid: Bool {
    isEmailValid && isPasswordValid
}

// ❌ Bad
@Published var loading: Bool     // Use "is" prefix
@Published var error: String?    // Use "errorMessage"
@Published var data: [Any]       // Be specific
```

---

## 🎯 Constants Naming

```swift
// ✅ Good - Group in enum namespace
enum Constants {
    static let apiTimeout: TimeInterval = 30
    static let maxRetries = 3
    static let defaultPageSize = 20
}

enum Colors {
    static let primary = Color("Primary")
    static let secondary = Color("Secondary")
}

// ✅ Good - Private constants
private let maxPasswordLength = 128
private let minPasswordLength = 6

// ❌ Bad
let API_TIMEOUT = 30             // No SCREAMING_SNAKE_CASE in Swift
let MaxRetries = 3               // camelCase for constants
var apiTimeout = 30              // Use let, not var
```

---

## 📱 Placeholder Variables for Code Generation

When creating templates or using AI generation, use these placeholders:

```swift
// Placeholders
{{PROJECT_NAME}}        // Swift_MVVM_Boilerplate
{{FEATURE_NAME}}        // Login, Home, Profile (PascalCase)
{{ENTITY}}              // User, Product, Order
{{ACTION}}              // Fetch, Create, Update, Delete
{{DOMAIN}}              // Auth, User, Product

// Examples
// View: {{FEATURE_NAME}}View.swift → LoginView.swift
// ViewModel: {{FEATURE_NAME}}ViewModel.swift → LoginViewModel.swift
// Service: {{DOMAIN}}Service.swift → AuthService.swift
// Model: {{ENTITY}}.swift → User.swift
// DTO: {{ENTITY}}DTO.swift → UserDTO.swift
```

---

## 🚫 Anti-Patterns to Avoid

❌ **Don't use Hungarian notation**:
```swift
// ❌ Bad
var strEmail: String
var intAge: Int
var bIsLoading: Bool

// ✅ Good
var email: String
var age: Int
var isLoading: Bool
```

❌ **Don't use abbreviations** (except common ones):
```swift
// ❌ Bad
var usrNm: String
var pwd: String
var authSvc: AuthService

// ✅ Good
var userName: String
var password: String
var authService: AuthService

// ✅ OK - Common abbreviations
var url: URL
var id: String
var api: API
```

❌ **Don't use underscores** (except in test method names):
```swift
// ❌ Bad
var user_name: String
func get_user() async

// ✅ Good
var userName: String
func getUser() async

// ✅ OK - Test methods
func testLogin_WithValidCredentials_Succeeds() { }
```

❌ **Don't use generic names**:
```swift
// ❌ Bad
var data: Any
var info: [String: Any]
var manager: Manager
var helper: Helper

// ✅ Good
var user: User
var userInfo: [String: String]
var authService: AuthService
var validator: EmailValidator
```

---

## ✅ Summary Checklist

When naming components, ensure:

- [ ] **Views** end with `View` (e.g., `LoginView`)
- [ ] **ViewModels** end with `ViewModel` (e.g., `LoginViewModel`)
- [ ] **Services** end with `Service` (e.g., `AuthService`)
- [ ] **Protocols** end with `Protocol` (e.g., `AuthServiceProtocol`)
- [ ] **DTOs** end with `DTO` (e.g., `UserDTO`)
- [ ] **Tests** end with `Tests` (e.g., `LoginViewModelTests`)
- [ ] **Mocks** start with `Mock` (e.g., `MockAuthService`)
- [ ] **Extensions** use `+` notation (e.g., `String+Validation.swift`)
- [ ] **Booleans** use `is`/`has`/`should`/`can` prefixes
- [ ] **Methods** use clear action verbs
- [ ] **No abbreviations** (except URL, ID, API)
- [ ] **PascalCase** for types, **camelCase** for members
- [ ] **One primary type per file**

---

**See also**:
- [ARCHITECTURE.md](./ARCHITECTURE.md) - Architecture patterns
- [FOLDER_STRUCTURE.md](./FOLDER_STRUCTURE.md) - Where to put files
- [CODE_STYLE.md](./CODE_STYLE.md) - Code formatting rules 
