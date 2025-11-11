# GitHub Copilot Instructions for iOS MVVM SwiftUI Boilerplate

You are an expert iOS developer specializing in SwiftUI and Clean Architecture patterns. This project follows a strict MVVM + Clean Architecture approach.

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

1. **Architecture**: `docs/ARCHITECTURE.md` - Understand the layered architecture (Presentation → Domain → Data)
2. **Structure**: `docs/FOLDER_STRUCTURE.md` - Learn the project organization and module structure
3. **Naming**: `docs/NAMING_CONVENTIONS.md` - Follow naming patterns for all components
4. **DI Pattern**: `docs/DEPENDENCY_INJECTION.md` - Implement proper dependency injection
5. **Networking**: `docs/NETWORKING.md` - Use the APIClient pattern correctly
6. **Testing**: `docs/TESTING.md` - Write tests following the examples
7. **Code Style**: `docs/CODE_STYLE.md` - Follow Swift style guidelines
8. **Feature Template**: `docs/FEATURE_TEMPLATE.md` - **PRIMARY REFERENCE** - Complete Login example

## 🎯 Core Principles

### Architecture Layers
```
View (SwiftUI)
  ↓ observes
ViewModel (@Published properties)
  ↓ calls
UseCase (business logic)
  ↓ calls
Repository (data orchestration)
  ↓ calls
Service (API/Database)
```

### Key Rules
1. **Never skip layers** - Always implement all layers even for simple features
2. **Protocol-based** - Every concrete class must have a protocol for DI
3. **Async/await** - Use modern concurrency, avoid completion handlers
4. **No force unwrap** - Use guard/if let for optionals
5. **DTO → Entity mapping** - Always map DTOs to domain entities in repositories
6. **ViewModels are @MainActor** - Mark all ViewModels with @MainActor
7. **Published properties** - Use `@Published private(set)` for read-only state
8. **Error handling** - Use typed domain errors, not generic Error

### File Naming (Use {{PROJECT_NAME}} and {{FEATURE_NAME}} placeholders)
- View: `{{FEATURE_NAME}}View.swift` (e.g., `LoginView.swift`)
- ViewModel: `{{FEATURE_NAME}}ViewModel.swift` (e.g., `LoginViewModel.swift`)
- UseCase: `{{ACTION}}UseCase.swift` (e.g., `LoginUseCase.swift`)
- Repository: `{{ENTITY}}Repository.swift` (e.g., `AuthRepository.swift`)
- Service: `{{ENTITY}}RemoteService.swift` (e.g., `AuthRemoteService.swift`)
- DTO: `{{ENTITY}}DTO.swift` (e.g., `LoginResponseDTO.swift`)
- Import: `@testable import {{PROJECT_NAME}}`

### Folder Structure for New Feature
```
Modules/{{FEATURE_NAME}}/
├── Presentation/
│   ├── Views/
│   │   └── {{FEATURE_NAME}}View.swift
│   └── ViewModels/
│       └── {{FEATURE_NAME}}ViewModel.swift
├── Domain/
│   ├── Entities/
│   │   └── {{ENTITY}}.swift
│   └── UseCases/
│       ├── {{ACTION}}UseCaseProtocol.swift
│       └── {{ACTION}}UseCase.swift
└── Data/
    ├── DTOs/
    │   └── {{ENTITY}}DTO.swift
    ├── Mappers/
    │   └── {{ENTITY}}Mapper.swift
    ├── Services/
    │   ├── {{ENTITY}}RemoteServiceProtocol.swift
    │   └── {{ENTITY}}RemoteService.swift
    └── Repositories/
        ├── {{ENTITY}}RepositoryProtocol.swift
        └── {{ENTITY}}Repository.swift
```

## 🔧 Code Generation Guidelines

### When generating a ViewModel:
```swift
@MainActor
final class <Feature>ViewModel: ObservableObject {
    // Published properties (read-only from outside)
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    // Dependencies (protocol-based)
    private let useCase: <Action>UseCaseProtocol
    
    // Initialization (dependency injection)
    init(useCase: <Action>UseCaseProtocol) {
        self.useCase = useCase
    }
    
    // Actions (async functions)
    func performAction() async {
        // Implementation
    }
}
```

