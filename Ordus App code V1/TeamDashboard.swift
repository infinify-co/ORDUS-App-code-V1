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
    @State private var selectedTab: TeamTab = .home
    @State private var showingProfile = false
    @State private var chats: [Chat] = sampleChats
    
    enum TeamTab: CaseIterable {
        case home, analytics, overview, projects, chat
        
        var title: String {
            switch self {
            case .overview: return "Overview"
            case .analytics: return "Analytics"
            case .home: return "Home"
            case .projects: return "Projects"
            case .chat: return "Chat"
            }
        }
        
        var lucideIcon: UIImage {
            switch self {
            case .overview: return Lucide.house
            case .analytics: return Lucide.trendingUp
            case .home: return Lucide.layoutDashboard
            case .projects: return Lucide.folderOpen
            case .chat: return Lucide.send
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
                    TeamHomeView()
                        .tag(TeamTab.home)
                    
                    TeamAnalyticsView()
                        .tag(TeamTab.analytics)
                    
                    TeamOverviewView()
                        .tag(TeamTab.overview)
                    
                    TeamProjectsView()
                        .tag(TeamTab.projects)
                    
                    TeamChatView(chats: $chats)
                        .tag(TeamTab.chat)
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                
                Spacer(minLength: 100) // Space for bottom tab bar
            }
            
                // Bottom Tab Bar - Floating Style
                HStack(spacing: 12) {
                    ForEach(TeamTab.allCases, id: \.self) { tab in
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
    }
    
    private func tabIcon(_ tab: TeamTab) -> some View {
        let isSelected = selectedTab == tab
        let hasUnreadMessages = tab == .chat && chats.contains { $0.unreadCount > 0 }
        
        return Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                selectedTab = tab
            }
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(isSelected ? Color.blue.opacity(0.1) : Color.clear)
                    .frame(width: isSelected ? 50 : 42, height: isSelected ? 50 : 42)
                    .overlay(
                        Image(uiImage: tab.lucideIcon)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: isSelected ? 24 : 22, height: isSelected ? 24 : 22)
                            .foregroundColor(isSelected ? .blue : .secondary)
                    )
                    .scaleEffect(isSelected ? 1.1 : 1.0)
                
                // Red dot indicator for unread messages
                if hasUnreadMessages {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 8, height: 8)
                        .offset(x: 15, y: -15)
                }
            }
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isSelected)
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
                    
                    Text("Team Projects")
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
            .padding(.top, 16)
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
                
                // Recent Activity
                VStack(alignment: .leading, spacing: 16) {
                    Text("Recent Activity")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 8) {
                        ActivityItem(
                            icon: "person.badge.plus",
                            title: "New team member added",
                            subtitle: "Sarah Johnson joined the team",
                            time: "2 hours ago",
                            color: .green
                        )
                        
                        ActivityItem(
                            icon: "checkmark.circle",
                            title: "Project milestone completed",
                            subtitle: "ORDUS Mobile App - Phase 1",
                            time: "4 hours ago",
                            color: .blue
                        )
                        
                        ActivityItem(
                            icon: "exclamationmark.triangle",
                            title: "Issue reported",
                            subtitle: "User login bug in production",
                            time: "6 hours ago",
                            color: .orange
                        )
                    }
                    .padding(.horizontal, 20)
                }
                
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
                            title: "Team Management",
                            icon: "person.3.sequence",
                            color: .blue
                        )
                        
                        QuickActionCard(
                            title: "Project Overview",
                            icon: "folder.fill",
                            color: .green
                        )
                        
                        QuickActionCard(
                            title: "Analytics",
                            icon: "chart.bar",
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

struct ActivityItem: View {
    let icon: String
    let title: String
    let subtitle: String
    let time: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .medium))
                .foregroundColor(.white)
                .frame(width: 32, height: 32)
                .background(color)
                .cornerRadius(16)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.black)
                
                Text(subtitle)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Text(time)
                .font(.system(size: 11, weight: .medium))
                .foregroundColor(.gray)
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 12)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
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

