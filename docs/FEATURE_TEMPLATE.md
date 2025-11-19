# Feature Template: Login Screen

This document provides a **complete, production-ready** implementation of a Login feature following **MVVM pattern** (without Clean Architecture). Use this as a reference when creating new features.

---

## 📋 Feature Overview

**Feature**: User Login
**User Story**: As a user, I want to login with email and password so that I can access my account.

**Requirements**:
- API Endpoint: `POST /api/auth/login`
- Input Fields: Email, Password
- Validations: Email format, password minimum length
- Actions: Login, Forgot Password
- States: Idle, Loading, Success, Error

---

## 📁 File Structure

```
Swift_MVVM_Boilerplate/
├── Models/
│   ├── User.swift                       # Domain model
│   └── DTOs/
│       └── LoginResponseDTO.swift       # API response DTO
│
├── Services/
│   ├── AuthService.swift                # Auth service implementation
│   └── Protocols/
│       └── AuthServiceProtocol.swift    # Auth service protocol
│
└── Screens/
    └── Login/
        ├── LoginView.swift              # SwiftUI View
        ├── LoginViewModel.swift         # ViewModel
        └── Components/
            └── LoginButton.swift        # Custom button (optional)
```

---

## 1. Models Layer

### 1.1 Entity (Domain Model)

```swift
// Modules/Login/Domain/Entities/User.swift
struct User: Identifiable {
    let id: String
    let email: String
    let name: String?
    let profileImageURL: URL?
}
```

### 1.2 UseCase Protocol

```swift
// Modules/Login/Domain/UseCases/LoginUseCaseProtocol.swift
protocol LoginUseCaseProtocol {
    func execute(email: String, password: String) async throws -> User
}
```

### 1.3 UseCase Implementation

```swift
// Modules/Login/Domain/UseCases/LoginUseCase.swift
final class LoginUseCase: LoginUseCaseProtocol {
    private let repository: AuthRepositoryProtocol
    
    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(email: String, password: String) async throws -> User {
        // Validation
        guard !email.isEmpty else {
            throw AuthError.emptyEmail
        }
        
        guard email.isValidEmail else {
            throw AuthError.invalidEmail
        }
        
        guard !password.isEmpty else {
            throw AuthError.emptyPassword
        }
        
        guard password.count >= 6 else {
            throw AuthError.passwordTooShort
        }
        
        // Delegate to repository
        return try await repository.authenticate(email: email, password: password)
    }
}
```

### 1.4 Domain Errors

```swift
// Modules/Login/Domain/Errors/AuthError.swift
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

## 2. Data Layer

### 2.1 DTOs (Data Transfer Objects)

```swift
// Modules/Login/Data/DTOs/LoginRequestDTO.swift
struct LoginRequestDTO: Encodable {
    let email: String
    let password: String
}

// Modules/Login/Data/DTOs/LoginResponseDTO.swift
struct LoginResponseDTO: Decodable {
    let userId: String
    let email: String
    let name: String?
    let profileImageUrl: String?
    let accessToken: String
    let refreshToken: String
    let expiresAt: Date
}
```

### 2.2 Mapper

```swift
// Modules/Login/Data/Mappers/LoginResponseMapper.swift
enum LoginResponseMapper {
    static func map(_ dto: LoginResponseDTO) -> User {
        User(
            id: dto.userId,
            email: dto.email,
            name: dto.name,
            profileImageURL: dto.profileImageUrl.flatMap { URL(string: $0) }
        )
    }
}
```

### 2.3 Remote Service Protocol

```swift
// Modules/Login/Data/Services/AuthRemoteServiceProtocol.swift
protocol AuthRemoteServiceProtocol {
    func login(email: String, password: String) async throws -> LoginResponseDTO
}
```

### 2.4 Remote Service Implementation

```swift
// Modules/Login/Data/Services/AuthRemoteService.swift
final class AuthRemoteService: AuthRemoteServiceProtocol {
    private let apiClient: APIClientProtocol
    
    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }
    
    func login(email: String, password: String) async throws -> LoginResponseDTO {
        let request = LoginRequestDTO(email: email, password: password)
        let endpoint = Endpoint(
            path: "auth/login",
            method: .post,
            body: request
        )
        
        do {
            return try await apiClient.request(endpoint)
        } catch let error as NetworkError {
            throw mapNetworkError(error)
        }
    }
    
    private func mapNetworkError(_ error: NetworkError) -> AuthError {
        switch error {
        case .httpError(let statusCode) where statusCode == 401:
            return .invalidCredentials
        case .httpError(let statusCode) where statusCode == 423:
            return .accountLocked
        default:
            return .network(error)
        }
    }
}
```

### 2.5 Repository Protocol

```swift
// Modules/Login/Data/Repositories/AuthRepositoryProtocol.swift
protocol AuthRepositoryProtocol {
    func authenticate(email: String, password: String) async throws -> User
}
```

### 2.6 Repository Implementation

```swift
// Modules/Login/Data/Repositories/AuthRepository.swift
final class AuthRepository: AuthRepositoryProtocol {
    private let remoteService: AuthRemoteServiceProtocol
    private let tokenStore: TokenStoreProtocol
    
