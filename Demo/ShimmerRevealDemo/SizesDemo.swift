//
//  SizesDemo.swift
//  ShimmerRevealDemo
//
//  Placeholders of several sizes, and gating done by hand with the
//  `tracingComplete` binding instead of `ShimmerRevealGroup`.
//
//  The pen speed is the same for all of them, so the small text line finishes
//  first and the big card last. The switch stays locked until every
//  placeholder has finished tracing, so the intro always plays in full.
//

import SwiftUI
import ShimmerReveal

struct SizesDemo: View {
    private static let cellCount = 6

    @State private var isVisible = false
    @State private var traced = Array(repeating: false, count: cellCount)
    /// Read when the placeholders are created, so change it while they are
    /// hidden.
    @State private var traceSpeed: CGFloat = 800

    private var allTraced: Bool { traced.allSatisfy { $0 } }
    private var tracedCount: Int { traced.filter { $0 }.count }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    controls

                    if isVisible {
                        placeholders
                            .transition(.opacity)
                    } else {
                        Text("Turn on the switch to show the placeholders.")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 60)
                    }
                }
                .padding(20)
                .animation(.easeInOut(duration: 0.3), value: isVisible)
            }
            .navigationTitle("Sizes")
        }
    }

    // MARK: Controls

    private var controls: some View {
        VStack(alignment: .leading, spacing: 14) {
            Toggle("Show placeholders", isOn: visibility)
                // Locked while any placeholder is still tracing.
                .disabled(isVisible && !allTraced)

            HStack(spacing: 12) {
                Text("Speed")
                Slider(value: $traceSpeed, in: 150...2000)
                    .disabled(isVisible)
                Text("\(Int(traceSpeed)) pt/s")
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
                    .frame(width: 80, alignment: .trailing)
            }

            status
                .font(.callout.weight(.semibold))
        }
    }

    /// Turning on always works. Turning off waits until every placeholder has
    /// finished tracing.
    private var visibility: Binding<Bool> {
        Binding(
            get: { isVisible },
            set: { newValue in
                if !newValue && !allTraced { return }
                if newValue { traced = Array(repeating: false, count: Self.cellCount) }
                isVisible = newValue
            }
        )
    }

    @ViewBuilder
    private var status: some View {
        if !isVisible {
            Label("Hidden", systemImage: "eye.slash")
                .foregroundStyle(.secondary)
        } else if !allTraced {
            Label("Tracing \(tracedCount)/\(Self.cellCount): switch locked", systemImage: "lock.fill")
                .foregroundStyle(.orange)
        } else {
            Label("All shimmering: you can turn the switch off", systemImage: "checkmark.circle.fill")
                .foregroundStyle(.green)
        }
    }

    // MARK: Placeholders

    private var placeholders: some View {
        VStack(alignment: .leading, spacing: 22) {
            // A line of text: short border, fastest trace.
            ShimmerReveal(cornerRadius: 9, tracingComplete: $traced[0])
                .frame(width: 200, height: 18)

            // A wide button.
            ShimmerReveal(cornerRadius: 14, tracingComplete: $traced[1])
                .frame(height: 52)

            // A list row, with detail drawn on the surface.
            ShimmerReveal(cornerRadius: 16, tracingComplete: $traced[2]) {
                HStack(spacing: 14) {
                    Circle()
                        .fill(.secondary.opacity(0.25))
                        .frame(width: 52, height: 52)
                    VStack(alignment: .leading, spacing: 8) {
                        Capsule().fill(.secondary.opacity(0.25)).frame(height: 14)
                        Capsule().fill(.secondary.opacity(0.25)).frame(width: 140, height: 12)
                    }
                    Spacer(minLength: 0)
                }
                .padding(14)
            }
            .frame(height: 80)

            // Two tiles.
            HStack(spacing: 12) {
                ShimmerReveal(cornerRadius: 12, tracingComplete: $traced[3]).frame(height: 80)
                ShimmerReveal(cornerRadius: 12, tracingComplete: $traced[4]).frame(height: 80)
            }

            // A big card: longest border, slowest trace.
            ShimmerReveal(cornerRadius: 20, tracingComplete: $traced[5])
                .frame(height: 200)
        }
        .transformShimmerRevealStyle { [traceSpeed] in $0.traceSpeed = traceSpeed }
    }
}

#Preview {
    SizesDemo()
}
