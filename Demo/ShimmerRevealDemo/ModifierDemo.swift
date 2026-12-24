//
//  ModifierDemo.swift
//  ShimmerRevealDemo
//
//  The `shimmerReveal(isLoading:cornerRadius:)` modifier on ordinary views.
//  The placeholders take their size from the views they cover, so there is no
//  skeleton to lay out by hand. Each view has sample data while it loads, to
//  give it a size.
//

import SwiftUI
import ShimmerReveal

struct ModifierDemo: View {
    @State private var profile: Profile?
    /// Changing this restarts the load task.
    @State private var loadID = 0

    private var isLoading: Bool { profile == nil }

    var body: some View {
        let shown = profile ?? .sample

        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    Image(systemName: shown.symbol)
                        .font(.system(size: 40))
                        .foregroundStyle(.white)
                        .frame(width: 96, height: 96)
                        .background(.indigo.gradient, in: .circle)
                        .shimmerReveal(isLoading: isLoading, cornerRadius: 48)

                    Text(shown.name)
                        .font(.title2.bold())
                        .shimmerReveal(isLoading: isLoading, cornerRadius: 10)

                    Text(shown.bio)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                        .background(.quaternary.opacity(0.5), in: .rect(cornerRadius: 16, style: .continuous))
                        .shimmerReveal(isLoading: isLoading, cornerRadius: 16)

                    Button {} label: {
                        Text("Follow").frame(maxWidth: .infinity, minHeight: 32)
                    }
                    .buttonStyle(.borderedProminent)
                    .buttonBorderShape(.roundedRectangle(radius: 14))
                    .shimmerReveal(isLoading: isLoading, cornerRadius: 14)
                }
                .padding(20)
            }
            .navigationTitle("Modifier")
            .toolbar {
                Button("Reload", systemImage: "arrow.clockwise") { loadID += 1 }
            }
            .task(id: loadID) { await load() }
        }
    }

    private func load() async {
        profile = nil
        try? await Task.sleep(for: .seconds(3))
        guard !Task.isCancelled else { return }
        profile = .sample
    }
}

private struct Profile {
    let name: String
    let symbol: String
    let bio: String

    static let sample = Profile(
        name: "Vera Rubin",
        symbol: "sparkles",
        bio: "Astronomer. Measured how fast galaxies rotate and found that most of their mass can't be seen."
    )
}

#Preview {
    ModifierDemo()
}
