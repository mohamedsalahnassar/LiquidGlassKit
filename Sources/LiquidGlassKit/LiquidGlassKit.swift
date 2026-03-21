import SwiftUI

// MARK: - Core Types

/// The configuration supporting the styling of Liquid Glass surfaces.
public struct LiquidGlass: Equatable, Sendable {
    var baseForm: Int
    var customTint: Color?
    var isInteractive: Bool
    
    private init(baseForm: Int = 0, customTint: Color? = nil, isInteractive: Bool = true) {
        self.baseForm = baseForm
        self.customTint = customTint
        self.isInteractive = isInteractive
    }
    
    public static var regular: LiquidGlass { .init(baseForm: 0) }
    public static var clear: LiquidGlass { .init(baseForm: 1) }
    public static var identity: LiquidGlass { .init(baseForm: 2) }
    
    public func tint(_ color: Color?) -> LiquidGlass {
        var copy = self
        copy.customTint = color
        return copy
    }
    
    public func interactive(_ isEnabled: Bool = true) -> LiquidGlass {
        var copy = self
        copy.isInteractive = isEnabled
        return copy
    }
}

/// The default shape for the glass effect.
public struct LiquidDefaultGlassEffectShape: Shape {
    public init() {}
    public func path(in rect: CGRect) -> Path {
        Capsule().path(in: rect)
    }
}

/// The transition behavior when glass elements morph or change.
public struct LiquidGlassEffectTransition: Sendable {
    var baseForm: Int
    private init(baseForm: Int) { self.baseForm = baseForm }
    
    public static var matchedGeometry: LiquidGlassEffectTransition { .init(baseForm: 0) }
    public static var materialize: LiquidGlassEffectTransition { .init(baseForm: 1) }
    public static var identity: LiquidGlassEffectTransition { .init(baseForm: 2) }
}

/// The display mode configuration for background glass effects.
public enum LiquidGlassBackgroundDisplayMode: Equatable, Hashable, Sendable {
    case always
    case implicit
    case never
}

/// A protocol defining effects that SwiftUI uses to fill a glass background shape.
public protocol LiquidGlassBackgroundEffect: Sendable {}
extension LiquidGlass: LiquidGlassBackgroundEffect {}

// MARK: - Native Mappers

public extension LiquidGlass {
    @available(iOS 26.0, macOS 26.0, tvOS 26.0, watchOS 26.0, *)
    func toNative() -> SwiftUI.Glass {
        var native: SwiftUI.Glass
        switch self.baseForm {
        case 1: native = .clear
        case 2: native = .identity
        default: native = .regular
        }
        
        native = native.tint(self.customTint)
        
        if !self.isInteractive {
            native = native.interactive(false)
        }
        
        return native
    }
}

public extension LiquidGlassEffectTransition {
    @available(iOS 26.0, macOS 26.0, tvOS 26.0, watchOS 26.0, *)
    func toNative() -> SwiftUI.GlassEffectTransition {
        switch self.baseForm {
        case 1: return .materialize
        case 2: return .identity
        default: return .matchedGeometry
        }
    }
}

public extension LiquidGlassBackgroundDisplayMode {
    #if os(visionOS)
    @available(visionOS 2.4, macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *)
    func toNative() -> SwiftUI.GlassBackgroundDisplayMode {
        switch self {
        case .always: return .always
        case .implicit: return .implicit
        case .never: return .never
        }
    }
    #endif
}

// MARK: - View Modifiers

public extension View {
    
