# Networking

## Design Principles
- Generic, reusable `APIClient` for all network requests.
- `Endpoint` struct encapsulates request details (path, method, query, body).
- Decode responses using `Decodable` DTOs.
- Map DTOs to domain models in Service layer (when needed).
- Handle errors gracefully with typed domain errors.
- Services handle both API calls and business logic.

## APIClient

The APIClient is a singleton that handles all network communication.

```swift
final class APIClient {
    static let shared = APIClient()
    
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder
    
    private init() {
        self.baseURL = Config.apiBaseURL
        self.session = URLSession.shared
        self.decoder = JSONDecoder()
        
        // Configure decoder
        self.decoder.dateDecodingStrategy = .iso8601
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }
    
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        // Implementation below
    }
}
```

## Endpoint Structure

```swift
struct Endpoint {
    let path: String
    let method: HTTPMethod
    var headers: [String: String] = [:]
    var queryParameters: [String: String] = [:]
    var body: Encodable?
    
    enum HTTPMethod: String {
        case get = "GET"
        case post = "POST"
        case put = "PUT"
        case delete = "DELETE"
        case patch = "PATCH"
    }
}
```

## APIClient Implementation

```swift
extension APIClient {
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        let request = try buildRequest(from: endpoint)
        
        let (data, response) = try await session.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.httpError(statusCode: httpResponse.statusCode)
        }
        
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw NetworkError.decodingFailed(error)
        }
    }
    
    private func buildRequest(from endpoint: Endpoint) throws -> URLRequest {
        var url = baseURL.appendingPathComponent(endpoint.path)
        
        // Add query parameters
        if !endpoint.queryParameters.isEmpty {
            var components = URLComponents(url: url, resolvingAgainstBaseURL: false)
            components?.queryItems = endpoint.queryParameters.map { 
                URLQueryItem(name: $0.key, value: $0.value) 
            }
            guard let urlWithQuery = components?.url else {
                throw NetworkError.invalidURL
            }
            url = urlWithQuery
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        
        // Add default headers
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        
        // Add auth token if available
        if let token = TokenStore.shared.getAccessToken() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        // Add custom headers
        endpoint.headers.forEach { request.setValue($0.value, forHTTPHeaderField: $0.key) }
        
        // Add body
        if let body = endpoint.body {
            request.httpBody = try JSONEncoder().encode(AnyEncodable(body))
        }
        
        return request
    }
}

// Helper to encode any Encodable
private struct AnyEncodable: Encodable {
    private let _encode: (Encoder) throws -> Void
    
    init(_ wrapped: Encodable) {
        _encode = wrapped.encode
    }
    
    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}
```

## Network Errors

```swift
enum NetworkError: Error {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingFailed(Error)
    case noInternetConnection
    case timeout
    case unknown(Error)
}

extension NetworkError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .invalidResponse:
            return "Invalid server response"
        case .httpError(let statusCode):
            return "HTTP error with status code: \(statusCode)"
        case .decodingFailed:
            return "Failed to decode server response"
        case .noInternetConnection:
            return "No internet connection"
        case .timeout:
            return "Request timed out"
        case .unknown(let error):
            return "Unknown error: \(error.localizedDescription)"
        }
    }
}
```

## Login Example Usage

### 1. Define DTOs

```swift
// Models/DTOs/LoginResponseDTO.swift
struct LoginResponseDTO: Decodable {
    let token: String
    let user: UserDTO
}

struct UserDTO: Decodable {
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

### 2. Service Layer

Services handle both API calls and business logic.

```swift
// Services/Protocols/AuthServiceProtocol.swift
protocol AuthServiceProtocol {
    func login(email: String, password: String) async throws -> User
    func logout() async throws
}

// Services/AuthService.swift
final class AuthService: AuthServiceProtocol {
    private let apiClient: APIClient
    private let tokenStore: TokenStore
    
    init(apiClient: APIClient = .shared, 
         tokenStore: TokenStore = .shared) {
        self.apiClient = apiClient
        self.tokenStore = tokenStore
    }
    
