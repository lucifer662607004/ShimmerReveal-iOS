import SwiftUI
import Testing
@testable import ShimmerReveal

@Suite("Trace timing")
struct TraceTimingTests {

    @Test("A square-cornered rectangle's perimeter is 2(w + h)")
    func sharpCorners() {
        let p = TraceTiming.perimeter(of: CGSize(width: 100, height: 50), cornerRadius: 0)
        #expect(p == 300)
    }

    @Test("Rounded corners shorten the perimeter by (8 − 2π)·r")
    func roundedCorners() {
        let p = TraceTiming.perimeter(of: CGSize(width: 100, height: 50), cornerRadius: 10)
        #expect(abs(p - (300 - (8 - 2 * .pi) * 10)) < 0.0001)
    }

    @Test("The radius is capped at half the shorter side, so a capsule works")
    func radiusIsCapped() {
        let capsule = TraceTiming.perimeter(of: CGSize(width: 100, height: 20), cornerRadius: 1_000)
        let exact = TraceTiming.perimeter(of: CGSize(width: 100, height: 20), cornerRadius: 10)
        #expect(capsule == exact)
    }

    @Test("A circle's perimeter is π·d")
    func circle() {
        let p = TraceTiming.perimeter(of: CGSize(width: 40, height: 40), cornerRadius: 20)
        #expect(abs(p - .pi * 40) < 0.0001)
    }

    @Test("Duration is perimeter divided by speed")
    func durationFollowsSpeed() {
        let d = TraceTiming.duration(
            for: CGSize(width: 300, height: 100), cornerRadius: 0, speed: 800, minimum: 0
        )
        #expect(d == 1)
    }

    @Test("A larger placeholder traces for longer at the same speed")
    func largerIsSlower() {
        let small = TraceTiming.duration(for: CGSize(width: 200, height: 18), cornerRadius: 9, speed: 400, minimum: 0)
        let large = TraceTiming.duration(for: CGSize(width: 360, height: 220), cornerRadius: 20, speed: 400, minimum: 0)
        #expect(large > small)
    }

    @Test("Small shapes never trace faster than the minimum")
    func minimumIsAFloor() {
        let d = TraceTiming.duration(for: CGSize(width: 20, height: 10), cornerRadius: 5, speed: 5_000, minimum: 0.4)
        #expect(d == 0.4)
    }

    @Test("Zero or negative speed falls back to the minimum", arguments: [0, -100] as [CGFloat])
    func badSpeed(speed: CGFloat) {
        let d = TraceTiming.duration(for: CGSize(width: 300, height: 100), cornerRadius: 12, speed: speed, minimum: 0.5)
        #expect(d == 0.5)
    }

    @Test("Negative sizes and radii are treated as zero")
    func negativeInput() {
        #expect(TraceTiming.perimeter(of: CGSize(width: -10, height: -10), cornerRadius: -4) == 0)
    }
}

@Suite("Style")
struct StyleTests {

    @Test("The default initializer matches the dark preset")
    func defaultIsDark() {
        #expect(ShimmerRevealStyle() == .dark)
    }

    @Test("The light preset differs from the dark one")
    func lightDiffers() {
        #expect(ShimmerRevealStyle.light != .dark)
        #expect(ShimmerRevealStyle.light.traceColor == .black)
    }

    @Test("Glow and border can be turned off")
    func switches() {
        var style = ShimmerRevealStyle.dark
        #expect(style.drawsGlow)
        #expect(style.drawsBorder)
        style.glowRadius = 0
        style.borderWidth = 0
        #expect(!style.drawsGlow)
        #expect(!style.drawsBorder)

        style = .dark
        style.glowOpacity = 0
        #expect(!style.drawsGlow)
    }

    @Test("The automatic source follows the color scheme")
    func automaticFollowsScheme() {
        let source = ShimmerRevealStyleSource.automatic
        #expect(source.resolved(for: .light) == .light)
        #expect(source.resolved(for: .dark) == .dark)
    }

    @Test("A fixed source ignores the color scheme")
    func fixedIgnoresScheme() {
        let source = ShimmerRevealStyleSource.fixed(.light)
        #expect(source.resolved(for: .dark) == .light)
    }

    @Test("A transform reaches both the light and the dark style")
    func transformHitsBoth() {
        let source = ShimmerRevealStyleSource.automatic.transformed { $0.traceSpeed = 1_900 }
        #expect(source.resolved(for: .light).traceSpeed == 1_900)
        #expect(source.resolved(for: .dark).traceSpeed == 1_900)
        // Everything else is left alone.
        #expect(source.resolved(for: .light).traceColor == ShimmerRevealStyle.light.traceColor)
    }

    @Test("Transforms stack in order")
    func transformsStack() {
        let source = ShimmerRevealStyleSource.fixed(.dark)
            .transformed { $0.traceSpeed = 100 }
            .transformed { $0.traceSpeed *= 3 }
        #expect(source.resolved(for: .dark).traceSpeed == 300)
    }
}

