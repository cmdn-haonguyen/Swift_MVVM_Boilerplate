# Generate Feature Command

## Auto-Detection

**IMPORTANT**: Before generating any code, detect the project name:

1. **Look for `.xcodeproj` file** in current directory
2. **Use parent folder name** as fallback
3. **Ask user** if uncertain

**Variables to replace**:
- `{{PROJECT_NAME}}` → detected/provided project name
- `{{FEATURE_NAME}}` → provided feature name (e.g., Profile, Settings)
- `{{ENTITY}}` → main entity name (usually same as feature)
- `{{ACTION}}` → action verb (e.g., FetchProfile, UpdateSettings)

---

## Prerequisites

Before generating:
1. Read `docs/ARCHITECTURE.md` to understand simple 3-layer MVVM architecture
2. Read `docs/ONBOARDING.md` for complete feature creation guide
3. Have API endpoint specification ready

---

## Usage Syntax

### Basic (AI will ask for details)
```
/generate-feature <FeatureName> [ProjectName]

Example:
/generate-feature Profile
```

### With Requirements (Recommended)
```
/generate-feature <FeatureName>

Requirements:
- API: <method> <path>
- Display: <field1>, <field2>, ...
- Actions: <action1>, <action2>, ...
- Validation: <rule1>, <rule2>, ...

Example:
/generate-feature Profile

Requirements:
- API: GET /api/v1/user/profile
- Display: name, email, avatar, bio, phone
- Actions: Edit profile, Change avatar, Logout
- Validation: Name required (2-50 chars), Email format, Phone 10 digits
```

### Detailed Specification
```
/generate-feature <FeatureName>

## API Endpoints
- <method> <path> - <description>
- <method> <path> - <description>

## Display Requirements
- <field1>: <description>
- <field2>: <description>

## User Actions
- <action1>: <description>
- <action2>: <description>

## Business Rules
- <rule1>
- <rule2>

## Validations
- <field>: <validation rules>

Example:
/generate-feature ShoppingCart

## API Endpoints
- GET /api/v1/cart - Fetch current cart
- POST /api/v1/cart/items - Add item to cart
- PUT /api/v1/cart/items/{id} - Update item quantity
- DELETE /api/v1/cart/items/{id} - Remove item

## Display Requirements
- Cart item list with: thumbnail, name, price, quantity, subtotal
- Total price calculation
- Empty state: "Your cart is empty"
- Item count badge

## User Actions
- Increase quantity (+1 button)
- Decrease quantity (-1 button)
- Remove item (swipe to delete)
- Clear all items
- Proceed to checkout

## Business Rules
- Min quantity per item: 1
- Max quantity per item: 99
- Auto-remove item if quantity = 0
- Calculate total = sum(price × quantity)
- Debounce quantity changes: 500ms

## Validations
- Product must exist in inventory
- Stock available check before adding
- Price must be greater than 0
- Quantity must be positive integer
```

## Real-World Examples

### Example 1: Simple Profile (Read-Only)
```
/generate-feature UserProfile

Requirements:
- API: GET /api/user/{id}
- Display: avatar, name, email, bio, joinedDate, followerCount
- Actions: None (display only)
```

### Example 2: Edit Form
```
/generate-feature EditProfile

Requirements:
- API: PUT /api/user/profile
- Fields: name (text), bio (textarea), avatar (image picker)
- Display: Current values pre-filled
- Actions: Save changes, Cancel, Upload avatar
- Validations:
  * Name: Required, 2-50 chars, no special chars
  * Bio: Optional, max 500 chars
  * Avatar: JPG/PNG only, max 5MB
```

### Example 3: List with Search & Filter
```
/generate-feature ProductCatalog

Requirements:
- API: GET /api/products?search={query}&category={cat}&page={page}
- Display per product: image, title, price, rating, inStock
- Actions:
  * Search by name
  * Filter by category (Electronics, Clothing, Books)
  * Sort by (price, rating, newest)
  * Pull to refresh
  * Infinite scroll pagination
  * Tap to view details
- Pagination: Cursor-based, 20 items per page
- Validations: Search min 2 chars
```

