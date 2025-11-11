# Networking

## Design Principles
- Generic, reusable `APIClient` protocol.
- `Endpoint` struct encapsulates request details (path, method, query, body).
- Decode responses using `Decodable` DTOs.
- Map DTOs to domain entities in separate Mapper layer.
- Handle errors gracefully with typed domain errors.

## APIClient Protocol

```swift
protocol APIClientProtocol {
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T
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

## Default APIClient Implementation

```swift
final class DefaultAPIClient: APIClientProtocol {
    private let baseURL: URL
    private let session: URLSession
    private let decoder: JSONDecoder
    
    init(baseURL: URL, 
         session: URLSession = .shared,
         decoder: JSONDecoder = JSONDecoder()) {
        self.baseURL = baseURL
        self.session = session
        self.decoder = decoder
        
        // Configure decoder
        self.decoder.dateDecodingStrategy = .iso8601
        self.decoder.keyDecodingStrategy = .convertFromSnakeCase
    }
    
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
        
        // Add headers
        endpoint.headers.forEach { request.setValue($0.value, forHTTPHeaderField: $0.key) }
        
        // Add body
        if let body = endpoint.body {
            request.httpBody = try JSONEncoder().encode(AnyEncodable(body))
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        
        return request
    }
}

// Helper to encode any Encodable
struct AnyEncodable: Encodable {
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

### 1. Remote Service

```swift
protocol AuthRemoteServiceProtocol {
    func login(email: String, password: String) async throws -> LoginResponseDTO
}

final class AuthRemoteService: AuthRemoteServiceProtocol {
    private let apiClient: APIClientProtocol
    
    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }
    
    func login(email: String, password: String) async throws -> LoginResponseDTO {
        let credentials = LoginRequestDTO(email: email, password: password)
        let endpoint = Endpoint(
            path: "auth/login",
            method: .post,
            body: credentials
        )
        return try await apiClient.request(endpoint)
    }
}
```

### 2. DTOs

```swift
struct LoginRequestDTO: Encodable {
    let email: String
    let password: String
}

struct LoginResponseDTO: Decodable {
    let userId: String
    let email: String
    let accessToken: String
    let refreshToken: String
    let expiresAt: Date
}
```

### 3. Repository Layer

```swift
protocol AuthRepositoryProtocol {
    func authenticate(email: String, password: String) async throws -> User
}

final class AuthRepository: AuthRepositoryProtocol {
    private let remoteService: AuthRemoteServiceProtocol
    private let tokenStore: TokenStoreProtocol
    
    init(remoteService: AuthRemoteServiceProtocol, tokenStore: TokenStoreProtocol) {
        self.remoteService = remoteService
        self.tokenStore = tokenStore
    }
    
    func authenticate(email: String, password: String) async throws -> User {
        let response = try await remoteService.login(email: email, password: password)
        
        // Store tokens
        try tokenStore.save(accessToken: response.accessToken, 
                           refreshToken: response.refreshToken)
        
        // Map to domain entity
        return LoginResponseMapper.map(response)
    }
}
```

## Authentication Headers

For authenticated requests, add an interceptor:

```swift
final class AuthenticatedAPIClient: APIClientProtocol {
    private let baseClient: APIClientProtocol
    private let tokenStore: TokenStoreProtocol
    
    init(baseClient: APIClientProtocol, tokenStore: TokenStoreProtocol) {
        self.baseClient = baseClient
        self.tokenStore = tokenStore
    }
    
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        var authenticatedEndpoint = endpoint
        
        if let token = try? tokenStore.getAccessToken() {
            authenticatedEndpoint.headers["Authorization"] = "Bearer \(token)"
        }
        
        return try await baseClient.request(authenticatedEndpoint)
    }
}
```

## Best Practices
- Always use `async/await` for network calls (avoid completion handlers).
- Decode at the service layer, map at the repository layer.
- Never expose DTOs to ViewModels – use domain entities.
- Handle network errors explicitly and convert to domain errors.
- Use `JSONDecoder` configuration for date/key strategies.
- Log requests/responses in debug mode (consider using OSLog or custom logger).
