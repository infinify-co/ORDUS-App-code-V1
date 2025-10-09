//
//  TeamDashboard.swift
//  Ordus App code V1
//
//  Created by jensen hancock on 16/9/2025.
//

import SwiftUI
import LucideIcons

struct TeamDashboard: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var selectedTab: TeamTab = .overview
    @State private var showingProfile = false
    
    enum TeamTab: CaseIterable {
        case overview, analytics, users, settings
        
        var title: String {
            switch self {
            case .overview: return "Overview"
            case .analytics: return "Analytics"
            case .users: return "Users"
            case .settings: return "Settings"
            }
        }
        
        var icon: String {
            switch self {
            case .overview: return "chart.bar.fill"
            case .analytics: return "chart.line.uptrend.xyaxis"
            case .users: return "person.3.fill"
            case .settings: return "gearshape.fill"
            }
        }
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                // Header
                TeamHeader()
                    .environmentObject(authManager)
                
                // Content
                TabView(selection: $selectedTab) {
                    TeamOverviewView()
                        .tag(TeamTab.overview)
                    
                    TeamAnalyticsView()
                        .tag(TeamTab.analytics)
                    
                    TeamUsersView()
                        .tag(TeamTab.users)
                    
                    TeamSettingsView()
                        .tag(TeamTab.settings)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                Spacer(minLength: 100) // Space for bottom tab bar
            }
            
            // Bottom Tab Bar
            VStack(spacing: 0) {
                Divider()
                    .background(Color.gray.opacity(0.3))
                
                HStack(spacing: 0) {
                    ForEach(TeamTab.allCases, id: \.self) { tab in
                        Button(action: {
                            selectedTab = tab
                        }) {
                            VStack(spacing: 4) {
                                Image(systemName: tab.icon)
                                    .font(.system(size: 20, weight: .medium))
                                    .foregroundColor(selectedTab == tab ? .red : .gray)
                                
                                Text(tab.title)
                                    .font(.system(size: 12, weight: .medium))
                                    .foregroundColor(selectedTab == tab ? .red : .gray)
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                        }
                    }
                }
                .background(Color.white)
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: -2)
            }
        }
        .background(Color(uiColor: .systemGray6))
        .navigationBarHidden(true)
    }
}

struct TeamHeader: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var showingProfile = false
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("ORDUS Team")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text("Welcome back, \(authManager.currentUser?.name ?? "Team Member")")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                HStack(spacing: 16) {
                    // Notifications
                    Button(action: {
                        // Handle notifications
                    }) {
                        Image(systemName: "bell")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.gray)
                    }
                    
                    // Profile
                    Button(action: {
                        showingProfile = true
                    }) {
                        Circle()
                            .fill(Color.red)
                            .frame(width: 36, height: 36)
                            .overlay(
                                Text(String(authManager.currentUser?.name.prefix(1) ?? "T"))
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundColor(.white)
                            )
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 60)
            .padding(.bottom, 20)
        }
        .background(Color.white)
        .sheet(isPresented: $showingProfile) {
            TeamProfileView()
                .environmentObject(authManager)
        }
    }
}

struct TeamOverviewView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Stats Cards
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    TeamStatCard(
                        title: "Total Users",
                        value: "12,847",
                        icon: "person.3.fill",
                        color: .blue
                    )
                    
                    TeamStatCard(
                        title: "Active Sessions",
                        value: "3,421",
                        icon: "eye.fill",
                        color: .green
                    )
                    
                    TeamStatCard(
                        title: "Revenue",
                        value: "$45.2K",
                        icon: "dollarsign.circle.fill",
                        color: .orange
                    )
                    
                    TeamStatCard(
                        title: "Support Tickets",
                        value: "23",
                        icon: "questionmark.circle.fill",
                        color: .red
                    )
                }
                .padding(.horizontal, 20)
                
                // Quick Actions
                VStack(alignment: .leading, spacing: 16) {
                    Text("Quick Actions")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 20)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        QuickActionCard(
                            title: "User Management",
                            icon: "person.crop.circle",
                            color: .blue
                        )
                        
                        QuickActionCard(
                            title: "Analytics",
                            icon: "chart.bar",
                            color: .green
                        )
                        
                        QuickActionCard(
                            title: "Support",
                            icon: "questionmark.circle",
                            color: .orange
                        )
                        
                        QuickActionCard(
                            title: "Settings",
                            icon: "gearshape",
                            color: .purple
                        )
                    }
                    .padding(.horizontal, 20)
                }
                
                Spacer(minLength: 40)
            }
            .padding(.top, 20)
        }
    }
}

