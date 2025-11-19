# Developer Onboarding

Welcome! This guide helps you get started with the boilerplate project.

---

## 1. Prerequisites

### Required
- macOS 13.0+ (Ventura or later)
- Xcode 15.0+
- Git
- CocoaPods (if using pods) or Swift Package Manager

### Recommended
- [Homebrew](https://brew.sh/)
- [SwiftLint](https://github.com/realm/SwiftLint)
- [SwiftFormat](https://github.com/nicklockwood/SwiftFormat)

---

## 2. Initial Setup

### Clone Repository
```bash
git clone <repository-url>
cd Swift_MVVM_Boilerplate
```

### Install Dependencies
```bash
# Run bootstrap script
./Scripts/bootstrap.sh

# Or manually install tools
brew install swiftlint swiftformat
```

### Open Project
```bash
# If using workspace
open Swift_MVVM_Boilerplate.xcworkspace

# If using project only
open Swift_MVVM_Boilerplate.xcodeproj
```

### Build & Run
1. Select target: `Swift_MVVM_Boilerplate`
2. Select simulator: iPhone 15 (or any iOS 16+ device)
3. Press `Cmd + R` to build and run

---

## 3. Project Structure Overview

```
Swift_MVVM_Boilerplate/
├── App/                  # App entry point
├── Screens/              # Feature screens (Login, Home, Profile, etc.)
│   └── Login/            # Example feature
│       ├── LoginView.swift         # SwiftUI View
│       ├── LoginViewModel.swift    # ViewModel
│       └── Components/             # Feature-specific components
├── Models/               # Domain models & DTOs
│   ├── User.swift
│   └── DTOs/
├── Services/             # Business logic & API calls
│   ├── AuthService.swift
│   └── Protocols/
├── Core/
│   ├── DI/               # Dependency injection container
│   ├── Network/          # API client
│   ├── Storage/          # UserDefaults, Keychain
│   └── Extensions/       # Shared utilities
├── Navigation/           # Routing & coordinators
├── Theme/                # Design system
└── docs/                 # Documentation (you are here!)
```

---

## 4. Creating Your First Feature

Let's create a **Login** screen step-by-step using simple MVVM.

### Step 1: Create Folder Structure
```bash
mkdir -p Swift_MVVM_Boilerplate/Screens/Login/Components
mkdir -p Swift_MVVM_Boilerplate/Models/DTOs
mkdir -p Swift_MVVM_Boilerplate/Services/Protocols
```

### Step 2: Define Model Layer

#### Domain Model
```swift
// Models/User.swift
struct User: Identifiable, Codable {
    let id: String
    let email: String
    let name: String?
    let avatarURL: String?
}
```

#### DTO (API Response)
```swift
// Models/DTOs/LoginResponseDTO.swift
struct LoginResponseDTO: Codable {
    let token: String
    let user: UserDTO
}

struct UserDTO: Codable {
    let id: String
    let email: String
    let name: String?
    let avatarURL: String?
    
    enum CodingKeys: String, CodingKey {
        case id, email, name
        case avatarURL = "avatar_url"
    }
}
```

### Step 3: Define Service Layer

#### Service Protocol
```swift
// Services/Protocols/AuthServiceProtocol.swift
protocol AuthServiceProtocol {
    func login(email: String, password: String) async throws -> User
    func logout() async throws
}
```

#### Service Implementation
```swift
// Services/AuthService.swift
final class AuthService: AuthServiceProtocol {
    private let apiClient: APIClient
    private let tokenStore: TokenStoreProtocol
    
    init(apiClient: APIClient, tokenStore: TokenStoreProtocol) {
        self.apiClient = apiClient
        self.tokenStore = tokenStore
    }
    
    func login(email: String, password: String) async throws -> User {
        // Validate inputs
        guard !email.isEmpty, email.contains("@") else {
            throw AuthError.invalidEmail
        }
        guard password.count >= 6 else {
            throw AuthError.passwordTooShort
        }
        
        // Make API call
        let endpoint = Endpoint(
            path: "/api/auth/login",
            method: .post,
            body: ["email": email, "password": password]
        )
        
        let dto: LoginResponseDTO = try await apiClient.request(endpoint)
        
        // Save token
        try tokenStore.save(dto.token)
        
        // Map DTO to domain model
        return User(
            id: dto.user.id,
            email: dto.user.email,
            name: dto.user.name,
            avatarURL: dto.user.avatarURL
        )
    }
    
    func logout() async throws {
        try tokenStore.delete()
    }
}

enum AuthError: LocalizedError {
    case invalidEmail
    case passwordTooShort
    case invalidCredentials
    
    var errorDescription: String? {
        switch self {
        case .invalidEmail:
            return "Please enter a valid email address"
        case .passwordTooShort:
            return "Password must be at least 6 characters"
        case .invalidCredentials:
            return "Invalid email or password"
        }
    }
}
```

### Step 4: Define Presentation Layer

#### ViewModel
```swift
// Screens/Login/LoginViewModel.swift
@MainActor
final class LoginViewModel: ObservableObject {
    // Published properties
    @Published var email = ""
    @Published var password = ""
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var isLoginSuccess = false
    
    // Dependencies
    private let authService: AuthServiceProtocol
    
    // Computed properties
    var isLoginEnabled: Bool {
        !email.isEmpty && !password.isEmpty && !isLoading
    }
    
    init(authService: AuthServiceProtocol) {
        self.authService = authService
    }
    
    func login() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let user = try await authService.login(email: email, password: password)
            isLoginSuccess = true
            print("✅ Logged in as \(user.email)")
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
```

#### View
```swift
// Screens/Login/LoginView.swift
struct LoginView: View {
    @StateObject private var viewModel = DIContainer.shared.makeLoginViewModel()
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Welcome Back")
                .font(.largeTitle)
                .bold()
            
            TextField("Email", text: $viewModel.email)
                .textFieldStyle(.roundedBorder)
                .autocapitalization(.none)
                .keyboardType(.emailAddress)
            
            SecureField("Password", text: $viewModel.password)
                .textFieldStyle(.roundedBorder)
            
            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
                    .font(.caption)
            }
            
            Button("Login") {
                Task { await viewModel.login() }
            }
            .buttonStyle(.borderedProminent)
            .disabled(!viewModel.isLoginEnabled)
        }
        .padding()
        .overlay {
            if viewModel.isLoading {
                ProgressView()
                    .scaleEffect(1.5)
            }
        }
    }
}

#Preview {
    LoginView()
}
```

### Step 5: Register in DI Container

```swift
// Core/DI/DIContainer.swift
extension DIContainer {
    func makeLoginViewModel() -> LoginViewModel {
        let authService = makeAuthService()
        return LoginViewModel(authService: authService)
    }
    
    private func makeAuthService() -> AuthServiceProtocol {
        let apiClient = APIClient.shared
        let tokenStore = KeychainTokenStore()
        return AuthService(apiClient: apiClient, tokenStore: tokenStore)
    }
}
```

### Step 6: Add to Navigation

```swift
// Navigation/Routes.swift
enum AppRoute {
    case login
    case home
}

// In your root coordinator
NavigationStack {
    LoginView()
}
```

---

## 5. Testing Your Feature

### ViewModel Test Example
```swift
// LoginTests/LoginViewModelTests.swift
@MainActor
final class LoginViewModelTests: XCTestCase {
    func testLoginSuccess() async {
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
    
    func testLoginFailure_InvalidEmail() async {
        // Given
        let mockService = MockAuthService(shouldFail: true)
        let viewModel = LoginViewModel(authService: mockService)
        viewModel.email = "invalid"
        viewModel.password = "password123"
        
        // When
        await viewModel.login()
        
        // Then
        XCTAssertFalse(viewModel.isLoginSuccess)
        XCTAssertNotNil(viewModel.errorMessage)
    }
}

// Mock
class MockAuthService: AuthServiceProtocol {
    var shouldFail = false
    
    init(shouldFail: Bool = false) {
        self.shouldFail = shouldFail
    }
    
    func login(email: String, password: String) async throws -> User {
        if shouldFail {
            throw AuthError.invalidCredentials
        }
        return User(id: "1", email: email, name: "Test User", avatarURL: nil)
    }
    
    func logout() async throws {}
}
```

### Service Test Example
```swift
// LoginTests/AuthServiceTests.swift
final class AuthServiceTests: XCTestCase {
    func testLoginValidation_InvalidEmail() async {
        // Given
        let mockAPIClient = MockAPIClient()
        let mockTokenStore = MockTokenStore()
        let service = AuthService(apiClient: mockAPIClient, tokenStore: mockTokenStore)
        
        // When/Then
        do {
            _ = try await service.login(email: "invalid", password: "password123")
            XCTFail("Should throw error")
        } catch AuthError.invalidEmail {
            // Success
        } catch {
            XCTFail("Wrong error type")
        }
    }
}
```

---

## 6. Feature Checklist

When implementing a new feature, ensure:

- [ ] **Model Layer**
  - [ ] Domain model defined (e.g., `User`, `Product`)
  - [ ] DTOs created for API responses (if needed)
  - [ ] Models conform to `Codable` and `Identifiable`

- [ ] **Service Layer**
  - [ ] Service protocol defined
  - [ ] Service implementation with business logic
  - [ ] Input validation included
  - [ ] Error handling with typed errors
  - [ ] API calls via APIClient

- [ ] **Presentation Layer**
  - [ ] ViewModel with `@Published` properties
  - [ ] ViewModel marked with `@MainActor`
  - [ ] Computed properties for derived state
  - [ ] View with proper SwiftUI components
  - [ ] Error handling UI
  - [ ] Loading states with ProgressView
  - [ ] SwiftUI Preview added

- [ ] **Testing**
  - [ ] ViewModel unit tests
  - [ ] Service unit tests
  - [ ] Mock services created
  - [ ] Test both success and failure cases

- [ ] **Integration**
  - [ ] Registered in DIContainer
  - [ ] Added to navigation/routing
  - [ ] Tested on simulator
  - [ ] SwiftLint passes

---

## 7. Common Tasks

### Running Tests
```bash
# Command line
xcodebuild test -scheme Swift_MVVM_Boilerplate -destination 'platform=iOS Simulator,name=iPhone 15'

# Or in Xcode: Cmd + U
```

### Linting
```bash
# Check for issues
swiftlint

# Auto-fix
swiftlint --fix
```

### Formatting
```bash
# Format all files
swiftformat .
```

---

## 8. Troubleshooting

### Build Errors
- Clean build folder: `Cmd + Shift + K`
- Delete derived data: `rm -rf ~/Library/Developer/Xcode/DerivedData`

### SwiftLint Warnings
- Review `.swiftlint.yml` configuration
- Disable specific rules if needed (with justification)

### Dependency Issues
- Update packages: File → Packages → Update to Latest Package Versions
- Reset package cache: File → Packages → Reset Package Caches

---

## 9. Resources

- [ARCHITECTURE.md](./ARCHITECTURE.md) - Architecture overview
- [FEATURE_TEMPLATE.md](./FEATURE_TEMPLATE.md) - Complete feature example
- [NAMING_CONVENTIONS.md](./NAMING_CONVENTIONS.md) - Naming guidelines
- [TESTING.md](./TESTING.md) - Testing strategies
- [CODE_STYLE.md](./CODE_STYLE.md) - Style guide

---

## 10. Getting Help

- Check existing documentation in `docs/`
- Review similar features in `Modules/`
- Ask team members (list your team's communication channels)
- Create an issue in the repository

---

**Ready to start coding? Open FEATURE_TEMPLATE.md and build your first feature!** 🚀
