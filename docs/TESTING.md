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
- **Unit Tests**: 80%+ coverage for business logic (UseCases, Repositories, ViewModels)
- **Integration Tests**: Key flows (API → Repository → UseCase)
- **UI Tests**: Critical user journeys (Login, main happy paths)

---

## 1. Unit Testing

### 1.1 Testing ViewModels

```swift
// LoginTests/LoginViewModelTests.swift
import XCTest
@testable import {{PROJECT_NAME}}

@MainActor
final class LoginViewModelTests: XCTestCase {
    var sut: LoginViewModel!
    var mockUseCase: MockLoginUseCase!
    
    override func setUp() {
        super.setUp()
        mockUseCase = MockLoginUseCase()
        sut = LoginViewModel(loginUseCase: mockUseCase)
    }
    
    override func tearDown() {
        sut = nil
        mockUseCase = nil
        super.tearDown()
    }
    
    // MARK: - Success Cases
    
    func testLoginSuccess() async {
        // Given
        let expectedUser = User(id: "123", email: "test@example.com", name: "Test User", profileImageURL: nil)
        mockUseCase.result = .success(expectedUser)
        sut.email = "test@example.com"
        sut.password = "password123"
        
        // When
        await sut.login()
        
        // Then
        XCTAssertTrue(sut.isLoginSuccessful)
        XCTAssertNil(sut.errorMessage)
        XCTAssertFalse(sut.isLoading)
        XCTAssertEqual(mockUseCase.executeCallCount, 1)
        XCTAssertEqual(mockUseCase.lastEmail, "test@example.com")
        XCTAssertEqual(mockUseCase.lastPassword, "password123")
    }
    
    // MARK: - Failure Cases
    
    func testLoginFailure_InvalidCredentials() async {
        // Given
        mockUseCase.result = .failure(AuthError.invalidCredentials)
        sut.email = "test@example.com"
        sut.password = "wrongpassword"
        
        // When
        await sut.login()
        
        // Then
        XCTAssertFalse(sut.isLoginSuccessful)
        XCTAssertEqual(sut.errorMessage, "Invalid email or password")
        XCTAssertFalse(sut.isLoading)
    }
    
    func testLoginFailure_NetworkError() async {
        // Given
        mockUseCase.result = .failure(AuthError.network(NSError(domain: "test", code: -1)))
        sut.email = "test@example.com"
        sut.password = "password123"
        
        // When
        await sut.login()
        
        // Then
        XCTAssertFalse(sut.isLoginSuccessful)
        XCTAssertNotNil(sut.errorMessage)
        XCTAssertTrue(sut.errorMessage?.contains("Network error") ?? false)
    }
    
    // MARK: - Validation Tests
    
    func testIsFormValid_ValidInputs() {
        // Given
        sut.email = "test@example.com"
        sut.password = "password123"
        
        // Then
        XCTAssertTrue(sut.isFormValid)
        XCTAssertTrue(sut.isLoginButtonEnabled)
    }
    
    func testIsFormValid_EmptyEmail() {
        // Given
        sut.email = ""
        sut.password = "password123"
        
        // Then
        XCTAssertFalse(sut.isFormValid)
        XCTAssertFalse(sut.isLoginButtonEnabled)
    }
    
    func testIsFormValid_InvalidEmail() {
        // Given
        sut.email = "invalid-email"
        sut.password = "password123"
        
        // Then
        XCTAssertFalse(sut.isFormValid)
        XCTAssertFalse(sut.isLoginButtonEnabled)
    }
    
    func testIsFormValid_ShortPassword() {
        // Given
        sut.email = "test@example.com"
        sut.password = "12345"
        
        // Then
        XCTAssertFalse(sut.isFormValid)
        XCTAssertFalse(sut.isLoginButtonEnabled)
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

### 1.2 Mock UseCase

```swift
// LoginTests/Mocks/MockLoginUseCase.swift
final class MockLoginUseCase: LoginUseCaseProtocol {
    var result: Result<User, Error> = .success(User(id: "1", email: "test@example.com", name: nil, profileImageURL: nil))
    var shouldDelay: Bool = false
    
    // Tracking
    var executeCallCount = 0
    var lastEmail: String?
    var lastPassword: String?
    
