//
//  ContentView.swift
//  Ordus App code V1
//
//  Created by jensen hancock on 16/9/2025.
//

import SwiftUI
import LucideIcons

struct ContentView: View {
    private let horizontalPadding: CGFloat = 20
    private let sectionSpacing: CGFloat = 24
    @State private var selectedArticle: Article?
    @State private var selectedTab: BottomTab = .home
    @StateObject private var blocksStore = BlocksStore()
    @State private var selectedTimeZone: TimeZone = TimeZone.current
    @State private var showingTimeZoneSelector = false
    @State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    @EnvironmentObject var authManager: AuthenticationManager
    
    private var headerTitle: String {
        return "ORDUS" // Always show ORDUS on all pages
    }
    
    private var showExploreSubtitle: Bool {
        return selectedTab == .health
    }
    
    private var showHealthSubtitle: Bool {
        return selectedTab == .grid
    }
    
    private var showBlocksSubtitle: Bool {
        return selectedTab == .profile
    }
    
    private var showChatsSubtitle: Bool {
        return selectedTab == .chat
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            VStack(spacing: 0) {
                OrdusHeader(title: headerTitle, showExploreSubtitle: showExploreSubtitle, showHealthSubtitle: showHealthSubtitle, showBlocksSubtitle: showBlocksSubtitle, showChatsSubtitle: showChatsSubtitle)
                    .environmentObject(authManager)
                    .background(Color.white)
                    .zIndex(1)
                
                Group {
                    switch selectedTab {
                    case .health:
                        ExploreScreen()
                    case .grid:
                        HealthView()
                    case .home:
                        ScrollView(showsIndicators: false) {
                            VStack(alignment: .leading, spacing: sectionSpacing) {
                                ProjectCard()
                                articlesSection(title: "Learn", articles: sampleArticles)
                                Spacer(minLength: 80)
                            }
                            .padding(.horizontal, horizontalPadding)
                            .padding(.top, 24)
                            .padding(.bottom, 100)
                        }
                    case .chat:
                        MessagesView(chats: ContentView.sampleChatsStatic)
                    case .profile:
                        BlocksView(store: blocksStore)
                    }
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            tabBar
                }
                .background(Color.white)
                .environmentObject(blocksStore)
                .onAppear { blocksStore.seedDailyDefaultsIfNeeded() }
                .onReceive(timer) { _ in
                    // Timer updates automatically trigger view refresh
                }
        .sheet(item: $selectedArticle) { article in
            ArticleDetailView(article: article)
        }
        .sheet(isPresented: $showingTimeZoneSelector) {
            TimeZoneSelectorView(selectedTimeZone: $selectedTimeZone)
        }
    }

    // MARK: - Messages UI
    private struct Chat: Identifiable {
        let id = UUID()
        let name: String
        let preview: String
        let time: String
    }

    private var sampleChats: [Chat] {
        [
            Chat(name: "Ava", preview: "Let's meet at 3?", time: "2m"),
            Chat(name: "Noah", preview: "Sent the files.", time: "12m"),
            Chat(name: "Mia", preview: "Nice work on Blocks!", time: "1h"),
            Chat(name: "Liam", preview: "👍", time: "3h"),
            Chat(name: "Zoe", preview: "Talk tomorrow?", time: "Yesterday")
        ]
    }

    private struct MessagesView: View {
        let chats: [Chat]
        var body: some View {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // Empty content for now - just white space
                    Spacer(minLength: 200)
                }
                .padding(.horizontal, 20)
                .padding(.top, 24)
                .padding(.bottom, 100)
            }
            .background(Color.white)
        }
    }

    // Static copy to allow inner view access without capturing self
    private static var sampleChatsStatic: [Chat] = [
        Chat(name: "Ava", preview: "Let's meet at 3?", time: "2m"),
        Chat(name: "Noah", preview: "Sent the files.", time: "12m"),
        Chat(name: "Mia", preview: "Nice work on Blocks!", time: "1h"),
        Chat(name: "Liam", preview: "👍", time: "3h"),
        Chat(name: "Zoe", preview: "Talk tomorrow?", time: "Yesterday")
    ]

    // MARK: - Blocks (Calendar tab)
    final class BlocksStore: ObservableObject {
        @Published var blocks: [Block] = []
        @Published var mustDoBlock: Block = Block(title: "Must DO's", allocatedMinutes: 30)
        @Published var workBlock: Block = Block(title: "Work", allocatedMinutes: 120)
        private let lastSeedKey = "blocks_last_daily_seed"

        func seedDailyDefaultsIfNeeded() {
            let formatter = DateFormatter()
            formatter.calendar = Calendar(identifier: .gregorian)
            formatter.dateFormat = "yyyy-MM-dd"
            let today = formatter.string(from: Date())

            let defaults = UserDefaults.standard
            let last = defaults.string(forKey: lastSeedKey)
            guard last != today else { return }

            // Seed defaults once per day
            if !blocks.contains(where: { $0.title == "Housekeeping" }) {
                blocks.append(Block(title: "Housekeeping", allocatedMinutes: 30))
            }
            if !blocks.contains(where: { $0.title == "Work" }) {
                blocks.append(Block(title: "Work", allocatedMinutes: 120))
            }

            defaults.set(today, forKey: lastSeedKey)
        }

        func addBlock(title: String, allocatedMinutes: Int) {
            let block = Block(title: title, allocatedMinutes: allocatedMinutes)
            blocks.append(block)
        }
    }

    struct Block: Identifiable {
        let id = UUID()
        var title: String
        var allocatedMinutes: Int
        var tasks: [TaskItem] = []
        var startedAt: Date? = nil
        var elapsedSeconds: Int = 0

        mutating func start() { startedAt = Date() }
        mutating func stop() {
            if let startedAt { elapsedSeconds += Int(Date().timeIntervalSince(startedAt)) }
            self.startedAt = nil
        }
        var isRunning: Bool { startedAt != nil }
        var progress: Double {
            let total = max(1, allocatedMinutes * 60)
            let running = startedAt.map { elapsedSeconds + Int(Date().timeIntervalSince($0)) } ?? elapsedSeconds
            return min(1.0, Double(running) / Double(total))
        }
    }

    struct TaskItem: Identifiable {
        let id = UUID()
        var title: String
        var done: Bool = false
    }

    private struct BlocksView: View {
        @ObservedObject var store: BlocksStore
        @State private var timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
        @State private var showingAdd = false
        @State private var newTitle = ""
        @State private var newMinutes = 50
        @State private var selectedDate = Date()

        var body: some View {
            NavigationView {
                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Date Picker
                        DatePickerView(selectedDate: $selectedDate, timeZone: TimeZone.current)
                            .padding(.horizontal, 20)
                            .padding(.top, 24)
                        
                        // Project Card
                        ProjectCard()
                            .padding(.horizontal, 20)
                        
                        // User Created Blocks
                        if !store.blocks.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Your Blocks")
                                    .font(.system(size: 18, weight: .semibold))
                                    .padding(.horizontal, 20)
                                
                                ForEach($store.blocks) { $block in
                                    BlockRow(block: $block)
                                        .padding(.horizontal, 20)
                                }
                            }
                        }
                        
                        Spacer(minLength: 100)
                    }
                }
                .background(Color.white)
            }
            .sheet(isPresented: $showingAdd) {
                NavigationView {
                    Form {
                        TextField("Title", text: $newTitle)
                        Stepper(value: $newMinutes, in: 10...240, step: 5) {
                            Text("Allocated: \(newMinutes) min")
                        }
                    }
                    .navigationTitle("New Block")
                    .toolbar {
                        ToolbarItem(placement: .cancellationAction) { Button("Cancel") { showingAdd = false } }
                        ToolbarItem(placement: .confirmationAction) {
                            Button("Add") {
                                store.addBlock(title: newTitle.isEmpty ? "Untitled" : newTitle, allocatedMinutes: newMinutes)
                                newTitle = ""; newMinutes = 50; showingAdd = false
                            }
                        }
                    }
                }
            }
        }
    }

    private struct DefaultBlockRow: View {
        @State private var title: String
        let subtitle: String
        let gradient: LinearGradient
        @Binding var tasks: [TaskItem]
        @Binding var block: Block
        @State private var newInlineTask = ""
        @State private var showDetail = false
        @State private var allocatedMinutes = 30
        @State private var isRunning = false
        @State private var remainingSeconds = 0
        @State private var timer: Timer?
        @State private var startedAt: Date?
        @State private var remainingBaselineAtStart: Int = 0
        @State private var isEditingTitle = false
        @State private var editableTitle = ""
        
        init(title: String, subtitle: String, gradient: LinearGradient, tasks: Binding<[TaskItem]>, block: Binding<Block>) {
            self._title = State(initialValue: title)
            self.subtitle = subtitle
            self.gradient = gradient
            self._tasks = tasks
            self._block = block
        }
        
        private func addTask() {
            guard !newInlineTask.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
            tasks.append(TaskItem(title: newInlineTask.trimmingCharacters(in: .whitespacesAndNewlines)))
            newInlineTask = ""
        }
        
        private func startTimer() {
            if !isRunning {
                startedAt = Date()
                // If resuming, continue from current remainingSeconds; otherwise start from full allocation
                if remainingSeconds > 0 {
                    remainingBaselineAtStart = remainingSeconds
                } else {
                    remainingBaselineAtStart = max(0, allocatedMinutes * 60)
                    remainingSeconds = remainingBaselineAtStart
                }
                isRunning = true
                block.start() // Start the block timer
                updateRemainingFromStart()
                timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
                    updateRemainingFromStart()
                }
            }
        }
        
        private func stopTimer() {
            isRunning = false
            block.stop() // Stop the block timer
            timer?.invalidate()
            timer = nil
            startedAt = nil
        }
        
        private func updateRemainingFromStart() {
            guard let startedAt else { return }
            let elapsed = max(0, Int(Date().timeIntervalSince(startedAt)))
            remainingSeconds = max(0, remainingBaselineAtStart - elapsed)
            if remainingSeconds == 0 { stopTimer() }
        }

        private var progress: Double {
            let totalSeconds = allocatedMinutes * 60
            return totalSeconds > 0 ? Double(remainingSeconds) / Double(totalSeconds) : 0
        }
        
        private var timeString: String {
            let minutes = remainingSeconds / 60
            let seconds = remainingSeconds % 60
            return String(format: "%02d:%02d", minutes, seconds)
        }

        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                
                // Connected gradient block and timer controls
                VStack(spacing: 0) {
                    // Header with gradient background
                    ZStack(alignment: .topLeading) {
                        gradient
                            .frame(height: 120)
                            .frame(maxWidth: .infinity)
                            .clipped()
                        
                        
                        VStack(alignment: .leading, spacing: 8) {
                            // Title at the top
                            HStack(spacing: 8) {
                                if isEditingTitle {
                                    TextField("Title", text: $editableTitle)
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white)
                                        .textFieldStyle(PlainTextFieldStyle())
                                        .background(Color.clear)
                                        .onSubmit {
                                            title = editableTitle
                                            isEditingTitle = false
                                        }
                                } else {
                                    Text(title)
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white)
                                }
                                
                                if isEditingTitle {
                                    Button(action: {
                                        title = editableTitle
                                        isEditingTitle = false
                                    }) {
                                        Image(systemName: "checkmark")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(.white)
                                    }
                                } else {
                                    Button(action: {
                                        isEditingTitle = true
                                        editableTitle = title
                                    }) {
                                        Image(systemName: "pencil")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(.white.opacity(0.8))
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.top, 16)
                            
                            Spacer()
                        }
                    }
                    
                    // Timer controls connected to gradient block
                    HStack(spacing: 8) {
                        // Time allocation stepper
                        HStack(spacing: 4) {
                            Button("-") {
                                if allocatedMinutes > 5 {
                                    allocatedMinutes -= 5
                                }
                            }
                            .buttonStyle(.bordered)
                            .font(.system(size: 12))
                            .frame(width: 24, height: 24)
                            
                            Text("\(allocatedMinutes)m")
                                .font(.system(size: 12, weight: .medium))
                                .frame(minWidth: 30)
                            
                            Button("+") {
                                if allocatedMinutes < 240 {
                                    allocatedMinutes += 5
                                }
                            }
                            .buttonStyle(.bordered)
                            .font(.system(size: 12))
                            .frame(width: 24, height: 24)
                        }
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                        
                        // Start/Stop button
                        Button(isRunning ? "Stop" : (remainingSeconds > 0 ? "Resume" : "Start")) {
                            if isRunning {
                                stopTimer()
                            } else {
                                startTimer()
                            }
                        }
                        .buttonStyle(.bordered)
                        .font(.system(size: 12))
                        .background(isRunning ? Color.red : Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                        
                        Spacer(minLength: 0)
                        
                        // Timer display on the right
                        VStack(spacing: 2) {
                            Text("\(remainingSeconds / 60):\(String(format: "%02d", remainingSeconds % 60))")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundColor(.black)
                            
                            Text("remaining")
                                .font(.system(size: 8, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(6)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .background(Color.white)
                }
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.black.opacity(0.06), lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
            }
            .padding(.vertical, 6)
            .onDisappear {
                stopTimer()
            }
            .onChange(of: allocatedMinutes) { _, _ in
                if isRunning {
                    // Preserve current remaining when allocation changes mid-run
                    if let startedAt {
                        let elapsed = max(0, Int(Date().timeIntervalSince(startedAt)))
                        remainingBaselineAtStart = remainingSeconds + elapsed
                    }
                } else {
                    // If paused, cap remaining to new total if needed
                    remainingSeconds = min(remainingSeconds, max(0, allocatedMinutes * 60))
                }
            }
        }
    }

    private struct DefaultBlockDetailView: View {
        let title: String
        @Binding var tasks: [TaskItem]
        @State private var newTaskTitle = ""
        @State private var editingTaskIndex: Int? = nil
        @State private var editingTaskTitle = ""
        
        private func addTask() {
            guard !newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
            tasks.append(TaskItem(title: newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)))
            newTaskTitle = ""
        }
        
        private func deleteTask(at indexSet: IndexSet) {
            tasks.remove(atOffsets: indexSet)
        }
        
        private func startEditingTask(at index: Int) {
            editingTaskIndex = index
            editingTaskTitle = tasks[index].title
        }
        
        private func saveEditingTask() {
            guard let index = editingTaskIndex else { return }
            if !editingTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                tasks[index].title = editingTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
            }
            editingTaskIndex = nil
            editingTaskTitle = ""
        }
        
        private func cancelEditingTask() {
            editingTaskIndex = nil
            editingTaskTitle = ""
        }

        var body: some View {
            NavigationView {
                List {
                    Section(header: Text("Tasks")) {
                        ForEach(tasks.indices, id: \.self) { idx in
                            HStack(spacing: 10) {
                                Image(systemName: tasks[idx].done ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(tasks[idx].done ? .green : .secondary)
                                
                                if editingTaskIndex == idx {
                                    TextField("Task name", text: $editingTaskTitle)
                                        .textFieldStyle(RoundedBorderTextFieldStyle())
                                        .onSubmit {
                                            saveEditingTask()
                                        }
                                        .onChange(of: editingTaskTitle) { _, newValue in
                                            // Auto-save when text changes and is not empty
                                            if !newValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                                tasks[idx].title = newValue.trimmingCharacters(in: .whitespacesAndNewlines)
                                            }
                                        }
                                        .onTapGesture {
                                            // Save when tapping outside the text field
                                            saveEditingTask()
                                        }
                                } else {
                                    Text(tasks[idx].title)
                                        .strikethrough(tasks[idx].done, color: .secondary)
                                        .foregroundStyle(tasks[idx].done ? .secondary : .primary)
                                }
                                
                                Spacer()
                                
                                if editingTaskIndex == idx {
                                    Button("Cancel") {
                                        cancelEditingTask()
                                    }
                                    .buttonStyle(.bordered)
                                    .font(.system(size: 12))
                                } else {
                                    Button("Edit") {
                                        startEditingTask(at: idx)
                                    }
                                    .buttonStyle(.bordered)
                                    .font(.system(size: 12))
                                }
                            }
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if editingTaskIndex != idx {
                                    tasks[idx].done.toggle()
                                }
                            }
                        }
                        .onDelete(perform: deleteTask)
                        
                        HStack {
                            TextField("New task", text: $newTaskTitle)
                                .onSubmit {
                                    addTask()
                                }
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            Button("Add") {
                                addTask()
                            }
                        }
                    }
                }
                .navigationTitle(title)
            .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                    EditButton()
                    }
                }
            }
        }
    }

    private struct BlockRow: View {
        @Binding var block: Block
        @State private var showDetail = false
        @State private var newInlineTask = ""

        var body: some View {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text(block.title)
                        .font(.system(size: 16, weight: .semibold))
                    Spacer()
                    Text("\(block.allocatedMinutes)m")
                        .foregroundColor(.secondary)
                }

                ProgressView(value: block.progress)
                    .progressViewStyle(.linear)

                HStack(spacing: 12) {
                    Button(block.isRunning ? "Stop" : "Start") {
                        if block.isRunning { block.stop() } else { block.start() }
                    }
                    .buttonStyle(.borderedProminent)

                    Spacer()
                    Button("Manage") { showDetail = true }
                        .buttonStyle(.bordered)
                }

                VStack(alignment: .leading, spacing: 8) {
                    ForEach(block.tasks.indices, id: \.self) { idx in
                        HStack(spacing: 10) {
                            Image(systemName: block.tasks[idx].done ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(block.tasks[idx].done ? .green : .secondary)
                            Text(block.tasks[idx].title)
                                .strikethrough(block.tasks[idx].done, color: .secondary)
                                .foregroundStyle(block.tasks[idx].done ? .secondary : .primary)
                            Spacer()
                        }
                        .contentShape(Rectangle())
                        .onTapGesture { block.tasks[idx].done.toggle() }
                    }

                    HStack(spacing: 8) {
                        TextField("New task", text: $newInlineTask)
                            .onSubmit {
                                guard !newInlineTask.isEmpty else { return }
                                block.tasks.append(TaskItem(title: newInlineTask))
                                newInlineTask = ""
                            }
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        Button("Add") {
                            guard !newInlineTask.isEmpty else { return }
                            block.tasks.append(TaskItem(title: newInlineTask))
                            newInlineTask = ""
                        }
                    }
                }
                .padding(10)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(Color.white)
                        .shadow(color: Color.black.opacity(0.05), radius: 6, x: 0, y: 3)
                )
            }
            .padding(.vertical, 6)
            .sheet(isPresented: $showDetail) {
                BlockDetailView(block: $block)
            }
        }
    }

    private struct BlockDetailView: View {
        @Binding var block: Block
        @State private var newTaskTitle = ""

        var body: some View {
            NavigationView {
                List {
                    Section(header: Text("Tasks")) {
                        ForEach($block.tasks) { $task in
                            HStack {
                                Image(systemName: task.done ? "checkmark.circle.fill" : "circle")
                                    .foregroundColor(task.done ? .green : .secondary)
                                Text(task.title)
                                Spacer()
                            }
                            .contentShape(Rectangle())
                            .onTapGesture { task.done.toggle() }
                        }
                        HStack {
                            TextField("New task", text: $newTaskTitle)
                                .onSubmit {
                                    guard !newTaskTitle.isEmpty else { return }
                                    block.tasks.append(TaskItem(title: newTaskTitle))
                                    newTaskTitle = ""
                                }
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                            Button("Add") {
                                guard !newTaskTitle.isEmpty else { return }
                                block.tasks.append(TaskItem(title: newTaskTitle))
                                newTaskTitle = ""
                            }
                        }
                    }

                    Section(header: Text("Time")) {
                        Stepper(value: $block.allocatedMinutes, in: 10...240, step: 5) {
                            Text("Allocated: \(block.allocatedMinutes) min")
                        }
                    }
                }
                .navigationTitle(block.title)
                .toolbar {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button(block.isRunning ? "Stop" : "Start") {
                            if block.isRunning { block.stop() } else { block.start() }
                        }
                    }
                }
            }
        }
    }


    private func formatWorkTimer() -> String {
        let workBlock = blocksStore.workBlock
        let elapsed = workBlock.elapsedSeconds + (workBlock.startedAt.map { Int(Date().timeIntervalSince($0)) } ?? 0)
        let remaining = max(0, workBlock.allocatedMinutes * 60 - elapsed)
        
        let minutes = remaining / 60
        let seconds = remaining % 60
        
        return String(format: "%02d:%02d", minutes, seconds)
    }
    
