# Testing Strategy

## Testing Pyramid
```
        /\
       /UI\       (Few - Slow - High-level)
      /----\
     /Integ.\     (Some - Medium)
    /--------\
   /  Unit    \   (Many - Fast - Focused)
  /------------\
```

## Test Coverage Goals
- **Unit Tests**: 80%+ coverage for business logic (ViewModels, Services)
- **Integration Tests**: Key flows (API → Service → ViewModel)
- **UI Tests**: Critical user journeys (Login, main happy paths)

## What to Test in Simple MVVM

### ✅ Always Test
1. **ViewModels** - Business logic, state management, computed properties
2. **Services** - API calls, validation, DTO mapping, error handling
3. **Models** - Complex computed properties or validation logic

### ⚠️ Optional Testing
1. **Views** - Only critical UI flows (use UI tests sparingly)
2. **Extensions** - Only complex utility functions
3. **Constants** - Usually not needed

### ❌ Don't Test
1. **Trivial getters/setters**
2. **UIViewController layout code**
3. **Property declarations**
4. **Dependency injection wiring**

---

## 1. Unit Testing

### 1.1 Testing ViewModels

ViewModels are the primary focus of unit testing in simple MVVM.

```swift
// LoginTests/LoginViewModelTests.swift
import XCTest
@testable import {{PROJECT_NAME}}

@MainActor
final class LoginViewModelTests: XCTestCase {
    var sut: LoginViewModel!
    var mockAuthService: MockAuthService!
    
    override func setUp() {
        super.setUp()
        mockAuthService = MockAuthService()
        sut = LoginViewModel(authService: mockAuthService)
    }
    
    override func tearDown() {
        sut = nil
        mockAuthService = nil
        super.tearDown()
    }
    
    // MARK: - Success Cases
    
    func testLogin_WithValidCredentials_Success() async {
        // Given
        let expectedUser = User(id: "123", email: "test@example.com", name: "Test User", avatarURL: nil)
        mockAuthService.loginResult = .success(expectedUser)
        sut.email = "test@example.com"
        sut.password = "password123"
        
        // When
        await sut.login()
        
        // Then
        XCTAssertTrue(sut.isLoginSuccess)
        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
        XCTAssertEqual(mockAuthService.loginCallCount, 1)
        XCTAssertEqual(mockAuthService.lastEmail, "test@example.com")
        XCTAssertEqual(mockAuthService.lastPassword, "password123")
    }
    
    // MARK: - Failure Cases
    
    func testLogin_WithInvalidCredentials_ShowsError() async {
        // Given
        mockAuthService.loginResult = .failure(AuthError.invalidCredentials)
        sut.email = "test@example.com"
        sut.password = "wrongpassword"
        
        // When
        await sut.login()
        
        // Then
        XCTAssertFalse(sut.isLoginSuccess)
        XCTAssertEqual(sut.errorMessage, "Invalid email or password")
        XCTAssertFalse(sut.isLoading)
    }
    
    func testLogin_WithNetworkError_ShowsError() async {
        // Given
        mockAuthService.loginResult = .failure(NetworkError.noConnection)
        sut.email = "test@example.com"
        sut.password = "password123"
        
        // When
        await sut.login()
        
        // Then
        XCTAssertFalse(sut.isLoginSuccess)
        XCTAssertNotNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
    }
    
    // MARK: - Computed Property Tests
    
    func testIsLoginEnabled_WithValidInputs_ReturnsTrue() {
        // Given
        sut.email = "test@example.com"
        sut.password = "password123"
        
        // Then
        XCTAssertTrue(sut.isLoginEnabled)
    }
    
    func testIsLoginEnabled_WithEmptyEmail_ReturnsFalse() {
        // Given
        sut.email = ""
        sut.password = "password123"
        
        // Then
        XCTAssertFalse(sut.isLoginEnabled)
    }
    
    func testIsLoginEnabled_WithEmptyPassword_ReturnsFalse() {
        // Given
        sut.email = "test@example.com"
        sut.password = ""
        
        // Then
        XCTAssertFalse(sut.isLoginEnabled)
    }
    
    func testIsLoginEnabled_WhileLoading_ReturnsFalse() async {
        // Given
        sut.email = "test@example.com"
        sut.password = "password123"
        mockAuthService.shouldDelay = true
        
        // When
        let loginTask = Task {
            await sut.login()
        }
        
        // Wait a bit for loading to start
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1s
        
        // Then
        XCTAssertFalse(sut.isLoginEnabled) // Should be disabled while loading
        
        await loginTask.value
    }
    
    // MARK: - Loading State Tests
    
    func testLoadingState_DuringLogin() async {
        // Given
        mockUseCase.shouldDelay = true
        sut.email = "test@example.com"
        sut.password = "password123"
        
        // When
        let loginTask = Task {
            await sut.login()
        }
        
        // Then (during)
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        XCTAssertTrue(sut.isLoading)
        
        // Wait for completion
        await loginTask.value
        XCTAssertFalse(sut.isLoading)
    }
    
    func testClearError() {
        // Given
        sut.errorMessage = "Some error"
        
        // When
        sut.clearError()
        
        // Then
        XCTAssertNil(sut.errorMessage)
    }
}
```

