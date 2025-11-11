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
- ✅ Complete MVVM + Clean Architecture layers
- ✅ Unit tests for all components
- ✅ SwiftUI best practices

**Reference**: Follow exactly the implementation in `docs/FEATURE_TEMPLATE.md`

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

## File Structure to Create

```
Modules/Login/
├── Domain/
│   ├── Entities/
│   │   └── User.swift
│   ├── UseCases/
│   │   ├── LoginUseCaseProtocol.swift
│   │   └── LoginUseCase.swift
│   └── Errors/
│       └── AuthError.swift
├── Data/
│   ├── DTOs/
│   │   ├── LoginRequestDTO.swift
│   │   └── LoginResponseDTO.swift
│   ├── Mappers/
│   │   └── LoginResponseMapper.swift
│   ├── Services/
│   │   ├── AuthRemoteServiceProtocol.swift
│   │   └── AuthRemoteService.swift
│   └── Repositories/
│       ├── AuthRepositoryProtocol.swift
│       └── AuthRepository.swift
└── Presentation/
    ├── ViewModels/
    │   └── LoginViewModel.swift
    └── Views/
        └── LoginView.swift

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
    ├── LoginUseCaseTests.swift
    ├── AuthRepositoryTests.swift
    └── Mocks/
        ├── MockLoginUseCase.swift
        ├── MockAuthRepository.swift
        ├── MockAuthRemoteService.swift
        └── MockTokenStore.swift
```

---

## Code to Generate

### 1. User Entity

**File**: `Modules/Login/Domain/Entities/User.swift`

```swift
struct User: Identifiable {
    let id: String
    let email: String
    let name: String?
    let profileImageURL: URL?
}
```

---

### 2. AuthError

**File**: `Modules/Login/Domain/Errors/AuthError.swift`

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

### 3. LoginUseCase

**File**: `Modules/Login/Domain/UseCases/LoginUseCaseProtocol.swift`
**File**: `Modules/Login/Domain/UseCases/LoginUseCase.swift`

Follow the pattern from `docs/FEATURE_TEMPLATE.md` with full validation.

---

### 4. Data Layer

Generate all DTOs, Mapper, Service, and Repository following `docs/FEATURE_TEMPLATE.md`.

---

### 5. LoginViewModel

**File**: `Modules/Login/Presentation/ViewModels/LoginViewModel.swift`

Include:
- `@Published var email: String`
- `@Published var password: String`
- `@Published private(set) var isLoading: Bool`
- `@Published private(set) var errorMessage: String?`
- `@Published private(set) var isLoginSuccessful: Bool`
- Computed property: `isFormValid`
- Computed property: `isLoginButtonEnabled`
- Method: `func login() async`
- Method: `func clearError()`

---

### 6. LoginView

**File**: `Modules/Login/Presentation/Views/LoginView.swift`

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

Register all dependencies following the pattern in `docs/DEPENDENCY_INJECTION.md`.

---

### 10. Tests

Generate complete test suite:
- LoginViewModelTests (test success, failure, validation)
- LoginUseCaseTests (test all validation rules)
- AuthRepositoryTests (test mapping and token storage)
- All mock objects

---

## Success Criteria

After generation, the Login screen should:

- [ ] Build without errors
- [ ] All tests pass
- [ ] Email validation works (format check)
- [ ] Password validation works (minimum 6 chars)
- [ ] Loading indicator shows during login
- [ ] Error messages display correctly
- [ ] Success state triggers navigation
- [ ] No force unwraps in code
- [ ] All protocols properly defined
- [ ] SwiftUI preview works

---

## References

**Primary Reference**: `docs/FEATURE_TEMPLATE.md` - Contains the complete, copy-paste ready Login implementation.

Additional docs:
- `docs/ARCHITECTURE.md`
- `docs/DEPENDENCY_INJECTION.md`
- `docs/NETWORKING.md`
- `docs/TESTING.md`

---

## After Generation

1. Add LoginView to your app's navigation
2. Configure API base URL in `Configurations/Configs.swift`
3. Test on simulator
4. Run tests: `Cmd + U`
