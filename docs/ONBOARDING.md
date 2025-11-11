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
├── Modules/              # Feature modules (Login, Home, Profile, etc.)
│   └── Login/            # Example feature
│       ├── Presentation/ # Views & ViewModels
│       ├── Domain/       # UseCases & Entities
│       └── Data/         # Repositories, Services, DTOs
├── Core/
│   ├── DI/               # Dependency injection container
│   ├── Network/          # API client
│   └── Extensions/       # Shared utilities
├── Navigation/           # Routing & coordinators
├── Theme/                # Design system
└── docs/                 # Documentation (you are here!)
```

---

## 4. Creating Your First Feature

Let's create a **Login** screen step-by-step.

### Step 1: Create Folder Structure
```bash
mkdir -p Swift_MVVM_Boilerplate/Modules/Login/{Presentation,Domain,Data}
mkdir -p Swift_MVVM_Boilerplate/Modules/Login/Presentation/{Views,ViewModels}
mkdir -p Swift_MVVM_Boilerplate/Modules/Login/Domain/{UseCases,Entities}
mkdir -p Swift_MVVM_Boilerplate/Modules/Login/Data/{Repositories,Services,DTOs,Mappers}
```

### Step 2: Define Domain Layer

#### Entity
```swift
// Modules/Login/Domain/Entities/User.swift
struct User: Identifiable {
    let id: String
    let email: String
    let name: String?
}
```

#### UseCase Protocol
```swift
// Modules/Login/Domain/UseCases/LoginUseCaseProtocol.swift
protocol LoginUseCaseProtocol {
    func execute(email: String, password: String) async throws -> User
}
```

#### UseCase Implementation
```swift
// Modules/Login/Domain/UseCases/LoginUseCase.swift
final class LoginUseCase: LoginUseCaseProtocol {
    private let repository: AuthRepositoryProtocol
    
    init(repository: AuthRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(email: String, password: String) async throws -> User {
        // Validate inputs
        guard !email.isEmpty, email.contains("@") else {
            throw AuthError.invalidEmail
        }
        
        // Call repository
        return try await repository.authenticate(email: email, password: password)
    }
}
```

### Step 3: Define Data Layer

#### DTO
```swift
// Modules/Login/Data/DTOs/LoginResponseDTO.swift
struct LoginResponseDTO: Decodable {
    let userId: String
    let email: String
    let name: String?
    let accessToken: String
}
```

#### Service
```swift
// Modules/Login/Data/Services/AuthRemoteService.swift
protocol AuthRemoteServiceProtocol {
    func login(email: String, password: String) async throws -> LoginResponseDTO
}

final class AuthRemoteService: AuthRemoteServiceProtocol {
    private let apiClient: APIClientProtocol
    
    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }
    
    func login(email: String, password: String) async throws -> LoginResponseDTO {
        let endpoint = Endpoint(
            path: "auth/login",
            method: .post,
            body: ["email": email, "password": password]
        )
        return try await apiClient.request(endpoint)
    }
}
```

#### Repository
```swift
// Modules/Login/Data/Repositories/AuthRepository.swift
protocol AuthRepositoryProtocol {
    func authenticate(email: String, password: String) async throws -> User
}

final class AuthRepository: AuthRepositoryProtocol {
    private let remoteService: AuthRemoteServiceProtocol
    
    init(remoteService: AuthRemoteServiceProtocol) {
        self.remoteService = remoteService
    }
    
    func authenticate(email: String, password: String) async throws -> User {
        let dto = try await remoteService.login(email: email, password: password)
        return User(id: dto.userId, email: dto.email, name: dto.name)
    }
}
```

### Step 4: Define Presentation Layer

#### ViewModel
```swift
// Modules/Login/Presentation/ViewModels/LoginViewModel.swift
@MainActor
final class LoginViewModel: ObservableObject {
    @Published var email: String = ""
    @Published var password: String = ""
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?
    
    private let loginUseCase: LoginUseCaseProtocol
    
    init(loginUseCase: LoginUseCaseProtocol) {
        self.loginUseCase = loginUseCase
    }
    
    func login() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let user = try await loginUseCase.execute(email: email, password: password)
            print("✅ Logged in as \(user.email)")
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
```

#### View
```swift
// Modules/Login/Presentation/Views/LoginView.swift
struct LoginView: View {
    @StateObject private var viewModel = DIContainer.shared.makeLoginViewModel()
    
    var body: some View {
        VStack(spacing: 20) {
            TextField("Email", text: $viewModel.email)
                .textFieldStyle(.roundedBorder)
                .autocapitalization(.none)
            
            SecureField("Password", text: $viewModel.password)
                .textFieldStyle(.roundedBorder)
            
            Button("Login") {
                Task { await viewModel.login() }
            }
            .disabled(viewModel.isLoading)
            
            if let error = viewModel.errorMessage {
                Text(error)
                    .foregroundColor(.red)
            }
        }
        .padding()
    }
}
```

### Step 5: Register in DI Container

```swift
// Core/DI/DIContainer+Login.swift
extension DIContainer {
    func makeLoginViewModel() -> LoginViewModel {
        let apiClient = DefaultAPIClient(baseURL: URL(string: "https://api.example.com")!)
        let remoteService = AuthRemoteService(apiClient: apiClient)
        let repository = AuthRepository(remoteService: remoteService)
        let useCase = LoginUseCase(repository: repository)
        return LoginViewModel(loginUseCase: useCase)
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

### Unit Test Example
```swift
// LoginTests/LoginViewModelTests.swift
@MainActor
final class LoginViewModelTests: XCTestCase {
    func testLoginSuccess() async {
        // Given
        let mockUseCase = MockLoginUseCase()
        let viewModel = LoginViewModel(loginUseCase: mockUseCase)
        viewModel.email = "test@example.com"
        viewModel.password = "password123"
        
        // When
        await viewModel.login()
        
        // Then
        XCTAssertNil(viewModel.errorMessage)
    }
}
```

---

## 6. Feature Checklist

When implementing a new feature, ensure:

- [ ] **Domain Layer**
  - [ ] Entity/Model defined
  - [ ] UseCase protocol created
  - [ ] UseCase implementation with validation
  - [ ] Domain errors defined

- [ ] **Data Layer**
  - [ ] DTOs created for API responses
  - [ ] Mapper to convert DTO → Entity
  - [ ] Service protocol defined
  - [ ] Service implementation
  - [ ] Repository protocol defined
  - [ ] Repository implementation

- [ ] **Presentation Layer**
  - [ ] ViewModel with `@Published` properties
  - [ ] View with proper SwiftUI components
  - [ ] Error handling UI
  - [ ] Loading states

- [ ] **Testing**
  - [ ] UseCase unit tests
  - [ ] ViewModel unit tests
  - [ ] Repository tests (with mocks)

- [ ] **Integration**
  - [ ] Registered in DIContainer
  - [ ] Added to navigation/routing
  - [ ] Tested on simulator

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
