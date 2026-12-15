import SwiftUI

@main
struct HuiShengHuoProApp: App {
    @StateObject private var store = AppStore()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(store)
                .onOpenURL { url in
                    store.handleDeepLink(url)
                }
                .task {
                    await store.refreshMaster()
                }
        }
    }
}
