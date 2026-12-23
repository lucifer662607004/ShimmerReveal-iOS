//
//  ShimmerRevealEnvironment.swift
//  ShimmerReveal
//

import SwiftUI

// MARK: - Style source

/// Where a placeholder gets its style: one fixed style, or a pair chosen by
/// the color scheme.
enum ShimmerRevealStyleSource: Hashable, Sendable {
    case fixed(ShimmerRevealStyle)
    case adaptive(light: ShimmerRevealStyle, dark: ShimmerRevealStyle)

    /// Light mode gets `.light` and dark mode gets `.dark`.
    static let automatic = ShimmerRevealStyleSource.adaptive(light: .light, dark: .dark)

    func resolved(for colorScheme: ColorScheme) -> ShimmerRevealStyle {
        switch self {
        case .fixed(let style):
            return style
        case .adaptive(let light, let dark):
            return colorScheme == .dark ? dark : light
        }
    }

    /// Applies `transform` to every style this source can produce.
    func transformed(_ transform: (inout ShimmerRevealStyle) -> Void) -> Self {
        switch self {
        case .fixed(var style):
            transform(&style)
            return .fixed(style)
        case .adaptive(var light, var dark):
            transform(&light)
            transform(&dark)
            return .adaptive(light: light, dark: dark)
        }
    }
}

extension EnvironmentValues {
    /// The style source that placeholders below this point read.
    @Entry var shimmerRevealStyleSource: ShimmerRevealStyleSource = .automatic

    /// Set by ``ShimmerRevealGroup`` on its placeholder once the data has
    /// loaded. A placeholder that finishes tracing after that keeps its
    /// outline and skips the shimmer, because the group is about to fade it
    /// out anyway.
    @Entry var shimmerRevealGroupIsLoaded: Bool = false
}

// MARK: - Public modifiers

extension View {

    /// Uses one style for every ``ShimmerReveal`` in this view, whatever the
    /// color scheme.
    ///
    /// ```swift
    /// SkeletonPage()
    ///     .shimmerRevealStyle(.dark)
    /// ```
    ///
    /// The closest call to a placeholder wins, so you can set a style for a
    /// whole screen and override it for one placeholder.
    ///
    /// - Parameter style: The style to use.
    public func shimmerRevealStyle(_ style: ShimmerRevealStyle) -> some View {
        environment(\.shimmerRevealStyleSource, .fixed(style))
    }

    /// Uses one style in light mode and another in dark mode for every
    /// ``ShimmerReveal`` in this view.
    ///
    /// Without any style modifier, placeholders behave as if you had called
    /// `.shimmerRevealStyle(light: .light, dark: .dark)`.
    ///
    /// - Parameters:
    ///   - light: The style to use when the color scheme is light.
    ///   - dark: The style to use when the color scheme is dark.
    public func shimmerRevealStyle(
        light: ShimmerRevealStyle,
        dark: ShimmerRevealStyle
    ) -> some View {
        environment(\.shimmerRevealStyleSource, .adaptive(light: light, dark: dark))
    }

    /// Changes some properties of the style this view would otherwise get,
    /// for every ``ShimmerReveal`` in it.
    ///
    /// The change applies to both the light and the dark style, so the
    /// placeholder still follows the color scheme:
    ///
    /// ```swift
    /// SkeletonPage()
    ///     .transformShimmerRevealStyle { $0.traceSpeed = 1900 }
    ///
    /// // No glow on small placeholders.
    /// ShimmerReveal(cornerRadius: 9)
    ///     .frame(width: 120, height: 18)
    ///     .transformShimmerRevealStyle { $0.glowRadius = 0 }
    /// ```
    ///
    /// Calls stack: an inner call starts from what the outer calls produced.
    ///
    /// - Parameter transform: Changes the style it is given.
    public func transformShimmerRevealStyle(
        _ transform: @escaping (inout ShimmerRevealStyle) -> Void
    ) -> some View {
        transformEnvironment(\.shimmerRevealStyleSource) { source in
            source = source.transformed(transform)
        }
    }
}
