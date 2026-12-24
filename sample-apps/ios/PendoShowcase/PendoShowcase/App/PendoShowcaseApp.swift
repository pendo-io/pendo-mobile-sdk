import SwiftUI
import UIKit
import Pendo

@main
struct PendoShowcaseApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    @StateObject private var pendo = PendoService.shared
    @StateObject private var appState = AppState()
    @StateObject private var shop = ShopStore()
    @StateObject private var tasks = TaskStore()
    @StateObject private var library = LibraryStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(pendo)
                .environmentObject(appState)
                .environmentObject(shop)
                .environmentObject(tasks)
                .environmentObject(library)
                .preferredColorScheme(appState.theme.colorScheme)
                .tint(.brand)
                // Only needed for SDKs older than 3.1, harmless on newer ones.
                .pendoEnableSwiftUI()
                // SwiftUI apps don't receive application(_:open:options:), so forward URLs to the delegate.
                .onOpenURL(perform: handleURL)
        }
    }

    private func handleURL(_ url: URL) {
        if appDelegate.application(UIApplication.shared, open: url, options: [:]) { return }
        appState.handleDeepLink(url)
    }
}

/// Decides between onboarding, sign-in and the main tab bar.
struct RootView: View {
    @EnvironmentObject private var appState: AppState
    @State private var didRestoreSession = false

    var body: some View {
        Group {
            if !appState.hasCompletedOnboarding {
                OnboardingView()
                    .transition(.opacity)
            } else if !appState.isSignedIn {
                LoginView()
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            } else {
                MainTabView()
                    .transition(.opacity)
            }
        }
        .animation(.easeInOut(duration: 0.3), value: appState.hasCompletedOnboarding)
        .animation(.easeInOut(duration: 0.3), value: appState.isSignedIn)
        .onAppear {
            // Step 3: start (or resume) a session for a returning visitor.
            guard !didRestoreSession else { return }
            didRestoreSession = true
            appState.restoreSession()
        }
    }
}

struct MainTabView: View {
    @EnvironmentObject private var appState: AppState
    @EnvironmentObject private var shop: ShopStore
    @EnvironmentObject private var tasks: TaskStore

    var body: some View {
        TabView(selection: $appState.selectedTab) {
            HomeView()
                .tabItem { Label(AppState.Tab.home.title, systemImage: AppState.Tab.home.symbol) }
                .tag(AppState.Tab.home)
            ShopView()
                .tabItem { Label(AppState.Tab.shop.title, systemImage: AppState.Tab.shop.symbol) }
                .badge(shop.cartCount)
                .tag(AppState.Tab.shop)
            TasksView()
                .tabItem { Label(AppState.Tab.tasks.title, systemImage: AppState.Tab.tasks.symbol) }
                .badge(tasks.dueTodayCount)
                .tag(AppState.Tab.tasks)
            LearnView()
                .tabItem { Label(AppState.Tab.learn.title, systemImage: AppState.Tab.learn.symbol) }
                .tag(AppState.Tab.learn)
            ProfileView()
                .tabItem { Label(AppState.Tab.profile.title, systemImage: AppState.Tab.profile.symbol) }
                .tag(AppState.Tab.profile)
        }
    }
}
