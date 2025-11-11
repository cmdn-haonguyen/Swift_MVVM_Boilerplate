# Dependency Injection

## Approach
- Protocol-based abstraction + Factory/Container pattern.
- Single `DIContainer` singleton to register and resolve dependencies.
- No business logic inside DIContainer – only construction and wiring.
- Inject dependencies via initializers (constructor injection).

## Benefits
- Testability: Replace real implementations with mocks.
- Flexibility: Swap data sources (API → local cache) easily.
- Clarity: Explicit dependencies visible in init signatures.

## DIContainer Example

```swift
import Foundation

final class DIContainer {
    static let shared = DIContainer()
    private init() {}

    // MARK: - Core Services
    private lazy var apiClient: APIClientProtocol = DefaultAPIClient(
        baseURL: URL(string: Configuration.apiBaseURL)!
    )
    
    private lazy var tokenStore: TokenStoreProtocol = KeychainTokenStore()

    // MARK: - Repositories
    private lazy var authRepository: AuthRepositoryProtocol = AuthRepository(
        remoteService: authRemoteService,
        tokenStore: tokenStore
    )
    
    private lazy var authRemoteService: AuthRemoteServiceProtocol = AuthRemoteService(
        apiClient: apiClient
    )

    // MARK: - Use Cases
    func makeLoginUseCase() -> LoginUseCaseProtocol {
        LoginUseCase(repository: authRepository)
    }

    // MARK: - ViewModels
    func makeLoginViewModel() -> LoginViewModel {
        LoginViewModel(loginUseCase: makeLoginUseCase())
    }
}
```

## Usage in SwiftUI View

```swift
struct LoginView: View {
    @StateObject private var viewModel = DIContainer.shared.makeLoginViewModel()
    
    var body: some View {
        // UI implementation
    }
}
```

## Testing with Mocks

In tests, bypass DIContainer and inject mocks directly:

```swift
@MainActor
final class LoginViewModelTests: XCTestCase {
    func testLoginSuccess() async {
        let mockUseCase = MockLoginUseCase()
        mockUseCase.result = .success(User(id: "1", email: "test@example.com"))
        
        let viewModel = LoginViewModel(loginUseCase: mockUseCase)
        await viewModel.login(email: "test@example.com", password: "password")
        
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }
}
```

## Advanced: Environment-Based DI

For different configurations (dev/prod/test):

```swift
enum DIEnvironment {
    case production
    case development
    case testing
}

final class DIContainer {
    static var shared = DIContainer(environment: .production)
    
    private let environment: DIEnvironment
    
    init(environment: DIEnvironment) {
        self.environment = environment
    }
    
    private var apiClient: APIClientProtocol {
        switch environment {
        case .production, .development:
            return DefaultAPIClient(baseURL: URL(string: Configuration.apiBaseURL)!)
        case .testing:
            return MockAPIClient()
        }
    }
}
```

## Guidelines
- Keep DIContainer free of business logic.
- Use `lazy var` for singleton services (API client, persistence).
- Use factory methods (`make...()`) for per-instance objects (ViewModels, UseCases).
- Never pass DIContainer into business logic layers – inject specific protocols instead.
