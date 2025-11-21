# Setup New Project Command

## Auto-Detection

**IMPORTANT**: Before generating any code, detect the project name:

1. **Look for `.xcodeproj` file** in current directory:
   ```
   MyApp.xcodeproj → Project name: "MyApp"
   ```

2. **Use parent folder name** as fallback:
   ```
   /path/to/AwesomeApp/ → Project name: "AwesomeApp"
   ```

3. **Ask user** if uncertain:
   ```
   "I couldn't detect the project name. What should I use?"
   ```

**Replace all `{{PROJECT_NAME}}` placeholders** in generated code with the detected/provided name.

---

## What Will Be Created

### Core Infrastructure

1. **Project Structure** (Simple MVVM)
   ```
   {{PROJECT_NAME}}/
   ├── Core/
   │   ├── DI/
   │   ├── Network/
   │   ├── Security/
   │   └── Extensions/
   ├── Screens/
   ├── Models/
   │   └── DTOs/
   ├── Services/
   │   └── Protocols/
   ├── Navigation/
   ├── Theme/
   ├── Configurations/
   └── Resources/
   ```

2. **Core Components**
   - APIClient.shared (singleton networking layer)
   - DIContainer (creates ViewModels only)
   - TokenStore.shared (singleton for secure storage)
   - Configuration management
   - Theme/Design tokens
   - Base extensions

3. **Supporting Files**
   - .swiftlint.yml
   - .swiftformat
   - Scripts/bootstrap.sh
   - README.md

---

## Prerequisites

- Xcode 15.0+
- iOS 16.0+ deployment target
- This documentation copied to your project

---

### Step 2: Generate Core Infrastructure

#### File: `Core/Network/APIClient.swift`

```swift
// Singleton pattern - no protocol needed
final class APIClient {
    static let shared = APIClient()
    private init() {}
    
    private let baseURL: URL
    private let session: URLSession
    
    func request<T: Decodable>(_ endpoint: Endpoint) async throws -> T {
        // Full implementation from docs/NETWORKING.md
    }
}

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

Generate the full implementation from `docs/NETWORKING.md` (APIClient as singleton).

---

#### File: `Core/Network/NetworkError.swift`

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
        // Implementation from docs/NETWORKING.md
    }
}
```

---

#### File: `Core/DI/DIContainer.swift`

```swift
final class DIContainer {
    static let shared = DIContainer()
    private init() {}
    
    // MARK: - ViewModel Factories
    // Feature-specific ViewModel factories will be added via extensions
    // Example:
    // func makeLoginViewModel() -> LoginViewModel {
    //     LoginViewModel(service: AuthService())
    // }
}
```

**Note**: Only ViewModels are registered in DIContainer. Services use singletons (APIClient.shared, TokenStore.shared).

---

#### File: `Configurations/Configuration.swift`

```swift
enum Configuration {
    enum Environment: String {
        case development = "DEV"
        case staging = "STG"
        case production = "PROD"
    }
    
    static var current: Environment {
        #if DEV
        return .development
        #elseif STG
        return .staging
        #else
        return .production
        #endif
    }
    
    static var apiBaseURL: String {
        switch current {
        case .development:
            return "https://api-dev.example.com"
        case .staging:
            return "https://api-staging.example.com"
        case .production:
            return "https://api.example.com"
        }
    }
}
```

---

#### File: `Theme/DesignTokens.swift`

```swift
import UIKit

enum DesignTokens {
    // Colors
    enum Colors {
        static let primary = UIColor.systemBlue
        static let secondary = UIColor.systemGray
        static let background = UIColor.systemBackground
        static let error = UIColor.systemRed
        static let success = UIColor.systemGreen
    }
    
    // Spacing
    enum Spacing {
        static let xs: CGFloat = 4
        static let sm: CGFloat = 8
        static let md: CGFloat = 16
        static let lg: CGFloat = 24
        static let xl: CGFloat = 32
    }
    
    // Typography
    enum Typography {
        static let title = UIFont.preferredFont(forTextStyle: .largeTitle)
        static let headline = UIFont.preferredFont(forTextStyle: .headline)
        static let body = UIFont.preferredFont(forTextStyle: .body)
        static let caption = UIFont.preferredFont(forTextStyle: .caption1)
    }
    
    // Corner Radius
    enum CornerRadius {
        static let small: CGFloat = 4
        static let medium: CGFloat = 8
        static let large: CGFloat = 12
    }
}
```

---

#### File: `Extensions/UIView+Extension.swift`