    /// Applies the Liquid Glass effect to a view with a controllable fallback shape style.
    @ViewBuilder
    nonisolated func liquidGlassEffect<F: ShapeStyle>(_ glass: LiquidGlass = .regular, in shape: some Shape = LiquidDefaultGlassEffectShape(), fallback: F) -> some View {
        if #available(iOS 26.0, macOS 26.0, tvOS 26.0, watchOS 26.0, *) {
            // Using the native API directly for iOS 26 with explicit mapper invocation
            self.glassEffect(glass.toNative(), in: shape)
        } else {
            self.background(shape.fill(fallback))
        }
    }

    /// Applies the Liquid Glass effect to a view using a default ultraThinMaterial fallback.
    @ViewBuilder
    nonisolated func liquidGlassEffect(_ glass: LiquidGlass = .regular, in shape: some Shape = LiquidDefaultGlassEffectShape()) -> some View {
        self.liquidGlassEffect(glass, in: shape, fallback: Material.ultraThinMaterial)
    }

    /// Associates an identity value to Liquid Glass effects defined within this view.
    @ViewBuilder
    nonisolated func liquidGlassEffectID(_ id: (some Hashable & Sendable)?, in namespace: Namespace.ID) -> some View {
        if #available(iOS 26.0, macOS 26.0, tvOS 26.0, watchOS 26.0, *) {
            self.glassEffectID(id, in: namespace)
        } else {
            if let id = id {
                self.matchedGeometryEffect(id: id, in: namespace, properties: .frame, isSource: true)
            } else {
                self
            }
        }
    }
    
    /// Associates a glass effect transition with any glass effects defined within this view.
    @ViewBuilder
    @MainActor @preconcurrency func liquidGlassEffectTransition(_ transition: LiquidGlassEffectTransition) -> some View {
        if #available(iOS 26.0, macOS 26.0, tvOS 26.0, watchOS 26.0, *) {
            self.glassEffectTransition(transition.toNative())
        } else {
            self
        }
    }

    /// Associates any Liquid Glass effects defined within this view to a union with the provided identifier.
    @ViewBuilder
    @MainActor @preconcurrency func liquidGlassEffectUnion(id: (some Hashable & Sendable)?, namespace: Namespace.ID) -> some View {
        if #available(iOS 26.0, macOS 26.0, tvOS 26.0, watchOS 26.0, *) {
            self.glassEffectUnion(id: id, namespace: namespace)
        } else {
            if let id = id {
                self.matchedGeometryEffect(id: id, in: namespace, properties: .frame, isSource: true)
            } else {
                self
            }
        }
    }
    
    /// Fills the view’s background with a custom glass background effect, a shape, and a controllable fallback shape style.
    @ViewBuilder
    nonisolated func liquidGlassBackgroundEffect<T, S, F>(_ effect: S, in shape: T, displayMode: LiquidGlassBackgroundDisplayMode = .always, fallback: F) -> some View where T : InsettableShape, S : LiquidGlassBackgroundEffect, F: ShapeStyle {
        #if os(visionOS)
        if #available(visionOS 2.4, macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *) {
            // Apple explicitly scopes glassBackgroundEffect natively to vision OS architectures only
            // Given the generic protocol S and missing exact cast without unsafeBitCast, it routes manually
            if let mappedEffect = effect as? LiquidGlass {
                self.glassBackgroundEffect(mappedEffect.toNative(), in: shape, displayMode: displayMode.toNative())
            } else {
                if displayMode == .never { self } else { self.background(shape.fill(fallback)) }
            }
        } else {
            if displayMode == .never { self } else { self.background(shape.fill(fallback)) }
        }
        #else
        if displayMode == .never { self } else { self.background(shape.fill(fallback)) }
        #endif
    }

    /// Fills the view’s background with a custom glass background effect and a shape that you specify, using a default ultraThinMaterial fallback.
    @ViewBuilder
    nonisolated func liquidGlassBackgroundEffect<T, S>(_ effect: S, in shape: T, displayMode: LiquidGlassBackgroundDisplayMode = .always) -> some View where T : InsettableShape, S : LiquidGlassBackgroundEffect {
        self.liquidGlassBackgroundEffect(effect, in: shape, displayMode: displayMode, fallback: Material.ultraThinMaterial)
    }
    
    /// Fills the view’s background with a custom glass background effect and a controllable fallback shape style.
    @ViewBuilder
    nonisolated func liquidGlassBackgroundEffect<S, F>(_ effect: S, displayMode: LiquidGlassBackgroundDisplayMode = .always, fallback: F) -> some View where S : LiquidGlassBackgroundEffect, F: ShapeStyle {
        #if os(visionOS)
        if #available(visionOS 2.4, macOS 26.0, iOS 26.0, tvOS 26.0, watchOS 26.0, *) {
            if let mappedEffect = effect as? LiquidGlass {
                self.glassBackgroundEffect(mappedEffect.toNative(), displayMode: displayMode.toNative())
            } else {
                self.liquidGlassBackgroundEffect(effect, in: Capsule(), displayMode: displayMode, fallback: fallback)
            }
        } else {
            self.liquidGlassBackgroundEffect(effect, in: Capsule(), displayMode: displayMode, fallback: fallback)
        }
        #else
        self.liquidGlassBackgroundEffect(effect, in: Capsule(), displayMode: displayMode, fallback: fallback)
        #endif
    }

    /// Fills the view’s background with a custom glass background effect using a default ultraThinMaterial fallback.
    @ViewBuilder
    nonisolated func liquidGlassBackgroundEffect<S>(_ effect: S, displayMode: LiquidGlassBackgroundDisplayMode = .always) -> some View where S : LiquidGlassBackgroundEffect {
        self.liquidGlassBackgroundEffect(effect, displayMode: displayMode, fallback: Material.ultraThinMaterial)
    }
}