    func execute(email: String, password: String) async throws -> User {
        executeCallCount += 1
        lastEmail = email
        lastPassword = password
        
        if shouldDelay {
            try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        }
        
        switch result {
        case .success(let user):
            return user
        case .failure(let error):
            throw error
        }
    }
}
```

---

### 1.3 Testing UseCases

```swift
// LoginTests/LoginUseCaseTests.swift
import XCTest
@testable import {{PROJECT_NAME}}

final class LoginUseCaseTests: XCTestCase {
    var sut: LoginUseCase!
    var mockRepository: MockAuthRepository!
    
    override func setUp() {
        super.setUp()
        mockRepository = MockAuthRepository()
        sut = LoginUseCase(repository: mockRepository)
    }
    
    override func tearDown() {
        sut = nil
        mockRepository = nil
        super.tearDown()
    }
    
    // MARK: - Success Cases
    
    func testExecute_Success() async throws {
        // Given
        let expectedUser = User(id: "123", email: "test@example.com", name: "Test", profileImageURL: nil)
        mockRepository.result = .success(expectedUser)
        
        // When
        let user = try await sut.execute(email: "test@example.com", password: "password123")
        
        // Then
        XCTAssertEqual(user.id, "123")
        XCTAssertEqual(user.email, "test@example.com")
        XCTAssertEqual(mockRepository.authenticateCallCount, 1)
    }
    
    // MARK: - Validation Errors
    