private struct ProjectCard: View {
    @EnvironmentObject var blocksStore: BlocksStore
    
    private var completionPercentage: Double {
        let workBlock = blocksStore.workBlock
        let totalTasks = workBlock.tasks.count
        guard totalTasks > 0 else { return 0.0 }
        
        let completedTasks = workBlock.tasks.filter { $0.done }.count
        return Double(completedTasks) / Double(totalTasks)
    }
    
    var body: some View {
            VStack(alignment: .leading, spacing: 16) {
                // Project Title and Subtitle
                VStack(alignment: .leading, spacing: 4) {
                    Text("OCT. 7")
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Text("see tasks for today...")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.secondary)
                }
                
                // Participants and Progress
                HStack {
                    // Participants Section
                    HStack(spacing: -8) {
                        ForEach(0..<5, id: \.self) { index in
                            let categoryIcons = ["briefcase.fill", "heart.fill", "book.fill", "pencil.and.outline", "star.fill"]
                            let categoryColors: [Color] = [.blue, .red, .green, .orange, .purple]
                            
                            Circle()
                                .fill(categoryColors[index].opacity(0.2))
                                .frame(width: 32, height: 32)
                                .overlay(
                                    Circle()
                                        .stroke(Color.white, lineWidth: 2)
                                )
                                .overlay(
                                    Image(systemName: categoryIcons[index])
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundColor(categoryColors[index])
                                )
                        }
                    }
                    
                    Spacer()
                    
                        // Circular Progress Indicator
                        ZStack {
                            Circle()
                                .stroke(Color.gray.opacity(0.2), lineWidth: 6)
                                .frame(width: 60, height: 60)
                            
                            Circle()
                                .trim(from: 0, to: CGFloat(completionPercentage))
                                .stroke(Color.blue, style: StrokeStyle(lineWidth: 6, lineCap: .round))
                                .frame(width: 60, height: 60)
                                .rotationEffect(.degrees(-90))
                            
                            Text("\(Int(completionPercentage * 100))%")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.blue)
                        }
                }
            }
            .padding(20)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 4)
            )
        }
    }
    
    private var statsCard: some View {
        VStack(spacing: 0) {
            // Information Section
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Image(systemName: "calendar")
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.7))
                            Text("October, Friday 4")
                                .font(.system(size: 20, weight: .bold))
                                .foregroundColor(.white)
                        }
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(formatWorkTimer())
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.white)
                    }
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            
            // Action Buttons Section
            VStack(spacing: 12) {
                HStack(spacing: 12) {
                    Button(action: {}) {
                        Text("Out for Lunch")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.blue)
                            )
                    }
                    
                    Button(action: {}) {
                        Text("Out for Break")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.gray.opacity(0.3))
                            )
                    }
                }
                
                Button(action: {}) {
                    HStack {
                        Image(systemName: "clock.arrow.circlepath")
                            .font(.system(size: 16))
                            .foregroundColor(.red)
                        Text("Clock Out")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.red)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(Color.gray.opacity(0.3))
                    )
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 20)
        }
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color(red: 0.15, green: 0.15, blue: 0.15))
                .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 10)
        )
    }

    private func stat(number: String, label: String) -> some View {
        VStack(spacing: 6) {
            Text(number)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.white)
            Text(label)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(.white.opacity(0.7))
        }
    }

    private func blocksSection(title: String, artworks: [Artwork]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                Rectangle()
                    .fill(Color.cyan)
                    .frame(width: 60, height: 3)
                    .cornerRadius(1.5)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(artworks) { artwork in
                        ArtworkCardView(artwork: artwork)
                            .frame(width: 160)
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }

    private func artworksSection(title: String, artworks: [Artwork]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                Rectangle()
                    .fill(Color.cyan)
                    .frame(width: 60, height: 3)
                    .cornerRadius(1.5)
                    .offset(y: 6)
                Spacer()
            }

            LazyVGrid(columns: [GridItem(.flexible(), spacing: 16), GridItem(.flexible())], spacing: 16) {
                ForEach(artworks) { artwork in
                    ArtworkCardView(artwork: artwork)
                }
            }
        }
    }

    private func articlesSection(title: String, articles: [Article]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(.system(size: 18, weight: .semibold))
                Rectangle()
                    .fill(Color.cyan)
                    .frame(width: 60, height: 3)
                    .cornerRadius(1.5)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(articles) { article in
                        ArticleCardView(article: article)
                            .frame(width: 160)
                            .onTapGesture { selectedArticle = article }
                    }
                }
                .padding(.horizontal, 4)
            }
        }
    }

    private var tabBar: some View {
        HStack(spacing: 12) {
            tabIcon(.grid, lucideIcon: Lucide.salad)
            tabIcon(.health, lucideIcon: Lucide.layoutGrid)
            tabIcon(.home, lucideIcon: Lucide.house)
            tabIcon(.profile, lucideIcon: Lucide.calendarRange)
            tabIcon(.chat, lucideIcon: Lucide.send)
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

    private struct ExploreScreen: View {
        @State private var showNotes = false
        @State private var showPortals = false
        @State private var showHistory = false
        @State private var showBookmarks = false
        @State private var showContent = false
        @State private var showLearn = false
        
        var body: some View {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    // AI Banner at top
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(LinearGradient(colors: [.black, .gray], startPoint: .topLeading, endPoint: .bottomTrailing))
                        .frame(height: 120)
                        .overlay(
                            HStack(spacing: 12) {
                                Image(systemName: "brain.head.profile")
                                    .font(.system(size: 32, weight: .semibold))
                                    .foregroundColor(.white)
                                    .shadow(color: Color.black.opacity(0.25), radius: 6, x: 0, y: 3)
                                VStack(alignment: .leading, spacing: 6) {
                                    Text("Stara AI")
                                        .font(.system(size: 18, weight: .semibold))
                                        .foregroundColor(.white)
                                    Text("Personal suggestions and insights")
                                        .font(.system(size: 12))
                                        .foregroundColor(.white.opacity(0.85))
                                }
                                Spacer()
                                Text("Coming Soon")
                                    .font(.system(size: 12, weight: .semibold))
                                    .foregroundColor(.white)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(Capsule().fill(Color.purple))
                            }
                            .padding(16)
                        )
                        .padding(.horizontal, 20)
                        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)

                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 16),
                        GridItem(.flexible(), spacing: 16)
                    ], spacing: 16) {
                        miniAppTile(title: "Notes", systemName: "note.text", colors: [.indigo, .blue]) { showNotes = true }
                        miniAppTile(title: "Learn", systemName: "book.fill", colors: [.teal, .cyan]) { showLearn = true }
                        miniAppTile(title: "History", systemName: "clock.arrow.circlepath", colors: [.orange, .red]) { showHistory = true }
                        miniAppTile(title: "Bookmarks", systemName: "bookmark.fill", colors: [.blue, .indigo]) { showBookmarks = true }
                        miniAppTile(title: "Content", systemName: "chart.bar.fill", colors: [.green, .mint]) { showContent = true }
                        miniAppTile(title: "Portals", systemName: "square.grid.3x3", colors: [.purple, .pink]) { showPortals = true }
                    }
                    .padding(.horizontal, 20)
                    
                    Spacer(minLength: 100)
                }
            }
            .padding(.top, 24)
            .sheet(isPresented: $showNotes) { NotesView() }
            .sheet(isPresented: $showPortals) { PortalsView() }
            .sheet(isPresented: $showHistory) { HistoryView() }
            .sheet(isPresented: $showBookmarks) { BookmarksView() }
            .sheet(isPresented: $showContent) { ContentCameraView() }
            .sheet(isPresented: $showLearn) { LearnView() }
            .background(Color.white)
        }
        
        private func miniAppTile(title: String, systemName: String, colors: [Color], action: @escaping () -> Void) -> some View {
            Button(action: action) {
                RoundedRectangle(cornerRadius: 16)
                    .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                    .frame(height: 120)
                    .overlay(
                        VStack(spacing: 8) {
                            Image(systemName: systemName)
                                .font(.system(size: 28, weight: .semibold))
                                .foregroundColor(.white)
                                .shadow(color: Color.black.opacity(0.2), radius: 4, x: 0, y: 2)
                            Text(title)
                                .font(.system(size: 16, weight: .semibold))
                                .foregroundColor(.white)
                        }
                    )
            }
            .buttonStyle(.plain)
        }
    }

    private func tabIcon(_ tab: BottomTab, systemName: String) -> some View {
        let isSelected = selectedTab == tab
        let isHome = tab == .home
        
        return Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                selectedTab = tab
            }
        }) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isSelected && isHome ? Color.blue.opacity(0.1) : 
                      isSelected ? Color.blue.opacity(0.1) : Color.clear)
                .frame(width: isSelected ? 50 : 42, height: isSelected ? 50 : 42)
                .overlay(
                    Image(systemName: systemName)
                        .font(.system(size: isSelected ? 20 : 18, weight: .medium))
                        .foregroundColor(isSelected && isHome ? .white : 
                                       isSelected ? .blue.opacity(0.7) : .secondary)
                )
                .scaleEffect(isSelected ? 1.1 : 1.0)
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isSelected)
    }
    
    private func tabIcon(_ tab: BottomTab, lucideIcon: UIImage) -> some View {
        let isSelected = selectedTab == tab
        let isHome = tab == .home
        
        return Button(action: {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                selectedTab = tab
            }
        }) {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .fill(isSelected && isHome ? Color.blue.opacity(0.1) : 
                      isSelected ? Color.blue.opacity(0.1) : Color.clear)
                .frame(width: isSelected ? 50 : 42, height: isSelected ? 50 : 42)
                .overlay(
                    Image(uiImage: lucideIcon)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: isSelected ? 24 : 22, height: isSelected ? 24 : 22)
                        .foregroundColor(isSelected && isHome ? .blue.opacity(0.7) : 
                                       isSelected ? .blue : .secondary)
                )
                .scaleEffect(isSelected ? 1.1 : 1.0)
        }
        .buttonStyle(.plain)
        .animation(.spring(response: 0.3, dampingFraction: 0.8), value: isSelected)
    }
}