### 1.2 Mock Service

Create mocks for all service protocols to enable testing.

```swift
// Tests/Mocks/MockAuthService.swift
final class MockAuthService: AuthServiceProtocol {
    var loginResult: Result<User, Error> = .success(
        User(id: "1", email: "test@example.com", name: "Test", avatarURL: nil)
    )
    var logoutResult: Result<Void, Error> = .success(())
    var shouldDelay = false
    
    // Tracking
    var loginCallCount = 0
    var logoutCallCount = 0
    var lastEmail: String?
    var lastPassword: String?
    
    func login(email: String, password: String) async throws -> User {
        loginCallCount += 1
        lastEmail = email
        lastPassword = password
        
        if shouldDelay {
            try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        }
        
        switch loginResult {
        case .success(let user):
            return user
        case .failure(let error):
            throw error
        }
    }
    
    func logout() async throws {
        logoutCallCount += 1
        
        switch logoutResult {
        case .success:
            return
        case .failure(let error):
            throw error
        }
    }
}
```

---

### 1.3 Testing Services

Services contain business logic and should be thoroughly tested.

```swift
// Tests/Services/AuthServiceTests.swift
import XCTest
@testable import {{PROJECT_NAME}}

final class AuthServiceTests: XCTestCase {
    var sut: AuthService!
    var mockAPIClient: MockAPIClient!
    var mockTokenStore: MockTokenStore!
    
    override func setUp() {
        super.setUp()
        mockAPIClient = MockAPIClient()
        mockTokenStore = MockTokenStore()
        sut = AuthService(apiClient: mockAPIClient, tokenStore: mockTokenStore)
    }
    
    override func tearDown() {
        sut = nil
        mockAPIClient = nil
        mockTokenStore = nil
        super.tearDown()
    }
    
    // MARK: - Success Cases
    
    func testLogin_WithValidCredentials_ReturnsUser() async throws {
        // Given
        let responseDTO = LoginResponseDTO(
            token: "token_123",
            user: UserDTO(id: "123", email: "test@example.com", name: "Test", avatarURL: nil)
        )
        mockAPIClient.mockResponse = responseDTO
        
        // When
        let user = try await sut.login(email: "test@example.com", password: "password123")
        
        // Then
        XCTAssertEqual(user.id, "123")
        XCTAssertEqual(user.email, "test@example.com")
        XCTAssertEqual(user.name, "Test")
        XCTAssertEqual(mockTokenStore.savedToken, "token_123")
        XCTAssertEqual(mockAPIClient.requestCallCount, 1)
    }
    
    func testLogin_Success_SavesToken() async throws {
        // Given
        let responseDTO = LoginResponseDTO(
            token: "secure_token",
            user: UserDTO(id: "456", email: "user@example.com", name: nil, avatarURL: nil)
        )
        mockAPIClient.mockResponse = responseDTO
        
        // When
        _ = try await sut.login(email: "user@example.com", password: "pass123")
        
        // Then
        XCTAssertEqual(mockTokenStore.savedToken, "secure_token")
        XCTAssertEqual(mockTokenStore.saveCallCount, 1)
    }
    
    // MARK: - Validation Errors
    
    func testLogin_WithEmptyEmail_ThrowsError() async {
        // When/Then
        do {
            _ = try await sut.login(email: "", password: "password123")
            XCTFail("Should throw invalidEmail error")
        } catch AuthError.invalidEmail {
            // Success - correct error thrown
            XCTAssertEqual(mockAPIClient.requestCallCount, 0) // Should not call API
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
    
    func testLogin_WithInvalidEmailFormat_ThrowsError() async {
        // When/Then
        do {
            _ = try await sut.login(email: "invalid-email", password: "password123")
            XCTFail("Should throw invalidEmail error")
        } catch AuthError.invalidEmail {
            // Success
            XCTAssertEqual(mockAPIClient.requestCallCount, 0)
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
    
    func testLogin_WithShortPassword_ThrowsError() async {
        // When/Then
        do {
            _ = try await sut.login(email: "test@example.com", password: "12345")
            XCTFail("Should throw passwordTooShort error")
        } catch AuthError.passwordTooShort {
            // Success
            XCTAssertEqual(mockAPIClient.requestCallCount, 0)
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
    
    // MARK: - API Errors
    
    func testLogin_WithInvalidCredentials_ThrowsError() async {
        // Given
        mockAPIClient.shouldFail = true
        mockAPIClient.errorToThrow = NetworkError.httpError(statusCode: 401)
        
        // When/Then
        do {
            _ = try await sut.login(email: "test@example.com", password: "wrongpassword")
            XCTFail("Should throw error")
        } catch {
            // Success - error thrown
            XCTAssertEqual(mockTokenStore.saveCallCount, 0) // Should not save token
        }
    }
    
    func testLogin_WithNetworkError_ThrowsError() async {
        // Given
        mockAPIClient.shouldFail = true
        mockAPIClient.errorToThrow = NetworkError.noConnection
        
        // When/Then
        do {
            _ = try await sut.login(email: "test@example.com", password: "password123")
            XCTFail("Should throw network error")
        } catch NetworkError.noConnection {
            // Success
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
    
    // MARK: - Logout Tests
    
    func testLogout_DeletesToken() async throws {
        // When
        try await sut.logout()
        
        // Then
        XCTAssertEqual(mockTokenStore.deleteCallCount, 1)
    }
    
    func testLogout_WhenTokenStoreFails_ThrowsError() async {
        // Given
        mockTokenStore.shouldFailOnDelete = true
        
        // When/Then
        do {
            try await sut.logout()
            XCTFail("Should throw error")
        } catch {
            // Success - error thrown
        }
    }
}
```

