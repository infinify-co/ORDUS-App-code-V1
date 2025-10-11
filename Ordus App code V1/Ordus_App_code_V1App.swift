//
//  Ordus_App_code_V1App.swift
//  Ordus App code V1
//
//  Created by jensen hancock on 16/9/2025.
//

import SwiftUI
import SwiftData

@main
struct Ordus_App_code_V1App: App {
    @StateObject private var authManager = AuthenticationManager()
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            Item.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            // Show appropriate view based on authentication status
            if authManager.isAuthenticated {
                if authManager.isTeamMember {
                    // Team members need to select mode first
                    if authManager.teamMode == nil {
                        TeamModeSelectionView()
                            .environmentObject(authManager)
                    } else {
                        // Show team dashboard after mode selection
                        TeamDashboard()
                            .environmentObject(authManager)
                    }
                } else {
                    // Show regular user dashboard
                    ContentView()
                        .environmentObject(authManager)
                }
            } else {
                // Show TikTok-style login interface
                SignInView()
                    .environmentObject(authManager)
            }
        }
        .modelContainer(sharedModelContainer)
    }
}