    func testExecute_EmptyEmail_ThrowsError() async {
        do {
            _ = try await sut.execute(email: "", password: "password123")
            XCTFail("Should throw emptyEmail error")
        } catch AuthError.emptyEmail {
            // Success
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
    
    func testExecute_InvalidEmail_ThrowsError() async {
        do {
            _ = try await sut.execute(email: "invalid-email", password: "password123")
            XCTFail("Should throw invalidEmail error")
        } catch AuthError.invalidEmail {
            // Success
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
    
    func testExecute_EmptyPassword_ThrowsError() async {
        do {
            _ = try await sut.execute(email: "test@example.com", password: "")
            XCTFail("Should throw emptyPassword error")
        } catch AuthError.emptyPassword {
            // Success
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
    
    func testExecute_ShortPassword_ThrowsError() async {
        do {
            _ = try await sut.execute(email: "test@example.com", password: "12345")
            XCTFail("Should throw passwordTooShort error")
        } catch AuthError.passwordTooShort {
            // Success
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
    
    // MARK: - Repository Errors
    
    func testExecute_InvalidCredentials_ThrowsError() async {
        // Given
        mockRepository.result = .failure(AuthError.invalidCredentials)
        
        // When/Then
        do {
            _ = try await sut.execute(email: "test@example.com", password: "wrongpassword")
            XCTFail("Should throw invalidCredentials error")
        } catch AuthError.invalidCredentials {
            // Success
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
}
```

### 1.4 Mock Repository

```swift
// LoginTests/Mocks/MockAuthRepository.swift
final class MockAuthRepository: AuthRepositoryProtocol {
    var result: Result<User, Error> = .success(User(id: "1", email: "test@example.com", name: nil, profileImageURL: nil))
    
    // Tracking
    var authenticateCallCount = 0
    var lastEmail: String?
    var lastPassword: String?
    
    func authenticate(email: String, password: String) async throws -> User {
        authenticateCallCount += 1
        lastEmail = email
        lastPassword = password
        
        switch result {
        case .success(let user):
            return user
        case .failure(let error):
            throw error
        }
    }
}
```

---

### 1.5 Testing Repositories

```swift
// LoginTests/AuthRepositoryTests.swift
import XCTest
@testable import {{PROJECT_NAME}}

final class AuthRepositoryTests: XCTestCase {
    var sut: AuthRepository!
    var mockRemoteService: MockAuthRemoteService!
    var mockTokenStore: MockTokenStore!
    
    override func setUp() {
        super.setUp()
        mockRemoteService = MockAuthRemoteService()
        mockTokenStore = MockTokenStore()
        sut = AuthRepository(remoteService: mockRemoteService, tokenStore: mockTokenStore)
    }
    
    override func tearDown() {
        sut = nil
        mockRemoteService = nil
        mockTokenStore = nil
        super.tearDown()
    }
    
    func testAuthenticate_Success_SavesTokens() async throws {
        // Given
        let responseDTO = LoginResponseDTO(
            userId: "123",
            email: "test@example.com",
            name: "Test User",
            profileImageUrl: nil,
            accessToken: "access_token_123",
            refreshToken: "refresh_token_123",
            expiresAt: Date()
        )
        mockRemoteService.result = .success(responseDTO)
        
        // When
        let user = try await sut.authenticate(email: "test@example.com", password: "password123")
        
        // Then
        XCTAssertEqual(user.id, "123")
        XCTAssertEqual(user.email, "test@example.com")
        XCTAssertEqual(mockTokenStore.savedAccessToken, "access_token_123")
        XCTAssertEqual(mockTokenStore.savedRefreshToken, "refresh_token_123")
        XCTAssertEqual(mockTokenStore.saveCallCount, 1)
    }
    
    func testAuthenticate_ServiceFailure_ThrowsError() async {
        // Given
        mockRemoteService.result = .failure(AuthError.invalidCredentials)
        
        // When/Then
        do {
            _ = try await sut.authenticate(email: "test@example.com", password: "wrong")
            XCTFail("Should throw error")
        } catch AuthError.invalidCredentials {
            // Success
            XCTAssertEqual(mockTokenStore.saveCallCount, 0)
        } catch {
            XCTFail("Wrong error type")
        }
    }
}
```

### 1.6 Mock Remote Service & Token Store

```swift
// LoginTests/Mocks/MockAuthRemoteService.swift
final class MockAuthRemoteService: AuthRemoteServiceProtocol {
    var result: Result<LoginResponseDTO, Error> = .success(LoginResponseDTO(
        userId: "1",
        email: "test@example.com",
        name: nil,
        profileImageUrl: nil,
        accessToken: "token",
        refreshToken: "refresh",
        expiresAt: Date()
    ))
    
    func login(email: String, password: String) async throws -> LoginResponseDTO {
        try result.get()
    }
}

// LoginTests/Mocks/MockTokenStore.swift
final class MockTokenStore: TokenStoreProtocol {
    var savedAccessToken: String?
    var savedRefreshToken: String?
    var saveCallCount = 0
    var shouldThrowOnSave = false
    
    func save(accessToken: String, refreshToken: String) throws {
        if shouldThrowOnSave {
            throw NSError(domain: "test", code: -1)
        }
        saveCallCount += 1
        savedAccessToken = accessToken
        savedRefreshToken = refreshToken
    }
    
    func getAccessToken() throws -> String? {
        savedAccessToken
    }
    
    func getRefreshToken() throws -> String? {
        savedRefreshToken
    }
    
    func clear() throws {
        savedAccessToken = nil
        savedRefreshToken = nil
    }
}
```

---

## 2. Integration Testing with Mock Server

### 2.1 Mock Server với URLProtocol

Giả lập toàn bộ HTTP layer (URL, method, headers, status code, delay, timeout):

```swift
// TestHelpers/MockURLProtocol.swift
import Foundation

/// Mock URLProtocol để giả lập HTTP requests/responses
final class MockURLProtocol: URLProtocol {
    // MARK: - Static Configuration
    
    /// Closure để xác định response cho mỗi request
    static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data?))?
    
    /// Delay trước khi trả về response (milliseconds)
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

### 2.4 URLSession với Mock Server

```swift
// TestHelpers/URLSession+Mock.swift
import Foundation

extension URLSession {
    /// Tạo URLSession sử dụng MockURLProtocol
    static func makeMockSession() -> URLSession {
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        return URLSession(configuration: config)
    }
}
```

### 2.5 Integration Test với Mock Server

```swift
// IntegrationTests/LoginIntegrationTests.swift
import XCTest
@testable import {{PROJECT_NAME}}

final class LoginIntegrationTests: XCTestCase {
    var mockServer: MockServerManager!
    var apiClient: DefaultAPIClient!
    var repository: AuthRepository!
    var useCase: LoginUseCase!
    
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
        
        // Setup dependencies với mock URLSession
        let mockSession = URLSession.makeMockSession()
        apiClient = DefaultAPIClient(
            baseURL: URL(string: "https://api.example.com")!,
            session: mockSession
        )
        
        let remoteService = AuthRemoteService(apiClient: apiClient)
        let tokenStore = MockTokenStore()
        repository = AuthRepository(remoteService: remoteService, tokenStore: tokenStore)
        useCase = LoginUseCase(repository: repository)
    }
    
    override func tearDown() {
        mockServer.clear()
        MockURLProtocol.requestHandler = nil
        MockURLProtocol.responseDelay = 0
        MockURLProtocol.shouldTimeout = false
        super.tearDown()
    }
    
    // MARK: - Success Cases
    
    func testFullLoginFlow_Success() async throws {
        // Given: Register mock API endpoint
        mockServer.register(
            path: "/auth/login",
            method: "POST",
            response: .success(json: """
                {
                    "userId": "123",
                    "email": "test@example.com",
                    "name": "Test User",
                    "profileImageUrl": null,
                    "accessToken": "token_123",
                    "refreshToken": "refresh_123",
                    "expiresAt": "2025-12-31T23:59:59Z"
                }
                """)
        )
        
        // When: Execute full flow
        let user = try await useCase.execute(
            email: "test@example.com",
            password: "password123"
        )
        
        // Then: Verify result
        XCTAssertEqual(user.id, "123")
        XCTAssertEqual(user.email, "test@example.com")
        XCTAssertEqual(user.name, "Test User")
    }
    
    // MARK: - Error Cases
    
    func testLoginFlow_InvalidCredentials_Returns401() async {
        // Given: Mock 401 response
        mockServer.register(
            path: "/auth/login",
            method: "POST",
            response: .error(statusCode: 401, message: "Invalid credentials")
        )
        
        // When/Then
        do {
            _ = try await useCase.execute(
                email: "test@example.com",
                password: "wrongpassword"
            )
            XCTFail("Should throw error")
        } catch let error as AuthError {
            XCTAssertEqual(error, .invalidCredentials)
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
    
    func testLoginFlow_AccountLocked_Returns423() async {
        // Given: Mock 423 response
        mockServer.register(
            path: "/auth/login",
            method: "POST",
            response: .error(statusCode: 423, message: "Account locked")
        )
        
        // When/Then
        do {
            _ = try await useCase.execute(
                email: "test@example.com",
                password: "password123"
            )
            XCTFail("Should throw error")
        } catch let error as AuthError {
            XCTAssertEqual(error, .accountLocked)
        } catch {
            XCTFail("Wrong error type: \(error)")
        }
    }
    
    func testLoginFlow_ServerError_Returns500() async {
        // Given: Mock 500 response
        mockServer.register(
            path: "/auth/login",
            method: "POST",
            response: .error(statusCode: 500, message: "Internal server error")
        )
        
        // When/Then
        do {
            _ = try await useCase.execute(
                email: "test@example.com",
                password: "password123"
            )
            XCTFail("Should throw error")
        } catch {
            // Success - should throw network error
            XCTAssertNotNil(error)
        }
    }
    
    // MARK: - Network Conditions
    
    func testLoginFlow_WithDelay_HandlesSlowNetwork() async throws {
        // Given: Simulate slow network (500ms delay)
        MockURLProtocol.responseDelay = 500
        
        mockServer.register(
            path: "/auth/login",
            method: "POST",
            response: .success(json: """
                {
                    "userId": "123",
                    "email": "test@example.com",
                    "name": "Test User",
                    "profileImageUrl": null,
                    "accessToken": "token_123",
                    "refreshToken": "refresh_123",
                    "expiresAt": "2025-12-31T23:59:59Z"
                }
                """)
        )
        
        // When: Measure time
        let startTime = Date()
        let user = try await useCase.execute(
            email: "test@example.com",
            password: "password123"
        )
        let duration = Date().timeIntervalSince(startTime)
        
        // Then: Should take at least 500ms
        XCTAssertEqual(user.id, "123")
        XCTAssertGreaterThanOrEqual(duration, 0.5)
    }
    
    func testLoginFlow_Timeout_ThrowsNetworkError() async {
        // Given: Simulate timeout
        MockURLProtocol.shouldTimeout = true
        
        mockServer.register(
            path: "/auth/login",
            method: "POST",
            response: .success(json: "{}")
        )
        
        // When/Then
        do {
            _ = try await useCase.execute(
                email: "test@example.com",
                password: "password123"
            )
            XCTFail("Should throw timeout error")
        } catch {
            // Success - should throw timeout error
            if let urlError = error as? URLError {
                XCTAssertEqual(urlError.code, .timedOut)
            }
        }
    }
    
    // MARK: - Request Verification
    
    func testLoginFlow_SendsCorrectRequestBody() async throws {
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
                    "userId": "123",
                    "email": "test@example.com",
                    "name": null,
                    "profileImageUrl": null,
                    "accessToken": "token",
                    "refreshToken": "refresh",
                    "expiresAt": "2025-12-31T23:59:59Z"
                }
                """.data(using: .utf8)
            
            return (response, data)
        }
        
        // When
        _ = try await useCase.execute(
            email: "test@example.com",
            password: "password123"
        )
        
        // Then: Verify request details
        XCTAssertEqual(capturedRequest?.httpMethod, "POST")
        XCTAssertTrue(capturedRequest?.url?.path.contains("/auth/login") ?? false)
        XCTAssertEqual(capturedRequest?.value(forHTTPHeaderField: "Content-Type"), "application/json")
        
        // Verify request body
        if let bodyData = capturedRequest?.httpBody {
            let json = try JSONSerialization.jsonObject(with: bodyData) as? [String: Any]
            XCTAssertEqual(json?["email"] as? String, "test@example.com")
            XCTAssertEqual(json?["password"] as? String, "password123")
        } else {
            XCTFail("Request body is missing")
        }
    }
    
    // MARK: - Custom Headers
    
    func testLoginFlow_ReceivesCustomHeaders() async throws {
        // Given: Response with custom headers
        mockServer.register(
            path: "/auth/login",
            method: "POST",
            response: MockServerResponse(
                statusCode: 200,
                data: """
                    {
                        "userId": "123",
                        "email": "test@example.com",
                        "name": null,
                        "profileImageUrl": null,
                        "accessToken": "token",
                        "refreshToken": "refresh",
                        "expiresAt": "2025-12-31T23:59:59Z"
                    }
                    """.data(using: .utf8),
                headers: [
                    "Content-Type": "application/json",
                    "X-Request-ID": "12345",
                    "X-RateLimit-Remaining": "99"
                ]
            )
        )
        
        // When
        let user = try await useCase.execute(
            email: "test@example.com",
            password: "password123"
        )
        
        // Then
        XCTAssertEqual(user.id, "123")
        // Headers would be available in the APIClient level if needed
    }
}
```

### 2.6 Testing Multiple Endpoints

```swift
func testMultipleEndpoints_DifferentResponses() async throws {
    // Given: Register multiple endpoints
    mockServer.register(
        path: "/auth/login",
        method: "POST",
        response: .success(json: """
            {
                "userId": "123",
                "email": "test@example.com",
                "accessToken": "token_123",
                "refreshToken": "refresh_123"
            }
            """)
    )
    
    mockServer.register(
        path: "/user/profile",
        method: "GET",
        response: .success(json: """
            {
                "userId": "123",
                "name": "Test User",
                "email": "test@example.com"
            }
            """)
    )
    
    // When/Then: Test both endpoints
    let loginUser = try await useCase.execute(
        email: "test@example.com",
        password: "password123"
    )
    XCTAssertEqual(loginUser.id, "123")
    
    // Test profile endpoint (if you have profile use case)
    // let profile = try await profileUseCase.execute(userId: "123")
    // XCTAssertEqual(profile.name, "Test User")
}
```

---

## 3. SwiftUI Testing

```swift
// UITests/LoginViewTests.swift
import XCTest

final class LoginViewUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    func testLoginFlow_Success() {
        // Given
        let emailField = app.textFields["Enter your email"]
        let passwordField = app.secureTextFields["Enter your password"]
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

1. **Test Structure**: Arrange-Act-Assert (Given-When-Then)
2. **Test Names**: `test<MethodName>_<Condition>_<ExpectedResult>`
3. **Mock Protocols**: Never mock concrete classes
4. **Async Testing**: Use `async/await` in test methods
5. **Isolation**: Each test should be independent
6. **Fast Execution**: Unit tests should run in milliseconds
7. **Coverage**: Focus on business logic, not trivial getters/setters

## Running Tests

```bash
# Run all tests
xcodebuild test -scheme {{PROJECT_NAME}} -destination 'platform=iOS Simulator,name=iPhone 15'

# Run specific test
xcodebuild test -scheme {{PROJECT_NAME}} -only-testing:{{PROJECT_NAME}}Tests/LoginViewModelTests/testLoginSuccess

# Generate coverage report
xcodebuild test -scheme {{PROJECT_NAME}} -enableCodeCoverage YES
```
