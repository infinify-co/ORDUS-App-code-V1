//
//  AffiliateDashboard.swift
//  Ordus App code V1
//
//  Created by jensen hancock on 16/9/2025.
//

import SwiftUI
import LucideIcons

struct AffiliateDashboard: View {
    @State private var selectedTab: AffiliateTab = .overview
    @State private var affiliateCode = "AFF123456" // This would be generated dynamically
    @State private var showingShareSheet = false
    
    enum AffiliateTab: CaseIterable {
        case overview, stats, referrals, earnings
        
        var title: String {
            switch self {
            case .overview: return "Overview"
            case .stats: return "Statistics"
            case .referrals: return "Referrals"
            case .earnings: return "Earnings"
            }
        }
        
        var lucideIcon: UIImage {
            switch self {
            case .overview: return Lucide.layoutDashboard
            case .stats: return Lucide.trendingUp
            case .referrals: return Lucide.users
            case .earnings: return Lucide.dollarSign
            }
        }
    }
    
    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                // Header
                AffiliateHeader(affiliateCode: affiliateCode, showingShareSheet: $showingShareSheet)
                
                // Content
                TabView(selection: $selectedTab) {
                    AffiliateOverviewView(affiliateCode: affiliateCode)
                        .tag(AffiliateTab.overview)
                    
                    AffiliateStatsView()
                        .tag(AffiliateTab.stats)
                    
                    AffiliateReferralsView()
                        .tag(AffiliateTab.referrals)
                    
                    AffiliateEarningsView()
                        .tag(AffiliateTab.earnings)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                Spacer(minLength: 100) // Space for bottom tab bar
            }
            
            // Bottom Tab Bar - Floating Style
            HStack(spacing: 12) {
                ForEach(AffiliateTab.allCases, id: \.self) { tab in
                    tabIcon(tab)
                }
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.1), radius: 20, x: 0, y: -5)
            )
            .padding(.horizontal, 20)
            .padding(.bottom, 8)
        }
        .background(Color(uiColor: .systemGray6))
        .navigationBarHidden(true)
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(affiliateLink: "https://ordus.app/affiliate/\(affiliateCode)")
        }
    }
    
    private func tabIcon(_ tab: AffiliateTab) -> some View {
        let isSelected = selectedTab == tab
        
        return Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                selectedTab = tab
            }
        }) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isSelected ? Color.purple.opacity(0.1) : Color.clear)
                .frame(width: isSelected ? 50 : 42, height: isSelected ? 50 : 42)
                .overlay(
                    Image(uiImage: tab.lucideIcon)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: isSelected ? 24 : 22, height: isSelected ? 24 : 22)
                        .foregroundColor(isSelected ? .purple : .secondary)
                )
                .scaleEffect(isSelected ? 1.1 : 1.0)
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isSelected)
    }
}

struct AffiliateHeader: View {
    let affiliateCode: String
    @Binding var showingShareSheet: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("ORDUS Affiliate")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.black)
                    
                    Text("Welcome, Affiliate Partner")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                // Share Button
                Button(action: {
                    showingShareSheet = true
                }) {
                    Image(uiImage: Lucide.share)
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.purple)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 20)
        }
        .background(Color.white)
    }
}

struct AffiliateOverviewView: View {
    let affiliateCode: String
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Affiliate Code Card
                VStack(spacing: 16) {
                    Text("Your Affiliate Code")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                    
                    HStack {
                        Text(affiliateCode)
                            .font(.system(size: 24, weight: .bold, design: .monospaced))
                            .foregroundColor(.purple)
                        
                        Button(action: {
                            UIPasteboard.general.string = affiliateCode
                        }) {
                            Image(uiImage: Lucide.copy)
                                .font(.system(size: 16))
                                .foregroundColor(.purple)
                        }
                    }
                    .padding()
                    .background(Color.purple.opacity(0.1))
                    .cornerRadius(12)
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(16)
                .padding(.horizontal, 20)
                .padding(.top, 20)
                
                // Stats Grid
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    AffiliateStatCard(
                        title: "Total Referrals",
                        value: "47",
                        icon: Lucide.users,
                        color: .blue
                    )
                    
                    AffiliateStatCard(
                        title: "Active Users",
                        value: "23",
                        icon: Lucide.userCheck,
                        color: .green
                    )
                    
                    AffiliateStatCard(
                        title: "Total Earnings",
                        value: "$1,247",
                        icon: Lucide.dollarSign,
                        color: .orange
                    )
                    
                    AffiliateStatCard(
                        title: "This Month",
                        value: "$312",
                        icon: Lucide.trendingUp,
                        color: .purple
                    )
                }
                .padding(.horizontal, 20)
                