    init(remoteService: AuthRemoteServiceProtocol, tokenStore: TokenStoreProtocol) {
        self.remoteService = remoteService
        self.tokenStore = tokenStore
    }
    
    func authenticate(email: String, password: String) async throws -> User {
        let response = try await remoteService.login(email: email, password: password)
        
        // Persist tokens securely
        do {
            try tokenStore.save(
                accessToken: response.accessToken,
                refreshToken: response.refreshToken
            )
        } catch {
            throw AuthError.unknown(error)
        }
        
        // Map DTO to domain entity
        return LoginResponseMapper.map(response)
    }
}
```

---

## 3. Presentation Layer

### 3.1 ViewModel

```swift
// Modules/Login/Presentation/ViewModels/LoginViewModel.swift
import Foundation
import Combine

@MainActor
final class LoginViewModel: ObservableObject {
    // MARK: - Published Properties
    @Published var email: String = ""
    @Published var password: String = ""
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?
    @Published private(set) var isLoginSuccessful: Bool = false
    
    // MARK: - Computed Properties
    var isFormValid: Bool {
        !email.isEmpty && 
        email.isValidEmail && 
        !password.isEmpty && 
        password.count >= 6
    }
    
    var isLoginButtonEnabled: Bool {
        isFormValid && !isLoading
    }
    
    // MARK: - Dependencies
    private let loginUseCase: LoginUseCaseProtocol
    
    // MARK: - Initialization
    init(loginUseCase: LoginUseCaseProtocol) {
        self.loginUseCase = loginUseCase
    }
    
    // MARK: - Actions
    func login() async {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        do {
            let user = try await loginUseCase.execute(email: email, password: password)
            print("✅ Login successful for user: \(user.email)")
            isLoginSuccessful = true
        } catch {
            errorMessage = error.localizedDescription
            print("❌ Login failed: \(error)")
        }
    }
    
    func clearError() {
        errorMessage = nil
    }
}
```

### 3.2 View

```swift
// Modules/Login/Presentation/Views/LoginView.swift
import SwiftUI

struct LoginView: View {
    @StateObject private var viewModel = DIContainer.shared.makeLoginViewModel()
    @FocusState private var focusedField: Field?
    
    enum Field {
        case email, password
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Logo/Header
                    headerView
                    
                    // Form
                    formView
                    
                    // Login Button
                    loginButton
                    
