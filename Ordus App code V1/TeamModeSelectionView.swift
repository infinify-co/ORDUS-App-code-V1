//
//  TeamModeSelectionView.swift
//  Ordus App code V1
//
//  Created by jensen hancock on 16/9/2025.
//

import SwiftUI

struct TeamModeSelectionView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    
    var body: some View {
        ZStack {
            Color(uiColor: .systemGray6)
                .ignoresSafeArea()
            
            VStack(spacing: 40) {
                // Header
                VStack(spacing: 12) {
                    Text("Select Your Mode")
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text("Choose how you want to access the team dashboard")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 40)
                }
                .padding(.top, 80)
                
                // Mode Selection Cards
                VStack(spacing: 20) {
                    ModeSelectionCard(
                        title: "Internal Team",
                        description: "Full access to team tools, projects, and internal communication",
                        icon: "person.3.fill",
                        color: .blue,
                        action: {
                            authManager.selectTeamMode(.internalTeam)
                        }
                    )
                    
                    ModeSelectionCard(
                        title: "Affiliates",
                        description: "Access to shared resources, collaboration tools, and partner features",
                        icon: "star.circle.fill",
                        color: .purple,
                        isAffiliate: true,
                        action: {
                            authManager.selectTeamMode(.affiliates)
                        }
                    )
                }
                .padding(.horizontal, 24)
                
                Spacer()
            }
        }
        .navigationBarHidden(true)
    }
}

struct ModeSelectionCard: View {
    let title: String
    let description: String
    let icon: String
    let color: Color
    var isAffiliate: Bool = false
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 20) {
                // Icon with optional affiliate badge
                ZStack {
                    Circle()
                        .fill(color.opacity(0.1))
                        .frame(width: 80, height: 80)
                    
                    Image(systemName: icon)
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundColor(color)
                    
                }
                
                // Text Content
                VStack(spacing: 8) {
                    Text(title)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text(description)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)
                }
                
                // Arrow
                HStack {
                    Spacer()
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(color)
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity)
            .background(
                Group {
                    if isAffiliate {
                        LinearGradient(
                            colors: [Color.white, color.opacity(0.03)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    } else {
                        Color.white
                    }
                }
            )
            .cornerRadius(20)
            .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(isAffiliate ? color.opacity(0.3) : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    TeamModeSelectionView()
        .environmentObject(AuthenticationManager())
}