### Example 4: Multi-Step Form
```
/generate-feature OrderCheckout

## API Endpoints
- POST /api/orders/validate - Validate order before checkout
- POST /api/orders/checkout - Complete order

## Flow
Step 1: Review Cart
- Display: Items list, quantities, prices, total
- Actions: Edit quantities, Remove items, Continue

Step 2: Shipping Address
- Fields: street, city, state, zip, phone
- Actions: Use saved address, Enter new, Continue
- Validations: All fields required, zip 5 digits, phone 10 digits

Step 3: Payment Method
- Options: Credit Card, PayPal, Apple Pay
- Fields (if CC): cardNumber, expiry, cvv, name
- Actions: Save for future, Pay now
- Validations: Card number 16 digits, CVV 3 digits, Expiry future date

Step 4: Confirmation
- Display: Order summary, estimated delivery
- Actions: Place order, Go back

## Business Rules
- Min order: $10
- Max items: 50
- Free shipping if total > $50
- Tax calculated based on shipping address
- Order timeout: 15 minutes

## Error Handling
- Out of stock: Remove item, show alert
- Payment failed: Show error, retry
- Network error: Save draft, allow resume
```

### Example 5: Real-time Chat
```
/generate-feature ChatConversation

## API Endpoints
- GET /api/chats/{id}/messages?before={cursor} - Load history
- POST /api/chats/{id}/messages - Send message
- WebSocket: wss://api.example.com/chat/{id} - Real-time updates

## Display Requirements
- Message list (reverse chronological)
- Each message: text, sender, timestamp, status (sent/delivered/read)
- Typing indicator when other user typing
- Scroll to bottom button (if scrolled up)

## User Actions
- Send text message
- Send image (photo library / camera)
- Long press: Copy, Delete, Reply
- Pull to load older messages
- Tap image to view fullscreen

## Business Rules
- Max message length: 1000 chars
- Max image size: 10MB
- Auto-mark as read when viewed
- Show timestamp if > 5min gap between messages
- Group messages by date

## Validations
- Message not empty (trim whitespace)
- Image format: JPG, PNG, GIF only
- Image size check before upload
```

### Example 6: Dashboard with Multiple Widgets
```
/generate-feature Dashboard

## API Endpoints
- GET /api/dashboard/summary - Overall stats
- GET /api/dashboard/recent-activities - Last 10 activities
- GET /api/dashboard/chart-data?period={week|month|year} - Chart data

## Display Requirements
Widgets:
1. Summary Cards (4 cards in 2x2 grid):
   - Total Revenue: value, trend (+5% ↑)
   - Orders: count, trend
   - Customers: count, trend
   - Avg Order Value: amount, trend

2. Chart Widget:
   - Line chart for selected period
   - X-axis: dates, Y-axis: revenue
   - Toggle: Week / Month / Year

3. Recent Activities:
   - List of last 10 activities
   - Each: icon, title, time ago
   - "View all" button

4. Quick Actions (buttons):
   - Create Order
   - View Reports
   - Manage Products

## User Actions
- Pull to refresh all widgets
- Tap card to view details
- Toggle chart period
- Tap activity to view details
- Use quick action buttons

## Business Rules
- Refresh data every 5 minutes (auto)
- Cache data for offline view (5 min)
- Show loading skeleton on initial load
- Show error state per widget if failed

## Validations
- Date range must be valid
- Handle empty states gracefully
```

---

## What to Generate (Simple MVVM - Only 3 Layers)

### 1. Model Layer

Create in `Models/`:

#### {{ENTITY}}.swift
- Define the domain model as a struct
- Include `Identifiable`, `Equatable` protocols
- Use clean, business-focused property names

Example:
```swift
struct Product: Identifiable, Equatable {
    let id: UUID
    let name: String
    let price: Double
    let imageURL: URL?
}
```

