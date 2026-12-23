//
//  FeedDemo.swift
//  ShimmerRevealDemo
//
//  A screen as an app would build it. `ShimmerRevealGroup` shows the
//  skeleton until the (fake) network call returns AND every placeholder has
//  finished tracing, then fades to the real feed.
//
//  Try the delays in the toolbar:
//  - Instant: the data is there at once, but the intro still plays in full.
//    The placeholders keep their outline and skip the shimmer, because they
//    are about to fade out.
//  - 3 seconds: the placeholders trace, then shimmer until the data arrives.
//  - Never: the placeholders shimmer forever.
//

import SwiftUI
import ShimmerReveal

struct FeedDemo: View {
    @State private var items: [FeedItem] = []
    @State private var delay: LoadDelay = .oneSecond
    /// Changing this restarts the load task.
    @State private var loadID = 0

    var body: some View {
        NavigationStack {
            ScrollView {
                ShimmerRevealGroup(isLoaded: !items.isEmpty) {
                    FeedContent(items: items)
                } placeholder: {
                    FeedPlaceholder()
                }
                .padding(20)
            }
            .navigationTitle("Feed")
            .toolbar {
                ToolbarItemGroup {
                    Picker("Delay", selection: $delay) {
                        ForEach(LoadDelay.allCases) { Text($0.title).tag($0) }
                    }
                    .onChange(of: delay) { _, _ in loadID += 1 }

                    Button("Reload", systemImage: "arrow.clockwise") { loadID += 1 }
                }
            }
            .task(id: loadID) { await load() }
        }
    }

    private func load() async {
        items = []
        guard let seconds = delay.seconds else { return }
        try? await Task.sleep(for: .seconds(seconds))
        guard !Task.isCancelled else { return }
        items = FeedItem.samples
    }
}

// MARK: - Placeholder

/// The skeleton. Each part has the size of the real part it stands in for,
/// so nothing jumps when the feed fades in.
private struct FeedPlaceholder: View {
    var body: some View {
        VStack(alignment: .leading, spacing: FeedMetrics.sectionSpacing) {
            // The hero has the longest border, so it finishes tracing last.
            ShimmerReveal(cornerRadius: FeedMetrics.heroRadius)
                .frame(height: FeedMetrics.heroHeight)

            VStack(alignment: .leading, spacing: 12) {
                titleBar(width: 140)
                ScrollView(.horizontal) {
                    HStack(spacing: 12) {
                        ForEach(0..<4, id: \.self) { _ in
                            ShimmerReveal(cornerRadius: FeedMetrics.tileRadius)
                                .frame(width: FeedMetrics.tileSize.width, height: FeedMetrics.tileSize.height)
                                .modifier(NoGlow())
                        }
                    }
                }
                .scrollDisabled(true)
                .scrollIndicators(.hidden)
            }

            VStack(alignment: .leading, spacing: 12) {
                titleBar(width: 110)
                ForEach(0..<4, id: \.self) { _ in
                    // A placeholder with detail drawn on its surface.
                    ShimmerReveal(cornerRadius: FeedMetrics.rowRadius) {
                        HStack(spacing: 14) {
                            Circle()
                                .fill(.secondary.opacity(0.25))
                                .frame(width: 44, height: 44)
                            VStack(alignment: .leading, spacing: 8) {
                                Capsule().fill(.secondary.opacity(0.25)).frame(height: 12)
                                Capsule().fill(.secondary.opacity(0.25)).frame(width: 120, height: 10)
                            }
                            Spacer(minLength: 0)
                        }
                        .padding(.horizontal, 16)
                    }
                    .frame(height: FeedMetrics.rowHeight)
                    .modifier(NoGlow())
                }
            }
        }
        // One pen speed for the whole page. Like every style change, it
        // applies on top of the automatic light/dark style.
        .transformShimmerRevealStyle { $0.traceSpeed = 1200 }
    }

    private func titleBar(width: CGFloat) -> some View {
        ShimmerReveal(cornerRadius: 10)
            .frame(width: width, height: 20)
            .modifier(NoGlow())
    }
}

/// The glow costs a blur on every frame of the trace, and on small
/// placeholders it is hard to see. The demo keeps it on the hero only.
private struct NoGlow: ViewModifier {
    func body(content: Content) -> some View {
        content.transformShimmerRevealStyle { $0.glowRadius = 0 }
    }
}

