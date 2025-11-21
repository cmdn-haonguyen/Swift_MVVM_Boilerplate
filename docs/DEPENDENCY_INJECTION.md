# Dependency Injection

## Approach
- Protocol-based Services + Factory pattern via DIContainer.
- Single `DIContainer` singleton to create and wire dependencies.
- No business logic inside DIContainer – only object construction.
- Inject dependencies via initializers (constructor injection).
- Simpler than Clean Architecture - only ViewModels and Services need DI.

## Benefits
- **Testability**: Replace real services with mocks in tests.
- **Flexibility**: Swap implementations easily (e.g., mock services).
- **Clarity**: Explicit dependencies visible in init signatures.
- **Simplicity**: Fewer layers means less DI complexity.

## DIContainer Structure

In simple MVVM, we only need to inject Services into ViewModels.

```swift
// Core/DI/DIContainer.swift
import Foundation

final class DIContainer {
    static let shared = DIContainer()
    private init() {}

    // MARK: - ViewModels
    
    func makeLoginViewModel() -> LoginViewModel {
        LoginViewModel(authService: makeAuthService())
    }
    
    func makeHomeViewModel() -> HomeViewModel {
        HomeViewModel(userService: makeUserService())
    }
    
    func makeProfileViewModel() -> ProfileViewModel {
        ProfileViewModel(
            userService: makeUserService(),
            authService: makeAuthService()
        )
    }

    // MARK: - Services
    
    private func makeAuthService() -> AuthServiceProtocol {
        AuthService(
            apiClient: .shared,
            tokenStore: .shared
        )
    }
    
    private func makeUserService() -> UserServiceProtocol {
        UserService(apiClient: .shared)
    }
    
    private func makeProductService() -> ProductServiceProtocol {
        ProductService(apiClient: .shared)
    }
}
```

## Core Singletons

Some objects are truly singleton and don't need DI:

```swift
// Core/Network/APIClient.swift
final class APIClient {
    static let shared = APIClient()
    private init() {
        // Configuration
    }
}

// Core/Storage/TokenStore.swift
final class TokenStore {
    static let shared = TokenStore()
    private init() {}
}

// Configuration/Config.swift
enum Config {
    static let apiBaseURL = URL(string: "https://api.example.com")!
    static let timeout: TimeInterval = 30
}
```

## Usage in ViewControllers

### Creating ViewModels

```swift
// Screens/Login/LoginViewController.swift
import UIKit
import Combine

final class LoginViewController: UIViewController {
    private let viewModel: LoginViewModel
    private var cancellables = Set<AnyCancellable>()
    
    init(viewModel: LoginViewModel = DIContainer.shared.makeLoginViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBindings()
    }
    
    private func setupBindings() {
        // Bind ViewModel properties using Combine
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                // Update UI
            }
            .store(in: &cancellables)
    }
}
```

### Why Use DIContainer?

**❌ Without DI (Hard to test):**
```swift
@MainActor
final class LoginViewModel {
    private let authService = AuthService() // Hardcoded dependency
    
    func login() async {
        // Can't test with mock service
    }
}
```

**✅ With DI (Easy to test):**
```swift
@MainActor
final class LoginViewModel {
    private let authService: AuthServiceProtocol // Protocol dependency
    
    init(authService: AuthServiceProtocol) {
        self.authService = authService
    }
    
    func login() async {
        // Can inject mock service in tests
    }
}
```

## Testing with Mocks

In tests, bypass DIContainer and inject mocks directly:

### Mock Service

```swift
// Tests/Mocks/MockAuthService.swift
final class MockAuthService: AuthServiceProtocol {
    var shouldFail = false
    var errorToThrow: Error?
    var loginCallCount = 0
    var logoutCallCount = 0
    
    func login(email: String, password: String) async throws -> User {
        loginCallCount += 1
        
        if shouldFail {
            throw errorToThrow ?? AuthError.invalidCredentials
        }
        
        return User(
            id: "mock_id",
            email: email,
            name: "Mock User",
            avatarURL: nil
        )
    }
    
    func logout() async throws {
        logoutCallCount += 1
        
        if shouldFail {
            throw errorToThrow ?? NSError(domain: "test", code: -1)
        }
    }
}
```

### ViewModel Test

```swift
// Tests/LoginViewModelTests.swift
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
        XCTAssertEqual(mockService.loginCallCount, 1)
    }
    
    func testLoginFailure() async {
        // Given
        let mockService = MockAuthService()
        mockService.shouldFail = true
        mockService.errorToThrow = AuthError.invalidEmail
        
        let viewModel = LoginViewModel(authService: mockService)
        viewModel.email = "invalid"
        viewModel.password = "password123"
        
        // When
        await viewModel.login()
        
        // Then
        XCTAssertFalse(viewModel.isLoginSuccess)
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertEqual(mockService.loginCallCount, 1)
    }
    
    func testIsLoginEnabled() {
        // Given
        let mockService = MockAuthService()
        let viewModel = LoginViewModel(authService: mockService)
        
        // When - empty fields
        XCTAssertFalse(viewModel.isLoginEnabled)
        
        // When - filled fields
        viewModel.email = "test@example.com"
        viewModel.password = "password123"
        XCTAssertTrue(viewModel.isLoginEnabled)
        
        // When - loading
        viewModel.isLoading = true
        XCTAssertFalse(viewModel.isLoginEnabled)
    }
}
```

### Service Test