### 1.4 Mock APIClient & TokenStore

```swift
// Tests/Mocks/MockAPIClient.swift
final class MockAPIClient: APIClient {
    var mockResponse: Any?
    var shouldFail = false
    var errorToThrow: Error = NetworkError.unknown
    var requestCallCount = 0
    
    override func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        requestCallCount += 1
        
        if shouldFail {
            throw errorToThrow
        }
        
        guard let response = mockResponse as? T else {
            throw NetworkError.decodingFailed
        }
        
        return response
    }
}

// Tests/Mocks/MockTokenStore.swift
final class MockTokenStore: TokenStore {
    var savedToken: String?
    var saveCallCount = 0
    var deleteCallCount = 0
    var shouldFailOnSave = false
    var shouldFailOnDelete = false
    
    override func save(_ token: String) throws {
        if shouldFailOnSave {
            throw NSError(domain: "test", code: -1, userInfo: nil)
        }
        saveCallCount += 1
        savedToken = token
    }
    
    override func getAccessToken() -> String? {
        return savedToken
    }
    
    override func delete() throws {
        if shouldFailOnDelete {
            throw NSError(domain: "test", code: -1, userInfo: nil)
        }
        deleteCallCount += 1
        savedToken = nil
    }
}
```

---

### 1.5 Testing Complex Business Logic

