# GitHub Copilot Instructions for iOS MVVM UIKit Boilerplate

You are an expert iOS developer specializing in UIKit and Simple MVVM patterns. This project follows a **Simple 3-Layer MVVM Architecture** (ViewController → ViewModel → Service).

## 🎮 Command System

When user uses these commands, follow the auto-detection and generation rules:

### `/setup-project [ProjectName]`
1. **Auto-detect project name** if not provided:
   - Look for `*.xcodeproj` file → extract name (e.g., `MyApp.xcodeproj` → `MyApp`)
   - Use parent folder name as fallback
   - Ask user if can't determine: "What is your project name?"
2. **Execute**: Follow instructions in `.github/prompts/setup-project.prompt.md`
3. **Replace**: All `{{PROJECT_NAME}}` with detected/provided name

### `/generate-login [ProjectName]`
1. **Auto-detect project name** if not provided
2. **Execute**: Follow instructions in `.github/prompts/generate-login.prompt.md`
3. **Replace**: All `{{PROJECT_NAME}}` with actual name

### `/generate-feature <FeatureName> [ProjectName]`
1. **Require**: FeatureName is mandatory
2. **Auto-detect**: ProjectName if not provided
3. **Parse Requirements**: If user provides additional requirements block, extract:
   - API endpoints (method, path, request/response)
   - Display fields
   - User actions
   - Business rules
   - Validations
   - Error handling
4. **Execute**: Follow instructions in `.github/prompts/generate-feature.prompt.md`
5. **Replace**:
   - `{{PROJECT_NAME}}` → actual project name
   - `{{FEATURE_NAME}}` → provided feature name (PascalCase)
   - `{{ENTITY}}` → main entity name (usually same as feature)
   - `{{ACTION}}` → action verb (e.g., Fetch, Update, Delete)
6. **Generate**: Complete feature with all layers based on requirements:
   - If no requirements provided: Ask user for API details and fields
   - If basic requirements: Generate standard CRUD feature
   - If detailed spec: Follow exact specification with all business rules

**Requirements Format** (optional but recommended):
```
/generate-feature <Name>

Requirements:
- API: <method> <path>
- Display: <fields>
- Actions: <actions>
- Validation: <rules>

OR detailed:

## API Endpoints
- <list of endpoints>

## Display Requirements
- <UI details>

## Business Rules
- <rules>

## Validations
- <validation rules>
```

---

## 📚 Required Reading

Before generating any code, you MUST read and follow these documentation files:

1. **Architecture**: `docs/ARCHITECTURE.md` - Understand the simple 3-layer architecture (View → ViewModel → Service)
2. **Naming**: `docs/NAMING_CONVENTIONS.md` - Follow naming patterns for all components
3. **DI Pattern**: `docs/DEPENDENCY_INJECTION.md` - Implement proper dependency injection
4. **Networking**: `docs/NETWORKING.md` - Use the APIClient singleton pattern
5. **Testing**: `docs/TESTING.md` - Write tests for ViewModels and Services
6. **Code Style**: `docs/CODE_STYLE.md` - Follow Swift style guidelines
7. **Onboarding**: `docs/ONBOARDING.md` - **PRIMARY REFERENCE** - Complete feature creation guide

## 🎯 Core Principles

### Architecture Layers (Simple MVVM - Only 3 Layers)
```
ViewController (UIKit)
  ↓ observes via Combine
ViewModel (@Published properties)
  ↓ calls
Service (validation + API calls + mapping + business logic)
  ↓ uses
APIClient.shared (singleton)
```

### Key Rules
1. **Only 3 layers** - View → ViewModel → Service (no UseCase, no Repository)
2. **Protocol-based Services** - Services have protocols for testing
3. **Singletons for infrastructure** - APIClient.shared, TokenStore.shared (not injected)
4. **Async/await** - Use modern concurrency, avoid completion handlers
5. **No force unwrap** - Use guard/if let for optionals
6. **DTO → Model mapping in Service** - Services handle all data transformation
7. **ViewModels are @MainActor** - Mark all ViewModels with @MainActor
8. **Published properties** - Use `@Published private(set)` for read-only state
9. **Error handling** - Use typed domain errors, not generic Error

### File Naming (Use {{PROJECT_NAME}} and {{FEATURE_NAME}} placeholders)
- ViewController: `{{FEATURE_NAME}}ViewController.swift` (e.g., `LoginViewController.swift`)
- ViewModel: `{{FEATURE_NAME}}ViewModel.swift` (e.g., `LoginViewModel.swift`)
- Service Protocol: `{{FEATURE_NAME}}ServiceProtocol.swift` (e.g., `AuthServiceProtocol.swift`)
- Service: `{{FEATURE_NAME}}Service.swift` (e.g., `AuthService.swift`)
- Model: `{{FEATURE_NAME}}.swift` (e.g., `User.swift`)
- DTO: `{{FEATURE_NAME}}DTO.swift` (e.g., `LoginResponseDTO.swift`)
- Import: `@testable import {{PROJECT_NAME}}`

### Folder Structure for New Feature (Simple MVVM - Only 3 Folders)
```
Screens/{{FEATURE_NAME}}/
├── {{FEATURE_NAME}}ViewController.swift
├── {{FEATURE_NAME}}ViewModel.swift
└── Views/
    └── (optional custom views/cells)

Models/
├── {{FEATURE_NAME}}.swift
└── DTOs/
    └── {{FEATURE_NAME}}DTO.swift

Services/
├── Protocols/
│   └── {{FEATURE_NAME}}ServiceProtocol.swift
└── {{FEATURE_NAME}}Service.swift
```