struct TeamHomeView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Quick Access Grid
                VStack(alignment: .leading, spacing: 16) {
                    Text("Quick Access")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                        .padding(.horizontal, 20)
                    .padding(.top, 20)
                
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        QuickAccessCard(
                            title: "Overview",
                            icon: "chart.bar.fill",
                            color: .blue
                        )
                        
                        QuickAccessCard(
                            title: "Analytics",
                            icon: "chart.line.uptrend.xyaxis",
                            color: .green
                        )
                        
                        QuickAccessCard(
                            title: "Projects",
                            icon: "folder.fill",
                            color: .orange
                        )
                        
                        QuickAccessCard(
                            title: "Chat",
                            icon: "message.fill",
                            color: .purple
                        )
                    }
                .padding(.horizontal, 20)
                }
                
                Spacer(minLength: 40)
            }
        }
    }
}

struct QuickAccessCard: View {
    let title: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 28, weight: .medium))
                .foregroundColor(color)
            
            Text(title)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.black)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 24)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

struct TeamChatView: View {
    @EnvironmentObject var authManager: AuthenticationManager
    @Binding var chats: [Chat]
    @State private var selectedChat: Chat?
    
    var body: some View {
        VStack(spacing: 0) {
            // Chat Header
            HStack {
                Text("Chats")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                
                Spacer()
                
                Button(action: {}) {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.gray)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 16)
            
            // Chat List
            ScrollView(showsIndicators: false) {
                LazyVStack(spacing: 0) {
                    ForEach(chats, id: \.id) { chat in
                        ChatRow(chat: chat) {
                            selectedChat = chat
                        }
                    }
                }
            }
        }
        .background(Color.white)
        .sheet(item: $selectedChat) { chat in
            ChatConversationView(chat: chat) {
                // Mark messages as read when conversation is opened
                markChatAsRead(chatId: chat.id)
            }
            .environmentObject(authManager)
        }
    }
    
    private func markChatAsRead(chatId: UUID) {
        chats = chats.map { chat in
            if chat.id == chatId {
                return Chat(
                    name: chat.name,
                    lastMessage: chat.lastMessage,
                    timestamp: chat.timestamp,
                    avatarColor: chat.avatarColor,
                    isRead: true,
                    unreadCount: 0
                )
            }
            return chat
        }
    }
}

struct ChatRow: View {
    let chat: Chat
    let onTap: () -> Void
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            Circle()
                .fill(chat.avatarColor)
                .frame(width: 50, height: 50)
                .overlay(
                    Text(chat.name.prefix(1))
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.white)
                )
            
            // Chat Info
            VStack(alignment: .leading, spacing: 4) {
                Text(chat.name)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.black)
                
                HStack(spacing: 4) {
                    Text(chat.lastMessage)
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .lineLimit(1)
                    
                    if chat.isRead {
                        Image(systemName: "checkmark")
                            .font(.system(size: 12))
                            .foregroundColor(.gray)
                    }
                }
            }
            
            Spacer()
            
            // Timestamp and Unread Badge
            VStack(alignment: .trailing, spacing: 4) {
                Text(chat.timestamp)
                    .font(.system(size: 12))
                    .foregroundColor(.gray)
                
                if chat.unreadCount > 0 {
                    Circle()
                        .fill(Color.red)
                        .frame(width: 20, height: 20)
                        .overlay(
                            Text("\(chat.unreadCount)")
                                .font(.system(size: 12, weight: .semibold))
                                .foregroundColor(.white)
                        )
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color.white)
        .onTapGesture {
            onTap()
        }
    }
}

struct Chat: Identifiable {
    let id = UUID()
    let name: String
    let lastMessage: String
    let timestamp: String
    let avatarColor: Color
    let isRead: Bool
    let unreadCount: Int
}

