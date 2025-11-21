# Code Style Guide

## Swift Style Guidelines

### 1. General Principles
- Prioritize clarity over brevity
- Follow Swift API Design Guidelines
- Use Swift idioms (prefer `guard`, `if let`, avoid force unwrap)
- Keep functions focused (single responsibility)
- Avoid deep nesting (max 3 levels)

---

## 2. Naming Conventions

### Variables & Constants
```swift
// ✅ Good
let userEmail = "test@example.com"
let maxLoginAttempts = 3
var isLoading = false

// ❌ Bad
let e = "test@example.com"  // Too short
let MAX_LOGIN_ATTEMPTS = 3   // Not Swift style
var loading = false          // Ambiguous type
```

### Functions
```swift
// ✅ Good - Clear, verb-based
func fetchUserProfile() async throws -> User
func validateEmail(_ email: String) -> Bool
func formatDate(_ date: Date) -> String

// ❌ Bad
func getData() async throws -> User  // Too generic
func checkEmail(_ email: String) -> Bool  // Use 'validate' or 'isValid'
```

### Classes & Structs
```swift
// ✅ Good - Singular, descriptive
struct User { }
class LoginViewModel: ObservableObject { }
protocol AuthRepositoryProtocol { }

// ❌ Bad
struct Users { }  // Singular preferred
class Login_View_Model { }  // No underscores
```

---

## 3. Code Organization

### File Structure

#### ViewController Files
```swift
// 1. Imports
import UIKit
import Combine

// 2. Type Definition
final class LoginViewController: UIViewController {
    // 3. Properties
    private let viewModel: LoginViewModel
    private var cancellables = Set<AnyCancellable>()
    
    // 4. UI Components
    private let emailTextField = UITextField()
    private let passwordTextField = UITextField()
    private let loginButton = UIButton()
    private let loadingIndicator = UIActivityIndicatorView()
    
    // 5. Initialization
    init(viewModel: LoginViewModel = DIContainer.shared.makeLoginViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // 6. Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
    }
    
    // 7. Setup Methods
    private func setupUI() {
        // Layout code
    }
    
    private func setupBindings() {
        // Combine bindings
    }
    
    // 8. Actions
    @objc private func loginButtonTapped() {
        Task {
            await viewModel.login()
        }
    }
}
```

#### ViewModel Files
```swift
// 1. Imports
import Foundation
import Combine

// 2. Type Definition
@MainActor
final class LoginViewModel {
    // 3. Published Properties
    @Published var email = ""
    @Published var password = ""
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    // 4. Dependencies
    private let authService: AuthServiceProtocol
    
    // 5. Computed Properties
    var isLoginEnabled: Bool {
        !email.isEmpty && !password.isEmpty && !isLoading
    }
    
    // 6. Initialization
    init(authService: AuthServiceProtocol) {
        self.authService = authService
    }
    
    // 7. Public Methods
    func login() async {
        // ...
    }
    
    // 8. Private Helpers
    private func validateInputs() -> Bool {
        // ...
    }
}
```

#### Service Files
```swift
// 1. Imports
import Foundation

// 2. Protocol Definition
protocol AuthServiceProtocol {
    func login(email: String, password: String) async throws -> User
    func logout() async throws
}

// 3. Implementation
final class AuthService: AuthServiceProtocol {
    // 4. Dependencies
    private let apiClient: APIClient
    private let tokenStore: TokenStore
    
    // 5. Initialization
    init(apiClient: APIClient = .shared, 
         tokenStore: TokenStore = .shared) {
        self.apiClient = apiClient
        self.tokenStore = tokenStore
    }
    
    // 6. Protocol Methods
    func login(email: String, password: String) async throws -> User {
        // Implementation
    }
    
    func logout() async throws {
        // Implementation
    }
    
    // 7. Private Helpers
    private func validateCredentials(email: String, password: String) throws {
        // ...
    }
}
```

---

## 4. Swift Syntax

### Optionals
```swift
// ✅ Good - Use optional binding
if let user = optionalUser {
    print(user.name)
}

guard let token = authToken else {
    throw AuthError.missingToken
}

// ❌ Bad - Never force unwrap in production code
let user = optionalUser!  // Crashes if nil
```

### Error Handling
```swift
// ✅ Good - Typed errors
enum AuthError: Error {
    case invalidCredentials
    case networkFailure(Error)
}

func login() async throws -> User {
    guard !email.isEmpty else {
        throw AuthError.invalidCredentials
    }
    // ...
}

// ❌ Bad - Generic errors
func login() throws -> User {
    if email.isEmpty {
        throw NSError(domain: "error", code: 1)  // Not descriptive
    }
}
```

