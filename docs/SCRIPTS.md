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

**Purpose**: Generate boilerplate code for a new feature.

**Usage**:
```bash
./Scripts/generate_feature.sh Profile
# Creates Modules/Profile/ with all layers
```

**Sample Implementation**:
```bash
#!/usr/bin/env bash
set -e

if [ $# -eq 0 ]; then
    echo "Usage: ./Scripts/generate_feature.sh <FeatureName>"
    echo "Example: ./Scripts/generate_feature.sh Profile"
    exit 1
fi

FEATURE_NAME="$1"
BASE_PATH="Swift_MVVM_Boilerplate/Modules/$FEATURE_NAME"

echo "🏗️  Generating feature: $FEATURE_NAME..."

# Create folder structure
mkdir -p "$BASE_PATH"/{Presentation/{Views,ViewModels},Domain/{UseCases,Entities},Data/{Repositories,Services,DTOs,Mappers}}

# Generate Entity
cat > "$BASE_PATH/Domain/Entities/${FEATURE_NAME}Entity.swift" << EOF
// $FEATURE_NAME/Domain/Entities/${FEATURE_NAME}Entity.swift
struct ${FEATURE_NAME}Entity: Identifiable {
    let id: String
    // Add your properties here
}
EOF

# Generate UseCase Protocol
cat > "$BASE_PATH/Domain/UseCases/${FEATURE_NAME}UseCaseProtocol.swift" << EOF
// $FEATURE_NAME/Domain/UseCases/${FEATURE_NAME}UseCaseProtocol.swift
protocol ${FEATURE_NAME}UseCaseProtocol {
    func execute() async throws -> ${FEATURE_NAME}Entity
}
EOF

# Generate UseCase
cat > "$BASE_PATH/Domain/UseCases/${FEATURE_NAME}UseCase.swift" << EOF
// $FEATURE_NAME/Domain/UseCases/${FEATURE_NAME}UseCase.swift
final class ${FEATURE_NAME}UseCase: ${FEATURE_NAME}UseCaseProtocol {
    private let repository: ${FEATURE_NAME}RepositoryProtocol
    
    init(repository: ${FEATURE_NAME}RepositoryProtocol) {
        self.repository = repository
    }
    
    func execute() async throws -> ${FEATURE_NAME}Entity {
        try await repository.fetch()
    }
}
EOF

# Generate ViewModel
cat > "$BASE_PATH/Presentation/ViewModels/${FEATURE_NAME}ViewModel.swift" << EOF
// $FEATURE_NAME/Presentation/ViewModels/${FEATURE_NAME}ViewModel.swift
import Foundation

@MainActor
final class ${FEATURE_NAME}ViewModel: ObservableObject {
    @Published private(set) var isLoading = false
    @Published private(set) var errorMessage: String?
    
    private let useCase: ${FEATURE_NAME}UseCaseProtocol
    
    init(useCase: ${FEATURE_NAME}UseCaseProtocol) {
        self.useCase = useCase
    }
    
    func load() async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            _ = try await useCase.execute()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
EOF

# Generate View
cat > "$BASE_PATH/Presentation/Views/${FEATURE_NAME}View.swift" << EOF
// $FEATURE_NAME/Presentation/Views/${FEATURE_NAME}View.swift
import SwiftUI

struct ${FEATURE_NAME}View: View {
    @StateObject private var viewModel = DIContainer.shared.make${FEATURE_NAME}ViewModel()
    
    var body: some View {
        Text("$FEATURE_NAME Screen")
            .task { await viewModel.load() }
    }
}

#Preview {
    ${FEATURE_NAME}View()
}
EOF

echo "✅ Feature generated at: $BASE_PATH"
echo ""
echo "Next steps:"
echo "1. Implement repository in Data/Repositories"
echo "2. Register in DIContainer"
echo "3. Add to navigation"
echo "4. Write tests"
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
