//
//  BlockingOverlayView.swift
//  GuiltPet
//
//  The "Trap" - Users cannot escape until they seal the pact
//

import SwiftUI

struct BlockingOverlayView: View {
    @StateObject private var aiService = PetAIService()
    @State private var userInput: String = ""
    @State private var fillProgress: Double = 0.0
    @State private var showPactButton: Bool = false
    @State private var petResponse: String = ""
    @State private var isTyping: Bool = false
    
    let overdueTasks: [Task]
    let petState: PetState
    let onEscape: () -> Void
    
    @FocusState private var isInputFocused: Bool
    
    var body: some View {
        ZStack {
            // Dark, clinical background
            LinearGradient(
                colors: [
                    Color.black,
                    Color(red: 0.1, green: 0, blue: 0.05)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header: Pet Status
                petStatusHeader
                    .padding(.top, 60)
                    .padding(.bottom, 20)
                
                // Chat History
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 12) {
                            // Initial greeting
                            if aiService.conversationHistory.isEmpty {
                                initialGreeting
                                    .id("initial")
                            }
                            
                            // Conversation
                            ForEach(aiService.conversationHistory) { message in
                                ChatBubbleView(message: message)
                                    .id(message.id)
                            }
                            
                            // Typing indicator
                            if isTyping {
                                typingIndicator
                            }
                        }
                        .padding(.vertical, 16)
                    }
                    .onChange(of: aiService.conversationHistory.count) { _, _ in
                        if let lastMessage = aiService.conversationHistory.last {
                            withAnimation {
                                proxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                
                Spacer()
                
                // Pact Button (appears after 3 messages)
                if showPactButton {
                    pactButtonSection
                        .padding(.horizontal, 20)
                        .padding(.bottom, 16)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
                
                // Input Field
                messageInputField
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
            }
        }
        .interactiveDismissDisabled()
        .onAppear {
            // Send initial toxic greeting
            sendInitialGreeting()
        }
    }
    
    // MARK: - UI Components
    
    private var petStatusHeader: some View {
        VStack(spacing: 8) {
            // Pet emoji (changes based on health)
            Text(PetMood.from(health: petState.health).rawValue)
                .font(.system(size: 72))
                .shadow(color: petState.isDying ? .red : .clear, radius: 20)
            
            // Health bar
            VStack(spacing: 4) {
                HStack {
                    Text("VITAL SIGNS")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(.white.opacity(0.6))
                    Spacer()
                    Text("\(Int(petState.health))%")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(healthColor)
                }
                
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 4)
                            .fill(.ultraThinMaterial)
                            .frame(height: 8)
                        
                        RoundedRectangle(cornerRadius: 4)
                            .fill(
                                LinearGradient(
                                    colors: [healthColor, healthColor.opacity(0.7)],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * (petState.health / 100.0), height: 8)
                    }
                }
                .frame(height: 8)
            }
            .padding(.horizontal, 40)
            
            // Active diseases
            if !petState.activeDiseases.isEmpty {
                VStack(spacing: 4) {
                    ForEach(Array(petState.activeDiseases.keys), id: \.self) { disease in
                        HStack {
                            Text(disease.icon)
                            Text(disease.medicalTerminology)
                                .font(.system(size: 11, weight: .medium, design: .monospaced))
                                .foregroundColor(.red.opacity(0.9))
                        }
                    }
                }
                .padding(.top, 8)
            }
        }
    }
    
    private var initialGreeting: some View {
        VStack(spacing: 12) {
            Text("⚠️ OVERDUE TASKS DETECTED")
                .font(.system(size: 14, weight: .heavy, design: .monospaced))
                .foregroundColor(.red)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
                .background(
                    RoundedRectangle(cornerRadius: 8)
                        .fill(.ultraThinMaterial)
                )
            
            Text("You must confront your neglect.")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
        }
        .padding(.vertical, 20)
    }
    
    private var typingIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<3) { index in
                Circle()
                    .fill(Color.gray.opacity(0.6))
                    .frame(width: 8, height: 8)
                    .scaleEffect(isTyping ? 1.0 : 0.5)
                    .animation(
                        .easeInOut(duration: 0.6)
                        .repeatForever()
                        .delay(Double(index) * 0.2),
                        value: isTyping
                    )
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(Color.white.opacity(0.1))
        )
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 12)
    }
    
    private var pactButtonSection: some View {
        VStack(spacing: 12) {
            Text("You may now attempt to escape...")
                .font(.system(size: 13, weight: .medium, design: .monospaced))
                .foregroundColor(.white.opacity(0.6))
            
            LiquidGlassButton(
                fillProgress: $fillProgress,
                onComplete: sealPact,
                onRelease: handleEarlyRelease
            )
        }
    }
    
    private var messageInputField: some View {
        HStack(spacing: 12) {
            TextField("Type your response...", text: $userInput)
                .font(.system(size: 16, weight: .medium, design: .rounded))
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 20)
                        .fill(.ultraThinMaterial)
                )
                .foregroundColor(.white)
                .focused($isInputFocused)
                .submitLabel(.send)
                .onSubmit {
                    sendMessage()
                }
            
            Button(action: sendMessage) {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(userInput.isEmpty ? .gray : Color(red: 0.6, green: 0.1, blue: 0.1))
            }
            .disabled(userInput.isEmpty || isTyping)
        }
    }
    
    // MARK: - Computed Properties
    
    private var healthColor: Color {
        switch petState.health {
        case 80...100: return .green
        case 50..<80: return .yellow
        case 20..<50: return .orange
        default: return .red
        }
    }
    
    // MARK: - Actions
    
    private func sendInitialGreeting() {
        // Haptic: Trap activated
        HapticEngine.shared.playToxicTrap()
        
        Task {
            isTyping = true
            // Typing pulse
            HapticEngine.shared.playTypingPulse()
            
            try? await Task.sleep(nanoseconds: 1_000_000_000) // 1 second delay
            
            do {
                let greeting = try await aiService.sendToxicMessage(
                    userMessage: "User opened the app with overdue tasks",
                    overdueTasks: overdueTasks,
                    petState: petState
                )
                isTyping = false
                
                // Haptic: Toxic message arrived
                HapticEngine.shared.playToxicAlert()
                
            } catch {
                isTyping = false
                // Fallback greeting
                let fallback = SimpleChatMessage(
                    content: "Oh, you're back. My health has been deteriorating while you were 'busy.'",
                    isUser: false
                )
                aiService.conversationHistory.append(fallback)
                
                // Haptic: Toxic message arrived
                HapticEngine.shared.playToxicAlert()
            }
        }
    }
    
    private func sendMessage() {
        guard !userInput.trimmingCharacters(in: .whitespaces).isEmpty else { return }
        
        let message = userInput
        userInput = ""
        isInputFocused = false
        
        // Haptic: User sent message (sterile click)
        HapticEngine.shared.playSterileClick()
        
        Task {
            isTyping = true
            
            // Typing pulse
            HapticEngine.shared.playTypingPulse()
            
            do {
                let response = try await aiService.sendToxicMessage(
                    userMessage: message,
                    overdueTasks: overdueTasks,
                    petState: petState
                )
                
                isTyping = false
                
                // Haptic: Toxic response based on pet state
                HapticEngine.shared.playToxicityFeedback(level: petState.toxicityLevel)
                
                // Show pact button after 3 exchanges
                if aiService.conversationHistory.filter({ $0.isUser }).count >= 3 {
                    withAnimation(.spring()) {
                        showPactButton = true
                    }
                    // Haptic: Button appeared (sterile present)
                    HapticEngine.shared.playSterilePresent()
                }
                
            } catch {
                isTyping = false
                // Haptic: Error
                HapticEngine.shared.playToxicFailure()
            }
        }
    }
    
    private func sealPact() {
        // Haptic feedback - Unlocking escape
        HapticEngine.shared.playDopamineUnlock()
        
        // Escape animation
        withAnimation(.easeOut(duration: 0.5)) {
            onEscape()
        }
    }
    
    private func handleEarlyRelease() {
        // Pet mocks the user for releasing early
        let mockMessages = [
            "Weak. Can't even hold a button for 10 seconds? Pathetic.",
            "You released too early. Just like how you quit on your violin practice.",
            "Commitment issues, I see. That'll serve you well in surgery. 🙄",
            "Try again. And this time, don't give up like you gave up on your tasks."
        ]
        
        let mockMessage = SimpleChatMessage(
            content: mockMessages.randomElement()!,
            isUser: false
        )
        
        withAnimation {
            aiService.conversationHistory.append(mockMessage)
        }
        
        // Note: Blood drain haptic already handled in LiquidGlassButton
        // This is just for the toxic message arrival
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            HapticEngine.shared.playToxicAlert()
        }
    }
}

#Preview {
    BlockingOverlayView(
        overdueTasks: [
            Task(title: "Practice scales", description: "30 minutes", category: .violin, dueDate: Date().addingTimeInterval(-86400 * 3)),
            Task(title: "Study cardiac anatomy", description: "Chapter 12", category: .biology, dueDate: Date().addingTimeInterval(-86400))
        ],
        petState: {
            var state = PetState()
            state.activeDiseases = [
                .fingerNecrosis: 60.0,
                .heartFailure: 30.0
            ]
            state.health = 55.0
            return state
        }(),
        onEscape: {
            print("Escaped!")
        }
    )
}