### Async/Await
```swift
// ✅ Good - Modern concurrency
func fetchData() async throws -> Data {
    try await apiClient.request(endpoint)
}

// When calling:
Task {
    await viewModel.loadData()
}

// ❌ Bad - Old-style completion handlers (avoid unless integrating with legacy code)
func fetchData(completion: @escaping (Result<Data, Error>) -> Void) {
    // ...
}
```

### Guard vs If
```swift
// ✅ Good - Use guard for early returns
func processLogin(email: String?, password: String?) throws {
    guard let email = email, !email.isEmpty else {
        throw AuthError.invalidEmail
    }
    
    guard let password = password, password.count >= 6 else {
        throw AuthError.invalidPassword
    }
    
    // Continue with valid data
}

// ❌ Bad - Nested if statements
func processLogin(email: String?, password: String?) throws {
    if let email = email {
        if !email.isEmpty {
            if let password = password {
                if password.count >= 6 {
                    // Deep nesting
                }
            }
        }
    }
}
```

---

## 5. SwiftUI Best Practices

### State Management
```swift
// ✅ Good - Clear property wrappers
struct LoginView: View {
    @StateObject private var viewModel: LoginViewModel  // Owns lifecycle
    @State private var isPasswordVisible = false        // Local UI state
    @Environment(\.dismiss) private var dismiss         // Environment
    
    var body: some View { }
}

// ❌ Bad
struct LoginView: View {
    var viewModel: LoginViewModel  // No property wrapper - won't update UI
}
```

### View Composition
```swift
// ✅ Good - Extract subviews
struct LoginView: View {
    var body: some View {
        VStack {
            headerView
            formView
            loginButton
        }
    }
    
    private var headerView: some View {
        VStack { /* ... */ }
    }
    
    private var formView: some View {
        VStack { /* ... */ }
    }
}

// ❌ Bad - Monolithic body
struct LoginView: View {
    var body: some View {
        VStack {
            // 200+ lines of view code
        }
    }
}
```

---

## 6. Comments & Documentation

### When to Comment
```swift
// ✅ Good - Complex logic explanation
/// Validates email format using RFC 5322 standard
/// - Parameter email: Email address to validate
/// - Returns: True if email is valid
func validateEmail(_ email: String) -> Bool {
    // Regex pattern follows RFC 5322
    let pattern = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
    return NSPredicate(format: "SELF MATCHES %@", pattern).evaluate(with: email)
}

// ❌ Bad - Obvious comments
let email = "test@example.com"  // Set email to test@example.com
```

### MARK Comments

#### ViewModel
```swift
@MainActor
final class LoginViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var email = ""
    @Published var password = ""
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    // MARK: - Dependencies
    private let authService: AuthServiceProtocol
    
    // MARK: - Computed Properties
    var isLoginEnabled: Bool {
        !email.isEmpty && !password.isEmpty && !isLoading
    }
    
    // MARK: - Initialization
    init(authService: AuthServiceProtocol) {
        self.authService = authService
    }
    
    // MARK: - Public Methods
    func login() async {
        // ...
    }
    
    func clearError() {
        errorMessage = nil
    }
    
    // MARK: - Private Helpers
    private func validateInputs() -> Bool {
        // ...
    }
}
```

#### Service
```swift
final class AuthService: AuthServiceProtocol {
    // MARK: - Dependencies
    private let apiClient: APIClient
    private let tokenStore: TokenStore
    
    // MARK: - Initialization
    init(apiClient: APIClient = .shared, 
         tokenStore: TokenStore = .shared) {
        self.apiClient = apiClient
        self.tokenStore = tokenStore
    }
    
    // MARK: - Public Methods
    func login(email: String, password: String) async throws -> User {
        // ...
    }
    
    func logout() async throws {
        // ...
    }
    
    // MARK: - Private Helpers
    private func validateCredentials(email: String, password: String) throws {
        // ...
    }
}
```

---

## 7. Formatting Rules

### Line Length
- **Maximum**: 120 characters
- Break long lines at logical points

### Indentation
- **4 spaces** (not tabs)
- Align multi-line parameters

```swift
// ✅ Good
func authenticate(
    email: String,
    password: String,
    rememberMe: Bool
) async throws -> User {
    // ...
}

// ❌ Bad
func authenticate(email: String, password: String, rememberMe: Bool) async throws -> User {
    // Single long line > 120 characters
}
```