@Suite("Highlight band")
struct HighlightBandTests {

    @Test("The tilted band's ends stay outside the view", arguments: [
        CGSize(width: 360, height: 44),   // a wide button
        CGSize(width: 200, height: 18),   // a line of text
        CGSize(width: 130, height: 170),  // a tall tile
    ], [-35, 0, 20, 45] as [Double])
    func endsStayOutside(size: CGSize, degrees: Double) {
        let band = size.width * 0.5
        let angle = Angle.degrees(degrees)
        let length = ShimmerSweep.bandLength(height: size.height, bandWidth: band, angle: angle)
        // Distance from the band's center to the corner of its end nearest the view.
        let reach = length / 2 * cos(angle.radians) - band / 2 * abs(sin(angle.radians))
        #expect(reach >= size.height / 2 - 0.0001)
    }
}

@Suite("Group progress")
struct GroupProgressTests {

    private func reduce(_ values: [ShimmerRevealProgress]) -> ShimmerRevealProgress {
        var value = ShimmerRevealProgressKey.defaultValue
        for next in values {
            ShimmerRevealProgressKey.reduce(value: &value) { next }
        }
        return value
    }

    @Test("The default value is never complete")
    func defaultIsIncomplete() {
        #expect(!ShimmerRevealProgressKey.defaultValue.isComplete)
    }

    @Test("Progress adds up across placeholders")
    func sums() {
        let value = reduce([
            .init(total: 1, traced: 1),
            .init(total: 1, traced: 0),
            .init(total: 2, traced: 1, isReported: true),
        ])
        #expect(value.total == 4)
        #expect(value.traced == 2)
        #expect(value.isReported)
        #expect(!value.isComplete)
    }

    @Test("Complete once every placeholder has traced")
    func complete() {
        let value = ShimmerRevealProgress(total: 3, traced: 3, isReported: true)
        #expect(value.isComplete)
    }

    @Test("A reported placeholder with no ShimmerReveal in it is complete")
    func emptyPlaceholder() {
        #expect(ShimmerRevealProgress(isReported: true).isComplete)
    }

    @Test("Unreported progress is incomplete even when the counts match")
    func unreported() {
        #expect(!ShimmerRevealProgress(total: 2, traced: 2).isComplete)
    }
}

@Suite("Modifier")
struct CoverTests {

    /// A cover over a view that has a size, as in most layouts.
    private func cover(isLoading: Bool) -> ShimmerRevealCover {
        var cover = ShimmerRevealCover(isLoading: isLoading)
        cover.hasSize = true
        return cover
    }

    @Test("A view that has already loaded is never covered")
    func alreadyLoaded() {
        #expect(!cover(isLoading: false).isVisible)
        #expect(cover(isLoading: true).isVisible)
    }

    @Test("Data that arrives mid-trace waits for the trace")
    func fastLoad() {
        var cover = cover(isLoading: true)
        cover.loadingChanged(to: false)
        #expect(cover.isVisible)
        cover.hasTraced = true
        cover.uncoverIfReady(isLoading: false)
        #expect(!cover.isVisible)
    }

    @Test("A finished trace waits for the data")
    func slowLoad() {
        var cover = cover(isLoading: true)
        cover.hasTraced = true
        cover.uncoverIfReady(isLoading: true)
        #expect(cover.isVisible)
        cover.loadingChanged(to: false)
        #expect(!cover.isVisible)
    }

    @Test("A view with no size doesn't wait for a trace that can't start")
    func noSize() {
        var cover = ShimmerRevealCover(isLoading: true)
        cover.loadingChanged(to: false)
        #expect(!cover.isVisible)
    }

    @Test("Loading again shows a new placeholder that has to trace again")
    func reload() {
        var cover = cover(isLoading: true)
        cover.hasTraced = true
        cover.loadingChanged(to: false)
        let first = cover.generation

        cover.loadingChanged(to: true)
        #expect(cover.isVisible)
        #expect(!cover.hasTraced)
        #expect(cover.generation != first)
        cover.loadingChanged(to: false)
        #expect(cover.isVisible)
    }

    @Test("Loading again mid-trace keeps the same placeholder")
    func reloadMidTrace() {
        var cover = cover(isLoading: true)
        cover.loadingChanged(to: false)
        let before = cover
        cover.loadingChanged(to: true)
        #expect(cover == before)
    }
}

@Suite("Views")
@MainActor
struct ViewConstructionTests {

    @Test("Placeholders build with and without detail")
    func construct() {
        _ = ShimmerReveal(cornerRadius: 12).body
        _ = ShimmerReveal(cornerRadius: 12, isShimmerEnabled: false) {
            Circle()
        }.body
    }

    @Test("A group builds with a binding-free placeholder")
    func group() {
        _ = ShimmerRevealGroup(isLoaded: false) {
            Text("Loaded")
        } placeholder: {
            ShimmerReveal(cornerRadius: 12)
        }.body
    }
}
