//
//  PlaygroundDemo.swift
//  ShimmerRevealDemo
//
//  One placeholder and a control for every `ShimmerRevealStyle` property.
//  Any change replays the trace. The code at the bottom reproduces what you
//  see.
//

import SwiftUI
import ShimmerReveal

struct PlaygroundDemo: View {
    @State private var preset: Preset = .dark
    @State private var style = ShimmerRevealStyle.dark
    @State private var cornerRadius: CGFloat = 24
    @State private var showsDetail = true
    @State private var traced = false
    /// Bumped to rebuild the placeholder, which restarts the trace.
    @State private var replayID = 0

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    preview
                        .listRowInsets(EdgeInsets())
                }

                Section("Preset") {
                    Picker("Preset", selection: $preset) {
                        ForEach(Preset.allCases) { Text($0.title).tag($0) }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: preset) { _, newValue in style = newValue.style }

                    Toggle("Detail on the surface", isOn: $showsDetail)
                    slider("Corner radius", value: $cornerRadius, in: 0...60, format: "%.0f pt")
                }

                Section("Tracing") {
                    slider("Pen speed", value: $style.traceSpeed, in: 100...3000, format: "%.0f pt/s")
                    slider("Minimum duration", value: $style.minimumTraceDuration, in: 0...2, format: "%.2f s")
                    slider("Line width", value: $style.lineWidth, in: 0.5...6, format: "%.1f pt")
                    slider("Outline opacity", value: $style.traceOpacity, in: 0...1, format: "%.2f")
                    slider("Glow radius", value: $style.glowRadius, in: 0...20, format: "%.0f pt")
                    slider("Glow opacity", value: $style.glowOpacity, in: 0...1, format: "%.2f")
                    ColorPicker("Outline color", selection: $style.traceColor)
                }

                Section("Shimmering") {
                    slider("Hand-off", value: $style.handoffDuration, in: 0...2, format: "%.2f s")
                    slider("Sweep duration", value: $style.shimmerDuration, in: 0.3...4, format: "%.1f s")
                    slider("Highlight opacity", value: $style.highlightOpacity, in: 0...1, format: "%.2f")
                    slider("Highlight width", value: $style.highlightWidth, in: 0.1...1.5, format: "%.2f")
                    slider("Highlight angle", value: $style.highlightAngle.degrees, in: -60...60, format: "%.0f°")
                    slider("Border width", value: $style.borderWidth, in: 0...4, format: "%.1f pt")
                    ColorPicker("Surface color", selection: $style.surfaceColor)
                    ColorPicker("Highlight color", selection: $style.highlightColor)
                }

                Section("Code") {
                    Text(code)
                        .font(.system(.footnote, design: .monospaced))
                        .textSelection(.enabled)
                }
            }
            .formStyle(.grouped)
            .navigationTitle("Playground")
            .onChange(of: style) { _, _ in replay() }
            .onChange(of: cornerRadius) { _, _ in replay() }
            .onChange(of: showsDetail) { _, _ in replay() }
        }
    }

    // MARK: Preview

    private var preview: some View {
        VStack(spacing: 14) {
            Group {
                if showsDetail {
                    ShimmerReveal(cornerRadius: cornerRadius, tracingComplete: $traced) {
                        VStack(alignment: .leading, spacing: 10) {
                            Spacer()
                            Capsule().fill(style.traceColor.opacity(0.15)).frame(width: 160, height: 16)
                            Capsule().fill(style.traceColor.opacity(0.15)).frame(width: 100, height: 12)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(20)
                    }
                } else {
                    ShimmerReveal(cornerRadius: cornerRadius, tracingComplete: $traced)
                }
            }
            .frame(height: 200)
            .id(replayID)
            .shimmerRevealStyle(style)

            HStack {
                Label(
                    traced ? "Shimmering" : "Tracing…",
                    systemImage: traced ? "checkmark.circle.fill" : "pencil.line"
                )
                .foregroundStyle(traced ? AnyShapeStyle(.green) : AnyShapeStyle(preset.foreground.opacity(0.7)))
                .contentTransition(.symbolEffect(.replace))

                Spacer()

                Button("Replay", systemImage: "arrow.counterclockwise", action: replay)
                    .buttonStyle(.bordered)
                    .tint(preset.foreground)
            }
            .font(.callout.weight(.medium))
        }
        .padding(20)
        .background(preset.background)
        // The preview has its own background, so give it the matching color
        // scheme. That also keeps the controls inside it readable.
        .environment(\.colorScheme, preset.colorScheme)
    }

    // MARK: Helpers

    private func replay() {
        traced = false
        replayID += 1
    }

    private func slider<V: BinaryFloatingPoint>(
        _ title: String,
        value: Binding<V>,
        in range: ClosedRange<V>,
        format: String
    ) -> some View where V.Stride: BinaryFloatingPoint {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: format, Double(value.wrappedValue)))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            Slider(value: value, in: range)
        }
    }

    /// Swift that rebuilds the current style: the preset plus every number
    /// that differs from it. Colors are left out to keep it short.
    private var code: String {
        let base = preset.style
        var lines = ["var style = ShimmerRevealStyle.\(preset.rawValue)"]
        func add<V: BinaryFloatingPoint>(_ name: String, _ value: V, _ baseValue: V) {
            guard abs(Double(value - baseValue)) > 0.001 else { return }
            lines.append("style.\(name) = \(String(format: "%g", Double(value)))")
        }
        add("traceSpeed", style.traceSpeed, base.traceSpeed)
        add("minimumTraceDuration", style.minimumTraceDuration, base.minimumTraceDuration)
        add("lineWidth", style.lineWidth, base.lineWidth)
        add("traceOpacity", style.traceOpacity, base.traceOpacity)
        add("glowRadius", style.glowRadius, base.glowRadius)
        add("glowOpacity", style.glowOpacity, base.glowOpacity)
        add("handoffDuration", style.handoffDuration, base.handoffDuration)
        add("shimmerDuration", style.shimmerDuration, base.shimmerDuration)
        add("highlightOpacity", style.highlightOpacity, base.highlightOpacity)
        add("highlightWidth", style.highlightWidth, base.highlightWidth)
        add("borderWidth", style.borderWidth, base.borderWidth)
        if abs(style.highlightAngle.degrees - base.highlightAngle.degrees) > 0.001 {
            lines.append("style.highlightAngle = .degrees(\(String(format: "%g", style.highlightAngle.degrees)))")
        }
        lines.append("")
        lines.append("ShimmerReveal(cornerRadius: \(String(format: "%g", Double(cornerRadius))))")
        lines.append("    .frame(height: 200)")
        lines.append("    .shimmerRevealStyle(style)")
        return lines.joined(separator: "\n")
    }
}

private enum Preset: String, CaseIterable, Identifiable {
    case dark, light

    var id: Self { self }
    var title: String { rawValue.capitalized }

    var style: ShimmerRevealStyle {
        switch self {
        case .dark: .dark
        case .light: .light
        }
    }

    var colorScheme: ColorScheme {
        switch self {
        case .dark: .dark
        case .light: .light
        }
    }

    var background: Color {
        switch self {
        case .dark: Color(red: 0.04, green: 0.05, blue: 0.09)
        case .light: Color(red: 0.97, green: 0.97, blue: 0.98)
        }
    }

    var foreground: Color {
        switch self {
        case .dark: .white
        case .light: .black
        }
    }
}

#Preview {
    PlaygroundDemo()
}