private struct HealthView: View {
    enum HealthTag: String, CaseIterable {
        case self_ = "Self"
        case exercise = "Exercise"
        case food = "Food"
        case sleep = "Sleep"
    }
    
    @State private var selectedTag: HealthTag = .self_
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Tag selector
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(HealthTag.allCases, id: \.self) { tag in
                            TagButton(
                                title: tag.rawValue,
                                isSelected: selectedTag == tag,
                                action: { selectedTag = tag }
                            )
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 16)
                }
                .background(Color.white)
                
                // Content based on selected tag
                ScrollView {
                    VStack(spacing: 20) {
                        switch selectedTag {
                        case .self_:
                            SelfSection()
                        case .exercise:
                            ExerciseSection()
                        case .food:
                            FoodSection()
                        case .sleep:
                            SleepSection()
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.vertical, 20)
                    .padding(.bottom, 100)
                }
                .padding(.top, 24)
            }
        }
    }
}

private struct TagButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15, weight: isSelected ? .semibold : .medium))
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.blue : Color(uiColor: .systemGray5))
                )
        }
        .buttonStyle(.plain)
    }
}

private struct ExerciseSection: View {
    @State private var minutes: Int = 0
    @State private var type: String = "Workout"
    @State private var notes: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Exercise Session")
                .font(.system(size: 24, weight: .bold))
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Duration")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                Stepper(value: $minutes, in: 0...300, step: 5) {
                    Text("\(minutes) minutes")
                        .font(.system(size: 16))
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Type")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                TextField("Workout type", text: $type)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Notes")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                TextField("How did it go?", text: $notes, axis: .vertical)
                    .lineLimit(3, reservesSpace: true)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            Button(action: {}) {
                Text("Save Session")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
    }
}

private struct FoodSection: View {
    @State private var mealType: String = "Breakfast"
    @State private var description: String = ""
    @State private var calories: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Food Log")
                .font(.system(size: 24, weight: .bold))
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Meal")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                TextField("Meal type", text: $mealType)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Description")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                TextField("What did you eat?", text: $description, axis: .vertical)
                    .lineLimit(3, reservesSpace: true)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Calories (optional)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                TextField("Estimated calories", text: $calories)
                    .keyboardType(.numberPad)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            Button(action: {}) {
                Text("Save Meal")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
    }
}

private struct SelfSection: View {
    @State private var mood: String = ""
    @State private var energy: Int = 5
    @State private var notes: String = ""
    @State private var gratitude: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Self Care")
                .font(.system(size: 24, weight: .bold))
            
            VStack(alignment: .leading, spacing: 12) {
                Text("How are you feeling?")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                TextField("Mood", text: $mood)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Energy Level")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                HStack(spacing: 12) {
                    Text("Low")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Slider(value: Binding(
                        get: { Double(energy) },
                        set: { energy = Int($0) }
                    ), in: 1...10, step: 1)
                    Text("High")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                
                Text("Level: \(energy)/10")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.blue)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Gratitude")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                TextField("What are you grateful for?", text: $gratitude, axis: .vertical)
                    .lineLimit(2, reservesSpace: true)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Notes")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                TextField("Any thoughts or reflections?", text: $notes, axis: .vertical)
                    .lineLimit(4, reservesSpace: true)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            Button(action: {}) {
                Text("Save Entry")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
    }
}

private struct SleepSection: View {
    @State private var sleepHours: Double = 7.0
    @State private var quality: Int = 5
    @State private var bedtime: String = ""
    @State private var wakeTime: String = ""
    @State private var notes: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Sleep Log")
                .font(.system(size: 24, weight: .bold))
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Hours of Sleep")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                HStack(spacing: 12) {
                    Text("0h")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Slider(value: $sleepHours, in: 0...12, step: 0.5)
                    Text("12h")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                
                Text(String(format: "%.1f hours", sleepHours))
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.blue)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Sleep Quality")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                HStack(spacing: 12) {
                    Text("Poor")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                    Slider(value: Binding(
                        get: { Double(quality) },
                        set: { quality = Int($0) }
                    ), in: 1...10, step: 1)
                    Text("Great")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.white)
                .cornerRadius(12)
                
                Text("Quality: \(quality)/10")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.blue)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Bedtime")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                TextField("e.g., 11:00 PM", text: $bedtime)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Wake Time")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                TextField("e.g., 7:00 AM", text: $wakeTime)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Notes")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)
                TextField("How did you sleep?", text: $notes, axis: .vertical)
                    .lineLimit(3, reservesSpace: true)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(12)
            }
            
            Button(action: {}) {
                Text("Save Sleep Log")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
    }
}

private struct NotesView: View {
    @State private var text: String = ""
    var body: some View {
        NavigationView {
            TextEditor(text: $text)
                .padding()
                .navigationTitle("Notes")
        }
    }
}

private struct PortalsView: View {
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Portals")) {
                    Text("To be configured")
                        .foregroundColor(.secondary)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Portals")
        }
    }
}

private struct HistoryView: View {
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Recent Activity")) {
                    Text("No recent activity")
                        .foregroundColor(.secondary)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("History")
        }
    }
}

private struct BookmarksView: View {
    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Saved Items")) {
                    Text("No bookmarks yet")
                        .foregroundColor(.secondary)
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Bookmarks")
        }
    }
}

private struct LearnView: View {
    @State private var selectedCategory: LearnCategory = .all
    @State private var searchText = ""
    
    private let learnCategories: [LearnCategory] = [.all, .productivity, .creativity, .focus, .habits]
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header with title and search bar
                HStack(spacing: 12) {
                    Text("Learn")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.primary)
                    
                    Spacer()
                    
                    SearchBar(text: $searchText)
                        .frame(maxWidth: 200)
                }
                .padding(.horizontal, 16)
                .padding(.top, 20)
                .padding(.bottom, 20)
                
                // Category filter
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(learnCategories, id: \.self) { category in
                            CategoryButton(
                                title: category.displayName,
                                isSelected: selectedCategory == category,
                                action: { selectedCategory = category }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 16)
                
                // Content - Uniform grid layout
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 12),
                        GridItem(.flexible(), spacing: 12)
                    ], spacing: 16) {
                        ForEach(filteredArticles) { article in
                            CompactArticleCard(article: article)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 100)
                }
            }
            .background(Color.white)
        }
    }
    
    private var filteredArticles: [LearnArticle] {
        let articles = LearnArticle.sampleArticles
        
        var filtered = articles
        
        // Filter by category
        if selectedCategory != .all {
            filtered = filtered.filter { $0.category == selectedCategory }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            filtered = filtered.filter { article in
                article.title.localizedCaseInsensitiveContains(searchText) ||
                article.subtitle.localizedCaseInsensitiveContains(searchText) ||
                article.tags.contains { $0.localizedCaseInsensitiveContains(searchText) }
            }
        }
        
        return filtered
    }
}

private enum LearnCategory: CaseIterable {
    case all, productivity, creativity, focus, habits
    
    var displayName: String {
        switch self {
        case .all: return "All"
        case .productivity: return "Productivity"
        case .creativity: return "Creativity"
        case .focus: return "Focus"
        case .habits: return "Habits"
        }
    }
}

