<p align="center">
  <img src="https://img.shields.io/badge/Swift-5.9+-orange.svg?style=for-the-badge" alt="Swift 5.9+">
  <img src="https://img.shields.io/badge/iOS-15.0+-blue.svg?style=for-the-badge" alt="iOS 15.0+">
  <img src="https://img.shields.io/badge/macOS-13.0+-blue.svg?style=for-the-badge" alt="macOS 13.0+">
  <img src="https://img.shields.io/badge/License-MIT-green.svg?style=for-the-badge" alt="License MIT">
</p>

# LiquidGlassKit 🪟

**LiquidGlassKit** is a lightweight, zero-dependency SwiftUI package that brings Apple's highly anticipated iOS 26 `.glassEffect` rendering topologies to all platforms, today. It guarantees an identical API surface matching Apple's specific iOS 26 core definitions while automatically supplying fully configurable, hardware-accelerated fallback rendering for devices running iOS 25 and earlier.

---

## ✨ Features

- **100% Native API Parity**: Drop-in `.liquidGlassEffect()` modifier that perfectly mirrors Apple's native iOS 26 definitions (`Glass`, `DefaultGlassEffectShape`, `GlassBackgroundEffect`).
- **Backwards Compatibility**: Flawless `.ultraThinMaterial` fallback bindings for iOS 15–25, securing legacy support with zero code changes.
- **Customizable Overrides**: Granular control over fallback `ShapeStyle`s when older operating systems require bespoke material configurations.
- **Zero Dependencies**: Pure Swift & SwiftUI.

## 📦 Installation

### Swift Package Manager

Add the following dependency to your `Package.swift` file:

```swift
dependencies: [
    .package(url: "https://github.com/mohamedsalahnassar/LiquidGlassKit.git", from: "1.0.0")
]
```

Or add it directly via Xcode:
**File > Add Packages...** and enter the repository URL.

---

## 🚀 Quick Start

### Basic Glass Effect
Apply the default iOS 26 topology instantly:
```swift
import SwiftUI
import LiquidGlassKit

struct HeroCard: View {
    var body: some View {
        Text("Glass Morphism")
            .padding()
            // On iOS 26+: uses the native `.glassEffect(.regular)`
            // On iOS < 26: falls back to `.ultraThinMaterial` securely
            .liquidGlassEffect() 
    }
}
```

### Advanced Fallback Control
Override the backwards compatibility layer with explicit fallback styles for older systems:
```swift
struct CustomGlassCard: View {
    var body: some View {
        VStack {
            Text("Premium Blur")
        }
        .padding(30)
        // Explicitly map thick material for iOS 15 users
        .liquidGlassEffect(
            .thick, 
            in: RoundedRectangle(cornerRadius: 24, style: .continuous), 
            fallback: .thickMaterial
        )
    }
}
```

### Interactive Topology Support
LiquidGlassKit automatically supports the advanced modifiers introduced for Liquid Glass forms, such as interactivity constraints and color tinting:

```swift
Button("Continue") { }
    .padding()
    .liquidGlassEffect(.thick.tint(.blue).interactive())
```

---

## 🏛️ Architecture

LiquidGlassKit wraps native conditional checks (`#available(iOS 26.0, *)`) inside generic extensions to bypass the Swift compiler's strict unavailability checks across entire View structs. It translates synthetic `LiquidGlass` configurations directly into CoreAnimation `UIBlurEffect` descriptors using internal `unsafeBitCast` protocol mapping when the OS runtime detects modern linking.

## 📄 License
LiquidGlassKit is released under the MIT license. See [LICENSE](LICENSE) for details.
