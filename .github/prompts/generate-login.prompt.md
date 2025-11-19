# Generate Login Screen Command

## Auto-Detection

**IMPORTANT**: Before generating any code, detect the project name:

1. **Look for `.xcodeproj` file** in current directory
2. **Use parent folder name** as fallback
3. **Ask user** if uncertain

**Replace all `{{PROJECT_NAME}}` placeholders** in generated code with the detected/provided name.

---

## What Will Be Generated

A production-ready Login screen with:
- ✅ Email & password form with validation
- ✅ Loading states and error handling
- ✅ Secure token storage (Keychain)
- ✅ Simple MVVM architecture (View → ViewModel → Service)
- ✅ Unit tests for ViewModel and Service
- ✅ SwiftUI best practices

**Reference**: Follow the implementation guide in `docs/ONBOARDING.md`

---

## Instructions

Generate the Login feature with these specifications:

### API Endpoint
- **URL**: `POST /auth/login`
- **Request Body**:
  ```json
  {
    "email": "user@example.com",
    "password": "password123"
  }
  ```
- **Response**:
  ```json
  {
    "userId": "123",
    "email": "user@example.com",
    "name": "John Doe",
    "profileImageUrl": "https://...",
    "accessToken": "eyJhbGc...",
    "refreshToken": "refresh_token",
    "expiresAt": "2025-12-31T23:59:59Z"
  }
  ```

### Validation Rules
- Email: Must not be empty, must contain "@", valid format
- Password: Must not be empty, minimum 6 characters

### Error Cases
- 401: Invalid credentials
- 423: Account locked
- Network errors
- Decoding errors

---

## File Structure to Create (Simple MVVM)

```
Screens/Login/
├── LoginView.swift
├── LoginViewModel.swift
└── Components/
    └── (optional UI components)

Models/
├── User.swift
└── DTOs/
    ├── LoginRequestDTO.swift
    └── LoginResponseDTO.swift

Services/
├── Protocols/
│   └── AuthServiceProtocol.swift
└── AuthService.swift

Core/
├── DI/
│   └── DIContainer+Login.swift
└── Security/
    ├── TokenStoreProtocol.swift
    └── KeychainTokenStore.swift

Extensions/
└── String+Validation.swift

{{PROJECT_NAME}}Tests/
└── LoginTests/
    ├── LoginViewModelTests.swift
    ├── AuthServiceTests.swift
    └── Mocks/
        ├── MockAuthService.swift
        └── MockTokenStore.swift
```

---

## Code to Generate

### 1. User Model

**File**: `Models/User.swift`

```swift
struct User: Identifiable, Equatable {
    let id: String
    let email: String
    let name: String?
    let profileImageURL: URL?
}
```

---

### 2. AuthError

**File**: `Models/AuthError.swift`

```swift
enum AuthError: Error {
    case emptyEmail
    case invalidEmail
    case emptyPassword
    case passwordTooShort
    case invalidCredentials
    case accountLocked
    case sessionExpired
    case network(Error)
    case unknown(Error)
}

extension AuthError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .emptyEmail:
            return "Email cannot be empty"
        case .invalidEmail:
            return "Please enter a valid email address"
        case .emptyPassword:
            return "Password cannot be empty"
        case .passwordTooShort:
            return "Password must be at least 6 characters"
        case .invalidCredentials:
            return "Invalid email or password"
        case .accountLocked:
            return "Your account has been locked. Please contact support."
        case .sessionExpired:
            return "Your session has expired. Please login again."
        case .network(let error):
            return "Network error: \(error.localizedDescription)"
        case .unknown(let error):
            return "An unexpected error occurred: \(error.localizedDescription)"
        }
    }
}
```

---

### 3. DTOs

**File**: `Models/DTOs/LoginRequestDTO.swift`
**File**: `Models/DTOs/LoginResponseDTO.swift`

```swift
struct LoginRequestDTO: Encodable {
    let email: String
    let password: String
}

struct LoginResponseDTO: Decodable {
    let userId: String
    let email: String
    let name: String?
    let profileImageUrl: String?
    let accessToken: String
    let refreshToken: String
    let expiresAt: String
}
```

---

### 4. AuthService

**File**: `Services/Protocols/AuthServiceProtocol.swift`
**File**: `Services/AuthService.swift`

Service handles: validation + API call + DTO mapping + token storage

