//
//  TraceTiming.swift
//  ShimmerReveal
//

import CoreGraphics

/// How long the draw-on lasts for a given shape. The math lives apart from
/// the view so it can be unit-tested.
enum TraceTiming {

    /// The perimeter of a rounded rectangle:
    /// `2(w + h) − (8 − 2π)·r`, with `r` capped at half the shorter side.
    static func perimeter(of size: CGSize, cornerRadius: CGFloat) -> CGFloat {
        let width = max(0, size.width)
        let height = max(0, size.height)
        let radius = min(max(0, cornerRadius), min(width, height) / 2)
        return 2 * (width + height) - (8 - 2 * .pi) * radius
    }

    /// Perimeter divided by pen speed, but never under `minimum`. A speed of
    /// zero or less falls back to `minimum`.
    static func duration(
        for size: CGSize,
        cornerRadius: CGFloat,
        speed: CGFloat,
        minimum: Double
    ) -> Double {
        let floor = max(0, minimum)
        guard speed > 0 else { return floor }
        let length = perimeter(of: size, cornerRadius: cornerRadius)
        return max(floor, Double(length / speed))
    }
}