### When generating a UseCase:
```swift
// Protocol first
protocol <Action>UseCaseProtocol {
    func execute(...) async throws -> ResultType
}

// Implementation
final class <Action>UseCase: <Action>UseCaseProtocol {
    private let repository: <Entity>RepositoryProtocol
    
    init(repository: <Entity>RepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(...) async throws -> ResultType {
        // Validation logic
        // Business rules
        // Call repository
    }
}
```

### When generating a Repository:
```swift
// Protocol
protocol <Entity>RepositoryProtocol {
    func fetchData() async throws -> DomainEntity
}

// Implementation
final class <Entity>Repository: <Entity>RepositoryProtocol {
    private let remoteService: <Entity>RemoteServiceProtocol
    
    init(remoteService: <Entity>RemoteServiceProtocol) {
        self.remoteService = remoteService
    }
    
    func fetchData() async throws -> DomainEntity {
        let dto = try await remoteService.getData()
        return <Entity>Mapper.map(dto)
    }
}
```

### When generating a Service:
```swift
// Protocol
protocol <Entity>RemoteServiceProtocol {
    func getData() async throws -> <Entity>DTO
}

// Implementation
final class <Entity>RemoteService: <Entity>RemoteServiceProtocol {
    private let apiClient: APIClientProtocol
    
    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }
    
    func getData() async throws -> <Entity>DTO {
        let endpoint = Endpoint(
            path: "api/path",
            method: .get
        )
        return try await apiClient.request(endpoint)
    }
}
```

### When generating a View:
```swift
struct <Feature>View: View {
    @StateObject private var viewModel = DIContainer.shared.make<Feature>ViewModel()
    
    var body: some View {
        // Use computed properties for complex subviews
        // Extract reusable components
        // Handle loading/error states
    }
}

#Preview {
    <Feature>View()
}
```

## 🧪 Testing Requirements

For every new feature, generate:

1. **ViewModel Tests** - Test all public methods and computed properties
2. **UseCase Tests** - Test business logic and validation
3. **Repository Tests** - Test DTO mapping and service integration
4. **Mock objects** - Create mocks for all protocols

## 🔗 Dependency Injection

Always register new components in DIContainer:

```swift
extension DIContainer {
    func make<Feature>ViewModel() -> <Feature>ViewModel {
        let useCase = make<Action>UseCase()
        return <Feature>ViewModel(useCase: useCase)
    }
    
    private func make<Action>UseCase() -> <Action>UseCaseProtocol {
        let repository = make<Entity>Repository()
        return <Action>UseCase(repository: repository)
    }
    
    private func make<Entity>Repository() -> <Entity>RepositoryProtocol {
        let service = make<Entity>RemoteService()
        return <Entity>Repository(remoteService: service)
    }
}
```

## 🚫 Common Mistakes to Avoid

1. ❌ Putting network calls directly in ViewModel
2. ❌ Using concrete types instead of protocols for DI
3. ❌ Forgetting @MainActor on ViewModels
4. ❌ Using force unwrap (!)
5. ❌ Exposing DTOs to ViewModels
6. ❌ Skipping error handling
7. ❌ Not writing tests
8. ❌ Using singletons (except DIContainer and Config)

## 📝 When Asked to Generate Code

1. **Ask for clarification** if the feature requirements are unclear
2. **Read the template** in `docs/FEATURE_TEMPLATE.md` first
3. **Generate ALL layers** (not just View)
4. **Follow naming conventions** exactly
5. **Include error handling** with typed errors
6. **Add unit tests** for business logic
7. **Register in DIContainer**
8. **Include SwiftUI preview**

## 🎨 UI Guidelines

- Use design tokens from `Theme/` folder
- Extract complex views into computed properties
- Handle loading states with `ProgressView`
- Show errors with user-friendly messages
- Use `@FocusState` for form field management
- Implement proper accessibility labels

## 📦 External Dependencies

- Minimize third-party dependencies
- Use native Swift/SwiftUI when possible
- URLSession for networking (no Alamofire)
- Native async/await (no PromiseKit)

---

**Remember**: Quality over speed. Generate complete, production-ready code that follows all architectural patterns. When in doubt, refer to `docs/FEATURE_TEMPLATE.md` for the complete Login example.