struct TeamStatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(color)
                
                Spacer()
            }
            
            VStack(alignment: .leading, spacing: 4) {
                Text(value)
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(20)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

struct QuickActionCard: View {
    let title: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 28, weight: .medium))
                .foregroundColor(color)
            
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.black)
                .multilineTextAlignment(.center)
        }
        .frame(height: 100)
        .frame(maxWidth: .infinity)
        .background(Color.white)
        .cornerRadius(16)
        .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

struct TeamAnalyticsView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                Text("Analytics Dashboard")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 20)
                
                // Placeholder for analytics content
                VStack(spacing: 16) {
                    Text("📊")
                        .font(.system(size: 64))
                    
                    Text("Analytics Coming Soon")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.gray)
                    
                    Text("Detailed analytics and reporting features will be available here.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 60)
                .background(Color.white)
                .cornerRadius(16)
                .padding(.horizontal, 20)
                
                Spacer(minLength: 40)
            }
        }
    }
}

struct TeamUsersView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                Text("User Management")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 20)
                
                // Placeholder for user management content
                VStack(spacing: 16) {
                    Text("👥")
                        .font(.system(size: 64))
                    
                    Text("User Management Coming Soon")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.gray)
                    
                    Text("User management, permissions, and administration features will be available here.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 60)
                .background(Color.white)
                .cornerRadius(16)
                .padding(.horizontal, 20)
                
                Spacer(minLength: 40)
            }
        }
    }
}

struct TeamSettingsView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                Text("Team Settings")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 20)
                
                VStack(spacing: 16) {
                    SettingsRow(
                        icon: "person.circle",
                        title: "Profile Settings",
                        action: {}
                    )
                    
                    SettingsRow(
                        icon: "bell",
                        title: "Notifications",
                        action: {}
                    )
                    
                    SettingsRow(
                        icon: "lock",
                        title: "Security",
                        action: {}
                    )
                    
                    SettingsRow(
                        icon: "questionmark.circle",
                        title: "Help & Support",
                        action: {}
                    )
                    
                    SettingsRow(
                        icon: "arrow.right.square",
                        title: "Sign Out",
                        action: {
                            authManager.signOut()
                        }
                    )
                }
                .padding(.horizontal, 20)
                
                Spacer(minLength: 40)
            }
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundColor(.gray)
                    .frame(width: 24)
                
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.black)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.gray)
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 20)
            .background(Color.white)
            .cornerRadius(12)
        }
    }
}

struct TeamProfileView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 32) {
                // Profile Header
                VStack(spacing: 16) {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 80, height: 80)
                        .overlay(
                            Text(String(authManager.currentUser?.name.prefix(1) ?? "T"))
                                .font(.system(size: 32, weight: .bold))
                                .foregroundColor(.white)
                        )
                    
                    VStack(spacing: 4) {
                        Text(authManager.currentUser?.name ?? "Team Member")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                        
                        Text("Team Member")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.gray)
                    }
                }
                .padding(.top, 40)
                
                Spacer()
                
                // Sign Out Button
                Button(action: {
                    authManager.signOut()
                    dismiss()
                }) {
                    HStack {
                        Image(systemName: "arrow.right.square")
                            .font(.system(size: 18, weight: .medium))
                        
                        Text("Sign Out")
                            .font(.system(size: 18, weight: .semibold))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(Color.red)
                    .cornerRadius(28)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
            .background(Color(uiColor: .systemGray6))
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#Preview {
    TeamDashboard()
        .environmentObject(AuthenticationManager())
}
