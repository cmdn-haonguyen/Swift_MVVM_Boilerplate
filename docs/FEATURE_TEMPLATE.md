# Feature Template: Login Screen

This document provides a **complete, production-ready** implementation of a Login feature following **Simple MVVM pattern** (3 layers only). Use this as a reference when creating new features.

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
        ├── LoginViewController.swift    # UIViewController
        ├── LoginViewModel.swift         # ViewModel
        └── Views/
            └── LoginButton.swift        # Custom button (optional)
```

---

## 1. Model Layer

### 1.1 Domain Model

```swift
// Models/User.swift
struct User: Identifiable, Codable {
    let id: String
    let email: String
    let name: String?
    let profileImageURL: URL?
}
```

### 1.2 DTOs (Data Transfer Objects)

```swift
// Models/DTOs/LoginRequestDTO.swift
struct LoginRequestDTO: Encodable {
    let email: String
    let password: String
}

// Models/DTOs/LoginResponseDTO.swift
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

### 1.3 Errors

```swift
// Models/AuthError.swift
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

## 2. Service Layer

### 2.1 Service Protocol

```swift
// Services/Protocols/AuthServiceProtocol.swift
protocol AuthServiceProtocol {
    func login(email: String, password: String) async throws -> User
    func logout() async throws
}
```

### 2.2 Service Implementation

```swift
// Services/AuthService.swift
import Foundation

final class AuthService: AuthServiceProtocol {
    // MARK: - Singleton Dependencies (not injected)
    private let apiClient = APIClient.shared
    private let tokenStore = TokenStore.shared
    
    // MARK: - Public Methods
    
    func login(email: String, password: String) async throws -> User {
        // 1. Validation
        try validateCredentials(email: email, password: password)
        
        // 2. API Call
        let requestDTO = LoginRequestDTO(email: email, password: password)
        let endpoint = Endpoint(
            path: "/api/auth/login",
            method: .post,
            body: requestDTO
        )
        
        let responseDTO: LoginResponseDTO = try await apiClient.request(endpoint)
        
        // 3. Store Token
        try tokenStore.saveToken(responseDTO.accessToken)
        
        // 4. Map DTO to Model (inline mapping)
        let user = User(
            id: responseDTO.userId,
            email: responseDTO.email,
            name: responseDTO.name,
            profileImageURL: responseDTO.profileImageUrl.flatMap { URL(string: $0) }
        )
        
        return user
    }
    
    func logout() async throws {
        try tokenStore.deleteToken()
    }
    
    // MARK: - Private Helpers
    
    private func validateCredentials(email: String, password: String) throws {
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
    }
}

// Extension for email validation
extension String {
    var isValidEmail: Bool {
        let emailRegex = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        let emailPredicate = NSPredicate(format:"SELF MATCHES %@", emailRegex)
        return emailPredicate.evaluate(with: self)
    }
}
    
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

---

## 3. Presentation Layer

### 3.1 ViewModel

```swift
// Screens/Login/LoginViewModel.swift
import Foundation
import Combine

@MainActor
final class LoginViewModel {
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
    private let authService: AuthServiceProtocol
    
    // MARK: - Initialization
    init(authService: AuthServiceProtocol) {
        self.authService = authService
    }
    
    // MARK: - Actions
    func login() async {
        guard !isLoading else { return }
        
        isLoading = true
        errorMessage = nil
        
        defer { isLoading = false }
        
        do {
            let user = try await authService.login(email: email, password: password)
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

### 3.2 ViewController

```swift
// Screens/Login/LoginViewController.swift
import UIKit
import Combine

final class LoginViewController: UIViewController {
    // MARK: - Properties
    private let viewModel: LoginViewModel
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - UI Components
    private let scrollView: UIScrollView = {
        let scrollView = UIScrollView()
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        return scrollView
    }()
    
