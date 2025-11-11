#!/usr/bin/env bash
set -e

echo "🚀 Starting bootstrap for Swift_MVVM_Boilerplate..."
echo ""

# Check if running on macOS
if [[ "$OSTYPE" != "darwin"* ]]; then
    echo "❌ This script requires macOS"
    exit 1
fi

# Install Homebrew if needed
if ! command -v brew &> /dev/null; then
    echo "📦 Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    echo "✅ Homebrew installed"
else
    echo "✅ Homebrew already installed"
fi

echo ""

# Install SwiftLint
if ! command -v swiftlint &> /dev/null; then
    echo "📦 Installing SwiftLint..."
    brew install swiftlint
    echo "✅ SwiftLint installed"
else
    echo "✅ SwiftLint already installed ($(swiftlint version))"
fi

echo ""

# Install SwiftFormat
if ! command -v swiftformat &> /dev/null; then
    echo "📦 Installing SwiftFormat..."
    brew install swiftformat
    echo "✅ SwiftFormat installed"
else
    echo "✅ SwiftFormat already installed ($(swiftformat --version))"
fi

echo ""
echo "🎉 Bootstrap complete!"
echo ""
echo "Next steps:"
echo "1. Open Swift_MVVM_Boilerplate.xcodeproj in Xcode"
echo "2. Build the project (Cmd + B)"
echo "3. Run tests (Cmd + U)"
echo ""
echo "To generate features, open project in VS Code and use:"
echo "  /generate-login"
echo "  /generate-feature Profile"
echo ""