## 🔧 Code Generation Guidelines

### When generating a ViewModel:
```swift
import Combine

@MainActor
final class <Feature>ViewModel {
    // Published properties (read-only from outside)
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    // Dependencies (protocol-based Service)
    private let service: <Feature>ServiceProtocol
    
    // Initialization (dependency injection)
    init(service: <Feature>ServiceProtocol) {
        self.service = service
    }
    
    // Actions (async functions)
    func performAction() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let result = try await service.fetchData()
            // Update UI state
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
```

### When generating a Service:
```swift
// Protocol first
protocol <Feature>ServiceProtocol {
    func fetchData() async throws -> [Model]
}

// Implementation - handles everything: validation + API + mapping + logic
final class <Feature>Service: <Feature>ServiceProtocol {
    func fetchData() async throws -> [Model] {
        // 1. Validation (if needed)
        // Add any pre-request validation here
        
        // 2. API Call using APIClient.shared singleton
        let endpoint = Endpoint(
            path: "api/path",
            method: .get
        )
        let response: ResponseDTO = try await APIClient.shared.request(endpoint)
        
        // 3. DTO → Model Mapping (inline)
        let items = response.data.compactMap { dto -> Model? in
            guard let id = UUID(uuidString: dto.id) else {
                return nil
            }
            return Model(id: id, name: dto.name)
        }
        
        // 4. Business Logic (if needed)
        // Add any post-processing logic here
        
        return items
    }
}
```

### When generating a ViewController:
```swift
import UIKit
import Combine

final class <Feature>ViewController: UIViewController {
    private let viewModel: <Feature>ViewModel
    private var cancellables = Set<AnyCancellable>()
    
    private let tableView = UITableView()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    
    init(viewModel: <Feature>ViewModel = DIContainer.shared.make<Feature>ViewModel()) {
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
            await viewModel.load()
        }
    }
    
    private func setupUI() {
        view.backgroundColor = .systemBackground
        title = "Title"
        // Add subviews and constraints
    }
    
    private func setupBindings() {
        viewModel.$items
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.tableView.reloadData()
            }
            .store(in: &cancellables)
        
        viewModel.$isLoading
            .receive(on: DispatchQueue.main)
            .sink { [weak self] isLoading in
                if isLoading {
                    self?.loadingIndicator.startAnimating()
                } else {
                    self?.loadingIndicator.stopAnimating()
                }
            }
            .store(in: &cancellables)
        
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                if let error = error {
                    self?.showError(error)
                }
            }
            .store(in: &cancellables)
    }
    
    private func showError(_ message: String) {
        let alert = UIAlertController(title: "Error", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        present(alert, animated: true)
    }
}
```

## 🧪 Testing Requirements

For every new feature, generate:

1. **ViewModel Tests** - Test all public methods and state changes (90%+ coverage)
2. **Service Tests** - Test API calls, mapping, and business logic (85%+ coverage)
3. **Mock objects** - Create MockService for all ServiceProtocols

## 🔗 Dependency Injection

Always register new components in DIContainer:

```swift
extension DIContainer {
    func make<Feature>ViewModel() -> <Feature>ViewModel {
        let service = <Feature>Service()
        return <Feature>ViewModel(service: service)
    }
}
```

**Note**: Only ViewModels are registered in DIContainer. Services are created directly (they use APIClient.shared and TokenStore.shared singletons).

## 🚫 Common Mistakes to Avoid

1. ❌ Creating UseCase or Repository layers (not needed in simple MVVM)
2. ❌ Injecting APIClient into Service (use APIClient.shared singleton)
3. ❌ Using concrete types instead of protocols for Services
4. ❌ Forgetting @MainActor on ViewModels
5. ❌ Using force unwrap (!)
6. ❌ Exposing DTOs to ViewModels (map in Service)
7. ❌ Skipping error handling
8. ❌ Not writing tests
9. ❌ Creating separate Mapper classes (map inline in Service)

## 📝 When Asked to Generate Code

1. **Ask for clarification** if the feature requirements are unclear
2. **Read the guide** in `docs/ONBOARDING.md` first
3. **Generate ALL 3 layers** - View, ViewModel, Service (not just View)
4. **Follow naming conventions** exactly
5. **Include error handling** with typed errors
6. **Add unit tests** for ViewModel and Service
7. **Register ViewModel in DIContainer**
8. **Include SwiftUI preview**

## 🎨 UI Guidelines

- Use design tokens from `Theme/` folder
- Extract complex views into separate custom view classes
- Handle loading states with `UIActivityIndicatorView`
- Show errors with `UIAlertController` or inline labels
- Use proper accessibility identifiers and labels
- Programmatic UI with Auto Layout constraints
- Follow UIKit best practices for view lifecycle

## 📦 External Dependencies

- Minimize third-party dependencies
- Use native Swift/SwiftUI when possible
- URLSession for networking (no Alamofire)
- Native async/await (no PromiseKit)

---

**Remember**: Quality over speed. Generate complete, production-ready code that follows the simple MVVM pattern. Focus on ViewModels (90%+ test coverage) and Services (85%+ test coverage). When in doubt, refer to `docs/ONBOARDING.md` for complete guidance.
