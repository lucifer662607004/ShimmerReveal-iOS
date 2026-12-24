//
//  ShimmerRevealDemoApp.swift
//  ShimmerRevealDemo
//
//  The demo uses the package the same way an app would: it links the
//  `ShimmerReveal` product from the local package at `..` and imports it.
//

import SwiftUI

@main
struct ShimmerRevealDemoApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            FeedDemo()
                .tabItem { Label("Feed", systemImage: "rectangle.stack") }

            ModifierDemo()
                .tabItem { Label("Modifier", systemImage: "wand.and.stars") }

            PlaygroundDemo()
                .tabItem { Label("Playground", systemImage: "slider.horizontal.3") }

            SizesDemo()
                .tabItem { Label("Sizes", systemImage: "square.resize") }
        }
    }
}

#Preview {
    ContentView()
}