private struct CategoryButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(isSelected ? .white : .primary)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(isSelected ? Color.blue : Color.white)
                        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                )
        }
        .buttonStyle(.plain)
    }
}

private struct LearnArticle: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let readTime: String
    let category: LearnCategory
    let tags: [String]
    let gradient: LinearGradient
    let content: String
    
    static let sampleArticles: [LearnArticle] = [
        LearnArticle(
            title: "5 Habits to Unlock Creativity",
            subtitle: "Practical ways to spark ideas daily",
            readTime: "6 min read",
            category: .creativity,
            tags: ["creativity", "habits", "ideas"],
            gradient: LinearGradient(colors: [.orange, .pink], startPoint: .topLeading, endPoint: .bottomTrailing),
            content: "Discover five actionable habits to consistently generate creative ideas: morning mind-dumps, constraint sprints, remix sessions, mindful walks, and daily ship rituals. Each habit includes a 10-minute starter exercise you can apply today."
        ),
        LearnArticle(
            title: "Beat Procrastination with 10-Minute Wins",
            subtitle: "A micro-commitment framework",
            readTime: "4 min read",
            category: .productivity,
            tags: ["productivity", "procrastination", "habits"],
            gradient: LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing),
            content: "Use the 10-minute win to break inertia. Learn how to define a smallest next step, set a visible timer, remove friction, and reward closure so momentum compounds throughout your day."
        ),
        LearnArticle(
            title: "Focus Stacks: Manage Energy, Not Time",
            subtitle: "Design deep-work blocks",
            readTime: "8 min read",
            category: .focus,
            tags: ["focus", "deep work", "energy"],
            gradient: LinearGradient(colors: [.mint, .teal], startPoint: .topLeading, endPoint: .bottomTrailing),
            content: "Structure your day into focus stacks: 50 minutes deep work + 10 minutes reset. We cover environment priming, attention cues, and reflection prompts that keep you in flow."
        ),
        LearnArticle(
            title: "Build Confidence Through Reps",
            subtitle: "Volume > perfection",
            readTime: "5 min read",
            category: .habits,
            tags: ["confidence", "practice", "growth"],
            gradient: LinearGradient(colors: [.indigo, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing),
            content: "Confidence is a byproduct of repeated exposure. Learn a simple weekly plan to rack up deliberate practice reps with tight feedback loops and low stakes."
        ),
        LearnArticle(
            title: "The Pomodoro Technique Reimagined",
            subtitle: "Beyond 25-minute blocks",
            readTime: "7 min read",
            category: .productivity,
            tags: ["pomodoro", "time management", "focus"],
            gradient: LinearGradient(colors: [.red, .orange], startPoint: .topLeading, endPoint: .bottomTrailing),
            content: "Explore advanced Pomodoro strategies: variable intervals, energy-based timing, and recovery protocols that adapt to your natural rhythms and task complexity."
        ),
        LearnArticle(
            title: "Creative Constraints That Liberate",
            subtitle: "Limitations as innovation catalysts",
            readTime: "6 min read",
            category: .creativity,
            tags: ["constraints", "innovation", "creative process"],
            gradient: LinearGradient(colors: [.purple, .pink], startPoint: .topLeading, endPoint: .bottomTrailing),
            content: "Learn how artificial constraints can actually boost creativity. Discover frameworks for setting productive limitations that force innovative thinking and breakthrough solutions."
        )
    ]
}

private struct FeaturedArticleCard: View {
    let article: LearnArticle
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Large image/gradient header
            ZStack(alignment: .bottomLeading) {
                article.gradient
                    .frame(height: 200)
                    .frame(maxWidth: .infinity)
                    .clipped()
                
                // Gradient overlay for better text readability
                LinearGradient(
                    colors: [Color.clear, Color.black.opacity(0.6)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 200)
                
                VStack(alignment: .leading, spacing: 8) {
                    // Category badge
                    Text(article.category.displayName.uppercased())
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule().fill(Color.white.opacity(0.2))
                        )
                    
                    Text(article.title)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundColor(.white)
                        .multilineTextAlignment(.leading)
                        .lineLimit(3)
                    
                    Text(article.subtitle)
                        .font(.system(size: 16))
                        .foregroundColor(.white.opacity(0.9))
                        .multilineTextAlignment(.leading)
                        .lineLimit(2)
                    
                    HStack {
                        Text(article.readTime)
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                        
                        Spacer()
                        
                        Image(systemName: "arrow.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
                .padding(20)
            }
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .shadow(color: Color.black.opacity(0.1), radius: 12, x: 0, y: 6)
    }
}

private struct CompactArticleCard: View {
    let article: LearnArticle
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Image/gradient header
            ZStack(alignment: .topTrailing) {
                article.gradient
                    .frame(height: 120)
                    .frame(maxWidth: .infinity)
                    .clipped()
                
                // Category badge
                Text(article.category.displayName.uppercased())
                    .font(.system(size: 10, weight: .semibold))
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        Capsule().fill(Color.black.opacity(0.3))
                    )
                    .padding(8)
            }
            
            // Content
            VStack(alignment: .leading, spacing: 8) {
                Text(article.title)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                Text(article.subtitle)
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                HStack {
                    Text(article.readTime)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.blue)
                    
                    Spacer()
                    
                    Image(systemName: "arrow.right")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundColor(.blue)
                }
            }
            .padding(12)
        }
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 4)
    }
}

private struct ContentCameraView: View {
    @State private var selectedTab: ContentTab = .stats
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Top Navigation Tiles
                HStack(spacing: 12) {
                    ContentTabButton(title: "Stats", icon: "chart.bar.fill", isSelected: selectedTab == .stats) {
                        selectedTab = .stats
                    }
                    ContentTabButton(title: "Plan", icon: "calendar.badge.plus", isSelected: selectedTab == .plan) {
                        selectedTab = .plan
                    }
                    ContentTabButton(title: "Connect", icon: "link", isSelected: selectedTab == .connect) {
                        selectedTab = .connect
                    }
                }
                .padding(.horizontal, 20)
                .padding(.top, 16)
                .padding(.bottom, 20)
                
                // Content based on selected tab
                ScrollView {
                    switch selectedTab {
                    case .stats:
                        StatsView()
                    case .plan:
                        PlanView()
                    case .connect:
                        ConnectView()
                    }
                }
            }
            .background(Color.white)
            .navigationTitle("Content")
        }
    }
}

private enum ContentTab {
    case stats, plan, connect
}

private struct ContentTabButton: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                Text(title)
                    .font(.system(size: 16, weight: .medium))
            }
            .foregroundColor(isSelected ? .white : .primary)
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.blue : Color.white)
                    .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

private struct StatsView: View {
    var body: some View {
        VStack(spacing: 24) {
            // Key Metrics Cards (like the dashboard image)
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                KPICard(title: "Views", value: "7,265", change: "+11.01%", isPositive: true, color: .blue)
                KPICard(title: "Visits", value: "3,671", change: "-0.03%", isPositive: false, color: .gray)
                KPICard(title: "New Users", value: "256", change: "+15.03%", isPositive: true, color: .blue)
                KPICard(title: "Active Users", value: "2,318", change: "+6.08%", isPositive: true, color: .gray)
            }
            .padding(.horizontal, 20)
            
            // Users Chart Section
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Users")
                        .font(.title2)
                        .fontWeight(.semibold)
                    Spacer()
                    HStack(spacing: 8) {
                        Text("Week")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Image(systemName: "chevron.down")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.gray.opacity(0.1))
                    )
                }
                
                // Mock line chart area
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .frame(height: 200)
                    .overlay(
                        VStack {
                            Text("📈")
                                .font(.system(size: 40))
                            Text("User Growth Chart")
                                .font(.headline)
                                .foregroundColor(.secondary)
                            Text("Jan - Jun 2025")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    )
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
            }
            .padding(.horizontal, 20)
            
            // Device Traffic Section
            VStack(alignment: .leading, spacing: 16) {
                Text("Device Traffic")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                VStack(spacing: 12) {
                    TrafficBar(label: "Android", value: 243, maxValue: 243, color: .blue)
                    TrafficBar(label: "iOS", value: 180, maxValue: 243, color: .gray)
                    TrafficBar(label: "Windows", value: 150, maxValue: 243, color: .gray)
                    TrafficBar(label: "Mac", value: 120, maxValue: 243, color: .gray)
                    TrafficBar(label: "Linux", value: 80, maxValue: 243, color: .gray)
                    TrafficBar(label: "Other", value: 60, maxValue: 243, color: .gray)
                }
            }
            .padding(.horizontal, 20)
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
            )
            .padding(.horizontal, 20)
            
            Spacer(minLength: 100)
        }
    }
}

private struct KPICard: View {
    let title: String
    let value: String
    let change: String
    let isPositive: Bool
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Image(systemName: isPositive ? "arrow.up.right" : "arrow.down.right")
                    .font(.caption)
                    .foregroundColor(isPositive ? .green : .red)
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(change)
                .font(.caption)
                .foregroundColor(isPositive ? .green : .red)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }
}

private struct TrafficBar: View {
    let label: String
    let value: Int
    let maxValue: Int
    let color: Color
    
    private var percentage: Double {
        Double(value) / Double(maxValue)
    }
    
    var body: some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .frame(width: 60, alignment: .leading)
            
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: 8)
                    
                    RoundedRectangle(cornerRadius: 4)
                        .fill(color)
                        .frame(width: geometry.size.width * percentage, height: 8)
                }
            }
            .frame(height: 8)
            
            Text("\(value)K")
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 40, alignment: .trailing)
        }
    }
}

private struct PlanView: View {
    @State private var projects: [SimpleProject] = [
        SimpleProject(title: "Project #1", description: "Your first project - tap to add notes", color: .blue),
        SimpleProject(title: "Project #2", description: "Your second project - tap to add notes", color: .purple),
        SimpleProject(title: "Project #3", description: "Your third project - tap to add notes", color: .orange)
    ]
    @State private var showingAddProject = false
    @State private var newProjectTitle = ""
    @State private var newProjectDescription = ""
    @State private var selectedProjectColor: Color = .blue
    @State private var selectedProject: SimpleProject?
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "calendar.badge.plus")
                        .font(.system(size: 20))
                        .foregroundColor(.blue)
                    Text("Planning")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Spacer()
                    
                    Button {
                        showingAddProject = true
                    } label: {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.blue)
                    }
                }
                
                // Stara AI Banner
                StaraAIBanner()
                
                VStack(spacing: 12) {
                    ForEach(projects.indices, id: \.self) { index in
                        Button {
                            selectedProject = projects[index]
                        } label: {
                            PlanningCard(
                                title: projects[index].title,
                                subtitle: projects[index].description,
                                color: projects[index].color,
                                notesPreview: getNotesPreviewForProject(projects[index].title)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
            )
            .padding(.horizontal, 20)
            
            Spacer(minLength: 100)
        }
        .sheet(isPresented: $showingAddProject) {
            AddProjectView(
                title: $newProjectTitle,
                description: $newProjectDescription,
                color: $selectedProjectColor,
                onSave: {
                    let newProject = SimpleProject(
                        title: newProjectTitle,
                        description: newProjectDescription,
                        color: selectedProjectColor
                    )
                    projects.append(newProject)
                    newProjectTitle = ""
                    newProjectDescription = ""
                    selectedProjectColor = .blue
                    showingAddProject = false
                },
                onCancel: {
                    newProjectTitle = ""
                    newProjectDescription = ""
                    selectedProjectColor = .blue
                    showingAddProject = false
                }
            )
        }
        .sheet(item: $selectedProject) { project in
            ProjectNotesView(project: project)
        }
    }
    
    private func getNotesPreviewForProject(_ projectTitle: String) -> String {
        let notes = UserDefaults.standard.string(forKey: "notes_\(projectTitle)") ?? ""
        if notes.isEmpty {
            return "No notes yet"
        }
        
        // Get first 50 characters and add ellipsis if longer
        let preview = String(notes.prefix(50))
        return notes.count > 50 ? preview + "..." : preview
    }
}

private struct SimpleProject: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let color: Color
}

private struct ProjectNotesView: View {
    let project: SimpleProject
    @State private var notes: String = ""
    @State private var projectName: String = ""
    @State private var isEditingNotes = false
    @State private var isEditingName = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header with project info
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Circle()
                                .fill(project.color)
                                .frame(width: 12, height: 12)
                            