### Braces
```swift
// ✅ Good - Opening brace on same line
if condition {
    // ...
} else {
    // ...
}

// ❌ Bad - Opening brace on new line (not Swift style)
if condition
{
    // ...
}
```

### Spacing
```swift
// ✅ Good
let sum = a + b
array.map { $0 * 2 }
if x == y { }

// ❌ Bad
let sum=a+b
array.map{$0*2}
if x==y{ }
```

---

## 8. Tooling

### SwiftLint
Install and configure SwiftLint for consistent style:

```yaml
# .swiftlint.yml
disabled_rules:
  - trailing_whitespace
  
opt_in_rules:
  - empty_count
  - empty_string

line_length: 120
function_body_length: 60
type_body_length: 300

excluded:
  - Pods
  - Generated
  - Tests
```

### SwiftFormat
```bash
# Install
brew install swiftformat

# Format all Swift files
swiftformat .

# Configuration (.swiftformat)
--indent 4
--maxwidth 120
--wraparguments before-first
--wrapcollections before-first
```

### Xcode Settings
- **Editor** → **Text Editing**
  - Show: Line numbers
  - Page guide at column: 120
  - Automatically trim trailing whitespace

---

## 9. Testing Style

### ViewModel Tests
```swift
// ✅ Good - Descriptive test names with Given-When-Then
@MainActor
final class LoginViewModelTests: XCTestCase {
    func testLogin_WithValidCredentials_Success() async {
        // Given
        let mockService = MockAuthService()
        let viewModel = LoginViewModel(authService: mockService)
        viewModel.email = "test@example.com"
        viewModel.password = "password123"
        
        // When
        await viewModel.login()
        
        // Then
        XCTAssertTrue(viewModel.isLoginSuccess)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    func testLogin_WithInvalidEmail_ShowsError() async {
        // Given
        let mockService = MockAuthService(shouldFail: true, error: AuthError.invalidEmail)
        let viewModel = LoginViewModel(authService: mockService)
        viewModel.email = "invalid"
        viewModel.password = "password123"
        
        // When
        await viewModel.login()
        
        // Then
        XCTAssertFalse(viewModel.isLoginSuccess)
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertEqual(viewModel.errorMessage, AuthError.invalidEmail.localizedDescription)
    }
    
    func testIsLoginEnabled_WithEmptyFields_ReturnsFalse() {
        // Given
        let mockService = MockAuthService()
        let viewModel = LoginViewModel(authService: mockService)
        
        // When/Then - empty fields
        XCTAssertFalse(viewModel.isLoginEnabled)
        
        // When - filled fields
        viewModel.email = "test@example.com"
        viewModel.password = "password123"
        
        // Then
        XCTAssertTrue(viewModel.isLoginEnabled)
    }
}
```

### Service Tests
```swift
final class AuthServiceTests: XCTestCase {
    func testLogin_WithValidCredentials_ReturnsUser() async throws {
        // Given
        let mockAPIClient = MockAPIClient()
        let mockTokenStore = MockTokenStore()
        let service = AuthService(apiClient: mockAPIClient, tokenStore: mockTokenStore)
        
        mockAPIClient.mockResponse = LoginResponseDTO(
            token: "token123",
            user: UserDTO(id: "1", email: "test@example.com", name: "Test", avatarURL: nil)
        )
        
        // When
        let user = try await service.login(email: "test@example.com", password: "password123")
        
        // Then
        XCTAssertEqual(user.email, "test@example.com")
        XCTAssertEqual(mockTokenStore.savedToken, "token123")
    }
    
    func testLogin_WithInvalidEmail_ThrowsError() async {
        // Given
        let mockAPIClient = MockAPIClient()
        let service = AuthService(apiClient: mockAPIClient, tokenStore: MockTokenStore())
        
        // When/Then
        do {
            _ = try await service.login(email: "invalid", password: "password123")
            XCTFail("Should throw AuthError.invalidEmail")
        } catch AuthError.invalidEmail {
            // Success - correct error thrown
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
}
```

### Mock Naming
```swift
// ✅ Good - Clear mock names
final class MockAuthService: AuthServiceProtocol { }
final class MockAPIClient: APIClient { }
final class MockTokenStore: TokenStore { }

// ❌ Bad
final class AuthServiceMock: AuthServiceProtocol { }  // Suffix not prefix
final class FakeAuthService: AuthServiceProtocol { }  // Use "Mock" consistently
```

