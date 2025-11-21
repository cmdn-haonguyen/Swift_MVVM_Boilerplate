# Architecture

## Overview
This boilerplate applies **MVVM (Model-View-ViewModel)** pattern for UIKit apps - a simpler, more straightforward architecture suitable for small to medium-sized projects:

```
┌─────────────────────────────────────────┐
│         View (UIViewController)         │
│    User Interface & User Interactions   │
└──────────────┬──────────────────────────┘
               │ Observe ViewModel properties
               │ User Actions (Button taps, etc.)
┌──────────────▼──────────────────────────┐
│      ViewModel (Observable)             │
│   Presentation Logic & State Management │
│    Observable/Combine properties        │
└──────────────┬──────────────────────────┘
               │ Protocol-based calls
               │ Business logic & API requests
┌──────────────▼──────────────────────────┐
│           Service Layer                 │
│  AuthService, UserService, etc.         │
│  Business Logic + API Communication     │
└──────────────┬──────────────────────────┘
               │ Network requests
┌──────────────▼──────────────────────────┐
│          APIClient                      │
│    Generic networking layer             │
│    URLSession wrapper                   │
└──────────────┬──────────────────────────┘
               │ HTTP
               ▼
          Backend API
```

Additional supporting layers:
- **Models**: Domain models and DTOs
- **Navigation**: Router/Coordinator for screen navigation
- **Core**: Networking, Storage, Extensions
- **Theme**: Design tokens (colors, fonts, spacing)
- **Configuration**: Environment & build configs
- **Utilities**: Helpers, validators, constants

## Design Principles

### 1. **Separation of Concerns**
- **View**: Only UI rendering and user interaction handling
- **ViewModel**: State management, presentation logic, coordination
- **Service**: Business logic and data operations
- **Model**: Data structures

### 2. **Simplified Data Flow**
```
User Action → ViewModel → Service → APIClient → Backend
Backend → APIClient → Service → ViewModel (updates @Published) → View (re-renders)
```

### 3. **Protocol-Based Dependency Injection**
- Services use protocols for easy testing and flexibility
- ViewModels depend on service protocols, not concrete implementations
- Inject dependencies via initializers

### 4. **Modern Swift Concurrency**
- Use `async/await` for asynchronous operations
- Mark ViewModels with `@MainActor` for UI updates
- Combine used only when streaming/reactive semantics are needed

### 5. **Single Responsibility**
- Each Service handles one domain (Auth, User, Product, etc.)
- ViewModels focus on one screen/feature
- No business logic in Views

### 6. **Error Handling**
- Define domain-specific error enums (e.g., `AuthError`, `NetworkError`)
- Services throw typed errors
- ViewModels catch and convert to user-friendly messages

### 7. **Testability**
- Protocol-based services can be easily mocked
- ViewModels can be tested with mock services
- No global singletons except DIContainer and Config

## Example Flow (User Login)

```swift
// 1. User taps Login button in LoginView
LoginView
  ↓
// 2. View calls ViewModel method
LoginViewModel.login()
  ↓
// 3. ViewModel calls Service
AuthService.login(email:password:)
  ↓
// 4. Service makes API request
APIClient.request(endpoint)
  ↓
// 5. Parse response & return Model
User (domain model)
  ↓
// 6. Update ViewModel state
@Published var user: User?
  ↓
// 7. View automatically re-renders
LoginView updates UI
```

### Error Flow
```swift
API Error
  ↓
Service throws AuthError.invalidCredentials
  ↓
ViewModel catches error
  ↓
errorMessage = "Invalid email or password"
  ↓
View observes change and displays error alert
```

## Layer Responsibilities

### **View Layer** (UIViewController)
✅ **Do:**
- Render UI based on ViewModel state
- Handle user interactions (button taps, text input)
- Bind to ViewModel properties using Combine or callbacks
- Update UI when ViewModel state changes
- Extract reusable components into custom UIViews

❌ **Don't:**
- Put business logic in ViewControllers
- Make API calls directly
- Store application state
- Perform data validation beyond UI constraints

**Example:**
```swift
final class LoginViewController: UIViewController {
    private let viewModel = DIContainer.shared.makeLoginViewModel()
    private var cancellables = Set<AnyCancellable>()
    
    private let emailTextField = UITextField()
    private let passwordTextField = UITextField()
    private let loginButton = UIButton()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        bindViewModel()
    }
    
    private func bindViewModel() {
        // Bind loading state
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                self?.loginButton.isEnabled = !isLoading
            }
            .store(in: &cancellables)
        
        // Bind error message
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                if let error = error {
                    self?.showError(error)
                }
            }
            .store(in: &cancellables)
    }
    
    @objc private func loginTapped() {
        Task {
            await viewModel.login()
        }
    }
        }
    }
}
```

### **ViewModel Layer** (Observable)
✅ **Do:**
- Manage UI state with observable properties (Combine `@Published` or callbacks)
- Coordinate between View and Service
- Handle user input validation
- Transform service data for UI display
- Handle navigation logic
- Expose computed properties for derived state