                            if isEditingName {
                                TextField("Project Name", text: $projectName)
                                    .font(.title2)
                                    .fontWeight(.bold)
                                    .textFieldStyle(RoundedBorderTextFieldStyle())
                                    .onSubmit {
                                        isEditingName = false
                                        saveProjectName(project.title, newName: projectName)
                                    }
                            } else {
                                Button {
                                    isEditingName = true
                                } label: {
                                    Text(projectName.isEmpty ? project.title : projectName)
                                        .font(.title2)
                                        .fontWeight(.bold)
                                        .foregroundColor(.primary)
                                }
                                .buttonStyle(.plain)
                            }
                            
                            Spacer()
                        }
                        
                        Text(project.description)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(project.color.opacity(0.1))
                    )
                    
                    // Notes section
                    VStack(alignment: .leading, spacing: 16) {
                        HStack {
                            Text("Your Notes")
                                .font(.headline)
                                .fontWeight(.semibold)
                            
                            Spacer()
                            
                            Button(isEditingNotes ? "Done" : "Edit") {
                                isEditingNotes.toggle()
                            }
                            .buttonStyle(.bordered)
                            .font(.system(size: 14))
                        }
                        
                        if isEditingNotes {
                            TextEditor(text: $notes)
                                .font(.system(size: 16))
                                .padding(12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(Color.white)
                                        .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                                )
                                .frame(minHeight: 300)
                        } else {
                            if notes.isEmpty {
                                VStack(spacing: 16) {
                                    Image(systemName: "note.text")
                                        .font(.system(size: 40))
                                        .foregroundColor(.gray)
                                    
                                    Text("No notes yet")
                                        .font(.headline)
                                        .foregroundColor(.secondary)
                                    
                                    Text("Tap 'Edit' to start writing your ideas and thoughts about this project.")
                                        .font(.subheadline)
                                        .foregroundColor(.secondary)
                                        .multilineTextAlignment(.center)
                                        .padding(.horizontal)
                                }
                                .padding(.vertical, 40)
                            } else {
                                Text(notes)
                                    .font(.system(size: 16))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .padding()
                                    .background(
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.white)
                                            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                                    )
                            }
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color.white)
                            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
                    )
                }
                .padding()
            }
            .background(Color.white)
            .navigationTitle("Project Notes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            // Load any existing notes and project name for this project
            notes = getNotesForProject(project.title)
            projectName = getProjectName(project.title)
        }
        .onDisappear {
            // Save notes and project name when leaving
            saveNotesForProject(project.title, notes: notes)
            if !projectName.isEmpty {
                saveProjectName(project.title, newName: projectName)
            }
        }
    }
    
    private func getNotesForProject(_ projectTitle: String) -> String {
        // In a real app, this would load from UserDefaults, Core Data, or another storage solution
        return UserDefaults.standard.string(forKey: "notes_\(projectTitle)") ?? ""
    }
    
    private func saveNotesForProject(_ projectTitle: String, notes: String) {
        // In a real app, this would save to persistent storage
        UserDefaults.standard.set(notes, forKey: "notes_\(projectTitle)")
    }
    
    private func getProjectName(_ projectTitle: String) -> String {
        // Load custom project name if it exists, otherwise use default
        return UserDefaults.standard.string(forKey: "name_\(projectTitle)") ?? ""
    }
    
    private func saveProjectName(_ projectTitle: String, newName: String) {
        // Save custom project name
        UserDefaults.standard.set(newName, forKey: "name_\(projectTitle)")
    }
}


private struct AddProjectView: View {
    @Binding var title: String
    @Binding var description: String
    @Binding var color: Color
    let onSave: () -> Void
    let onCancel: () -> Void
    
    private let availableColors: [Color] = [.blue, .purple, .orange, .green, .red, .pink, .indigo, .mint]
    
    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("Project Details")) {
                    TextField("Project Title", text: $title)
                    TextField("Description", text: $description)
                }
                
                Section(header: Text("Color")) {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 4), spacing: 16) {
                        ForEach(availableColors, id: \.self) { projectColor in
                            Circle()
                                .fill(projectColor)
                                .frame(width: 40, height: 40)
                                .overlay(
                                    Circle()
                                        .stroke(Color.black, lineWidth: color == projectColor ? 3 : 0)
                                )
                                .onTapGesture {
                                    color = projectColor
                                }
                        }
                    }
                    .padding(.vertical, 8)
                }
            }
            .navigationTitle("New Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel", action: onCancel)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: onSave)
                        .disabled(title.isEmpty)
                }
            }
        }
    }
    
}

private struct ConnectView: View {
    @State private var socialConnections: [SocialPlatform] = [
        SocialPlatform(name: "Instagram", icon: "camera.fill", color: .pink, isConnected: true, views: "12.5K", followers: "2.3K", engagement: "4.2%"),
        SocialPlatform(name: "Facebook", icon: "person.2.fill", color: .blue, isConnected: false, views: "0", followers: "0", engagement: "0%"),
        SocialPlatform(name: "X (Twitter)", icon: "bird.fill", color: .black, isConnected: true, views: "8.7K", followers: "1.1K", engagement: "3.8%"),
        SocialPlatform(name: "TikTok", icon: "music.note", color: .black, isConnected: true, views: "45.2K", followers: "5.8K", engagement: "6.1%")
    ]
    
    var body: some View {
        VStack(spacing: 24) {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Image(systemName: "link")
                        .font(.system(size: 20))
                        .foregroundColor(.blue)
                    Text("Connect Your Socials")
                        .font(.title2)
                        .fontWeight(.semibold)
                }
                
                VStack(spacing: 16) {
                    ForEach(socialConnections.indices, id: \.self) { index in
                        SocialConnectCard(
                            platform: socialConnections[index],
                            onToggle: {
                                socialConnections[index].isConnected.toggle()
                            }
                        )
                    }
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
            )
            .padding(.horizontal, 20)
            
            // Summary Stats
            VStack(alignment: .leading, spacing: 16) {
                Text("Social Media Summary")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 16) {
                    SummaryCard(title: "Total Views", value: "66.4K", icon: "eye.fill", color: .blue)
                    SummaryCard(title: "Total Followers", value: "9.2K", icon: "person.2.fill", color: .green)
                    SummaryCard(title: "Avg Engagement", value: "4.7%", icon: "heart.fill", color: .red)
                    SummaryCard(title: "Connected", value: "3/4", icon: "checkmark.circle.fill", color: .orange)
                }
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(Color.white)
                    .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
            )
            .padding(.horizontal, 20)
            
            Spacer(minLength: 100)
        }
    }
}

private struct SocialPlatform {
    let name: String
    let icon: String
    let color: Color
    var isConnected: Bool
    let views: String
    let followers: String
    let engagement: String
}

private struct SocialConnectCard: View {
    let platform: SocialPlatform
    let onToggle: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: platform.icon)
                    .font(.system(size: 20))
                    .foregroundColor(platform.color)
                    .frame(width: 30)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(platform.name)
                        .font(.system(size: 16, weight: .semibold))
                    Text(platform.isConnected ? "Connected" : "Not connected")
                        .font(.system(size: 14))
                        .foregroundColor(platform.isConnected ? .green : .secondary)
                }
                
                Spacer()
                
                Button(platform.isConnected ? "Disconnect" : "Connect") {
                    onToggle()
                }
                .buttonStyle(.bordered)
                .font(.system(size: 14))
                .foregroundColor(platform.isConnected ? .red : .blue)
            }
            
            if platform.isConnected {
                HStack(spacing: 20) {
                    MetricItem(label: "Views", value: platform.views, color: .blue)
                    MetricItem(label: "Followers", value: platform.followers, color: .green)
                    MetricItem(label: "Engagement", value: platform.engagement, color: .orange)
                }
                .padding(.top, 8)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.05))
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(platform.isConnected ? platform.color.opacity(0.05) : Color.gray.opacity(0.05))
        )
    }
}

private struct MetricItem: View {
    let label: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(color)
            Text(label)
                .font(.system(size: 10))
                .foregroundColor(.secondary)
        }
    }
}

private struct SummaryCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }
}


private struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 24))
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(color.opacity(0.1))
        )
    }
}

private struct PlanningCard: View {
    let title: String
    let subtitle: String
    let color: Color
    let notesPreview: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 12) {
                Circle()
                    .fill(color)
                    .frame(width: 12, height: 12)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                    Text(subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            
            // Notes preview
            HStack {
                Text(notesPreview)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .italic()
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                Spacer()
            }
            .padding(.leading, 24) // Align with the text above
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.gray.opacity(0.05))
        )
    }
}

private struct Artwork: Identifiable {
    let id = UUID()
    let title: String
    let author: String
    let priceLabel: String
    let imageName: String
    let gradient: LinearGradient
}

private struct ArtworkCardView: View {
    let artwork: Artwork

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                Group {
                    if UIImage(named: artwork.imageName) != nil {
                        Image(artwork.imageName)
                            .resizable()
                            .scaledToFill()
                    } else {
                        artwork.gradient
                    }
                }
                .frame(height: 120)
                .frame(maxWidth: .infinity)
                .clipped()

                HStack(spacing: 8) {
                    pricePill(artwork.priceLabel)
                    Spacer(minLength: 0)
                }
                .padding(10)
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.black.opacity(0.06), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)

            HStack(spacing: 8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(artwork.title)
                        .font(.system(size: 14, weight: .semibold))
                    Text(artwork.author)
                        .font(.system(size: 11))
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            .padding(.top, 8)
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
        }
    }

    private func pricePill(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 10, weight: .semibold))
            .foregroundColor(.white)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                Capsule().fill(Color.purple)
                    .shadow(color: Color.black.opacity(0.15), radius: 6, x: 0, y: 4)
            )
    }
}

private struct Article: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    let readTime: String
    let imageName: String
    let gradient: LinearGradient
    let body: String
}

private struct ArticleCardView: View {
    let article: Article

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .bottomLeading) {
                Group {
                    if UIImage(named: article.imageName) != nil {
                        Image(article.imageName)
                            .resizable()
                            .scaledToFill()
                    } else {
                        article.gradient
                    }
                }
                .frame(height: 100)
                .frame(maxWidth: .infinity)
                .clipped()

                HStack(spacing: 8) {
                    Text(article.readTime)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(Capsule().fill(Color.purple))
                    Spacer(minLength: 0)
                }
                .padding(10)
            }
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .stroke(Color.black.opacity(0.06), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)

            VStack(alignment: .leading, spacing: 4) {
                Text(article.title)
                    .font(.system(size: 14, weight: .semibold))
                Text(article.subtitle)
                    .font(.system(size: 11))
                    .foregroundColor(.secondary)
            }
            .padding(.top, 8)
            .padding(.horizontal, 8)
            .padding(.bottom, 8)
        }
    }
}

private struct ArticleDetailView: View {
    let article: Article

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if UIImage(named: article.imageName) != nil {
                        Image(article.imageName)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 200)
                            .clipped()
                            .cornerRadius(16)
                    } else {
                        article.gradient
                            .frame(height: 200)
                            .cornerRadius(16)
                    }

                    Text(article.title)
                        .font(.system(size: 22, weight: .bold))
                    Text(article.subtitle)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                    Text(article.body)
                        .font(.system(size: 16))
                        .foregroundColor(.primary)
                }
                .padding(20)
            }
            .navigationTitle("Learn")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

private enum BottomTab {
    case grid, health, home, chat, profile
}

private struct PlaceholderView: View {
    let title: String
    var body: some View {
        VStack(spacing: 12) {
            Spacer(minLength: 40)
            Text(title)
                .font(.system(size: 22, weight: .semibold))
            Text("Coming soon")
                .foregroundColor(.secondary)
            Spacer()
        }
    }
}

// MARK: - Sample Data (replace image names with your assets to match the screenshot exactly)

private let sampleMyWork: [Artwork] = [
    Artwork(
        title: "Must DO's",
        author: "Priority Tasks",
        priceLabel: "3 items",
        imageName: "mywork_1", // Replace with your asset name
        gradient: LinearGradient(colors: [.red, .orange], startPoint: .topLeading, endPoint: .bottomTrailing)
    ),
    Artwork(
        title: "Work",
        author: "Professional Tasks",
        priceLabel: "5 items",
        imageName: "mywork_2", // Replace with your asset name
        gradient: LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing)
    )
]

