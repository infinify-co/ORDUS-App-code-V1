//
//  AffiliateLinkView.swift
//  Ordus App code V1
//
//  Created by jensen hancock on 16/9/2025.
//

import SwiftUI

struct AffiliateLinkView: View {
    let affiliateCode: String
    @State private var showingDashboard = false
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Logo/Branding
            VStack(spacing: 16) {
                Image(systemName: "star.circle.fill")
                    .font(.system(size: 80))
                    .foregroundColor(.purple)
                
                Text("ORDUS")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundColor(.black)
                
                Text("Affiliate Partner")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.purple)
            }
            
            // Welcome Message
            VStack(spacing: 16) {
                Text("Welcome to your")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(.black)
                
                Text("Affiliate Dashboard")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.black)
                
                Text("Track your referrals, earnings, and performance")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            // Affiliate Code Display
            VStack(spacing: 12) {
                Text("Your Affiliate Code")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.gray)
                
                Text(affiliateCode)
                    .font(.system(size: 24, weight: .bold, design: .monospaced))
                    .foregroundColor(.purple)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.purple.opacity(0.1))
                    .cornerRadius(12)
            }
            
            // Access Dashboard Button
            Button(action: {
                showingDashboard = true
            }) {
                HStack {
                    Text("Access Dashboard")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.white)
                    
                    Image(systemName: "arrow.right")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 56)
                .background(
                    LinearGradient(
                        colors: [Color.purple, Color.purple.opacity(0.8)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .cornerRadius(28)
                .shadow(color: Color.purple.opacity(0.3), radius: 8, x: 0, y: 4)
            }
            .padding(.horizontal, 40)
            
            // Quick Stats Preview
            VStack(spacing: 16) {
                Text("Quick Stats")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.black)
                
                HStack(spacing: 20) {
                    StatPreview(
                        title: "Referrals",
                        value: "47",
                        color: .blue
                    )
                    
                    StatPreview(
                        title: "Earnings",
                        value: "$1,247",
                        color: .green
                    )
                }
            }
            .padding(.horizontal, 40)
            
            Spacer()
        }
        .background(Color(uiColor: .systemGray6).ignoresSafeArea())
        .navigationBarHidden(true)
        .fullScreenCover(isPresented: $showingDashboard) {
            AffiliateDashboard()
        }
    }
}

struct StatPreview: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(color)
            
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

// URL Handler for deep linking
struct AffiliateURLHandler {
    static func handleURL(_ url: URL) -> String? {
        // Parse URL like: https://ordus.app/affiliate/AFF123456
        let components = url.pathComponents
        
        if components.count >= 3 && components[1] == "affiliate" {
            return components[2] // Return the affiliate code
        }
        
        return nil
    }
    
    static func generateAffiliateURL(code: String) -> String {
        return "https://ordus.app/affiliate/\(code)"
    }
    
    static func generateSampleAffiliateCodes() -> [String] {
        return [
            "AFF123456",
            "AFF789012", 
            "AFF345678",
            "AFF901234"
        ]
    }
}

#Preview {
    AffiliateLinkView(affiliateCode: "AFF123456")
}
