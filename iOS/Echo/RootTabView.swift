import SwiftUI

struct RootTabView: View {
    var body: some View {
        TabView {
            SayingListView()
                .tabItem {
                    Label("Home", systemImage: "quote.bubble.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gearshape.fill")
                }
        }
        .tint(ECTheme.gold)
        .onAppear {
            let appearance = UITabBarAppearance()
            appearance.configureWithOpaqueBackground()
            appearance.backgroundColor = UIColor(ECTheme.surface)
            UITabBar.appearance().standardAppearance = appearance
            UITabBar.appearance().scrollEdgeAppearance = appearance
        }
    }
}

#Preview {
    RootTabView()
        .environmentObject(EchoStore())
        .environmentObject(PurchaseManager())
}
