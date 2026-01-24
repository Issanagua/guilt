//
//  ContentView.swift
//  GuiltPet
//
//  Main dashboard view
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var tasks: [Task]
    @EnvironmentObject var aiService: PetAIService
    
    @State private var petState = PetState()
    @State private var showBlockingOverlay = false
    @State private var showSettings = false
    @State private var showAddTask = false
    
    private var overdueTasks: [Task] {
        tasks.filter { $0.isOverdue }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                // Kawaii gradient background
                LinearGradient(
                    colors: [
                        Color(red: 1.0, green: 0.7, blue: 0.85), // Pastel pink
                        Color(red: 0.71, green: 0.89, blue: 0.84), // Mint
                        Color(red: 0.78, green: 0.81, blue: 0.92) // Lavender
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Pet Status Card
                        petStatusCard
                        
                        // Quick Stats
                        quickStatsSection
                        
                        // Task List
                        taskListSection
                        
                        Spacer(minLength: 40)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("GuiltPet")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(action: { showSettings = true }) {
                        Image(systemName: "gearshape.fill")
                            .foregroundColor(.black.opacity(0.6))
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showAddTask = true }) {
                        Image(systemName: "plus.circle.fill")
                            .foregroundColor(.black.opacity(0.6))
                    }
                }
            }
        }
        .fullScreenCover(isPresented: $showBlockingOverlay) {
            BlockingOverlayView(
                overdueTasks: overdueTasks,
                petState: petState,
                onEscape: {
                    showBlockingOverlay = false
                }
            )
        }
        .sheet(isPresented: $showSettings) {
            SettingsView()
        }
        .sheet(isPresented: $showAddTask) {
            AddTaskView()
        }
        .onAppear {
            checkForOverdueTasks()
        }
        .onChange(of: tasks.count) { _, _ in
            checkForOverdueTasks()
        }
    }
    
    // MARK: - UI Components
    
    private var petStatusCard: some View {
        VStack(spacing: 20) {
            // Pet avatar
            Text(PetMood.from(health: petState.health).rawValue)
                .font(.system(size: 100))
                .shadow(color: petState.isDying ? .red.opacity(0.6) : .clear, radius: 30)
            
            // Health bar
            VStack(spacing: 10) {
                HStack {
                    Text("HEALTH")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .tracking(1.2)
                        .foregroundColor(.black.opacity(0.5))
                    Spacer()
                    Text("\(Int(petState.health))")
                        .font(.system(size: 28, weight: .thin, design: .rounded))
                        .foregroundColor(healthColor)
                }
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.black.opacity(0.06))
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [healthColor, healthColor.opacity(0.8)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * (petState.health / 100.0), height: 8)
                            .animation(.spring(response: 0.6, dampingFraction: 0.8), value: petState.health)
                    }
                }
                .frame(height: 8)
            }
            
            // Active diseases
            if !petState.activeDiseases.isEmpty {
                Divider()
                    .padding(.vertical, 4)
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("ACTIVE CONDITIONS")
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .tracking(1.2)
                        .foregroundColor(.black.opacity(0.5))
                    
                    ForEach(Array(petState.activeDiseases.keys.sorted(by: { petState.activeDiseases[$0]! > petState.activeDiseases[$1]! })), id: \.self) { disease in
                        HStack(spacing: 12) {
                            Text(disease.icon)
                                .font(.system(size: 20))
                            VStack(alignment: .leading, spacing: 3) {
                                Text(disease.rawValue)
                                    .font(.system(size: 14, weight: .medium, design: .rounded))
                                    .foregroundColor(.black.opacity(0.8))
                                Text(disease.medicalTerminology)
                                    .font(.system(size: 10, weight: .regular, design: .rounded))
                                    .tracking(0.3)
                                    .foregroundColor(.red.opacity(0.7))
                            }
                            Spacer()
                            Text("\(Int(petState.activeDiseases[disease] ?? 0))")
                                .font(.system(size: 20, weight: .thin, design: .rounded))
                                .foregroundColor(.red)
                        }
                        .padding(.vertical, 2)
                    }
                }
            }
        }
        .padding(24)
        .background(
            RoundedRectangle(cornerRadius: 32, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.08), radius: 20, x: 0, y: 10)
                .shadow(color: .black.opacity(0.04), radius: 1, x: 0, y: 1)
        )
    }
    
    private var quickStatsSection: some View {
        HStack(spacing: 12) {
            statCard(
                icon: "checkmark.circle.fill",
                value: "\(tasks.filter { $0.isCompleted }.count)",
                label: "Completed",
                color: .green
            )
            
            statCard(
                icon: "clock.fill",
                value: "\(tasks.filter { !$0.isCompleted && !$0.isOverdue }.count)",
                label: "Pending",
                color: .blue
            )
            
            statCard(
                icon: "exclamationmark.triangle.fill",
                value: "\(overdueTasks.count)",
                label: "Overdue",
                color: .red
            )
        }
    }
    
    private func statCard(icon: String, value: String, label: String, color: Color) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundColor(color)
            
            Text(value)
                .font(.system(size: 32, weight: .thin, design: .rounded))
                .foregroundColor(.black.opacity(0.85))
            
            Text(label.uppercased())
                .font(.system(size: 9, weight: .semibold, design: .rounded))
                .tracking(1.0)
                .foregroundColor(.black.opacity(0.45))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
                .shadow(color: .black.opacity(0.03), radius: 1, x: 0, y: 1)
        )
    }
    
    private var taskListSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("TASKS")
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .tracking(1.5)
                .foregroundColor(.black.opacity(0.6))
            
            if tasks.isEmpty {
                emptyStateView
            } else {
                ForEach(tasks.sorted(by: { !$0.isOverdue && $1.isOverdue })) { task in
                    TaskRowView(task: task, onToggle: {
                        toggleTask(task)
                    }, onDelete: {
                        deleteTask(task)
                    })
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 18) {
            Text("📝")
                .font(.system(size: 64))
            
            Text("No tasks yet")
                .font(.system(size: 19, weight: .medium, design: .rounded))
                .foregroundColor(.black.opacity(0.7))
            
            Text("TAP + TO ADD YOUR FIRST TASK")
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .tracking(1.2)
                .foregroundColor(.black.opacity(0.4))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 48)
        .background(
            RoundedRectangle(cornerRadius: 28, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.05), radius: 12, x: 0, y: 4)
        )
    }
    
    private var healthColor: Color {
        switch petState.health {
        case 80...100: return .green
        case 50..<80: return .yellow
        case 20..<50: return .orange
        default: return .red
        }
    }
    
    // MARK: - Actions
    
    private func checkForOverdueTasks() {
        let oldHealth = petState.health
        petState.updateDiseases(from: overdueTasks)
        
        // Haptic: Pet state changed
        if oldHealth != petState.health {
            HapticEngine.shared.playPetStateChange(oldHealth: oldHealth, newHealth: petState.health)
        }
        
        if !overdueTasks.isEmpty {
            // Trigger the trap
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                showBlockingOverlay = true
            }
        }
    }
    
    private func toggleTask(_ task: Task) {
        task.isCompleted.toggle()
        if task.isCompleted {
            task.completedAt = Date()
            // Haptic: Task completed (dopamine success)
            HapticEngine.shared.playDopamineSuccess()
        } else {
            task.completedAt = nil
            // Haptic: Task uncompleted (sterile tap)
            HapticEngine.shared.playSterileTap()
        }
        
        try? modelContext.save()
        checkForOverdueTasks()
    }
    
    private func deleteTask(_ task: Task) {
        // Haptic: Task deleted (visceral thump)
        HapticEngine.shared.playVisceralThump()
        
        modelContext.delete(task)
        try? modelContext.save()
    }
}

