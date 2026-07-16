import SwiftUI

@main
struct EchoApp: App {
    @StateObject private var store = EchoStore()
    @StateObject private var purchases = PurchaseManager()
    @AppStorage("echo_haptics_enabled") private var hapticsEnabled: Bool = true

    var body: some Scene {
        WindowGroup {
            RootTabView()
                .environmentObject(store)
                .environmentObject(purchases)
                .preferredColorScheme(.dark)
                .onAppear {
                    Haptics.enabled = hapticsEnabled
                }
        }
    }
}
