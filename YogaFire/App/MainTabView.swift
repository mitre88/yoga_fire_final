/*
 MainTabView.swift
 TabView principal de Yoga Fire con navegación por tabs.
 Usa el nuevo API de Tab de iOS 18+ con Liquid Glass nativo.
*/

import SwiftUI

// MARK: - AppTab

/// Tabs disponibles en la navegación principal.
enum AppTab: String, CaseIterable, Identifiable {
    case home = "Home"
    case bookmarks = "Bookmarks"
    case stats = "Stats"
    case settings = "Settings"

    var id: String { rawValue }

    var symbolName: String {
        switch self {
        case .home: return "house.fill"
        case .bookmarks: return "bookmark.fill"
        case .stats: return "chart.bar.fill"
        case .settings: return "gearshape.fill"
        }
    }
}

// MARK: - MainTabView

/// TabView principal de la app con Liquid Glass automático en iOS 26.
struct MainTabView: View {

    @State private var selectedTab: AppTab = .home

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab(AppTab.home.rawValue, systemImage: AppTab.home.symbolName, value: AppTab.home) {
                NavigationStack {
                    HomeView()
                }
            }

            Tab(AppTab.bookmarks.rawValue, systemImage: AppTab.bookmarks.symbolName, value: AppTab.bookmarks) {
                NavigationStack {
                    BookmarksView()
                }
            }

            Tab(AppTab.stats.rawValue, systemImage: AppTab.stats.symbolName, value: AppTab.stats) {
                NavigationStack {
                    DashboardView()
                }
            }

            Tab(AppTab.settings.rawValue, systemImage: AppTab.settings.symbolName, value: AppTab.settings) {
                NavigationStack {
                    SettingsView()
                }
            }
        }
        .onChange(of: selectedTab) { _, _ in
            HapticsManager.tabChanged()
        }
        // Liquid Glass se aplica automáticamente al TabView nativo en iOS 26
    }
}

#Preview {
    MainTabView()
        .modelContainer(for: [
            FavoriteRoutine.self,
            CompletedRoutine.self,
            UserStreak.self,
            ExerciseRecord.self
        ])
        .preferredColorScheme(.dark)
}