// MARK: - Task Row View

struct TaskRowView: View {
    let task: Task
    let onToggle: () -> Void
    let onDelete: () -> Void
    
    @State private var isPressed = false
    
    var body: some View {
        HStack(spacing: 14) {
            Button(action: onToggle) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 26))
                    .foregroundColor(task.isCompleted ? .green : (task.isOverdue ? .red : .gray))
            }
            .buttonStyle(ScaleButtonStyle())
            
            VStack(alignment: .leading, spacing: 6) {
                Text(task.title)
                    .font(.system(size: 16, weight: .medium, design: .rounded))
                    .foregroundColor(.black.opacity(0.85))
                    .strikethrough(task.isCompleted)
                
                HStack(spacing: 6) {
                    Text(task.category.icon)
                        .font(.system(size: 13))
                    Text(task.category.rawValue.uppercased())
                        .font(.system(size: 10, weight: .semibold, design: .rounded))
                        .tracking(0.8)
                        .foregroundColor(.black.opacity(0.5))
                    
                    if task.isOverdue && !task.isCompleted {
                        Text("•")
                            .foregroundColor(.red.opacity(0.5))
                        Text("\(task.daysOverdue)D OVERDUE")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .tracking(0.5)
                            .foregroundColor(.red)
                    }
                }
            }
            
            Spacer()
            
            Button(action: onDelete) {
                Image(systemName: "trash.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.red.opacity(0.6))
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(18)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(task.isOverdue && !task.isCompleted ? 
                      Color.red.opacity(0.08) : 
                      Color.white.opacity(0.6))
                .shadow(color: .black.opacity(0.04), radius: 8, x: 0, y: 2)
        )
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .onLongPressGesture(minimumDuration: 0.05, pressing: { pressing in
            isPressed = pressing
        }, perform: {})
    }
}

// MARK: - Scale Button Style

struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1.0)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Add Task View

struct AddTaskView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var category: TaskCategory = .coding
    @State private var dueDate: Date = Date().addingTimeInterval(86400)
    
    var body: some View {
        NavigationView {
            Form {
                Section("Task Details") {
                    TextField("Title", text: $title)
                    TextField("Description", text: $description)
                }
                
                Section("Category") {
                    Picker("Category", selection: $category) {
                        ForEach(TaskCategory.allCases, id: \.self) { cat in
                            HStack {
                                Text(cat.icon)
                                Text(cat.rawValue)
                            }
                            .tag(cat)
                        }
                    }
                    .onChange(of: category) { _, _ in
                        // Haptic: Category changed
                        HapticEngine.shared.playSterileSelection()
                    }
                }
                
                Section("Due Date") {
                    DatePicker("Due Date", selection: $dueDate, displayedComponents: [.date, .hourAndMinute])
                }
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        HapticEngine.shared.playSterileDismiss()
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add") {
                        addTask()
                    }
                    .disabled(title.isEmpty)
                }
            }
        }
    }
    
    private func addTask() {
        // Haptic: Task added (dopamine success)
        HapticEngine.shared.playDopamineSuccess()
        
        let newTask = Task(
            title: title,
            description: description,
            category: category,
            dueDate: dueDate
        )
        
        modelContext.insert(newTask)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Task.self, ChatMessage.self, ChatSession.self])
        .environmentObject(PetAIService())
}