private let sampleLiked: [Artwork] = [
    Artwork(
        title: "The Unkown",
        author: "iamjackrider",
        priceLabel: "ETH 12.25",
        imageName: "liked_1", // Replace with your asset name
        gradient: LinearGradient(colors: [.gray.opacity(0.6), .black.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing)
    ),
    Artwork(
        title: "The Unkown",
        author: "iamjackrider",
        priceLabel: "ETH 12.25",
        imageName: "liked_2", // Replace with your asset name
        gradient: LinearGradient(colors: [.red, .yellow], startPoint: .topLeading, endPoint: .bottomTrailing)
    )
]

private let sampleArticles: [Article] = [
    Article(
        title: "5 Habits to Unlock Creativity",
        subtitle: "Practical ways to spark ideas daily",
        readTime: "6 min read",
        imageName: "learn_1",
        gradient: LinearGradient(colors: [.orange, .pink], startPoint: .topLeading, endPoint: .bottomTrailing),
        body: "Discover five actionable habits to consistently generate creative ideas: morning mind-dumps, constraint sprints, remix sessions, mindful walks, and daily ship rituals. Each habit includes a 10-minute starter exercise you can apply today."
    ),
    Article(
        title: "Beat Procrastination with 10-Minute Wins",
        subtitle: "A micro-commitment framework",
        readTime: "4 min read",
        imageName: "learn_2",
        gradient: LinearGradient(colors: [.blue, .purple], startPoint: .topLeading, endPoint: .bottomTrailing),
        body: "Use the 10-minute win to break inertia. Learn how to define a smallest next step, set a visible timer, remove friction, and reward closure so momentum compounds throughout your day."
    ),
    Article(
        title: "Focus Stacks: Manage Energy, Not Time",
        subtitle: "Design deep-work blocks",
        readTime: "8 min read",
        imageName: "learn_3",
        gradient: LinearGradient(colors: [.mint, .teal], startPoint: .topLeading, endPoint: .bottomTrailing),
        body: "Structure your day into focus stacks: 50 minutes deep work + 10 minutes reset. We cover environment priming, attention cues, and reflection prompts that keep you in flow."
    ),
    Article(
        title: "Build Confidence Through Reps",
        subtitle: "Volume > perfection",
        readTime: "5 min read",
        imageName: "learn_4",
        gradient: LinearGradient(colors: [.indigo, .cyan], startPoint: .topLeading, endPoint: .bottomTrailing),
        body: "Confidence is a byproduct of repeated exposure. Learn a simple weekly plan to rack up deliberate practice reps with tight feedback loops and low stakes."
    )
]

// MARK: - Modern Date Picker
private struct DatePickerView: View {
    @Binding var selectedDate: Date
    let timeZone: TimeZone
    @State private var currentDays: [Date] = []
    @State private var lastUpdateDate: Date = Date()
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                ForEach(currentDays, id: \.self) { date in
                    DateItemView(
                        date: date,
                        isSelected: Calendar.current.isDate(date, inSameDayAs: selectedDate),
                        onTap: { selectedDate = date },
                        timeZone: timeZone
                    )
                    
                    if date != currentDays.last {
                        Rectangle()
                            .fill(Color.gray.opacity(0.3))
                            .frame(width: 1, height: 40)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .onAppear {
            generateCurrentDays()
        }
        .onChange(of: timeZone) { _, _ in
            generateCurrentDays()
        }
        .onReceive(Timer.publish(every: 60, on: .main, in: .common).autoconnect()) { _ in
            // Check if we need to update the days (new day)
            let calendar = Calendar.current
            if !calendar.isDate(lastUpdateDate, inSameDayAs: Date()) {
                generateCurrentDays()
                lastUpdateDate = Date()
            }
        }
    }
    
    private func generateCurrentDays() {
        var calendar = Calendar.current
        calendar.timeZone = timeZone
        
        let today = Date()
        
        // Generate today + next 3 days (4 days total)
        currentDays = (0..<4).compactMap { dayOffset in
            calendar.date(byAdding: .day, value: dayOffset, to: today)
        }
    }
}

private struct DateItemView: View {
    let date: Date
    let isSelected: Bool
    let onTap: () -> Void
    let timeZone: TimeZone
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.timeZone = timeZone
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    private var dayName: String {
        let formatter = DateFormatter()
        formatter.timeZone = timeZone
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                Text(dayNumber)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(textColor)
                
                Text(dayName)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundColor(textColor.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: isSelected ? 8 : 0)
                    .fill(backgroundColor)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var backgroundColor: Color {
        if isSelected {
            return Color.blue
        } else {
            return Color.clear
        }
    }
    
    private var textColor: Color {
        if isSelected {
            return Color.white
        } else {
            return Color.black
        }
    }
}

private struct DateCard: View {
    let date: Date
    let isSelected: Bool
    let onTap: () -> Void
    let timeZone: TimeZone
    
    private var dayNumber: String {
        let formatter = DateFormatter()
        formatter.timeZone = timeZone
        formatter.dateFormat = "d"
        return formatter.string(from: date)
    }
    
    private var dayName: String {
        let formatter = DateFormatter()
        formatter.timeZone = timeZone
        formatter.dateFormat = "EEE"
        return formatter.string(from: date)
    }
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 4) {
                // Colored top bar
                Rectangle()
                    .fill(isSelected ? Color.blue : Color.gray.opacity(0.3))
                    .frame(height: 4)
                    .frame(maxWidth: .infinity)
                
                // Day content
                VStack(spacing: 2) {
                    Text(dayNumber)
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(isSelected ? .blue : .primary)
                    
                    Text(dayName)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(isSelected ? .blue : .secondary)
                }
                .padding(.vertical, 8)
            }
            .frame(width: 50)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.white)
                    .shadow(
                        color: isSelected ? Color.blue.opacity(0.2) : Color.black.opacity(0.05),
                        radius: isSelected ? 8 : 4,
                        x: 0,
                        y: isSelected ? 4 : 2
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

private struct TimeZoneSelectorView: View {
    @Binding var selectedTimeZone: TimeZone
    @Environment(\.dismiss) private var dismiss
    @State private var searchText = ""
    
    private let popularTimeZones: [TimeZone] = [
        TimeZone(identifier: "America/New_York")!,
        TimeZone(identifier: "America/Chicago")!,
        TimeZone(identifier: "America/Denver")!,
        TimeZone(identifier: "America/Los_Angeles")!,
        TimeZone(identifier: "Europe/London")!,
        TimeZone(identifier: "Europe/Paris")!,
        TimeZone(identifier: "Asia/Tokyo")!,
        TimeZone(identifier: "Asia/Shanghai")!,
        TimeZone(identifier: "Australia/Sydney")!,
        TimeZone(identifier: "Pacific/Auckland")!
    ]
    
    private var filteredTimeZones: [TimeZone] {
        if searchText.isEmpty {
            return popularTimeZones
        } else {
            return TimeZone.knownTimeZoneIdentifiers.compactMap { identifier in
                TimeZone(identifier: identifier)
            }.filter { timeZone in
                timeZone.identifier.localizedCaseInsensitiveContains(searchText) ||
                timeZone.localizedName(for: .standard, locale: Locale.current)?.localizedCaseInsensitiveContains(searchText) == true
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search bar
                SearchBar(text: $searchText)
                    .padding()
                
                List {
                    ForEach(filteredTimeZones, id: \.identifier) { timeZone in
                        TimeZoneRow(
                            timeZone: timeZone,
                            isSelected: timeZone.identifier == selectedTimeZone.identifier,
                            onTap: {
                                selectedTimeZone = timeZone
                                dismiss()
                            }
                        )
                    }
                }
            }
            .navigationTitle("Select Time Zone")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}

private struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField("Search time zones", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.1))
        )
    }
}

private struct TimeZoneRow: View {
    let timeZone: TimeZone
    let isSelected: Bool
    let onTap: () -> Void
    
    private var timeZoneName: String {
        timeZone.localizedName(for: .standard, locale: Locale.current) ?? timeZone.identifier
    }
    
    private var currentTime: String {
        let formatter = DateFormatter()
        formatter.timeZone = timeZone
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: Date())
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(timeZoneName)
                        .font(.system(size: 16, weight: .medium))
                        .foregroundColor(.primary)
                    
                    Text(timeZone.identifier)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text(currentTime)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text("Local time")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .foregroundColor(.blue)
                        .font(.system(size: 16, weight: .semibold))
                }
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }
}

private struct StaraAIBanner: View {
    @State private var showingForm = false
    
    var body: some View {
        Button {
            showingForm = true
        } label: {
            HStack(spacing: 12) {
                // AI Icon
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 20))
                    .foregroundColor(.purple)
                
                VStack(alignment: .leading, spacing: 2) {
                    Text("Idea generation")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text("Powered by Stara AI")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Sparkle icon
                Image(systemName: "sparkles")
                    .font(.system(size: 16))
                    .foregroundColor(.purple)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [Color.purple.opacity(0.1), Color.blue.opacity(0.05)]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.purple.opacity(0.2), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
        .sheet(isPresented: $showingForm) {
            ContentCreationForm()
        }
    }
}

private struct ContentCreationForm: View {
    @Environment(\.dismiss) private var dismiss
    @State private var contentType: String = ""
    @State private var showingVoiceInput = false
    @State private var showingIdeasGallery = false
    
    var body: some View {
        NavigationView {
            if showingIdeasGallery {
                IdeasGalleryView(contentType: contentType) {
                    showingIdeasGallery = false
                }
            } else {
                VStack(spacing: 32) {
                    // Header
                    VStack(spacing: 16) {
                        // AI Icon
                        Image(systemName: "brain.head.profile")
                            .font(.system(size: 40))
                            .foregroundColor(.purple)
                            .padding(.top, 20)
                        
                        Text("What type of content do you make?")
                            .font(.title2)
                            .fontWeight(.semibold)
                            .multilineTextAlignment(.center)
                            .foregroundColor(.primary)
                    }
                    
                    // Input Section
                    VStack(spacing: 16) {
                        HStack(spacing: 12) {
                            // Plus icon
                            Image(systemName: "plus")
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                            
                            // Text input
                            TextField("Answer here", text: $contentType)
                                .font(.system(size: 16))
                                .textFieldStyle(.plain)
                                .onSubmit {
                                    if !contentType.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                        showingIdeasGallery = true
                                    }
                                }
                            
                            Spacer()
                            
                            // Voice input button
                            Button {
                                showingVoiceInput.toggle()
                            } label: {
                                Image(systemName: "mic")
                                    .font(.system(size: 16))
                                    .foregroundColor(.gray)
                            }
                            
                            // Waveform icon
                            Image(systemName: "waveform")
                                .font(.system(size: 16))
                                .foregroundColor(.gray)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(Color.gray.opacity(0.1))
                                )
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.white)
                                .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
                        )
                        .padding(.horizontal, 20)
                    }
                    
                    Spacer()
                    
                    // Submit Button
                    Button {
                        showingIdeasGallery = true
                    } label: {
                        HStack {
                            Text("Generate Ideas")
                                .font(.system(size: 16, weight: .semibold))
                            Text("(or press Enter)")
                                .font(.system(size: 14, weight: .medium))
                                .opacity(0.8)
                        }
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [Color.purple, Color.blue]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                    }
                    .disabled(contentType.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .opacity(contentType.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.5 : 1.0)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
                .background(Color.white)
                .navigationTitle("Stara AI")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancel") {
                            dismiss()
                        }
                    }
                }
            }
        }
    }
}

