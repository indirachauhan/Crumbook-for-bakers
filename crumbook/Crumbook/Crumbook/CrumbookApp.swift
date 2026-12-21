import SwiftUI

@main
struct CrumbookApp: App {
    @State private var store = BakeryStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(store)
                .tint(Theme.accent)
        }
    }
}

struct RootView: View {
    @Environment(BakeryStore.self) private var store

    var body: some View {
        if !store.isSignedIn {
            SignInView()
        } else if store.needsSetup {
            BakerSetupView()            // B-40: guided setup for new bakers
        } else {
            MainTabView()
        }
    }
}

struct MainTabView: View {
    @Environment(BakeryStore.self) private var store

    var body: some View {
        TabView {
            DashboardView()
                .tabItem { Label("Today", systemImage: "house") }
            RequestsView()
                .tabItem { Label("Requests", systemImage: "tray") }
                .badge(store.newRequests.count)
            OrdersView()
                .tabItem { Label("Orders", systemImage: "list.bullet.rectangle") }
            CalendarScreen()
                .tabItem { Label("Calendar", systemImage: "calendar") }
            SettingsView()
                .tabItem { Label("Settings", systemImage: "gearshape") }
        }
    }
}

#Preview {
    let store = BakeryStore()
    store.isSignedIn = true
    return RootView().environment(store).tint(Theme.accent)
}