```swift
protocol AuthServiceProtocol {
    func login(email: String, password: String) async throws -> User
}

final class AuthService: AuthServiceProtocol {
    func login(email: String, password: String) async throws -> User {
        // 1. Validation
        guard !email.isEmpty else { throw AuthError.emptyEmail }
        guard email.isValidEmail else { throw AuthError.invalidEmail }
        guard !password.isEmpty else { throw AuthError.emptyPassword }
        guard password.count >= 6 else { throw AuthError.passwordTooShort }
        
        // 2. API Call
        let request = LoginRequestDTO(email: email, password: password)
        let endpoint = Endpoint(path: "/auth/login", method: .post, body: request)
        let response: LoginResponseDTO = try await APIClient.shared.request(endpoint)
        
        // 3. Store Tokens
        try TokenStore.shared.save(
            accessToken: response.accessToken,
            refreshToken: response.refreshToken
        )
        
        // 4. DTO → Model Mapping
        return User(
            id: response.userId,
            email: response.email,
            name: response.name,
            profileImageURL: URL(string: response.profileImageUrl ?? "")
        )
    }
}
```

---

### 5. LoginViewModel

**File**: `Screens/Login/LoginViewModel.swift`

```swift
@MainActor
final class LoginViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var isLoginSuccessful = false
    
    private let service: AuthServiceProtocol
    
    init(service: AuthServiceProtocol) {
        self.service = service
    }
    
    var isFormValid: Bool {
        !email.isEmpty && email.isValidEmail && password.count >= 6
    }
    
    func login() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            _ = try await service.login(email: email, password: password)
            isLoginSuccessful = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
```

---

### 6. LoginView

**File**: `Screens/Login/LoginView.swift`

Include:
- Logo/header section
- Email TextField with validation
- Password SecureField
- "Forgot Password?" link
- Login button (disabled when invalid)
- Error display with dismiss
- Loading indicator
- Success alert
- SwiftUI Preview

---

### 7. TokenStore

**File**: `Core/Security/TokenStoreProtocol.swift`
**File**: `Core/Security/KeychainTokenStore.swift`

Protocol with:
- `func save(accessToken: String, refreshToken: String) throws`
- `func getAccessToken() throws -> String?`
- `func getRefreshToken() throws -> String?`
- `func clear() throws`

---

### 8. String+Validation

**File**: `Extensions/String+Validation.swift`

```swift
extension String {
    var isValidEmail: Bool {
        let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
        let predicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return predicate.evaluate(with: self)
    }
}
```

---

### 9. DI Registration

**File**: `Core/DI/DIContainer+Login.swift`

```swift
extension DIContainer {
    func makeLoginViewModel() -> LoginViewModel {
        LoginViewModel(service: AuthService())
    }
}
```

**Note**: Only register ViewModel. Service is created directly (uses APIClient.shared and TokenStore.shared).

---

### 10. Tests

Generate complete test suite:
- LoginViewModelTests (test success, failure, validation, loading states) - 90%+ coverage
- AuthServiceTests (test validation, API calls, mapping, token storage) - 85%+ coverage
- Mock objects: MockAuthService, MockTokenStore

---

## Success Criteria

After generation, the Login screen should:

- [ ] Build without errors
- [ ] All tests pass (90%+ ViewModel, 85%+ Service)
- [ ] Email validation works (format check)
- [ ] Password validation works (minimum 6 chars)
- [ ] Loading indicator shows during login
- [ ] Error messages display correctly
- [ ] Success state triggers navigation
- [ ] No force unwraps in code
- [ ] Service protocol properly defined
- [ ] SwiftUI preview works
- [ ] Only 3 layers: View → ViewModel → Service

---

## References

**Primary Reference**: `docs/ONBOARDING.md` - Complete feature creation guide with simple MVVM.

Additional docs:
- `docs/ARCHITECTURE.md` - Simple 3-layer architecture
- `docs/DEPENDENCY_INJECTION.md` - DI pattern (ViewModel creation only)
- `docs/NETWORKING.md` - APIClient.shared singleton usage
- `docs/TESTING.md` - Testing ViewModel and Service

---

## After Generation

1. Add LoginView to your app's navigation
2. Configure API base URL in `Configurations/Configs.swift`
3. Test on simulator
4. Run tests: `Cmd + U`