let sampleChats: [Chat] = [
    Chat(name: "Rafael Mante", lastMessage: "Figma ipsum component variant main", timestamp: "19:45", avatarColor: .red, isRead: false, unreadCount: 0),
    Chat(name: "Dixie Haag", lastMessage: "Figma ipsum component variant main", timestamp: "19:45", avatarColor: .purple, isRead: false, unreadCount: 2),
    Chat(name: "Andrew Legros", lastMessage: "Figma", timestamp: "19:45", avatarColor: .orange, isRead: true, unreadCount: 0),
    Chat(name: "Alyssa Wisozk-Kihn", lastMessage: "Figma Ipsum component vorlont moin", timestamp: "19:45", avatarColor: .pink, isRead: false, unreadCount: 0),
    Chat(name: "Terrence Lemke", lastMessage: "Figma ipsum component variant main", timestamp: "19:45", avatarColor: .green, isRead: false, unreadCount: 2),
    Chat(name: "Katherine Bernhard", lastMessage: "Figma", timestamp: "19:45", avatarColor: .blue, isRead: true, unreadCount: 0),
    Chat(name: "Rafael Mante", lastMessage: "Figma ipsum component variant main", timestamp: "19:45", avatarColor: .red, isRead: false, unreadCount: 0)
]

struct ChatConversationView: View {
    let chat: Chat
    let onDismiss: () -> Void
    @EnvironmentObject var authManager: AuthenticationManager
    @Environment(\.dismiss) private var dismiss
    @State private var messageText = ""
    @State private var messages: [ConversationMessage] = []
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Chat Header
                HStack {
                    Button(action: { 
                        onDismiss()
                        dismiss() 
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 18, weight: .medium))
                            .foregroundColor(.blue)
                    }
                    
                    Spacer()
                        .frame(width: 16)
                    
