
import SwiftUI

@main
struct LudoNovaApp: App {
    var body: some Scene {
        WindowGroup {
            MainTabView()
                .preferredColorScheme(.dark)
                .environment(\.layoutDirection, .rightToLeft)
        }
    }
}

struct MainTabView: View {
    var body: some View {
        TabView {
            AutoControlView()
                .tabItem {
                    Label("الأوتو", systemImage: "waveform.path")
                }

            TjafiOverlay()
                .tabItem {
                    Label("تجافي", systemImage: "sparkles")
                }

            ActivityView()
                .tabItem {
                    Label("السجل", systemImage: "clock.arrow.circlepath")
                }

            AboutView()
                .tabItem {
                    Label("حول", systemImage: "info.circle")
                }
        }
        .tint(.cyan)
    }
}