If your Service has complex business logic, add specific tests:

```swift
// Tests/Services/ProductServiceTests.swift
final class ProductServiceTests: XCTestCase {
    var sut: ProductService!
    var mockAPIClient: MockAPIClient!
    
    override func setUp() {
        super.setUp()
        mockAPIClient = MockAPIClient()
        sut = ProductService(apiClient: mockAPIClient)
    }
    
    func testGetProducts_Success_MapsCorrectly() async throws {
        // Given
        let dtos = [
            ProductDTO(id: "1", name: "Product 1", price: 99.99, stock: 10),
            ProductDTO(id: "2", name: "Product 2", price: 49.99, stock: 5)
        ]
        mockAPIClient.mockResponse = dtos
        
        // When
        let products = try await sut.getProducts()
        
        // Then
        XCTAssertEqual(products.count, 2)
        XCTAssertEqual(products[0].id, "1")
        XCTAssertEqual(products[0].name, "Product 1")
        XCTAssertEqual(products[0].price, 99.99)
        XCTAssertEqual(products[1].id, "2")
    }
    
    func testGetProducts_WithFilter_CallsCorrectEndpoint() async throws {
        // Given
        mockAPIClient.mockResponse = [ProductDTO]()
        
        // When
        _ = try? await sut.getProducts(category: "electronics", minPrice: 50)
        
        // Then
        // Verify endpoint parameters (if you track them in mock)
        XCTAssertEqual(mockAPIClient.requestCallCount, 1)
    }
    
    func testCalculateTotalPrice_WithMultipleProducts_ReturnsCorrectSum() {
        // Given
        let products = [
            Product(id: "1", name: "A", price: 10.0, stock: 1),
            Product(id: "2", name: "B", price: 20.0, stock: 2)
        ]
        
        // When
        let total = sut.calculateTotal(products: products, quantities: ["1": 2, "2": 1])
        
        // Then
        XCTAssertEqual(total, 40.0) // (10*2) + (20*1)
    }
}
```

---

## 2. Integration Testing with Mock Server

### 2.1 Mock Server with URLProtocol

Mock the entire HTTP layer (URL, method, headers, status code, delay, timeout):

```swift
// TestHelpers/MockURLProtocol.swift
import Foundation

/// Mock URLProtocol to simulate HTTP requests/responses
final class MockURLProtocol: URLProtocol {
    // MARK: - Static Configuration
    
    /// Closure to determine response for each request
    static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data?))?
    
    /// Delay before returning response (milliseconds)
    static var responseDelay: UInt64 = 0
    
    /// Simulate timeout
    static var shouldTimeout: Bool = false
    
    // MARK: - URLProtocol Override
    
    override class func canInit(with request: URLRequest) -> Bool {
        return true
    }
    
    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }
    
    override func startLoading() {
        // Simulate timeout
        if MockURLProtocol.shouldTimeout {
            let error = URLError(.timedOut)
            client?.urlProtocol(self, didFailWithError: error)
            return
        }
        
        // Simulate delay
        if MockURLProtocol.responseDelay > 0 {
            Task {
                try? await Task.sleep(nanoseconds: MockURLProtocol.responseDelay * 1_000_000)
                await handleRequest()
            }
        } else {
            Task {
                await handleRequest()
            }
        }
    }
    
    override func stopLoading() {
        // Cleanup if needed
    }
    
    // MARK: - Private Methods
    
    private func handleRequest() async {
        guard let handler = MockURLProtocol.requestHandler else {
            let error = URLError(.cannotLoadFromNetwork)
            client?.urlProtocol(self, didFailWithError: error)
            return
        }
        
        do {
            let (response, data) = try handler(request)
            
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            
            if let data = data {
                client?.urlProtocol(self, didLoad: data)
            }
            
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }
}
```

### 2.2 Mock Server Response Builder