private struct IdeasGalleryView: View {
    let contentType: String
    let onBack: () -> Void
    @State private var ideas: [IdeaCard] = []
    @State private var scrollOffset: CGFloat = 0
    @State private var currentBatch: Int = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Button {
                    onBack()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.purple)
                }
                
                Spacer()
                
                VStack(spacing: 4) {
                    Text("AI Ideas")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                    
                    Text("Based on: \(contentType.isEmpty ? "Your content" : contentType)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Placeholder for symmetry
                Color.clear
                    .frame(width: 18, height: 18)
            }
            .padding(.horizontal, 20)
            .padding(.top, 10)
            .padding(.bottom, 20)
            
            // Ideas Gallery with continuous waterfall effect
            GeometryReader { geometry in
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible(), spacing: 8),
                        GridItem(.flexible(), spacing: 8),
                        GridItem(.flexible(), spacing: 8)
                    ], spacing: 12) {
                        ForEach(ideas.indices, id: \.self) { index in
                            SimplifiedIdeaCardView(idea: ideas[index])
                        }
                    }
                    .padding(.horizontal, 16)
                    .offset(y: scrollOffset)
                }
                .disabled(true) // Disable manual scrolling
            }
        }
        .background(Color.white)
        .onAppear {
            generateInitialIdeas()
            startWaterfallAnimation()
            scheduleIdeaRefresh()
        }
    }
    
    private func generateInitialIdeas() {
        ideas = generateNewIdeasBatch()
    }
    
    private func scheduleIdeaRefresh() {
        // Refresh ideas every 30 seconds (when animation completes a cycle)
        Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { _ in
            withAnimation(.linear(duration: 1.0)) {
                // Reset scroll position
                scrollOffset = 0
            }
            
            // Generate new batch of ideas
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                currentBatch += 1
                ideas = generateRephrasedIdeasBatch()
                startWaterfallAnimation()
            }
        }
    }
    
    private func generateNewIdeasBatch() -> [IdeaCard] {
        let allIdeas = [
            "Interactive Tutorial Series",
            "Behind-the-Scenes Content",
            "User-Generated Challenges",
            "Educational Infographics",
            "Live Q&A Sessions",
            "Product Showcase Videos",
            "Trending Topic Discussions",
            "Collaboration Ideas",
            "Seasonal Content Themes",
            "Community Spotlights",
            "Expert Interviews",
            "How-To Guides",
            "Case Study Breakdowns",
            "Industry News Analysis",
            "Creative Challenges",
            "Storytelling Series",
            "Data Visualization",
            "Interactive Polls",
            "Guest Features",
            "Problem-Solution Content",
            "Comparison Reviews",
            "Timeline Stories",
            "Before & After Content",
            "Day-in-the-Life Series",
            "Tips & Tricks Compilation"
        ]
        
        // Shuffle and pick random 15 ideas each time
        return allIdeas.shuffled().prefix(15).enumerated().map { index, title in
            IdeaCard(
                id: UUID(),
                title: title,
                description: generateDescription(for: title),
                category: getCategory(for: title),
                color: getColor(for: index)
            )
        }
    }
    
    private func generateRephrasedIdeasBatch() -> [IdeaCard] {
        let allIdeas = [
            "Interactive Tutorial Series",
            "Behind-the-Scenes Content",
            "User-Generated Challenges",
            "Educational Infographics",
            "Live Q&A Sessions",
            "Product Showcase Videos",
            "Trending Topic Discussions",
            "Collaboration Ideas",
            "Seasonal Content Themes",
            "Community Spotlights",
            "Expert Interviews",
            "How-To Guides",
            "Case Study Breakdowns",
            "Industry News Analysis",
            "Creative Challenges",
            "Storytelling Series",
            "Data Visualization",
            "Interactive Polls",
            "Guest Features",
            "Problem-Solution Content",
            "Comparison Reviews",
            "Timeline Stories",
            "Before & After Content",
            "Day-in-the-Life Series",
            "Tips & Tricks Compilation"
        ]
        
        // Shuffle and pick random 15 ideas each time with rephrased descriptions
        return allIdeas.shuffled().prefix(15).enumerated().map { index, title in
            IdeaCard(
                id: UUID(),
                title: title,
                description: generateRephrasedDescription(for: title),
                category: getCategory(for: title),
                color: getColor(for: index)
            )
        }
    }
    
    
    private func generateDescription(for title: String) -> String {
        let descriptions: [String: String] = [
            "Interactive Tutorial Series": "Create step-by-step video guides that teach your audience new skills. Break down complex topics into digestible lessons with hands-on exercises and real-world examples. Perfect for building authority and providing genuine value.",
            
            "Behind-the-Scenes Content": "Share the authentic process behind your work - from planning to execution. Show the failures, learning moments, and personal insights that make your brand relatable and trustworthy.",
            
            "User-Generated Challenges": "Launch community challenges that encourage your audience to create content using your products or services. This builds engagement, creates social proof, and generates authentic content for your brand.",
            
            "Educational Infographics": "Transform complex data and concepts into visually appealing, easy-to-understand graphics. These are highly shareable and establish you as a thought leader in your industry.",
            
            "Live Q&A Sessions": "Host regular live sessions where you answer audience questions in real-time. This creates direct connection, builds community, and allows for immediate feedback and interaction.",
            
            "Product Showcase Videos": "Create compelling video content that highlights your product features, benefits, and use cases. Focus on storytelling and emotional connection rather than just listing features.",
            
            "Trending Topic Discussions": "Comment on current industry trends and news while adding your unique perspective. This keeps your content timely and relevant while positioning you as an industry expert.",
            
            "Collaboration Ideas": "Partner with other creators, brands, or influencers in your niche. Collaborations expand your reach, bring fresh perspectives, and create cross-promotional opportunities.",
            
            "Seasonal Content Themes": "Align your content with holidays, seasons, or cultural events. This creates timely, relevant content that resonates with your audience's current interests and activities.",
            
            "Community Spotlights": "Feature and celebrate your most engaged community members. This builds loyalty, encourages participation, and shows appreciation for your audience.",
            
            "Expert Interviews": "Conduct interviews with industry experts, thought leaders, or successful individuals. This provides valuable insights to your audience while expanding your network and credibility.",
            
            "How-To Guides": "Create comprehensive, actionable guides that solve specific problems your audience faces. Focus on providing step-by-step instructions with clear outcomes and results.",
            
            "Case Study Breakdowns": "Share detailed case studies of successful projects, campaigns, or strategies. Include specific metrics, challenges faced, and lessons learned to provide real value.",
            
            "Industry News Analysis": "Provide thoughtful commentary on industry developments and news. Add your unique insights and predictions to help your audience understand the implications.",
            
            "Creative Challenges": "Design fun, creative challenges that encourage your audience to participate and share their results. These create engagement and user-generated content while being entertaining."
        ]
        
        return descriptions[title] ?? "A compelling content idea that will engage your audience and drive meaningful interactions. This concept combines creativity with strategic thinking to deliver value while building your brand presence."
    }
    
    private func generateRephrasedDescription(for title: String) -> String {
        let rephrasedDescriptions: [String: [String]] = [
            "Interactive Tutorial Series": [
                "Build a comprehensive video series that walks viewers through complex processes step by step. Focus on practical applications and real-world scenarios that help your audience master new skills and gain confidence in their abilities.",
                "Develop an engaging educational series that breaks down intricate topics into manageable segments. Use clear demonstrations and practical examples to ensure your viewers can follow along and apply what they learn immediately.",
                "Create detailed instructional content that transforms complex subjects into accessible learning experiences. Emphasize hands-on practice and provide actionable takeaways that viewers can implement right away."
            ],
            "Behind-the-Scenes Content": [
                "Document your authentic creative journey, sharing both successes and setbacks. Reveal the human side of your process, including brainstorming sessions, failed attempts, and breakthrough moments that shaped your final work.",
                "Take your audience on an intimate tour of your creative process. Show the messy, imperfect reality behind polished results, including the challenges, pivots, and unexpected discoveries along the way.",
                "Share genuine moments from your creative workflow, from initial concept to final execution. Include personal reflections, lessons learned, and the emotional journey that accompanies bringing ideas to life."
            ],
            "User-Generated Challenges": [
                "Launch engaging community initiatives that inspire your audience to create and share their own content. Design challenges that align with your brand values while encouraging creativity and authentic participation.",
                "Create fun, interactive campaigns that motivate your community to showcase their talents. Develop challenges that are accessible yet meaningful, fostering connection and building a sense of belonging among participants.",
                "Design creative contests that invite your audience to contribute their unique perspectives. Focus on challenges that highlight individual creativity while reinforcing your brand's core message and values."
            ],
            "Educational Infographics": [
                "Transform complex data and concepts into visually stunning, easy-to-understand graphics. Create shareable content that distills important information into digestible, visually appealing formats that educate and inform your audience.",
                "Develop compelling visual content that makes intricate topics accessible to everyone. Use striking design elements and clear typography to present information in ways that are both educational and visually engaging.",
                "Craft informative graphics that break down sophisticated concepts into simple, memorable visuals. Focus on creating content that people want to share, combining educational value with strong visual appeal."
            ],
            "Live Q&A Sessions": [
                "Host interactive live events where you connect directly with your audience in real-time. Answer questions, provide insights, and create genuine conversations that build trust and deepen community relationships.",
                "Create intimate live experiences that allow for authentic interaction and immediate feedback. Use these sessions to address audience concerns, share expertise, and foster meaningful connections with your community.",
                "Organize engaging live discussions that provide value through direct audience interaction. Focus on creating a welcoming environment where questions are encouraged and insights are shared openly."
            ],
            "Product Showcase Videos": [
                "Create compelling video content that highlights your product's unique value proposition through storytelling. Focus on demonstrating real-world benefits and emotional connections rather than just listing features.",
                "Develop engaging product demonstrations that show your offerings in action. Use narrative techniques to help viewers envision how your products can solve their problems and enhance their lives.",
                "Produce authentic product stories that connect with viewers on an emotional level. Show how your offerings make a difference in people's lives through genuine testimonials and real-world applications."
            ],
            "Trending Topic Discussions": [
                "Engage with current industry trends and news while adding your unique perspective and insights. Position yourself as a thoughtful voice that helps your audience understand the implications of what's happening.",
                "Provide thoughtful commentary on trending topics in your field, offering analysis that goes beyond surface-level observations. Help your audience understand the deeper meaning and potential impact of current events.",
                "Share your expert take on what's trending in your industry, providing context and analysis that helps your audience stay informed and make sense of rapid changes and developments."
            ],
            "Collaboration Ideas": [
                "Partner with other creators, brands, or industry leaders to create content that combines different perspectives and expertise. Focus on collaborations that bring genuine value to both audiences and create win-win opportunities.",
                "Develop strategic partnerships that expand your reach while providing fresh content angles. Work with others who share your values and can help you reach new audiences with authentic, valuable content.",
                "Create meaningful partnerships that leverage different strengths and audiences. Focus on collaborations that feel natural and provide genuine value rather than forced promotional content."
            ],
            "Seasonal Content Themes": [
                "Align your content strategy with holidays, seasons, and cultural events that resonate with your audience. Create timely, relevant content that capitalizes on current interests and seasonal trends.",
                "Develop content that taps into the energy and sentiment of different times of year. Use seasonal themes to create timely, engaging content that feels current and relevant to your audience's lives.",
                "Create content that celebrates and reflects the changing seasons and cultural moments. Use these opportunities to connect with your audience through shared experiences and seasonal traditions."
            ],
            "Community Spotlights": [
                "Highlight and celebrate the amazing people in your community who contribute value and engagement. Showcase their stories, achievements, and contributions to create a sense of appreciation and belonging.",
                "Feature community members who exemplify your brand values and contribute positively to the group. Use these spotlights to strengthen community bonds and encourage continued participation.",
                "Recognize and appreciate the individuals who make your community special. Share their stories and achievements to foster a sense of pride and connection among all community members."
            ],
            "Expert Interviews": [
                "Conduct insightful conversations with industry experts and thought leaders who can provide valuable perspectives to your audience. Focus on extracting practical insights and actionable advice from these discussions.",
                "Host engaging interviews with knowledgeable professionals who can share expertise and insights. Create conversations that provide genuine value while showcasing your network and credibility.",
                "Facilitate meaningful discussions with experts who can educate and inspire your audience. Use these interviews to provide access to knowledge and perspectives that might not be readily available elsewhere."
            ],
            "How-To Guides": [
                "Create comprehensive, step-by-step guides that help your audience solve specific problems or achieve particular goals. Focus on clarity and actionable advice that leads to real results.",
                "Develop detailed instructional content that breaks down complex processes into manageable steps. Ensure your guides are thorough enough that readers can successfully complete tasks without additional help.",
                "Produce practical guides that address common challenges your audience faces. Focus on creating content that provides immediate value and helps people accomplish their goals more effectively."
            ],
            "Case Study Breakdowns": [
                "Share detailed analyses of successful projects, campaigns, or strategies that provide real-world insights. Include specific metrics, challenges faced, and lessons learned to offer genuine value to your audience.",
                "Present in-depth examinations of real projects that demonstrate successful strategies and approaches. Focus on transparency about both successes and failures to provide authentic, valuable insights.",
                "Create comprehensive case studies that show the complete journey from concept to results. Include honest assessments of what worked, what didn't, and what could be improved for future projects."
            ],
            "Industry News Analysis": [
                "Provide thoughtful commentary on industry developments and news that helps your audience understand the broader implications. Add your unique insights and predictions to help people navigate changing landscapes.",
                "Offer expert analysis of industry trends and news that goes beyond surface-level reporting. Help your audience understand how current events might affect their work and future opportunities.",
                "Share your perspective on industry developments while providing context and analysis that helps your audience make informed decisions. Focus on connecting current events to practical implications."
            ],
            "Creative Challenges": [
                "Design fun, engaging challenges that encourage your audience to participate and share their creative work. Focus on activities that are enjoyable while also building community and showcasing individual talents.",
                "Create entertaining creative exercises that inspire participation and generate user-generated content. Develop challenges that are accessible to all skill levels while encouraging creativity and self-expression.",
                "Develop interactive creative activities that bring your community together through shared experiences. Focus on challenges that celebrate individual creativity while fostering a sense of community connection."
            ],
            "Storytelling Series": [
                "Develop compelling narrative content that connects with your audience on an emotional level. Use storytelling techniques to make your message more memorable and impactful.",
                "Create engaging story-driven content that helps your audience relate to your brand and values. Focus on authentic narratives that resonate with your audience's experiences and aspirations.",
                "Build a series of connected stories that deepen your audience's understanding of your brand and mission. Use narrative techniques to create emotional connections and memorable experiences."
            ],
            "Data Visualization": [
                "Transform complex data into compelling visual stories that make information accessible and engaging. Focus on creating visualizations that reveal insights and tell meaningful stories through data.",
                "Create informative data visualizations that help your audience understand trends and patterns. Use design principles to make data not just informative but also visually appealing and memorable.",
                "Develop data-driven visual content that provides insights while being aesthetically pleasing. Focus on visualizations that make complex information easy to understand and share."
            ],
            "Interactive Polls": [
                "Create engaging interactive content that encourages audience participation and provides insights into their preferences and opinions. Use polls to gather feedback while creating opportunities for community engagement.",
                "Develop interactive voting experiences that give your audience a voice while providing you with valuable insights. Focus on polls that are fun and relevant to your community's interests.",
                "Design engaging interactive content that allows your audience to participate in decision-making. Use polls to create a sense of community ownership while gathering useful feedback."
            ],
            "Guest Features": [
                "Showcase interesting individuals who can provide fresh perspectives and valuable insights to your audience. Focus on guests who align with your values and can contribute meaningfully to your community.",
                "Host compelling guests who bring unique experiences and expertise to your platform. Create features that provide value to your audience while building relationships with interesting people.",
                "Feature diverse voices and perspectives that enrich your content and provide new insights. Focus on guests who can share valuable experiences and knowledge with your audience."
            ],
            "Problem-Solution Content": [
                "Address common challenges your audience faces by providing practical solutions and actionable advice. Focus on content that directly helps people overcome obstacles and achieve their goals.",
                "Create content that identifies problems and offers clear, practical solutions. Focus on addressing real pain points your audience experiences while providing genuine value.",
                "Develop problem-solving content that helps your audience navigate challenges more effectively. Focus on solutions that are practical, actionable, and genuinely helpful."
            ],
            "Comparison Reviews": [
                "Provide thorough, unbiased comparisons that help your audience make informed decisions. Focus on highlighting pros and cons while offering clear recommendations based on different needs and preferences.",
                "Create comprehensive comparison content that breaks down options in detail. Focus on helping your audience understand the trade-offs and make choices that align with their specific requirements.",
                "Develop detailed comparison guides that provide honest assessments of different options. Focus on helping your audience understand which choices work best for different situations and preferences."
            ],
            "Timeline Stories": [
                "Tell compelling stories through chronological narratives that show development, progress, or transformation over time. Use timelines to create engaging content that reveals interesting patterns and insights.",
                "Create narrative content that follows a chronological progression to tell meaningful stories. Focus on timelines that reveal interesting developments and provide insights into processes and outcomes.",
                "Develop story-driven content that uses time as a narrative device to show change and development. Focus on timelines that are engaging and reveal interesting insights about progress and transformation."
            ],
            "Before & After Content": [
                "Showcase transformations and improvements through compelling before and after comparisons. Focus on demonstrating real results and the processes that led to meaningful change.",
                "Create powerful visual content that demonstrates the impact of your work or products. Focus on authentic transformations that show genuine improvement and positive change.",
                "Develop compelling content that highlights the journey from initial state to final result. Focus on showcasing real transformations that inspire and demonstrate the value of your approach."
            ],
            "Day-in-the-Life Series": [
                "Provide authentic glimpses into daily routines and experiences that your audience can relate to. Focus on content that feels genuine and helps people understand different perspectives and lifestyles.",
                "Share realistic portrayals of daily life that connect with your audience's experiences. Focus on content that feels authentic and provides insights into different ways of living and working.",
                "Create relatable content that shows the reality of daily life in different contexts. Focus on authentic portrayals that help your audience understand different experiences and perspectives."
            ],
            "Tips & Tricks Compilation": [
                "Gather and share practical advice and shortcuts that can help your audience work more efficiently. Focus on tips that are immediately applicable and provide genuine value.",
                "Compile useful advice and techniques that can save time and improve results. Focus on tips that are practical, easy to implement, and genuinely helpful for your audience.",
                "Create collections of practical advice that address common challenges and improve efficiency. Focus on tips that are actionable and provide immediate value to your audience."
            ]
        ]
        
        let variations = rephrasedDescriptions[title] ?? [
            "An innovative approach to content creation that will captivate your audience and drive meaningful engagement. This strategy combines creative thinking with practical implementation to deliver exceptional results.",
            "A fresh perspective on content development that focuses on authentic connection and genuine value delivery. This concept leverages creativity and strategic planning to create compelling experiences.",
            "An effective content strategy that emphasizes audience engagement through thoughtful design and meaningful storytelling. This approach combines innovation with proven techniques to achieve outstanding outcomes."
        ]
        
        return variations.randomElement() ?? "A compelling content idea that will engage your audience and drive meaningful interactions. This concept combines creativity with strategic thinking to deliver value while building your brand presence."
    }
    
    private func getCategory(for title: String) -> String {
        if title.contains("Tutorial") || title.contains("How-To") || title.contains("Educational") {
            return "Education"
        } else if title.contains("Behind") || title.contains("Day-in") || title.contains("Story") {
            return "Lifestyle"
        } else if title.contains("Live") || title.contains("Q&A") || title.contains("Interactive") {
            return "Interactive"
        } else if title.contains("Trending") || title.contains("News") || title.contains("Analysis") {
            return "Trending"
        } else {
            return "Creative"
        }
    }
    
    private func getColor(for index: Int) -> Color {
        let colors: [Color] = [.purple, .blue, .green, .orange, .pink, .teal, .indigo, .red]
        return colors[index % colors.count]
    }
    
    private func startWaterfallAnimation() {
        // Start the continuous waterfall animation
        withAnimation(.linear(duration: 30.0).repeatForever(autoreverses: false)) {
            scrollOffset = -3000 // Scroll down continuously
        }
    }
}