```swift
// Tests/AuthServiceTests.swift
final class AuthServiceTests: XCTestCase {
    func testLoginValidation_InvalidEmail() async {
        // Given
        let service = AuthService(
            apiClient: MockAPIClient(),
            tokenStore: MockTokenStore()
        )
        
        // When/Then
        do {
            _ = try await service.login(email: "invalid", password: "password123")
            XCTFail("Should throw error")
        } catch AuthError.invalidEmail {
            // Success - correct error thrown
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
    
    func testLoginValidation_PasswordTooShort() async {
        // Given
        let service = AuthService(
            apiClient: MockAPIClient(),
            tokenStore: MockTokenStore()
        )
        
        // When/Then
        do {
            _ = try await service.login(email: "test@example.com", password: "123")
            XCTFail("Should throw error")
        } catch AuthError.passwordTooShort {
            // Success
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
}
```

## Pattern Breakdown

### What Gets Injected?

```
ViewController (UIKit)
  ↓ creates via DIContainer
ViewModel
  ↓ depends on (injected)
Service (Protocol)
  ↓ uses
APIClient (Singleton - no injection needed)
TokenStore (Singleton - no injection needed)
```

### Injection Levels

**Level 1: ViewModel → Service** ✅ Always inject
```swift
final class LoginViewModel: ObservableObject {
    private let authService: AuthServiceProtocol // Injected
    
    init(authService: AuthServiceProtocol) {
        self.authService = authService
    }
}
```

**Level 2: Service → Core** ✅ Can inject or use singletons
```swift
final class AuthService: AuthServiceProtocol {
    private let apiClient: APIClient      // Singleton is OK
    private let tokenStore: TokenStore    // Singleton is OK
    
    init(apiClient: APIClient = .shared, 
         tokenStore: TokenStore = .shared) {
        self.apiClient = apiClient
        self.tokenStore = tokenStore
    }
}
```

**Level 3: Core utilities** ❌ Don't inject - use singletons
```swift
// APIClient, TokenStore, Config - these are singletons
APIClient.shared
TokenStore.shared
Config.apiBaseURL
```

## Complete Example: Adding a New Feature

### 1. Create Service Protocol

```swift
// Services/Protocols/ProductServiceProtocol.swift
protocol ProductServiceProtocol {
    func getProducts() async throws -> [Product]
    func getProduct(id: String) async throws -> Product
}
```

### 2. Implement Service

```swift
// Services/ProductService.swift
final class ProductService: ProductServiceProtocol {
    private let apiClient: APIClient
    
    init(apiClient: APIClient = .shared) {
        self.apiClient = apiClient
    }
    
    func getProducts() async throws -> [Product] {
        let endpoint = Endpoint(path: "/api/products", method: .get)
        let dtos: [ProductDTO] = try await apiClient.request(endpoint)
        return dtos.map { Product(id: $0.id, name: $0.name, price: $0.price) }
    }
    
    func getProduct(id: String) async throws -> Product {
        let endpoint = Endpoint(path: "/api/products/\(id)", method: .get)
        let dto: ProductDTO = try await apiClient.request(endpoint)
        return Product(id: dto.id, name: dto.name, price: dto.price)
    }
}
```

### 3. Create ViewModel

```swift
// Screens/Products/ProductListViewModel.swift
@MainActor
final class ProductListViewModel: ObservableObject {
    @Published private(set) var products: [Product] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    private let productService: ProductServiceProtocol
    
    init(productService: ProductServiceProtocol) {
        self.productService = productService
    }
    
    func loadProducts() async {
        isLoading = true
        errorMessage = nil
        
        do {
            products = try await productService.getProducts()
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
```

### 4. Register in DIContainer

```swift
// Core/DI/DIContainer.swift
extension DIContainer {
    func makeProductListViewModel() -> ProductListViewModel {
        ProductListViewModel(productService: makeProductService())
    }
    
    private func makeProductService() -> ProductServiceProtocol {
        ProductService(apiClient: .shared)
    }
}
```

### 5. Use in ViewController

```swift
// Screens/Products/ProductListViewController.swift
final class ProductListViewController: UIViewController {
    private let viewModel: ProductListViewModel
    private var cancellables = Set<AnyCancellable>()
    private let tableView = UITableView()
    
    init(viewModel: ProductListViewModel = DIContainer.shared.makeProductListViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        
        Task {
            await viewModel.loadProducts()
        }
    }
    
    private func setupBindings() {
        viewModel.$products
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
    }
}
```

## Guidelines

### ✅ Do:
- Keep DIContainer free of business logic.
- Use factory methods (`makeViewModel()`) for ViewModels.
- Use factory methods (`makeService()`) for Services.
- Inject protocols, not concrete types.
- Make service factory methods `private`.
- Use default parameters for optional dependencies.
- Create mocks for all service protocols.

### ❌ Don't:
- Don't inject DIContainer into ViewModels or Services.
- Don't create ViewModels inside DIContainer as `lazy var`.
- Don't put business logic in DIContainer.
- Don't make APIClient or TokenStore injectable (use singletons).
- Don't create multiple instances of DIContainer.

## Why This is Simpler Than Clean Architecture

**Clean Architecture DI:**
```
ViewModel → UseCase → Repository → Service → APIClient
(4 injection levels)
```

**Simple MVVM DI:**
```
ViewModel → Service → APIClient (singleton)
(1 injection level)
```

**Benefits:**
- ✅ Fewer protocols to maintain
- ✅ Fewer factory methods
- ✅ Less boilerplate code
- ✅ Easier to understand for new developers
- ✅ Still fully testable with mocks