    func login(email: String, password: String) async throws -> User {
        // 1. Validate inputs
        guard !email.isEmpty, email.contains("@") else {
            throw AuthError.invalidEmail
        }
        guard password.count >= 6 else {
            throw AuthError.passwordTooShort
        }
        
        // 2. Make API call
        let endpoint = Endpoint(
            path: "/api/auth/login",
            method: .post,
            body: ["email": email, "password": password]
        )
        
        let dto: LoginResponseDTO = try await apiClient.request(endpoint)
        
        // 3. Store token
        try tokenStore.save(dto.token)
        
        // 4. Map DTO to domain model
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

### 3. ViewModel Usage

```swift
// Screens/Login/LoginViewModel.swift
@MainActor
final class LoginViewModel: ObservableObject {
    @Published var email = ""
    @Published var password = ""
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    private let authService: AuthServiceProtocol
    
    init(authService: AuthServiceProtocol) {
        self.authService = authService
    }
    
    func login() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let user = try await authService.login(email: email, password: password)
            // Navigate to home screen
        } catch {
            errorMessage = error.localizedDescription
        }
        
        isLoading = false
    }
}
```

## Token Management

Tokens are automatically added to requests in `buildRequest()` method:

```swift
// Core/Storage/TokenStore.swift
final class TokenStore {
    static let shared = TokenStore()
    
    private let keychain = KeychainManager.shared
    private let tokenKey = "access_token"
    
    private init() {}
    
    func save(_ token: String) throws {
        try keychain.save(token, forKey: tokenKey)
    }
    
    func getAccessToken() -> String? {
        try? keychain.get(tokenKey)
    }
    
    func delete() throws {
        try keychain.delete(tokenKey)
    }
}
```

The APIClient automatically adds the Bearer token to all requests:

```swift
// In buildRequest() method
if let token = TokenStore.shared.getAccessToken() {
    request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
}
```

## Additional Examples

### GET Request with Query Parameters

```swift
// Services/UserService.swift
func getUser(id: String) async throws -> User {
    let endpoint = Endpoint(
        path: "/api/users/\(id)",
        method: .get
    )
    
    let dto: UserDTO = try await apiClient.request(endpoint)
    
    return User(
        id: dto.id,
        email: dto.email,
        name: dto.name,
        avatarURL: dto.avatarURL
    )
}

// With query parameters
func searchUsers(query: String) async throws -> [User] {
    let endpoint = Endpoint(
        path: "/api/users/search",
        method: .get,
        queryParameters: ["q": query, "limit": "20"]
    )
    
    let dtos: [UserDTO] = try await apiClient.request(endpoint)
    
    return dtos.map { dto in
        User(id: dto.id, email: dto.email, name: dto.name, avatarURL: dto.avatarURL)
    }
}
```

### POST Request with Body

```swift
func updateProfile(name: String, bio: String) async throws -> User {
    let endpoint = Endpoint(
        path: "/api/users/profile",
        method: .put,
        body: ["name": name, "bio": bio]
    )
    
    let dto: UserDTO = try await apiClient.request(endpoint)
    
    return User(
        id: dto.id,
        email: dto.email,
        name: dto.name,
        avatarURL: dto.avatarURL
    )
}
```

### DELETE Request

```swift
func deleteAccount() async throws {
    let endpoint = Endpoint(
        path: "/api/users/me",
        method: .delete
    )
    
    // For endpoints that return no content
    struct EmptyResponse: Decodable {}
    let _: EmptyResponse = try await apiClient.request(endpoint)
}
```

## Best Practices

### ✅ Do:
- Always use `async/await` for network calls (no completion handlers).
- Handle validation in Service layer before making API calls.
- Map DTOs to domain models in Service layer.
- Never expose DTOs to ViewModels – use domain models.
- Handle network errors explicitly and convert to domain errors.
- Use `JSONDecoder` configuration for date/key strategies.
- Store tokens securely in Keychain.
- Add authentication headers automatically in APIClient.
- Use protocol-based services for testability.

### ❌ Don't:
- Don't make API calls directly from ViewModels.
- Don't expose APIClient to ViewModels.
- Don't use completion handlers (use async/await).
- Don't hardcode API URLs (use Config).
- Don't store tokens in UserDefaults (use Keychain).
- Don't ignore HTTP status codes.
- Don't swallow errors silently.

## Testing

### Mock APIClient for Testing

```swift
// Tests/Mocks/MockAPIClient.swift
final class MockAPIClient: APIClient {
    var mockResponse: Any?
    var shouldFail = false
    var errorToThrow: Error?
    
    override func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        if shouldFail {
            throw errorToThrow ?? NetworkError.unknown(NSError(domain: "test", code: -1))
        }
        
        guard let response = mockResponse as? T else {
            throw NetworkError.decodingFailed(NSError(domain: "test", code: -1))
        }
        
        return response
    }
}
```

### Test Service with Mock

```swift
final class AuthServiceTests: XCTestCase {
    func testLoginSuccess() async throws {
        // Given
        let mockAPIClient = MockAPIClient()
        let mockResponse = LoginResponseDTO(
            token: "mock_token",
            user: UserDTO(id: "1", email: "test@example.com", name: "Test", avatarURL: nil)
        )
        mockAPIClient.mockResponse = mockResponse
        
        let service = AuthService(apiClient: mockAPIClient, tokenStore: MockTokenStore())
        
        // When
        let user = try await service.login(email: "test@example.com", password: "password123")
        
        // Then
        XCTAssertEqual(user.email, "test@example.com")
    }
}
```
