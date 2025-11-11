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
```swift
// 1. Imports
import Foundation
import SwiftUI

// 2. Type Definition
struct LoginView: View {
    // 3. Properties
    @StateObject private var viewModel: LoginViewModel
    @State private var showPassword = false
    
    // 4. Initialization
    init(viewModel: LoginViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }
    
    // 5. Body
    var body: some View {
        // ...
    }
    
    // 6. Private Helpers
    private func submitLogin() {
        // ...
    }
}

// 7. Extensions
extension LoginView {
    private var headerView: some View {
        // ...
    }
}

// 8. Previews
#Preview {
    LoginView(viewModel: LoginViewModel(loginUseCase: MockLoginUseCase()))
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
```swift
class LoginViewModel: ObservableObject {
    // MARK: - Properties
    @Published var email: String = ""
    @Published var password: String = ""
    
    // MARK: - Dependencies
    private let loginUseCase: LoginUseCaseProtocol
    
    // MARK: - Initialization
    init(loginUseCase: LoginUseCaseProtocol) {
        self.loginUseCase = loginUseCase
    }
    
    // MARK: - Public Methods
    func login() async {
        // ...
    }
    
    // MARK: - Private Helpers
    private func validateInputs() -> Bool {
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

```swift
// ✅ Good - Descriptive test names
func testLogin_WithValidCredentials_ReturnsUser() async throws {
    // Given
    let email = "test@example.com"
    let password = "password123"
    
    // When
    let user = try await sut.login(email: email, password: password)
    
    // Then
    XCTAssertEqual(user.email, email)
}

// ❌ Bad
func test1() async throws {
    XCTAssertTrue(true)  // What are we testing?
}
```

---

## 10. Code Review Checklist

Before submitting PR:
- [ ] No force unwraps (`!`) in production code
- [ ] All functions have clear purpose
- [ ] Proper error handling (no silent failures)
- [ ] SwiftLint passes with no warnings
- [ ] Unit tests added for new logic
- [ ] No commented-out code
- [ ] Meaningful variable names
- [ ] Max file length < 400 lines
- [ ] Public APIs documented

---

## Resources
- [Swift API Design Guidelines](https://swift.org/documentation/api-design-guidelines/)
- [SwiftLint Rules](https://realm.github.io/SwiftLint/rule-directory.html)
- [Ray Wenderlich Swift Style Guide](https://github.com/raywenderlich/swift-style-guide)
