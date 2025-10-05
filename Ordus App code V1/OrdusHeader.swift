//
//  OrdusHeader.swift
//  Ordus App code V1
//
//  Created by AI Assistant
//

import SwiftUI
import LucideIcons

struct OrdusHeader: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @State private var showingUserMenu = false
    @State private var showingTimeZoneSelector = false
    @State private var showingAuthSheet = false
    
        let title: String
        let showAvatar: Bool
        let horizontalPadding: CGFloat
        let showExploreSubtitle: Bool
        let showHealthSubtitle: Bool
        
        init(title: String = "ORDUS.", showAvatar: Bool = true, horizontalPadding: CGFloat = 20, showExploreSubtitle: Bool = false, showHealthSubtitle: Bool = false) {
            self.title = title
            self.showAvatar = showAvatar
            self.horizontalPadding = horizontalPadding
            self.showExploreSubtitle = showExploreSubtitle
            self.showHealthSubtitle = showHealthSubtitle
        }
    
    var body: some View {
        HStack {
            // Left side: Subtitle + ORDUS Logo (fixed width)
            HStack(spacing: 12) {
                if showExploreSubtitle {
                    Text("Explore")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                } else if showHealthSubtitle {
                    Text("Health")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                }
                
                // ORDUS Logo
                Image("AppIcon") // Using the app icon as logo
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 32, height: 32)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            
            // Center: ORDUS text (perfectly centered)
            Text(title)
                .font(.system(size: 32, weight: .bold))
                .frame(maxWidth: .infinity)
            
            // Right side: User icon (fixed width)
            HStack {
                if showAvatar {
                    avatar
                } else {
                    Color.clear.frame(width: 28, height: 28)
                }
            }
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .padding(.horizontal, horizontalPadding)
        .padding(.top, 8)
        .padding(.bottom, 16)
    }
    
    private var avatar: some View {
        Button {
            showingUserMenu = true
        } label: {
            Image(uiImage: Lucide.circleUserRound)
                .resizable()
                .aspectRatio(contentMode: .fit)
                .frame(width: 28, height: 28)
                .foregroundColor(.black)
        }
        .buttonStyle(.plain)
        .confirmationDialog("Account", isPresented: $showingUserMenu, titleVisibility: .visible) {
            Button("Select Time Zone") { showingTimeZoneSelector = true }
            if authManager.isAuthenticated {
                Button("Log Out", role: .destructive) { authManager.signOut() }
            } else {
                Button("Log In") { showingAuthSheet = true }
            }
            Button("Cancel", role: .cancel) {}
        }
    }
}

// Alternative header for modal/sheet views
struct OrdusModalHeader: View {
    let title: String
    let subtitle: String?
    
    init(title: String = "ORDUS.", subtitle: String? = nil) {
        self.title = title
        self.subtitle = subtitle
    }
    
    var body: some View {
        VStack(spacing: 20) {
            Text(title)
                .font(.system(size: 32, weight: .bold))
                .foregroundColor(.primary)
            
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.system(size: 16))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.top, 40)
    }
}

#Preview {
    VStack {
        OrdusHeader()
        Spacer()
    }
    .environmentObject(AuthenticationManager())
}