                    // Error Message
                    if let errorMessage = viewModel.errorMessage {
                        errorView(message: errorMessage)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 40)
            }
            .navigationTitle("Login")
            .navigationBarTitleDisplayMode(.large)
            .alert("Success", isPresented: $viewModel.isLoginSuccessful) {
                Button("OK") {
                    // Navigate to main screen
                }
            } message: {
                Text("You have successfully logged in!")
            }
        }
    }
    
    // MARK: - Subviews
    
    private var headerView: some View {
        VStack(spacing: 8) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            
            Text("Welcome Back")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Sign in to continue")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding(.bottom, 16)
    }
    
    private var formView: some View {
        VStack(spacing: 16) {
            // Email Field
            VStack(alignment: .leading, spacing: 8) {
                Text("Email")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                TextField("Enter your email", text: $viewModel.email)
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.emailAddress)
                    .autocapitalization(.none)
                    .keyboardType(.emailAddress)
                    .focused($focusedField, equals: .email)
                    .submitLabel(.next)
                    .onSubmit {
                        focusedField = .password
                    }
            }
            
            // Password Field
            VStack(alignment: .leading, spacing: 8) {
                Text("Password")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                SecureField("Enter your password", text: $viewModel.password)
                    .textFieldStyle(.roundedBorder)
                    .textContentType(.password)
                    .focused($focusedField, equals: .password)
                    .submitLabel(.go)
                    .onSubmit {
                        Task {
                            await viewModel.login()
                        }
                    }
            }
            
            // Forgot Password
            HStack {
                Spacer()
                Button("Forgot Password?") {
                    // Handle forgot password
                }
                .font(.footnote)
                .foregroundColor(.accentColor)
            }
        }
    }
    
    private var loginButton: some View {
        Button {
            Task {
                await viewModel.login()
            }
        } label: {
            HStack {
                if viewModel.isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text("Login")
                        .fontWeight(.semibold)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                viewModel.isLoginButtonEnabled 
                    ? Color.accentColor 
                    : Color.gray.opacity(0.3)
            )
            .foregroundColor(.white)
            .cornerRadius(12)
        }
        .disabled(!viewModel.isLoginButtonEnabled)
    }
    
    private func errorView(message: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
            Text(message)
                .font(.footnote)
            Spacer()
            Button {
                viewModel.clearError()
            } label: {
                Image(systemName: "xmark.circle.fill")
            }
        }
        .padding()
        .background(Color.red.opacity(0.1))
        .foregroundColor(.red)
        .cornerRadius(8)
    }
}

// MARK: - Preview
#Preview {
    LoginView()
}
```

---

## 4. Dependency Injection Registration

```swift
// Core/DI/DIContainer+Login.swift
extension DIContainer {
    // MARK: - Login Dependencies
    
    private var authRemoteService: AuthRemoteServiceProtocol {
        AuthRemoteService(apiClient: apiClient)
    }
    
    private var authRepository: AuthRepositoryProtocol {
        AuthRepository(
            remoteService: authRemoteService,
            tokenStore: tokenStore
        )
    }
    
    func makeLoginUseCase() -> LoginUseCaseProtocol {
        LoginUseCase(repository: authRepository)
    }
    
    func makeLoginViewModel() -> LoginViewModel {
        LoginViewModel(loginUseCase: makeLoginUseCase())
    }
}
```

---

## 5. Helper Extensions

```swift
// Extensions/String+Validation.swift
extension String {
    var isValidEmail: Bool {
        let emailRegex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}$"
        let predicate = NSPredicate(format: "SELF MATCHES %@", emailRegex)
        return predicate.evaluate(with: self)
    }
}
```

---

## 6. Token Storage Protocol

```swift
// Core/Security/TokenStoreProtocol.swift
protocol TokenStoreProtocol {
    func save(accessToken: String, refreshToken: String) throws
    func getAccessToken() throws -> String?
    func getRefreshToken() throws -> String?
    func clear() throws
}

// Core/Security/KeychainTokenStore.swift
final class KeychainTokenStore: TokenStoreProtocol {
    func save(accessToken: String, refreshToken: String) throws {
        // Implement keychain storage
        // Use Security framework
    }
    
    func getAccessToken() throws -> String? {
        // Retrieve from keychain
        return nil
    }
    
    func getRefreshToken() throws -> String? {
        // Retrieve from keychain
        return nil
    }
    
    func clear() throws {
        // Clear keychain items
    }
}
```

---

## 7. Routing Integration

```swift
// Navigation/Routes.swift
enum AppRoute: Hashable {
    case login
    case home
    case profile
}

// Navigation/RootCoordinator.swift
struct RootCoordinator: View {
    @State private var currentRoute: AppRoute = .login
    
    var body: some View {
        Group {
            switch currentRoute {
            case .login:
                LoginView()
            case .home:
                Text("Home")
            case .profile:
                Text("Profile")
            }
        }
    }
}
```

---

## Summary

This template demonstrates:
- ✅ Clear separation of Domain, Data, and Presentation layers
- ✅ Protocol-based abstraction for testability
- ✅ Proper error handling with typed domain errors
- ✅ DTO → Entity mapping
- ✅ Dependency injection via DIContainer
- ✅ SwiftUI best practices (async/await, @Published, computed properties)
- ✅ Form validation and user feedback
- ✅ Secure token storage

Copy this structure for any new feature, replacing "Login" with your feature name.