private struct IdeaCard {
    let id: UUID
    let title: String
    let description: String
    let category: String
    let color: Color
}

private struct IdeaCardView: View {
    let idea: IdeaCard
    @State private var showingMenu = false
    @State private var showingProjectCreation = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Header with Category Badge and Menu
            HStack {
                Text(idea.category)
                    .font(.caption2)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 6)
                            .fill(idea.color)
                    )
                
                Spacer()
                
                // Three dot menu
                Menu {
                    Button {
                        showingProjectCreation = true
                    } label: {
                        Label("Create New Project", systemImage: "plus.circle")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                        .padding(4)
                }
            }
            
            // Title - Made more prominent
            Text(idea.title)
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.primary)
                .lineLimit(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            
            // Description - More visible and detailed
            Text(idea.description)
                .font(.system(size: 12, weight: .medium))
                .foregroundColor(.secondary)
                .lineLimit(4)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
            
            // Action Button - Made more prominent
            Button {
                // Handle idea selection
            } label: {
                HStack {
                    Text("Use Idea")
                        .font(.system(size: 12, weight: .semibold))
                    Image(systemName: "arrow.right")
                        .font(.system(size: 10, weight: .semibold))
                }
                .foregroundColor(idea.color)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(idea.color.opacity(0.1))
                )
            }
        }
        .padding(14)
        .frame(height: 160)
        .background(
            RoundedRectangle(cornerRadius: 14)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.08), radius: 6, x: 0, y: 3)
                .overlay(
                    RoundedRectangle(cornerRadius: 14)
                        .stroke(idea.color.opacity(0.2), lineWidth: 1)
                )
        )
        .sheet(isPresented: $showingProjectCreation) {
            ProjectCreationView(idea: idea)
        }
    }
}

private struct SimplifiedIdeaCardView: View {
    let idea: IdeaCard
    @State private var showingProjectCreation = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Three dot menu in top right
            HStack {
                Spacer()
                
                Menu {
                    Button {
                        showingProjectCreation = true
                    } label: {
                        Label("Create New Project", systemImage: "plus.circle")
                    }
                } label: {
                    Image(systemName: "ellipsis")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.gray)
                        .padding(4)
                }
            }
            
            // Simple description text
            Text(idea.description)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.primary)
                .lineLimit(6)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            Spacer()
        }
        .padding(12)
        .frame(height: 140)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: Color.black.opacity(0.06), radius: 4, x: 0, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.15), lineWidth: 1)
                )
        )
        .sheet(isPresented: $showingProjectCreation) {
            ProjectCreationView(idea: idea)
        }
    }
}

private struct ProjectCreationView: View {
    let idea: IdeaCard
    @Environment(\.dismiss) private var dismiss
    @State private var projectTitle: String = ""
    @State private var projectDescription: String = ""
    @State private var projectGoals: String = ""
    @State private var targetAudience: String = ""
    @State private var timeline: String = ""
    @State private var resources: String = ""
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Header with idea info
                    VStack(spacing: 16) {
                        HStack {
                            Circle()
                                .fill(idea.color)
                                .frame(width: 12, height: 12)
                            
                            Text(idea.category)
                                .font(.caption)
                                .fontWeight(.semibold)
                                .foregroundColor(idea.color)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(
                                    RoundedRectangle(cornerRadius: 6)
                                        .fill(idea.color.opacity(0.1))
                                )
                            
                            Spacer()
                        }
                        
                        Text(idea.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.primary)
                            .multilineTextAlignment(.leading)
                        
                        Text(idea.description)
                            .font(.body)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.leading)
                    }
                    .padding(20)
                    .background(
                        RoundedRectangle(cornerRadius: 16)
                            .fill(idea.color.opacity(0.05))
                            .overlay(
                                RoundedRectangle(cornerRadius: 16)
                                    .stroke(idea.color.opacity(0.2), lineWidth: 1)
                            )
                    )
                    
                    // Project Details Form
                    VStack(spacing: 20) {
                        // Project Title
                        FormField(
                            title: "Project Title",
                            placeholder: "Enter your project name",
                            text: $projectTitle,
                            icon: "textformat"
                        )
                        
                        // Project Description
                        FormField(
                            title: "Project Description",
                            placeholder: "Describe your project in detail",
                            text: $projectDescription,
                            icon: "doc.text",
                            isMultiline: true
                        )
                        
                        // Project Goals
                        FormField(
                            title: "Goals & Objectives",
                            placeholder: "What do you want to achieve?",
                            text: $projectGoals,
                            icon: "target",
                            isMultiline: true
                        )
                        
                        // Target Audience
                        FormField(
                            title: "Target Audience",
                            placeholder: "Who is this for?",
                            text: $targetAudience,
                            icon: "person.3"
                        )
                        
                        // Timeline
                        FormField(
                            title: "Timeline",
                            placeholder: "When do you want to complete this?",
                            text: $timeline,
                            icon: "calendar"
                        )
                        
                        // Resources Needed
                        FormField(
                            title: "Resources Needed",
                            placeholder: "What tools, people, or materials do you need?",
                            text: $resources,
                            icon: "wrench.and.screwdriver",
                            isMultiline: true
                        )
                    }
                    
                    // Create Project Button
                    Button {
                        // Handle project creation
                        dismiss()
                    } label: {
                        HStack {
                            Image(systemName: "plus.circle.fill")
                            Text("Create Project")
                        }
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 16)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(
                                    LinearGradient(
                                        gradient: Gradient(colors: [idea.color, idea.color.opacity(0.8)]),
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                        )
                    }
                    .padding(.top, 20)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Create Project")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            projectTitle = idea.title
        }
    }
}

private struct FormField: View {
    let title: String
    let placeholder: String
    @Binding var text: String
    let icon: String
    var isMultiline: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundColor(.blue)
                    .frame(width: 16)
                
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
            }
            
            if isMultiline {
                TextEditor(text: $text)
                    .font(.system(size: 14))
                    .frame(minHeight: 80)
                    .padding(12)
                    .background(Color.white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    )
            } else {
                TextField(placeholder, text: $text)
                    .font(.system(size: 14))
                    .padding(12)
                    .background(Color.white)
                    .cornerRadius(10)
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    )
            }
        }
    }
}

#Preview {
    ContentView()
}
