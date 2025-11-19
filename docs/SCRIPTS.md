# Scripts Documentation

This project includes automation scripts to streamline development workflows.

---

## Available Scripts

| Script | Location | Purpose |
|--------|----------|---------|
| `bootstrap.sh` | `Scripts/bootstrap.sh` | Initial project setup: installs tools (SwiftLint, SwiftFormat) |
| `format.sh` | `Scripts/format.sh` | Format all Swift files using SwiftFormat |
| `lint.sh` | `Scripts/lint.sh` | Run SwiftLint checks |
| `test.sh` | `Scripts/test.sh` | Run all unit tests |
| `generate_feature.sh` | `Scripts/generate_feature.sh` | Generate new feature boilerplate code |

---

## 1. bootstrap.sh

**Purpose**: Set up development environment on a new machine.

**What it does**:
- Installs Homebrew (if not already installed)
- Installs SwiftLint
- Installs SwiftFormat
- Verifies Xcode installation

**Usage**:
```bash
./Scripts/bootstrap.sh
```

**Sample Implementation**:
```bash
#!/usr/bin/env bash
set -e

echo "🚀 Starting bootstrap..."

# Check if Homebrew is installed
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

# Verify Xcode
if ! command -v xcodebuild &> /dev/null; then
    echo "⚠️  Xcode not found. Please install from App Store."
    exit 1
else
    echo "✅ Xcode found: $(xcodebuild -version | head -n 1)"
fi

echo "✅ Bootstrap complete!"
```

---

## 2. format.sh

**Purpose**: Auto-format all Swift files according to `.swiftformat` configuration.

**Usage**:
```bash
./Scripts/format.sh
```

**Sample Implementation**:
```bash
#!/usr/bin/env bash
set -e

echo "🎨 Formatting Swift files..."

if ! command -v swiftformat &> /dev/null; then
    echo "❌ SwiftFormat not installed. Run ./Scripts/bootstrap.sh first."
    exit 1
fi

swiftformat . \
    --exclude Pods,DerivedData,Build \
    --indent 4 \
    --maxwidth 120

echo "✅ Formatting complete!"
```

---

## 3. lint.sh

**Purpose**: Run SwiftLint checks and report style violations.

**Usage**:
```bash
./Scripts/lint.sh              # Check only
./Scripts/lint.sh --fix        # Auto-fix issues
./Scripts/lint.sh --strict     # Treat warnings as errors
```

**Sample Implementation**:
```bash
#!/usr/bin/env bash

echo "🔍 Running SwiftLint..."

if ! command -v swiftlint &> /dev/null; then
    echo "❌ SwiftLint not installed. Run ./Scripts/bootstrap.sh first."
    exit 1
fi

# Parse arguments
FIX_MODE=false
STRICT_MODE=false

while [[ $# -gt 0 ]]; do
    case $1 in
        --fix)
            FIX_MODE=true
            shift
            ;;
        --strict)
            STRICT_MODE=true
            shift
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

# Run SwiftLint
if [ "$FIX_MODE" = true ]; then
    swiftlint --fix
    echo "✅ Auto-fixed issues"
fi

if [ "$STRICT_MODE" = true ]; then
    swiftlint --strict
else
    swiftlint
fi

echo "✅ Linting complete!"
```

---

## 4. test.sh

**Purpose**: Run all unit tests and generate coverage report.

**Usage**:
```bash
./Scripts/test.sh                           # Run all tests
./Scripts/test.sh --coverage                # Generate coverage report
./Scripts/test.sh --device "iPhone 15"      # Specify device
```

**Sample Implementation**:
```bash
#!/usr/bin/env bash
set -e

SCHEME="Swift_MVVM_Boilerplate"
DEVICE="iPhone 15"
COVERAGE=false

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --coverage)
            COVERAGE=true
            shift
            ;;
        --device)
            DEVICE="$2"
            shift 2
            ;;
        *)
            echo "Unknown option: $1"
            exit 1
            ;;
    esac
done

echo "🧪 Running tests on $DEVICE..."

if [ "$COVERAGE" = true ]; then
    xcodebuild test \
        -scheme "$SCHEME" \
        -destination "platform=iOS Simulator,name=$DEVICE" \
        -enableCodeCoverage YES \
        | xcpretty
    
    echo "📊 Generating coverage report..."
    # Add coverage report generation here
else
    xcodebuild test \
        -scheme "$SCHEME" \
        -destination "platform=iOS Simulator,name=$DEVICE" \
        | xcpretty
fi

echo "✅ Tests complete!"
```