#### DTOs/{{ENTITY}}DTO.swift
- Match the API response structure exactly
- Use `Codable` protocol
- Use snake_case with CodingKeys to match API

Example:
```swift
struct ProductDTO: Codable {
    let id: String
    let name: String
    let price: Double
    let imageUrl: String?
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case price
        case imageUrl = "image_url"
    }
}
```

#### {{FEATURE_NAME}}Error.swift
- Define domain-specific errors as enum
- Implement `LocalizedError` for user-friendly messages

---

### 2. Service Layer

Create in `Services/`:

#### Protocols/{{FEATURE_NAME}}ServiceProtocol.swift
- Define protocol for all operations
- Use async throws
- Return domain models, not DTOs

Example:
```swift
protocol ProductServiceProtocol {
    func fetchProducts() async throws -> [Product]
    func fetchProduct(id: UUID) async throws -> Product
}
```

#### {{FEATURE_NAME}}Service.swift
- Implement the protocol
- **Handles everything**: validation + API calls + DTO mapping + business logic
- Use `APIClient.shared` singleton (no injection)

Example:
```swift
final class ProductService: ProductServiceProtocol {
    func fetchProducts() async throws -> [Product] {
        // 1. Validation (if needed)
        
        // 2. API Call using APIClient.shared
        let endpoint = Endpoint(path: "/api/products", method: .get)
        let response: [ProductDTO] = try await APIClient.shared.request(endpoint)
        
        // 3. DTO → Model Mapping (inline)
        let products = response.compactMap { dto -> Product? in
            guard let id = UUID(uuidString: dto.id),
                  let imageURL = URL(string: dto.imageUrl ?? "") else {
                return nil
            }
            return Product(id: id, name: dto.name, price: dto.price, imageURL: imageURL)
        }
        
        // 4. Business Logic (if needed)
        
        return products
    }
}
```

---

### 3. Presentation Layer

Create in `Screens/{{FEATURE_NAME}}/`:

#### {{FEATURE_NAME}}ViewModel.swift
```swift
@MainActor
final class {{FEATURE_NAME}}ViewModel: ObservableObject {
    // Published properties with private(set)
    @Published private(set) var items: [Model] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    // User input properties (public)
    @Published var searchText: String = ""
    
    // Computed properties
    var filteredItems: [Model] {
        // Filter logic
    }
    
    // Dependencies (protocol-based Service)
    private let service: {{FEATURE_NAME}}ServiceProtocol
    
    // Init
    init(service: {{FEATURE_NAME}}ServiceProtocol) {
        self.service = service
    }
    
    // Public methods
    func fetchData() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            items = try await service.fetchData()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
```

#### Views/[Feature]ViewController.swift
```swift
import UIKit
import Combine

final class [Feature]ViewController: UIViewController {
    private let viewModel: [Feature]ViewModel
    private var cancellables = Set<AnyCancellable>()
    
    private let tableView = UITableView()
    private let loadingIndicator = UIActivityIndicatorView(style: .large)
    private let errorLabel = UILabel()
    
    init(viewModel: [Feature]ViewModel = DIContainer.shared.make[Feature]ViewModel()) {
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
        title = "[Feature]"
        
        // Add subviews and constraints
        // Setup tableView, loadingIndicator, errorLabel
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
                self?.updateLoadingState(isLoading)
            }
            .store(in: &cancellables)
        
        viewModel.$errorMessage
            .receive(on: DispatchQueue.main)
            .sink { [weak self] error in
                self?.updateErrorState(error)
            }
            .store(in: &cancellables)
    }
    
    private func updateLoadingState(_ isLoading: Bool) {
        if isLoading {
            loadingIndicator.startAnimating()
            tableView.isHidden = true
        } else {
            loadingIndicator.stopAnimating()
            tableView.isHidden = false
        }
    }
    
    private func updateErrorState(_ error: String?) {
        if let error = error {
            errorLabel.text = error
            errorLabel.isHidden = false
        } else {
            errorLabel.isHidden = true
        }
    }
}
```