                    Circle()
                        .fill(chat.avatarColor)
                        .frame(width: 40, height: 40)
                        .overlay(
                            Text(chat.name.prefix(1))
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                        )
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(chat.name)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                        
                        Text("Online")
                            .font(.system(size: 12))
                            .foregroundColor(.green)
                    }
                    
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.white)
                .overlay(
                    Rectangle()
                        .frame(height: 0.5)
                        .foregroundColor(Color.gray.opacity(0.3)),
                    alignment: .bottom
                )
                
                // Messages
                ScrollViewReader { proxy in
                    ScrollView(showsIndicators: false) {
                        LazyVStack(spacing: 12) {
                            ForEach(messages) { message in
                                ConversationBubble(message: message)
                                    .id(message.id)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                    }
                    .onAppear {
                        loadMessages()
                        if let lastMessage = messages.last {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                    .onChange(of: messages.count) { _ in
                        if let lastMessage = messages.last {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
                
                // Message Input
                HStack(spacing: 12) {
                    TextField("Type a message...", text: $messageText)
                        .textFieldStyle(PlainTextFieldStyle())
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(20)
                    
                    Button(action: sendMessage) {
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundColor(.white)
                            .frame(width: 36, height: 36)
                            .background(messageText.isEmpty ? Color.gray : Color.blue)
                            .cornerRadius(18)
                    }
                    .disabled(messageText.isEmpty)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Color.white)
                .overlay(
                    Rectangle()
                        .frame(height: 0.5)
                        .foregroundColor(Color.gray.opacity(0.3)),
                    alignment: .top
                )
            }
            .background(Color(uiColor: .systemGray6))
        }
        .navigationBarHidden(true)
    }
    
    private func loadMessages() {
        // Sample conversation messages
        messages = [
            ConversationMessage(
                id: UUID(),
                text: "Hey! How's the project going?",
                isFromCurrentUser: false,
                timestamp: Date().addingTimeInterval(-3600),
                sender: chat.name
            ),
            ConversationMessage(
                id: UUID(),
                text: "Going well! Just finished the design mockups",
                isFromCurrentUser: true,
                timestamp: Date().addingTimeInterval(-3500),
                sender: "You"
            ),
            ConversationMessage(
                id: UUID(),
                text: "That's great! Can you share them with the team?",
                isFromCurrentUser: false,
                timestamp: Date().addingTimeInterval(-3400),
                sender: chat.name
            ),
            ConversationMessage(
                id: UUID(),
                text: "Sure, I'll upload them to the shared drive",
                isFromCurrentUser: true,
                timestamp: Date().addingTimeInterval(-3300),
                sender: "You"
            ),
            ConversationMessage(
                id: UUID(),
                text: chat.lastMessage,
                isFromCurrentUser: false,
                timestamp: Date().addingTimeInterval(-300),
                sender: chat.name
            )
        ]
    }
    
    private func sendMessage() {
        guard !messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let newMessage = ConversationMessage(
            id: UUID(),
            text: messageText,
            isFromCurrentUser: true,
            timestamp: Date(),
            sender: authManager.currentUser?.name ?? "You"
        )
        
        messages.append(newMessage)
        messageText = ""
    }
}

struct ConversationMessage: Identifiable {
    let id: UUID
    let text: String
    let isFromCurrentUser: Bool
    let timestamp: Date
    let sender: String
}

struct ConversationBubble: View {
    let message: ConversationMessage
    
    var body: some View {
        HStack {
            if message.isFromCurrentUser {
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(message.text)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.blue)
                        .cornerRadius(20)
                        .cornerRadius(4, corners: [.bottomRight])
                    
                    Text(timeString(from: message.timestamp))
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text(message.text)
                        .font(.system(size: 16))
                    .foregroundColor(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.white)
                        .cornerRadius(20)
                        .cornerRadius(4, corners: [.bottomLeft])
                        .shadow(color: Color.black.opacity(0.1), radius: 2, x: 0, y: 1)
                    
                    Text(timeString(from: message.timestamp))
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                }
                
                Spacer()
            }
        }
    }
    
    private func timeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

struct ChatMessage: Identifiable {
    let id: UUID
    let text: String
    let sender: String
    let timestamp: Date
    let isFromCurrentUser: Bool
}

struct ChatBubble: View {
    let message: ChatMessage
    
    var body: some View {
        HStack {
            if message.isFromCurrentUser {
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(message.text)
                        .font(.system(size: 16))
                        .foregroundColor(.white)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(Color.blue)
                        .cornerRadius(20)
                        .cornerRadius(4, corners: [.bottomRight])
                    
                    Text(timeString(from: message.timestamp))
                        .font(.system(size: 11))
                    .foregroundColor(.gray)
            }
            } else {
                VStack(alignment: .leading, spacing: 4) {
                    Text(message.sender)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.gray)
                    
                    Text(message.text)
                        .font(.system(size: 16))
                        .foregroundColor(.black)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
            .background(Color.white)
                        .cornerRadius(20)
                        .cornerRadius(4, corners: [.bottomLeft])
                    
                    Text(timeString(from: message.timestamp))
                        .font(.system(size: 11))
                        .foregroundColor(.gray)
                }
                
                Spacer()
            }
        }
    }
    
    private func timeString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}

// Extension for custom corner radius
extension View {
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
}

struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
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