                // Recent Activity
                VStack(alignment: .leading, spacing: 16) {
                    Text("Recent Activity")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 12) {
                        ActivityRow(
                            title: "New referral signed up",
                            subtitle: "john.doe@email.com",
                            time: "2 hours ago",
                            icon: Lucide.userPlus,
                            color: .green
                        )
                        
                        ActivityRow(
                            title: "Commission earned",
                            subtitle: "$25.00 from referral",
                            time: "5 hours ago",
                            icon: Lucide.dollarSign,
                            color: .orange
                        )
                        
                        ActivityRow(
                            title: "Link shared",
                            subtitle: "Social media post",
                            time: "1 day ago",
                            icon: Lucide.share,
                            color: .blue
                        )
                    }
                    .padding(.horizontal, 20)
                }
                
                Spacer(minLength: 40)
            }
        }
    }
}

struct AffiliateStatsView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                Text("Detailed Statistics")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 20)
                
                // Chart Placeholder
                VStack(spacing: 16) {
                    Text("Referral Growth")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                    
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.1))
                        .frame(height: 200)
                        .overlay(
                            VStack {
                                Image(uiImage: Lucide.trendingUp)
                                    .font(.system(size: 40))
                                    .foregroundColor(.gray)
                                Text("Chart Coming Soon")
                                    .font(.system(size: 14))
                                    .foregroundColor(.gray)
                            }
                        )
                }
                .padding(20)
                .background(Color.white)
                .cornerRadius(16)
                .padding(.horizontal, 20)
                
                Spacer(minLength: 40)
            }
        }
    }
}

struct AffiliateReferralsView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                Text("Your Referrals")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 20)
                
                VStack(spacing: 12) {
                    ReferralRow(
                        name: "John Doe",
                        email: "john.doe@email.com",
                        status: "Active",
                        joinedDate: "2 days ago",
                        earnings: "$25.00"
                    )
                    
                    ReferralRow(
                        name: "Jane Smith",
                        email: "jane.smith@email.com",
                        status: "Active",
                        joinedDate: "1 week ago",
                        earnings: "$45.00"
                    )
                    
                    ReferralRow(
                        name: "Mike Johnson",
                        email: "mike.j@email.com",
                        status: "Inactive",
                        joinedDate: "2 weeks ago",
                        earnings: "$15.00"
                    )
                }
                .padding(.horizontal, 20)
                
                Spacer(minLength: 40)
            }
        }
    }
}

struct AffiliateEarningsView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                Text("Earnings Overview")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 20)
                
                // Total Earnings Card
                VStack(spacing: 16) {
                    Text("Total Earnings")
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.gray)
                    
                    Text("$1,247.50")
                        .font(.system(size: 36, weight: .bold))
                        .foregroundColor(.green)
                    
                    Text("+$312.00 this month")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.green.opacity(0.8))
                }
                .padding(24)
                .background(
                    LinearGradient(
                        colors: [Color.green.opacity(0.1), Color.green.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .cornerRadius(16)
                .padding(.horizontal, 20)
                
                // Earnings History
                VStack(alignment: .leading, spacing: 16) {
                    Text("Recent Earnings")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 12) {
                        EarningsRow(
                            description: "Referral commission",
                            amount: "$25.00",
                            date: "Today",
                            status: "Paid"
                        )
                        
                        EarningsRow(
                            description: "Monthly bonus",
                            amount: "$50.00",
                            date: "Yesterday",
                            status: "Paid"
                        )
                        
                        EarningsRow(
                            description: "Referral commission",
                            amount: "$15.00",
                            date: "3 days ago",
                            status: "Pending"
                        )
                    }
                    .padding(.horizontal, 20)
                }
                
                Spacer(minLength: 40)
            }
        }
    }
}

// Supporting Views
struct AffiliateStatCard: View {
    let title: String
    let value: String
    let icon: UIImage
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(uiImage: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 20, weight: .bold))
                .foregroundColor(.black)
            
            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct ActivityRow: View {
    let title: String
    let subtitle: String
    let time: String
    let icon: UIImage
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(uiImage: icon)
                .font(.system(size: 16))
                .foregroundColor(color)
                .frame(width: 24, height: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text(time)
                .font(.system(size: 12))
                .foregroundColor(.gray)
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
    }
}

struct ReferralRow: View {
    let name: String
    let email: String
    let status: String
    let joinedDate: String
    let earnings: String
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(Color.purple.opacity(0.2))
                .frame(width: 40, height: 40)
                .overlay(
                    Text(String(name.prefix(1)))
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.purple)
                )
            
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Text(email)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                
                Text("Joined \(joinedDate)")
                    .font(.system(size: 11))
                    .foregroundColor(.gray.opacity(0.8))
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(earnings)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.green)
                
                Text(status)
                    .font(.system(size: 11))
                    .foregroundColor(status == "Active" ? .green : .gray)
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
    }
}

struct EarningsRow: View {
    let description: String
    let amount: String
    let date: String
    let status: String
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(description)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.black)
                
                Text(date)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text(amount)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.green)
                
                Text(status)
                    .font(.system(size: 11))
                    .foregroundColor(status == "Paid" ? .green : .orange)
            }
        }
        .padding(12)
        .background(Color.white)
        .cornerRadius(12)
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let affiliateLink: String
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let activityViewController = UIActivityViewController(
            activityItems: [affiliateLink],
            applicationActivities: nil
        )
        return activityViewController
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    AffiliateDashboard()
}