---

### 4. Dependency Injection

Create in `Core/DI/`:

#### DIContainer+[Feature].swift
```swift
extension DIContainer {
    func make[Feature]ViewModel() -> [Feature]ViewModel {
        let service = [Feature]Service()
        return [Feature]ViewModel(service: service)
    }
}
        [Entity]Repository(remoteService: make[Entity]RemoteService())
    }
    
    private func make[Entity]RemoteService() -> [Entity]RemoteServiceProtocol {
        [Entity]RemoteService(apiClient: apiClient)
    }
}
```

---

### 5. Tests

Create in `{{PROJECT_NAME}}Tests/[Feature]Tests/`:

#### [Feature]ViewModelTests.swift
- Test loading success
- Test loading failure
- Test error handling
- Test computed properties
- Test user actions

#### [Action]UseCaseTests.swift
- Test validation logic
- Test business rules
- Test repository integration

#### [Entity]RepositoryTests.swift
- Test DTO mapping
- Test service integration
- Test error propagation

#### Mocks/
- Mock[Action]UseCase.swift
- Mock[Entity]Repository.swift
- Mock[Entity]RemoteService.swift

---

## How AI Interprets Your Requirements

### Input: Simple Command
```
/generate-feature Profile
```

**AI will:**
1. Auto-detect project name from `.xcodeproj`
2. Ask you for details: "What API endpoint? What fields to display?"
3. Generate basic structure while waiting for your response

### Input: With Requirements
```
/generate-feature Profile

Requirements:
- API: GET /api/user/profile
- Display: name, email, avatar
- Actions: Edit, Logout
```

**AI will:**
1. Auto-detect project name
2. Read `docs/FEATURE_TEMPLATE.md` for pattern
3. Generate complete feature:
   - **Domain Layer:**
     - `User` entity with id, name, email, avatarURL
     - `FetchProfileUseCase` + protocol
     - `ProfileError` enum (network, notFound, etc.)
   
   - **Data Layer:**
     - `UserDTO` matching API response
     - `UserMapper` for DTO → Entity
     - `ProfileRemoteServiceProtocol` + implementation
     - `ProfileRepositoryProtocol` + implementation
   
   - **Presentation Layer:**
     - `ProfileViewModel` with @Published properties
     - `ProfileView` with name, email, avatar display
     - Edit button leading to edit screen
     - Logout button with confirmation
   
   - **DI:**
     - `DIContainer+Profile.swift` extension
   
   - **Tests:**
     - `ProfileViewModelTests`
     - `FetchProfileUseCaseTests`
     - `ProfileRepositoryTests`
     - Mock objects

### Input: Detailed Specification
```
/generate-feature ShoppingCart

## API Endpoints
- GET /api/v1/cart
- POST /api/v1/cart/items
- PUT /api/v1/cart/items/{id}
- DELETE /api/v1/cart/items/{id}

## Display Requirements
- Cart items: image, name, price, quantity
- Total calculation
- Empty state

## Actions
- Update quantity, Remove, Checkout

## Business Rules
- Min qty: 1, Max: 99
- Auto-remove if qty = 0
```

**AI will:**
1. Auto-detect project name
2. Generate comprehensive feature:
   - **Domain Layer:**
     - `CartItem` entity (productId, name, price, quantity, imageURL)
     - `Cart` entity (items: [CartItem], total: Double)
     - 4 UseCases: `FetchCartUseCase`, `AddItemUseCase`, `UpdateItemUseCase`, `RemoveItemUseCase`
     - `CartError` with business rule violations
   
   - **Data Layer:**
     - `CartDTO`, `CartItemDTO`
     - `CartMapper` with business logic (total calculation)
     - `CartRemoteService` with 4 endpoints
     - `CartRepository` orchestrating all operations
   
   - **Presentation Layer:**
     - `ShoppingCartViewModel` with:
       - `@Published private(set) var items: [CartItem]`
       - `@Published private(set) var total: Double`
       - `func updateQuantity(_ itemId: String, _ quantity: Int)`
       - `func removeItem(_ itemId: String)`
       - Business rules validation
     - `ShoppingCartView` with:
       - List of items with +/- buttons
       - Swipe to delete
       - Empty state view
       - Total price display
       - Checkout button
   
   - **DI + Tests:**
     - Complete DI setup
     - All tests with various scenarios
     - Mock services