struct TeamProjectsView: View {
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                Text("Team Projects")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.top, 20)
                
                // Active Projects
                VStack(alignment: .leading, spacing: 16) {
                    Text("Active Projects")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 20)
                    
                    VStack(spacing: 12) {
                        ProjectCard(
                            title: "ORDUS Mobile App",
                            status: "In Progress",
                            progress: 0.75,
                            teamSize: 5,
                            deadline: "Dec 15, 2024"
                        )
                        
                        ProjectCard(
                            title: "Backend API Development",
                            status: "Review",
                            progress: 0.90,
                            teamSize: 3,
                            deadline: "Dec 10, 2024"
                        )
                        
                        ProjectCard(
                            title: "User Analytics Dashboard",
                            status: "Planning",
                            progress: 0.20,
                            teamSize: 4,
                            deadline: "Jan 15, 2025"
                        )
                    }
                    .padding(.horizontal, 20)
                }
                
                // Quick Actions
                VStack(alignment: .leading, spacing: 16) {
                    Text("Quick Actions")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.black)
                        .padding(.horizontal, 20)
                    
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 12) {
                        QuickActionCard(
                            title: "New Project",
                            icon: "plus.circle",
                            color: .blue
                        )
                        
                        QuickActionCard(
                            title: "Project Reports",
                            icon: "doc.text",
                            color: .green
                        )
                        
                        QuickActionCard(
                            title: "Team Calendar",
                            icon: "calendar",
                            color: .orange
                        )
                        
                        QuickActionCard(
                            title: "Resource Planning",
                            icon: "person.3.sequence",
                            color: .purple
                        )
                    }
                    .padding(.horizontal, 20)
                }
                
                Spacer(minLength: 40)
            }
        }
    }
}

struct ProjectCard: View {
    let title: String
    let status: String
    let progress: Double
    let teamSize: Int
    let deadline: String
    
    var statusColor: Color {
        switch status {
        case "In Progress": return .blue
        case "Review": return .orange
        case "Planning": return .gray
        default: return .green
        }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                    
                    Text("Due: \(deadline)")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Text(status)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(statusColor)
                    .cornerRadius(8)
            }
            
            HStack {
                Text("Team: \(teamSize) members")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.gray)
                
                Spacer()
                
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(statusColor)
            }
            
            ProgressView(value: progress)
                .progressViewStyle(LinearProgressViewStyle(tint: statusColor))
        }
        .padding(16)
        .background(Color.white)
        .cornerRadius(12)
        .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
    }
}

// Sample chat messages
let sampleMessages: [ChatMessage] = [
    ChatMessage(
        id: UUID(),
        text: "Good morning team! Ready for today's standup?",
        sender: "Sarah Johnson",
        timestamp: Calendar.current.date(byAdding: .minute, value: -30, to: Date()) ?? Date(),
        isFromCurrentUser: false
    ),
    ChatMessage(
        id: UUID(),
        text: "Morning Sarah! Yes, I've completed the user authentication flow.",
        sender: "Mike Chen",
        timestamp: Calendar.current.date(byAdding: .minute, value: -25, to: Date()) ?? Date(),
        isFromCurrentUser: false
    ),
    ChatMessage(
        id: UUID(),
        text: "Great work Mike! The new login system looks fantastic.",
        sender: "You",
        timestamp: Calendar.current.date(byAdding: .minute, value: -20, to: Date()) ?? Date(),
        isFromCurrentUser: true
    ),
    ChatMessage(
        id: UUID(),
        text: "Thanks! I'm working on the team dashboard features now.",
        sender: "Mike Chen",
        timestamp: Calendar.current.date(byAdding: .minute, value: -15, to: Date()) ?? Date(),
        isFromCurrentUser: false
    ),
    ChatMessage(
        id: UUID(),
        text: "Perfect timing! I need to discuss the project timeline with everyone.",
        sender: "Sarah Johnson",
        timestamp: Calendar.current.date(byAdding: .minute, value: -10, to: Date()) ?? Date(),
        isFromCurrentUser: false
    ),
    ChatMessage(
        id: UUID(),
        text: "Let's schedule a meeting for 2 PM today.",
        sender: "You",
        timestamp: Calendar.current.date(byAdding: .minute, value: -5, to: Date()) ?? Date(),
        isFromCurrentUser: true
    )
]

#Preview {
    TeamDashboard()
        .environmentObject(AuthenticationManager())
}