```swift
// TestHelpers/MockServerResponse.swift
import Foundation

struct MockServerResponse {
    let statusCode: Int
    let data: Data?
    let headers: [String: String]
    
    static func success(json: String, headers: [String: String] = [:]) -> MockServerResponse {
        MockServerResponse(
            statusCode: 200,
            data: json.data(using: .utf8),
            headers: headers.merging(["Content-Type": "application/json"]) { $1 }
        )
    }
    
    static func error(statusCode: Int, message: String? = nil) -> MockServerResponse {
        let json = message.map { "{\"error\": \"\($0)\"}" } ?? "{}"
        return MockServerResponse(
            statusCode: statusCode,
            data: json.data(using: .utf8),
            headers: ["Content-Type": "application/json"]
        )
    }
}
```

### 2.3 Mock Server Manager

```swift
// TestHelpers/MockServerManager.swift
import Foundation

final class MockServerManager {
    static let shared = MockServerManager()
    
    private var routes: [Route: MockServerResponse] = [:]
    
    struct Route: Hashable {
        let path: String
        let method: String
        
        init(path: String, method: String = "GET") {
            self.path = path
            self.method = method
        }
    }
    
    // MARK: - Configuration
    
    func register(path: String, method: String = "GET", response: MockServerResponse) {
        let route = Route(path: path, method: method)
        routes[route] = response
    }
    
    func clear() {
        routes.removeAll()
    }
    
    // MARK: - Request Handler
    
    func handleRequest(_ request: URLRequest) throws -> (HTTPURLResponse, Data?) {
        guard let url = request.url,
              let method = request.httpMethod else {
            throw URLError(.badURL)
        }
        
        let path = url.path
        let route = Route(path: path, method: method)
        
        guard let mockResponse = routes[route] else {
            // Default 404 response
            let response = HTTPURLResponse(
                url: url,
                statusCode: 404,
                httpVersion: nil,
                headerFields: ["Content-Type": "application/json"]
            )!
            let data = "{\"error\": \"Not Found\"}".data(using: .utf8)
            return (response, data)
        }
        
        let response = HTTPURLResponse(
            url: url,
            statusCode: mockResponse.statusCode,
            httpVersion: nil,
            headerFields: mockResponse.headers
        )!
        
        return (response, mockResponse.data)
    }
}
```

### 2.4 URLSession with Mock Server

```swift
// TestHelpers/URLSession+Mock.swift
import Foundation

extension URLSession {
    /// Create URLSession using MockURLProtocol
    static func makeMockSession() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        return URLSession(configuration: config)
    }
}
```

### 2.5 Integration Test with Mock Server

Test the full flow from ViewModel → Service → APIClient.