## What Gets Generated - Detailed Breakdown

### File Structure Created (Simple MVVM - Only 3 Layers)
```
Screens/[FeatureName]/
├── [Feature]ViewController.swift
├── [Feature]ViewModel.swift
└── Views/ (if complex UI)

Models/
├── [Entity].swift
└── DTOs/
    ├── [Entity]DTO.swift
    └── [Entity]RequestDTO.swift (if needed)

Services/
├── Protocols/
│   └── [Feature]ServiceProtocol.swift
    │   │   └── [Entity]RemoteService.swift
    │   └── Repositories/
    │       ├── [Entity]RepositoryProtocol.swift
    │       └── [Entity]Repository.swift
    └── Presentation/
        ├── Views/
        │   ├── [Feature]View.swift
        │   └── Components/ (if complex UI)
        │       ├── [Component1]View.swift
        │       └── [Component2]View.swift
        └── ViewModels/
            └── [Feature]ViewModel.swift

└── [Feature]Service.swift

Core/
└── DI/
    └── DIContainer+[Feature].swift

{{PROJECT_NAME}}Tests/
└── [Feature]Tests/
    ├── [Feature]ViewModelTests.swift
    ├── [Feature]ServiceTests.swift
    └── Mocks/
        └── Mock[Feature]Service.swift
```

### Code Quality Guarantees

Every generated feature will have:

✅ **Architecture Compliance:**
- Simple 3-layer MVVM (ViewController → ViewModel → Service)
- Clean separation of concerns
- No unnecessary abstraction layers

✅ **Protocol-Based Services:**
- Services have protocols for testing
- Easy to mock for testing
- Loose coupling

✅ **Error Handling:**
- Typed domain errors
- User-friendly error messages
- Proper error propagation

✅ **Modern Swift:**
- async/await (no completion handlers)
- @MainActor on ViewModels
- @Published for reactive updates
- No force unwraps (!)

✅ **UIKit Best Practices:**
- Programmatic UI with Auto Layout
- Combine bindings for reactive updates
- Loading/error states handled
- Proper view lifecycle management

✅ **Testing:**
- 90%+ ViewModel coverage
- 85%+ Service coverage
- All business logic tested
- Mock objects provided
- Test scenarios cover success/failure cases

✅ **Naming Conventions:**
- Consistent naming across layers
- Follows `docs/NAMING_CONVENTIONS.md`
- Clear, descriptive names

---

## Checklist

After generation, verify:

- [ ] Only 3 layers created (ViewController, ViewModel, Service)
- [ ] Protocol defined for Service
- [ ] Error handling with typed domain errors
- [ ] DTO → Model mapping in Service (inline)
- [ ] ViewModel marked with @MainActor
- [ ] Published properties use `private(set)`
- [ ] No force unwraps (!)
- [ ] Combine bindings implemented
- [ ] DI registration complete (ViewModel only)
- [ ] Unit tests generated (ViewModel 90%+, Service 85%+)
- [ ] Code follows naming conventions from `docs/NAMING_CONVENTIONS.md`

---

## References

- **Real-world examples**: `.github/FEATURE_EXAMPLES.md` - 10+ detailed examples you can copy
- **Full Login example**: `docs/FEATURE_TEMPLATE.md`
- **Architecture guide**: `docs/ARCHITECTURE.md`
- **Naming conventions**: `docs/NAMING_CONVENTIONS.md`
- **Testing strategies**: `docs/TESTING.md`