❌ **Don't:**
- Make direct API calls (use Service layer)
- Parse JSON or handle network details
- Contain complex business logic (delegate to Service)
- Reference UIKit views or controllers directly

**Example:**
```swift
@MainActor
final class LoginViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    private let authService: AuthServiceProtocol
    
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
            // Handle success
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
```

### **Service Layer**
✅ **Do:**
- Implement business logic
- Make API calls via APIClient
- Handle data transformation (DTO → Model)
- Throw domain-specific errors
- Cache data if needed
- Use protocols for abstraction

❌ **Don't:**
- Update UI directly
- Access @Published properties
- Handle UI state

**Example:**
```swift
protocol AuthServiceProtocol {
    func login(email: String, password: String) async throws -> User
}

final class AuthService: AuthServiceProtocol {
    private let apiClient: APIClient
    private let tokenStore: TokenStoreProtocol
    
    init(apiClient: APIClient, tokenStore: TokenStoreProtocol) {
        self.apiClient = apiClient
        self.tokenStore = tokenStore
    }
    
    func login(email: String, password: String) async throws -> User {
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
}
```

### **Model Layer**
✅ **Do:**
- Define domain models (clean, UI-ready structures)
- Define DTOs for API responses (match backend structure)
- Keep models immutable (use `struct`)
- Implement `Codable` for JSON parsing
- Add computed properties for derived data

❌ **Don't:**
- Put business logic in models
- Make models reference ViewModels or Views

**Example:**
```swift
// Domain Model (UI-friendly)
struct User: Identifiable {
    let id: String
    let email: String
    let name: String
    let avatarURL: String?
}

// DTO (matches API response)
struct LoginResponseDTO: Codable {
    let token: String
    let user: UserDTO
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

## Navigation / Routing

### Simple Navigation (for small apps)
Use UIKit's native navigation:
```swift
// In ViewController
let homeVC = HomeViewController()
navigationController?.pushViewController(homeVC, animated: true)

// Or present modally
let loginVC = LoginViewController()
present(loginVC, animated: true)
```

### Coordinator Pattern (for larger apps)
Centralize navigation logic:
```swift
protocol Coordinator {
    var navigationController: UINavigationController { get }
    func start()
}

final class AppCoordinator: Coordinator {
    let navigationController: UINavigationController
    
    init(navigationController: UINavigationController) {
        self.navigationController = navigationController
    }
    
    func start() {
        showLogin()
    }
    
    func showLogin() {
        let viewModel = DIContainer.shared.makeLoginViewModel()
        let loginVC = LoginViewController(viewModel: viewModel)
        navigationController.pushViewController(loginVC, animated: true)
    }
    
    func showHome() {
        let homeVC = HomeViewController()
        navigationController.pushViewController(homeVC, animated: true)
    }
}
```

## Benefits of This Architecture

✅ **Simplicity**: Only 3 main layers (View, ViewModel, Service)
✅ **Testability**: Protocol-based services are easy to mock
✅ **Maintainability**: Clear separation of concerns
✅ **Scalability**: Easy to add new features
✅ **Team Friendly**: Easy for new developers to understand
✅ **SwiftUI Native**: Leverages SwiftUI's reactive patterns
✅ **Modern**: Uses async/await, @MainActor, protocols

## When to Use This vs Clean Architecture

**Use Simple MVVM when:**
- Small to medium-sized projects
- Team size < 5 developers
- Time-to-market is critical
- Requirements are straightforward
- Limited business logic complexity

**Use Clean Architecture (MVVM + Domain/Data layers) when:**
- Large, complex projects
- Multiple data sources (API + local DB + cache)
- Complex business rules
- Team size > 5 developers
- Need strict layer boundaries
- Plan to support multiple platforms

## Extension Points

### Adding Caching
```swift
final class CachedUserService: UserServiceProtocol {
    private let remoteService: UserServiceProtocol
    private var cache: [String: User] = [:]
    
    func getUser(id: String) async throws -> User {
        if let cached = cache[id] {
            return cached
        }
        let user = try await remoteService.getUser(id: id)
        cache[id] = user
        return user
    }
}
```

### Adding Analytics
```swift
final class AnalyticsAuthService: AuthServiceProtocol {
    private let service: AuthServiceProtocol
    private let analytics: AnalyticsProtocol
    
    func login(email: String, password: String) async throws -> User {
        analytics.track("login_attempt")
        do {
            let user = try await service.login(email: email, password: password)
            analytics.track("login_success", properties: ["user_id": user.id])
            return user
        } catch {
            analytics.track("login_failed", properties: ["error": error.localizedDescription])
            throw error
        }
    }
}
```

### Adding Offline Support
```swift
final class OfflineFirstUserService: UserServiceProtocol {
    private let remoteService: UserServiceProtocol
    private let localStorage: LocalStorageProtocol
    
    func getUser(id: String) async throws -> User {
        // Try local first
        if let local = try? await localStorage.getUser(id: id) {
            return local
        }
        
        // Fallback to remote
        let remote = try await remoteService.getUser(id: id)
        try? await localStorage.save(user: remote)
        return remote
    }
}
```