```swift
// IntegrationTests/LoginIntegrationTests.swift
import XCTest
@testable import {{PROJECT_NAME}}

@MainActor
final class LoginIntegrationTests: XCTestCase {
    var mockServer: MockServerManager!
    var apiClient: APIClient!
    var tokenStore: TokenStore!
    var authService: AuthService!
    var viewModel: LoginViewModel!
    
    override func setUp() {
        super.setUp()
        
        // Setup Mock Server
        mockServer = MockServerManager.shared
        mockServer.clear()
        
        // Setup request handler
        MockURLProtocol.requestHandler = { [weak self] request in
            try self!.mockServer.handleRequest(request)
        }
        
        MockURLProtocol.responseDelay = 0
        MockURLProtocol.shouldTimeout = false
        
        // Setup dependencies with mock URLSession
        let mockSession = URLSession.makeMockSession()
        apiClient = APIClient(baseURL: URL(string: "https://api.example.com")!, session: mockSession)
        tokenStore = MockTokenStore()
        authService = AuthService(apiClient: apiClient, tokenStore: tokenStore)
        viewModel = LoginViewModel(authService: authService)
    }
    
    override func tearDown() {
        mockServer.clear()
        MockURLProtocol.requestHandler = nil
        MockURLProtocol.responseDelay = 0
        MockURLProtocol.shouldTimeout = false
        super.tearDown()
    }
    
    // MARK: - Success Cases
    
    func testFullLoginFlow_Success() async {
        // Given: Register mock API endpoint
        mockServer.register(
            path: "/api/auth/login",
            method: "POST",
            response: .success(json: """
                {
                    "token": "token_123",
                    "user": {
                        "id": "123",
                        "email": "test@example.com",
                        "name": "Test User",
                        "avatar_url": null
                    }
                }
                """)
        )
        
        viewModel.email = "test@example.com"
        viewModel.password = "password123"
        
        // When: Execute full flow (ViewModel → Service → APIClient)
        await viewModel.login()
        
        // Then: Verify ViewModel state
        XCTAssertTrue(viewModel.isLoginSuccess)
        XCTAssertNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
        
        // Verify token was saved
        XCTAssertEqual(tokenStore.getAccessToken(), "token_123")
    }
    
    // MARK: - Error Cases
    
    func testLoginFlow_InvalidCredentials_Returns401() async {
        // Given: Mock 401 response
        mockServer.register(
            path: "/api/auth/login",
            method: "POST",
            response: .error(statusCode: 401, message: "Invalid credentials")
        )
        
        viewModel.email = "test@example.com"
        viewModel.password = "wrongpassword"
        
        // When
        await viewModel.login()
        
        // Then
        XCTAssertFalse(viewModel.isLoginSuccess)
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertFalse(viewModel.isLoading)
    }
    
    func testLoginFlow_ServerError_Returns500() async {
        // Given: Mock 500 response
        mockServer.register(
            path: "/api/auth/login",
            method: "POST",
            response: .error(statusCode: 500, message: "Internal server error")
        )
        
        viewModel.email = "test@example.com"
        viewModel.password = "password123"
        
        // When
        await viewModel.login()
        
        // Then
        XCTAssertFalse(viewModel.isLoginSuccess)
        XCTAssertNotNil(viewModel.errorMessage)
        XCTAssertTrue(viewModel.errorMessage?.contains("error") ?? false)
    }
    
    // MARK: - Network Conditions
    
    func testLoginFlow_WithDelay_HandlesSlowNetwork() async {
        // Given: Simulate slow network (500ms delay)
        MockURLProtocol.responseDelay = 500
        
        mockServer.register(
            path: "/api/auth/login",
            method: "POST",
            response: .success(json: """
                {
                    "token": "token_123",
                    "user": {
                        "id": "123",
                        "email": "test@example.com",
                        "name": "Test User",
                        "avatar_url": null
                    }
                }
                """)
        )
        
        viewModel.email = "test@example.com"
        viewModel.password = "password123"
        
        // When: Measure time
        let startTime = Date()
        await viewModel.login()
        let duration = Date().timeIntervalSince(startTime)
        
        // Then: Should take at least 500ms and succeed
        XCTAssertTrue(viewModel.isLoginSuccess)
        XCTAssertGreaterThanOrEqual(duration, 0.5)
    }
    
    func testLoginFlow_Timeout_ShowsError() async {
        // Given: Simulate timeout
        MockURLProtocol.shouldTimeout = true
        
        mockServer.register(
            path: "/api/auth/login",
            method: "POST",
            response: .success(json: "{}")
        )
        
        viewModel.email = "test@example.com"
        viewModel.password = "password123"
        
        // When
        await viewModel.login()
        
        // Then
        XCTAssertFalse(viewModel.isLoginSuccess)
        XCTAssertNotNil(viewModel.errorMessage)
    }
    
    // MARK: - Request Verification
    
    func testLoginFlow_SendsCorrectRequestBody() async {
        // Given: Capture request
        var capturedRequest: URLRequest?
        
        MockURLProtocol.requestHandler = { request in
            capturedRequest = request
            
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: ["Content-Type": "application/json"]
            )!
            
            let data = """
                {
                    "token": "token_123",
                    "user": {
                        "id": "123",
                        "email": "test@example.com",
                        "name": null,
                        "avatar_url": null
                    }
                }
                """.data(using: .utf8)
            
            return (response, data)
        }
        
        viewModel.email = "test@example.com"
        viewModel.password = "password123"
        
        // When
        await viewModel.login()
        
        // Then: Verify request details
        XCTAssertEqual(capturedRequest?.httpMethod, "POST")
        XCTAssertTrue(capturedRequest?.url?.path.contains("/api/auth/login") ?? false)
        XCTAssertEqual(capturedRequest?.value(forHTTPHeaderField: "Content-Type"), "application/json")
        
        // Verify request body
        if let bodyData = capturedRequest?.httpBody {
            let json = try? JSONSerialization.jsonObject(with: bodyData) as? [String: Any]
            XCTAssertEqual(json?["email"] as? String, "test@example.com")
            XCTAssertEqual(json?["password"] as? String, "password123")
        } else {
            XCTFail("Request body is missing")
        }
    }
}
```