---

## 5. generate_feature.sh

**Purpose**: Generate boilerplate code for a new feature (Simple MVVM structure).

**Usage**:
```bash
./Scripts/generate_feature.sh UserProfile
# Creates Screens/UserProfile/ with View, ViewModel, and registers Service
```

**Sample Implementation**:
```bash
#!/usr/bin/env bash
set -e

if [ $# -eq 0 ]; then
    echo "Usage: ./Scripts/generate_feature.sh <FeatureName>"
    echo "Example: ./Scripts/generate_feature.sh UserProfile"
    exit 1
fi

FEATURE_NAME="$1"
PROJECT_NAME="Swift_MVVM_Boilerplate"
SCREENS_PATH="$PROJECT_NAME/Screens/$FEATURE_NAME"
SERVICES_PATH="$PROJECT_NAME/Services"
MODELS_PATH="$PROJECT_NAME/Models"

echo "🏗️  Generating feature: $FEATURE_NAME..."

# Create folder structure (Simple MVVM - only 3 folders)
mkdir -p "$SCREENS_PATH/Components"
mkdir -p "$SERVICES_PATH/Protocols"
mkdir -p "$MODELS_PATH/DTOs"

# 1. Generate Model
cat > "$MODELS_PATH/${FEATURE_NAME}.swift" << EOF
//
//  ${FEATURE_NAME}.swift
//  Swift_MVVM_Boilerplate
//
//  Created by generate_feature.sh
//

import Foundation

struct ${FEATURE_NAME}: Identifiable, Equatable {
    let id: UUID
    let name: String
    let createdAt: Date
}
EOF

# 2. Generate DTO
cat > "$MODELS_PATH/DTOs/${FEATURE_NAME}DTO.swift" << EOF
//
//  ${FEATURE_NAME}DTO.swift
//  Swift_MVVM_Boilerplate
//
//  Created by generate_feature.sh
//

import Foundation

struct ${FEATURE_NAME}DTO: Codable {
    let id: String
    let name: String
    let createdAt: String
    
    enum CodingKeys: String, CodingKey {
        case id
        case name
        case createdAt = "created_at"
    }
}

struct ${FEATURE_NAME}ListResponseDTO: Codable {
    let data: [${FEATURE_NAME}DTO]
}
EOF

# 3. Generate Service Protocol
cat > "$SERVICES_PATH/Protocols/${FEATURE_NAME}ServiceProtocol.swift" << EOF
//
//  ${FEATURE_NAME}ServiceProtocol.swift
//  Swift_MVVM_Boilerplate
//
//  Created by generate_feature.sh
//

import Foundation

protocol ${FEATURE_NAME}ServiceProtocol {
    func fetch${FEATURE_NAME}List() async throws -> [${FEATURE_NAME}]
}
EOF

# 4. Generate Service Implementation
cat > "$SERVICES_PATH/${FEATURE_NAME}Service.swift" << EOF
//
//  ${FEATURE_NAME}Service.swift
//  Swift_MVVM_Boilerplate
//
//  Created by generate_feature.sh
//

import Foundation

final class ${FEATURE_NAME}Service: ${FEATURE_NAME}ServiceProtocol {
    func fetch${FEATURE_NAME}List() async throws -> [${FEATURE_NAME}] {
        // 1. API Call
        let endpoint = Endpoint(
            path: "api/${FEATURE_NAME,,}",
            method: .get
        )
        let response: ${FEATURE_NAME}ListResponseDTO = try await APIClient.shared.request(endpoint)
        
        // 2. DTO → Model Mapping
        let items = response.data.compactMap { dto -> ${FEATURE_NAME}? in
            guard let id = UUID(uuidString: dto.id),
                  let date = ISO8601DateFormatter().date(from: dto.createdAt) else {
                return nil
            }
            
            return ${FEATURE_NAME}(
                id: id,
                name: dto.name,
                createdAt: date
            )
        }
        
        return items
    }
}
EOF

# 5. Generate ViewModel
cat > "$SCREENS_PATH/${FEATURE_NAME}ViewModel.swift" << EOF
//
//  ${FEATURE_NAME}ViewModel.swift
//  Swift_MVVM_Boilerplate
//
//  Created by generate_feature.sh
//

import Foundation

@MainActor
final class ${FEATURE_NAME}ViewModel: ObservableObject {
    @Published private(set) var items: [${FEATURE_NAME}] = []
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    private let service: ${FEATURE_NAME}ServiceProtocol
    
    init(service: ${FEATURE_NAME}ServiceProtocol) {
        self.service = service
    }
    
    func fetchItems() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        
        do {
            items = try await service.fetch${FEATURE_NAME}List()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
EOF

# 6. Generate View
cat > "$SCREENS_PATH/${FEATURE_NAME}View.swift" << EOF
//
//  ${FEATURE_NAME}View.swift
//  Swift_MVVM_Boilerplate
//
//  Created by generate_feature.sh
//

import SwiftUI

struct ${FEATURE_NAME}View: View {
    @StateObject private var viewModel = DIContainer.shared.make${FEATURE_NAME}ViewModel()
    
    var body: some View {
        List {
            ForEach(viewModel.items) { item in
                Text(item.name)
            }
        }
        .navigationTitle("${FEATURE_NAME}")
        .task {
            await viewModel.fetchItems()
        }
        .overlay {
            if viewModel.isLoading {
                ProgressView()
            }
        }
        .alert("Error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("OK") {
                viewModel.errorMessage = nil
            }
        } message: {
            if let error = viewModel.errorMessage {
                Text(error)
            }
        }
    }
}

#Preview {
    NavigationStack {
        ${FEATURE_NAME}View()
    }
}
EOF

echo "✅ Feature generated successfully!"
echo ""
echo "📁 Files created:"
echo "  - Models/${FEATURE_NAME}.swift"
echo "  - Models/DTOs/${FEATURE_NAME}DTO.swift"
echo "  - Services/Protocols/${FEATURE_NAME}ServiceProtocol.swift"
echo "  - Services/${FEATURE_NAME}Service.swift"
echo "  - Screens/${FEATURE_NAME}/${FEATURE_NAME}View.swift"
echo "  - Screens/${FEATURE_NAME}/${FEATURE_NAME}ViewModel.swift"
echo ""
echo "📝 Next steps:"
echo "1. Register ViewModel in DIContainer:"
echo "   func make${FEATURE_NAME}ViewModel() -> ${FEATURE_NAME}ViewModel {"
echo "       ${FEATURE_NAME}ViewModel(service: ${FEATURE_NAME}Service())"
echo "   }"
echo "2. Update API endpoint path in ${FEATURE_NAME}Service"
echo "3. Customize Model properties as needed"
echo "4. Add to navigation"
echo "5. Write tests for ViewModel and Service"
```