```swift
import UIKit

extension UIView {
    func addSubviews(_ views: UIView...) {
        views.forEach { addSubview($0) }
    }
    
    func roundCorners(corners: UIRectCorner, radius: CGFloat) {
        let path = UIBezierPath(
            roundedRect: bounds,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}
```

---

### Step 3: Configuration Files

#### File: `.swiftlint.yml`

```yaml
disabled_rules:
  - trailing_whitespace

opt_in_rules:
  - empty_count
  - empty_string

line_length: 120
function_body_length: 60
type_body_length: 300

excluded:
  - Pods
  - DerivedData
  - Build
  - Tests
  - .build
```

---

#### File: `.swiftformat`

```
--indent 4
--maxwidth 120
--wraparguments before-first
--wrapcollections before-first
--exclude Pods,DerivedData
```

---

#### File: `Scripts/bootstrap.sh`

```bash
#!/usr/bin/env bash
set -e

echo "🚀 Starting bootstrap..."

# Install Homebrew if needed
if ! command -v brew &> /dev/null; then
    echo "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Install SwiftLint
if ! command -v swiftlint &> /dev/null; then
    echo "Installing SwiftLint..."
    brew install swiftlint
else
    echo "✅ SwiftLint already installed"
fi

# Install SwiftFormat
if ! command -v swiftformat &> /dev/null; then
    echo "Installing SwiftFormat..."
    brew install swiftformat
else
    echo "✅ SwiftFormat already installed"
fi

echo "✅ Bootstrap complete!"
```

Make it executable:
```bash
chmod +x Scripts/bootstrap.sh
```

---

### Step 4: Root App File

#### File: `[YourApp]App.swift`

```swift
import SwiftUI

@main
struct YourApp: App {
    var body: some Scene {
        WindowGroup {
            RootCoordinatorView()
        }
    }
}
```

---

#### File: `Navigation/RootCoordinatorView.swift`

```swift
import SwiftUI

struct RootCoordinatorView: View {
    @State private var isAuthenticated = false
    
    var body: some View {
        Group {
            if isAuthenticated {
                Text("Home Screen")
            } else {
                Text("Login Screen - Generate with Login prompt")
            }
        }
    }
}
```

---

### Step 5: Folder Structure (Simple MVVM)

Create these empty directories:

```bash
mkdir -p Core/{DI,Network,Security,Extensions}
mkdir -p Screens
mkdir -p Models/DTOs
mkdir -p Services/Protocols
mkdir -p Navigation
mkdir -p Theme
mkdir -p Configurations
mkdir -p Resources
mkdir -p Scripts
mkdir -p Tests
```

---

## After Setup

1. **Run bootstrap script**:
   ```bash
   ./Scripts/bootstrap.sh
   ```

2. **Build the project**:
   - Open in Xcode
   - Select scheme
   - Press `Cmd + B`

3. **Verify structure**:
   - Check all folders created
   - APIClient compiles
   - DIContainer accessible
   - Configuration values correct

4. **Next steps**:
   - Generate Login screen: Use `generate-login.prompt.md` prompt
   - Generate new features: Use `generate-feature.prompt.md` prompt
   - Configure API base URL in `Configurations/Configuration.swift`

---

## Generated Files Checklist

- [ ] Core/Network/APIClient.swift (singleton)
- [ ] Core/Network/NetworkError.swift
- [ ] Core/DI/DIContainer.swift (creates ViewModels only)
- [ ] Core/Security/TokenStore.swift (singleton)
- [ ] Configurations/Configuration.swift
- [ ] Theme/DesignTokens.swift
- [ ] Extensions/View+Extension.swift
- [ ] Navigation/RootCoordinatorView.swift
- [ ] .swiftlint.yml
- [ ] .swiftformat
- [ ] Scripts/bootstrap.sh
- [ ] Folder structure created (Screens/, Models/, Services/)

---

## References

- Complete networking implementation: `docs/NETWORKING.md`
- DI pattern (Simple MVVM): `docs/DEPENDENCY_INJECTION.md`
- Architecture overview: `docs/ARCHITECTURE.md`
- Onboarding guide: `docs/ONBOARDING.md`

---

## Troubleshooting

### Build Errors
- Ensure all files are added to target
- Check import statements
- Verify folder references in Xcode

### Configuration Issues
- Check scheme settings
- Verify build configurations (DEV, STG, PROD)
- Add custom flags if needed

---

**Ready to build your first feature?** Use the `generate-login.prompt.md` prompt next! 🚀