---

## 3. UI Testing

```swift
// UITests/LoginViewControllerUITests.swift
import XCTest

final class LoginViewControllerUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    func testLoginFlow_Success() {
        // Given
        let emailField = app.textFields["Email"]
        let passwordField = app.secureTextFields["Password"]
        let loginButton = app.buttons["Login"]
        
        // When
        emailField.tap()
        emailField.typeText("test@example.com")
        
        passwordField.tap()
        passwordField.typeText("password123")
        
        loginButton.tap()
        
        // Then
        let successAlert = app.alerts["Success"]
        XCTAssertTrue(successAlert.waitForExistence(timeout: 5))
    }
    
    func testLoginButton_DisabledWhenInvalid() {
        let loginButton = app.buttons["Login"]
        XCTAssertFalse(loginButton.isEnabled)
    }
}
```

---

## Best Practices

### ✅ Do's

1. **Test Structure**: Always use Given-When-Then (Arrange-Act-Assert)
2. **Test Names**: `test<MethodName>_<Condition>_<ExpectedResult>`
3. **Mock Protocols**: Create mocks for all service protocols
4. **Async Testing**: Use `async/await` in test methods with `@MainActor` for ViewModels
5. **Isolation**: Each test should be independent (no shared state)
6. **Fast Execution**: Unit tests should run in milliseconds
7. **Focus on Behavior**: Test what the code does, not how it does it
8. **Track Calls**: Use call counters in mocks to verify interactions
9. **Test Edge Cases**: Empty strings, nil values, boundary conditions
10. **Clean Setup/Teardown**: Reset all mocks between tests

### ❌ Don'ts

1. **Don't test trivial code**: Getters/setters, property declarations
2. **Don't test UI layout**: Use UI tests sparingly for critical flows only
3. **Don't mock value types**: Only mock protocols (services, repositories)
4. **Don't test implementation details**: Test public interfaces
5. **Don't skip error cases**: Always test both success and failure paths
6. **Don't use real network**: Always mock APIClient in tests
7. **Don't ignore test failures**: Fix or update tests immediately
8. **Don't write slow tests**: If a unit test takes >100ms, it's not a unit test

### Test Coverage Goals

**Simple MVVM Target Coverage:**
- ViewModels: 90%+ (most important!)
- Services: 85%+ (business logic)
- Models: 50%+ (only if complex logic)
- Views: 10-20% (UI tests only for critical flows)
- Overall: 70-80%

**What to prioritize:**
1. 🔥 **High Priority**: ViewModels, Service validation logic, error handling
2. ⚠️ **Medium Priority**: Service API calls, DTO mapping
3. ✅ **Low Priority**: Simple getters, view rendering, constants

## Running Tests

```bash
# Run all tests
xcodebuild test -scheme {{PROJECT_NAME}} -destination 'platform=iOS Simulator,name=iPhone 15'

# Run specific test
xcodebuild test -scheme {{PROJECT_NAME}} -only-testing:{{PROJECT_NAME}}Tests/LoginViewModelTests/testLoginSuccess

# Generate coverage report
xcodebuild test -scheme {{PROJECT_NAME}} -enableCodeCoverage YES
```