---

## 6. CI/CD Integration

### GitHub Actions Example

Create `.github/workflows/ci.yml`:

```yaml
name: CI

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main, develop ]

jobs:
  test:
    runs-on: macos-13
    steps:
    - uses: actions/checkout@v3
    
    - name: Install dependencies
      run: ./Scripts/bootstrap.sh
    
    - name: Lint
      run: ./Scripts/lint.sh
    
    - name: Format check
      run: |
        swiftformat --lint .
    
    - name: Run tests
      run: ./Scripts/test.sh --coverage
```

---

## Making Scripts Executable

```bash
chmod +x Scripts/*.sh
```

---

## Best Practices

1. **Always use `set -e`** at the top of scripts to exit on errors
2. **Add help messages** for scripts with arguments
3. **Use colored output** for better visibility (echo "✅", "❌", "⚠️")
4. **Validate prerequisites** before running commands
5. **Make scripts idempotent** - safe to run multiple times

---

## Adding New Scripts

When creating a new script:

1. Place it in `Scripts/` directory
2. Make it executable: `chmod +x Scripts/your-script.sh`
3. Add usage documentation to this file
4. Include error handling and user feedback
5. Test on a clean environment

---

## Troubleshooting

### Permission Denied
```bash
chmod +x Scripts/bootstrap.sh
```

### Script Not Found
Ensure you're running from project root:
```bash
cd /path/to/Swift_MVVM_Boilerplate
./Scripts/bootstrap.sh
```

### Homebrew Issues
```bash
# Reinstall Homebrew
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

---

**Need to add a new script?** Follow the template structure above and document it here.