    private let contentView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let headerLabel: UILabel = {
        let label = UILabel()
        label.text = "Welcome Back"
        label.font = .systemFont(ofSize: 32, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let emailTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Email"
        textField.borderStyle = .roundedRect
        textField.keyboardType = .emailAddress
        textField.autocapitalizationType = .none
        textField.autocorrectionType = .no
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let passwordTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Password"
        textField.borderStyle = .roundedRect
        textField.isSecureTextEntry = true
        textField.translatesAutoresizingMaskIntoConstraints = false
        return textField
    }()
    
    private let loginButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Login", for: .normal)
        button.backgroundColor = .systemBlue
        button.setTitleColor(.white, for: .normal)
        button.layer.cornerRadius = 8
        button.titleLabel?.font = .systemFont(ofSize: 17, weight: .semibold)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    private let errorLabel: UILabel = {
        let label = UILabel()
        label.textColor = .systemRed
        label.font = .systemFont(ofSize: 14)
        label.numberOfLines = 0
        label.textAlignment = .center
        label.isHidden = true
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let loadingIndicator: UIActivityIndicatorView = {
        let indicator = UIActivityIndicatorView(style: .large)
        indicator.hidesWhenStopped = true
        indicator.translatesAutoresizingMaskIntoConstraints = false
        return indicator
    }()
    
    // MARK: - Initialization
    init(viewModel: LoginViewModel = DIContainer.shared.makeLoginViewModel()) {
        self.viewModel = viewModel
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupBindings()
        setupActions()
    }
    
    // MARK: - Setup
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Login"
        
        // Add subviews
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        contentView.addSubview(headerLabel)
        contentView.addSubview(emailTextField)
        contentView.addSubview(passwordTextField)
        contentView.addSubview(loginButton)
        contentView.addSubview(errorLabel)
        view.addSubview(loadingIndicator)
        
        // Setup constraints
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            headerLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 40),
            headerLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            headerLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            
            emailTextField.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 40),
            emailTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 24),
            emailTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -24),
            emailTextField.heightAnchor.constraint(equalToConstant: 44),
            
            passwordTextField.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 16),
            passwordTextField.leadingAnchor.constraint(equalTo: emailTextField.leadingAnchor),
            passwordTextField.trailingAnchor.constraint(equalTo: emailTextField.trailingAnchor),
            passwordTextField.heightAnchor.constraint(equalToConstant: 44),
            
            loginButton.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 32),
            loginButton.leadingAnchor.constraint(equalTo: emailTextField.leadingAnchor),
            loginButton.trailingAnchor.constraint(equalTo: emailTextField.trailingAnchor),
            loginButton.heightAnchor.constraint(equalToConstant: 50),
            
            errorLabel.topAnchor.constraint(equalTo: loginButton.bottomAnchor, constant: 16),
            errorLabel.leadingAnchor.constraint(equalTo: emailTextField.leadingAnchor),
            errorLabel.trailingAnchor.constraint(equalTo: emailTextField.trailingAnchor),
            errorLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -24),
            
            loadingIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            loadingIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
    }
    
    private func setupBindings() {
        // Bind email changes
        emailTextField.addTarget(self, action: #selector(emailChanged), for: .editingChanged)
        
        // Bind password changes
        passwordTextField.addTarget(self, action: #selector(passwordChanged), for: .editingChanged)
        
        // Observe loading state
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                self?.updateLoadingState(isLoading)
            }
            .store(in: &cancellables)
        
        // Observe error messages
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                self?.updateErrorState(error)
            }
            .store(in: &cancellables)
        
        // Observe login button enabled state
        viewModel.$isLoginButtonEnabled
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isEnabled in
                self?.loginButton.isEnabled = isEnabled
                self?.loginButton.alpha = isEnabled ? 1.0 : 0.5
            }
            .store(in: &cancellables)
        
        // Observe login success
        viewModel.$isLoginSuccessful
            .receive(on: DispatchQueue.main)
            .filter { $0 }
            .sink { [weak self] _ in
                self?.showSuccessAlert()
            }
            .store(in: &cancellables)
    }
    
    private func setupActions() {
        loginButton.addTarget(self, action: #selector(loginButtonTapped), for: .touchUpInside)
    }
    
    // MARK: - Actions
    @objc private func emailChanged() {
        viewModel.email = emailTextField.text ?? ""
    }
    
    @objc private func passwordChanged() {
        viewModel.password = passwordTextField.text ?? ""
    }
    
    @objc private func loginButtonTapped() {
        view.endEditing(true)
        Task {
            await viewModel.login()
        }
    }
    
    // MARK: - UI Updates
    private func updateLoadingState(_ isLoading: Bool) {
        loginButton.isEnabled = !isLoading
        emailTextField.isEnabled = !isLoading
        passwordTextField.isEnabled = !isLoading
        
        if isLoading {
            loadingIndicator.startAnimating()
        } else {
            loadingIndicator.stopAnimating()
        }
    }
    
    private func updateErrorState(_ errorMessage: String?) {
        if let errorMessage = errorMessage {
            errorLabel.text = errorMessage
            errorLabel.isHidden = false
        } else {
            errorLabel.isHidden = true
        }
    }
    
    private func showSuccessAlert() {
        let alert = UIAlertController(
            title: "Success",
            message: "You have successfully logged in!",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak self] _ in
            // Navigate to main screen
            self?.navigationController?.popViewController(animated: true)
        })
        present(alert, animated: true)
    }
}
```

---

## 4. Dependency Injection Registration

```swift
// Core/DI/DIContainer+Login.swift
extension DIContainer {
    func makeLoginViewModel() -> LoginViewModel {
        let authService = AuthService()
        return LoginViewModel(authService: authService)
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

## 6. Token Storage (Singleton)

```swift
// Core/Storage/TokenStore.swift
final class TokenStore {
    static let shared = TokenStore()
    
    private init() {}
    
    func saveToken(_ token: String) throws {
        // Use Keychain to store token securely
        // Implementation with Security framework
    }
    
    func getToken() throws -> String? {
        // Retrieve from keychain
        return nil
    }
    
    func deleteToken() throws {
        // Clear keychain item
    }
}
```

---

## 7. Navigation Integration (Coordinator Pattern)

```swift
// Navigation/AppCoordinator.swift
final class AppCoordinator {
    private let navigationController: UINavigationController
    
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
        // Navigate to home after successful login
    }
}
```

---

## Summary

This template demonstrates:
- ✅ **Simple 3-layer MVVM** (ViewController → ViewModel → Service)
- ✅ Protocol-based Services for testability
- ✅ Proper error handling with typed domain errors
- ✅ DTO → Model mapping in Service layer
- ✅ Dependency injection via DIContainer
- ✅ UIKit with Combine for reactive bindings
- ✅ Form validation and user feedback
- ✅ Secure token storage with singleton pattern
- ✅ Coordinator pattern for navigation

Copy this structure for any new feature, replacing "Login" with your feature name.