// MARK: - Real content

private struct FeedContent: View {
    let items: [FeedItem]

    var body: some View {
        VStack(alignment: .leading, spacing: FeedMetrics.sectionSpacing) {
            if let hero = items.first {
                hero.gradient
                    .frame(height: FeedMetrics.heroHeight)
                    .overlay(alignment: .bottomLeading) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Featured").font(.caption.weight(.semibold)).opacity(0.8)
                            Text(hero.title).font(.title.bold())
                        }
                        .foregroundStyle(.white)
                        .padding(20)
                    }
                    .overlay(alignment: .topTrailing) {
                        Image(systemName: hero.symbol)
                            .font(.system(size: 44))
                            .foregroundStyle(.white.opacity(0.85))
                            .padding(20)
                    }
                    .clipShape(.rect(cornerRadius: FeedMetrics.heroRadius, style: .continuous))
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Popular").font(.title3.bold()).frame(height: 20)
                ScrollView(.horizontal) {
                    HStack(spacing: 12) {
                        ForEach(items.dropFirst().prefix(5)) { item in
                            item.gradient
                                .frame(width: FeedMetrics.tileSize.width, height: FeedMetrics.tileSize.height)
                                .overlay {
                                    Image(systemName: item.symbol)
                                        .font(.system(size: 34))
                                        .foregroundStyle(.white)
                                }
                                .overlay(alignment: .bottomLeading) {
                                    Text(item.title)
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.white)
                                        .padding(10)
                                }
                                .clipShape(.rect(cornerRadius: FeedMetrics.tileRadius, style: .continuous))
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }

            VStack(alignment: .leading, spacing: 12) {
                Text("Recent").font(.title3.bold()).frame(height: 20)
                ForEach(items.suffix(4)) { item in
                    HStack(spacing: 14) {
                        item.gradient
                            .frame(width: 44, height: 44)
                            .clipShape(.circle)
                            .overlay {
                                Image(systemName: item.symbol).foregroundStyle(.white)
                            }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.title).font(.headline)
                            Text(item.subtitle).font(.subheadline).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 16)
                    .frame(height: FeedMetrics.rowHeight)
                    .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: FeedMetrics.rowRadius, style: .continuous))
                }
            }
        }
    }
}

// MARK: - Data

private enum FeedMetrics {
    static let sectionSpacing: CGFloat = 28
    static let heroHeight: CGFloat = 220
    static let heroRadius: CGFloat = 24
    static let tileSize = CGSize(width: 130, height: 170)
    static let tileRadius: CGFloat = 18
    static let rowHeight: CGFloat = 72
    static let rowRadius: CGFloat = 18
}

private enum LoadDelay: String, CaseIterable, Identifiable {
    case instant, oneSecond, threeSeconds, never

    var id: Self { self }

    var title: String {
        switch self {
        case .instant: "Instant"
        case .oneSecond: "1 second"
        case .threeSeconds: "3 seconds"
        case .never: "Never"
        }
    }

    var seconds: Double? {
        switch self {
        case .instant: 0
        case .oneSecond: 1
        case .threeSeconds: 3
        case .never: nil
        }
    }
}

private struct FeedItem: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let symbol: String
    let colors: [Color]

    var gradient: LinearGradient {
        LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static let samples: [FeedItem] = [
        .init(title: "Nebula Drift", subtitle: "Deep space", symbol: "sparkles", colors: [.purple, .indigo]),
        .init(title: "Aurora", subtitle: "Northern lights", symbol: "wind", colors: [.green, .teal]),
        .init(title: "Solar Flare", subtitle: "Sun", symbol: "sun.max.fill", colors: [.orange, .red]),
        .init(title: "Moonrise", subtitle: "Night sky", symbol: "moon.stars.fill", colors: [.blue, .indigo]),
        .init(title: "Comet", subtitle: "Ice and dust", symbol: "sparkle", colors: [.cyan, .blue]),
        .init(title: "Ring World", subtitle: "Gas giants", symbol: "circle.circle", colors: [.pink, .purple]),
        .init(title: "Starfield", subtitle: "Milky Way", symbol: "star.fill", colors: [.yellow, .orange]),
        .init(title: "Eclipse", subtitle: "Shadow play", symbol: "circle.lefthalf.filled", colors: [.gray, .black]),
    ]
}

#Preview {
    FeedDemo()
}