### Test Organization
```swift
// ✅ Good - Group related tests
final class LoginViewModelTests: XCTestCase {
    // MARK: - Login Tests
    func testLogin_WithValidCredentials_Success() async { }
    func testLogin_WithInvalidEmail_ShowsError() async { }
    func testLogin_WithNetworkError_ShowsError() async { }
    
    // MARK: - Validation Tests
    func testIsLoginEnabled_WithEmptyFields_ReturnsFalse() { }
    func testIsLoginEnabled_WithFilledFields_ReturnsTrue() { }
    func testIsLoginEnabled_WhileLoading_ReturnsFalse() { }
}

// ❌ Bad - Random test order
func test1() async throws {
    XCTAssertTrue(true)
}
```

---

## 10. MVVM-Specific Best Practices

### ViewModels
```swift
// ✅ Good
@MainActor  // Always mark ViewModels with @MainActor
final class LoginViewModel: ObservableObject {
    // Published properties are private(set) if modified internally only
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    // User input properties are mutable
    @Published var email = ""
    @Published var password = ""
    
    // Use computed properties for derived state
    var isLoginEnabled: Bool {
        !email.isEmpty && !password.isEmpty && !isLoading
    }
    
    // Dependencies are protocol-based
    private let authService: AuthServiceProtocol
    
    init(authService: AuthServiceProtocol) {
        self.authService = authService
    }
}

// ❌ Bad
class LoginViewModel: ObservableObject {  // Missing @MainActor
    @Published var isLoading = false  // Should be private(set)
    var email = ""  // Missing @Published
    
    private let authService = AuthService()  // Hardcoded, not protocol
}
```

### Services
```swift
// ✅ Good - Protocol first
protocol AuthServiceProtocol {
    func login(email: String, password: String) async throws -> User
}

final class AuthService: AuthServiceProtocol {
    private let apiClient: APIClient
    
    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }
    
    func login(email: String, password: String) async throws -> User {
        // Validate before API call
        guard !email.isEmpty, email.contains("@") else {
            throw AuthError.invalidEmail
        }
        
        // Make API call
        let dto: LoginResponseDTO = try await apiClient.request(endpoint)
        
        // Map DTO to domain model
        return User(id: dto.user.id, email: dto.user.email, name: dto.user.name)
    }
}

// ❌ Bad - No protocol, no validation
final class AuthService {
    func login(email: String, password: String) async throws -> LoginResponseDTO {
        // Direct DTO exposure, no validation
        return try await APIClient.shared.request(endpoint)
    }
}
```

### Views
```swift
// ✅ Good - Clean separation
struct LoginView: View {
    @StateObject private var viewModel = DIContainer.shared.makeLoginViewModel()
    @State private var showPassword = false  // Local UI state only
    
    var body: some View {
        VStack {
            headerView
            formView
            loginButton
        }
    }
    
    private var formView: some View {
        VStack {
            TextField("Email", text: $viewModel.email)
            SecureField("Password", text: $viewModel.password)
        }
    }
}

// ❌ Bad - Business logic in View
struct LoginView: View {
    @State private var email = ""
    
    var body: some View {
        Button("Login") {
            // ❌ API call directly in View
            Task {
                let response = try await APIClient.shared.request(endpoint)
            }
        }
    }
}
```

---

## 11. Code Review Checklist

Before submitting PR:

### General
- [ ] No force unwraps (`!`) in production code
- [ ] All functions have clear, single purpose
- [ ] Proper error handling (no silent failures)
- [ ] SwiftLint passes with no warnings
- [ ] No commented-out code
- [ ] Meaningful variable names
- [ ] Max file length < 400 lines

### MVVM Architecture
- [ ] ViewModels marked with `@MainActor`
- [ ] `@Published` properties are `private(set)` when appropriate
- [ ] Services use protocols for DI
- [ ] No business logic in Views
- [ ] DTOs mapped to domain models in Services
- [ ] ViewModels don't access APIClient directly

### Testing
- [ ] Unit tests added for new ViewModels
- [ ] Unit tests added for new Services
- [ ] Mock services created for protocols
- [ ] Tests follow Given-When-Then structure
- [ ] Test names are descriptive

### Documentation
- [ ] Public APIs documented with `///` comments
- [ ] Complex logic has explanatory comments
- [ ] MARK comments for organization
- [ ] README updated if needed

---

## Resources
- [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/)
- [SwiftLint Rules](https://realm.github.io/SwiftLint/rule-directory.html)
- [Ray Wenderlich Swift Style Guide](https://github.com/raywenderlich/swift-style-guide)
