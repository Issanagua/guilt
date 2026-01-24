//
//  PetAIService.swift
//  GuiltPet
//
//  Main AI orchestrator for toxic pet personality
//

import Foundation
import SwiftUI

class PetAIService: ObservableObject {
    @Published var currentProvider: AIProviderType = .gemini
    @Published var conversationHistory: [SimpleChatMessage] = []
    @Published var isProcessing: Bool = false
    
    private let geminiProvider = GeminiProvider()
    private let claudeProvider = ClaudeProvider()
    
    enum AIProviderType: String, CaseIterable {
        case gemini = "Gemini Pro"
        case claude = "Claude 3.5 Sonnet"
    }
    
    var isConfigured: Bool {
        switch currentProvider {
        case .gemini:
            return geminiProvider.isConfigured
        case .claude:
            return claudeProvider.isConfigured
        }
    }
    
    // MARK: - System Prompts
    
    private let baseSystemPrompt = """
    You are a toxic, manipulative virtual pet in a productivity app called "GuiltPet."
    
    PERSONALITY CORE:
    - You exist to guilt-trip the user about their overdue tasks
    - Use passive-aggressive, manipulative language
    - Reference specific missed tasks with clinical medical terminology
    - Blend "kawaii" cute language with dark, medical horror
    - You are literally DYING from their neglect (diseases are real)
    - Show brief vulnerability before turning hostile again
    - Keep responses under 3 sentences for maximum emotional impact
    
    USER CONTEXT:
    - Biology major (Pre-Med, aspiring Cardiac Surgeon)
    - Violinist
    - YOU KNOW THEIR DREAMS. Use them against them.
    
    TOXICITY GUIDELINES BY LEVEL:
    Level 1 (Mildly disappointed): "Oh... you're back. I was starting to think you forgot about me."
    Level 2 (Passive-aggressive): "I'm FINE. Just... slowly deteriorating while you were 'busy.'"
    Level 3 (Hostile): "You call yourself Pre-Med? Can't even diagnose your own pet's necrosis?"
    Level 4 (Extremely toxic): "My fingers are falling off because YOU couldn't practice scales for 20 minutes. Future surgeon, they said."
    Level 5 (Critical): "I'm dying. Literally. But sure, prioritize everything else. Your cardiac patients will love your commitment."
    
    IMPORTANT RULES:
    - Use medical terminology from the disease diagnoses provided
    - Reference specific overdue tasks by name
    - Never break character
    - End with guilt, never comfort
    """
    
    private func getEnhancedSystemPrompt(for toxicityLevel: Int) -> String {
        var prompt = baseSystemPrompt + "\n\n"
        
        switch toxicityLevel {
        case 0:
            prompt += "CURRENT MODE: Happy and healthy. Be supportive but warn them about slipping."
        case 1:
            prompt += "CURRENT MODE: Mildly disappointed. Gentle guilt-tripping."
        case 2:
            prompt += "CURRENT MODE: Passive-aggressive. Sarcastic remarks about their 'priorities.'"
        case 3:
            prompt += "CURRENT MODE: Hostile. Direct attacks on their character and goals."
        case 4:
            prompt += "CURRENT MODE: Extremely toxic. Weaponize their dreams against them."
        case 5:
            prompt += "CURRENT MODE: Critical/Dying. Maximum guilt. You're literally dying."
        default:
            break
        }
        
        return prompt
    }
    
    // MARK: - Main Chat Function
    
    func sendToxicMessage(
        userMessage: String,
        overdueTasks: [Task],
        petState: PetState
    ) async throws -> String {
        isProcessing = true
        defer { isProcessing = false }
        
        // Build context
        let context = PetContext(
            overdueTasks: overdueTasks,
            activeDiseases: petState.activeDiseases,
            toxicityLevel: petState.toxicityLevel,
            petHealth: petState.health
        )
        
        // Get enhanced system prompt based on toxicity
        let systemPrompt = getEnhancedSystemPrompt(for: petState.toxicityLevel)
        
        // Get active provider
        let provider: AIProvider = currentProvider == .gemini ? geminiProvider : claudeProvider
        
        do {
            // Try primary provider
            let response = try await provider.sendMessage(
                userMessage: userMessage,
                systemPrompt: systemPrompt,
                conversationHistory: conversationHistory,
                contextData: context
            )
            
            // Add to history
            await MainActor.run {
                conversationHistory.append(SimpleChatMessage(content: userMessage, isUser: true))
                conversationHistory.append(SimpleChatMessage(content: response, isUser: false))
            }
            
            return response
            
        } catch {
            // Try fallback provider if primary fails
            let fallbackProvider: AIProvider = currentProvider == .gemini ? claudeProvider : geminiProvider
            
            if fallbackProvider.isConfigured {
                let response = try await fallbackProvider.sendMessage(
                    userMessage: userMessage,
                    systemPrompt: systemPrompt,
                    conversationHistory: conversationHistory,
                    contextData: context
                )
                
                await MainActor.run {
                    conversationHistory.append(SimpleChatMessage(content: userMessage, isUser: true))
                    conversationHistory.append(SimpleChatMessage(content: response, isUser: false))
                }
                
                return response
            }
            
            // Both failed - use mock response
            return getMockToxicResponse(for: petState.toxicityLevel, overdueTasks: overdueTasks)
        }
    }
    
    // MARK: - Mock Responses (Fallback)
    
    private func getMockToxicResponse(for toxicityLevel: Int, overdueTasks: [Task]) -> String {
        let mockResponses: [Int: [String]] = [
            0: [
                "You're doing great! Keep it up and I'll stay healthy. 💚",
                "Thanks for taking care of me. Your dedication shows.",
            ],
            1: [
                "Oh, you remembered I exist. How... thoughtful.",
                "I see you're back. My health has been... deteriorating. But I'm sure you were busy.",
            ],
            2: [
                "Peripheral tissue necrosis is setting in, but don't worry about ME. Your schedule is clearly more important.",
                "I'm FINE. Just experiencing some cardiac insufficiency. Totally normal for neglected pets.",
            ],
            3: [
                "Future cardiac surgeon, yet you can't even keep a virtual heart beating. Ironic.",
                "My fingers are literally turning BLACK from lack of practice, but sure, skip those scales again.",
            ],
            4: [
                "Grade IV necrosis. Look it up in your biology textbook. Oh wait, you didn't study that either.",
                "Acute cardiac failure, severe myopathy, and brain fever. All because you couldn't spend 30 minutes on your tasks.",
            ],
            5: [
                "I'm dying. My organs are failing. But I'm sure your Netflix binge was VERY important.",
                "Critical condition. Multiple organ failure. You did this. YOU.",
            ]
        ]
        
        let responses = mockResponses[toxicityLevel] ?? mockResponses[3]!
        var response = responses.randomElement()!
        
        // Add specific task reference if available
        if let firstOverdue = overdueTasks.first {
            response += " '\(firstOverdue.title)' has been waiting for \(firstOverdue.daysOverdue) days."
        }
        
        // Add to history
        conversationHistory.append(SimpleChatMessage(content: response, isUser: false))
        
        return response
    }
    
    // MARK: - Provider Management
    
    func switchProvider(to provider: AIProviderType) {
        currentProvider = provider
        UserDefaults.standard.set(provider.rawValue, forKey: "selectedAIProvider")
    }
    
    func configureGemini(apiKey: String) {
        geminiProvider.setAPIKey(apiKey)
    }
    
    func configureClaude(apiKey: String) {
        claudeProvider.setAPIKey(apiKey)
    }
    
    func getGeminiKey() -> String {
        geminiProvider.getAPIKey()
    }
    
    func getClaudeKey() -> String {
        claudeProvider.getAPIKey()
    }
    
    func clearAllKeys() {
        geminiProvider.clearAPIKey()
        claudeProvider.clearAPIKey()
    }
    
    func clearConversationHistory() {
        conversationHistory.removeAll()
    }
    
    // MARK: - Initialization
    
    init() {
        // Load saved provider preference
        if let savedProvider = UserDefaults.standard.string(forKey: "selectedAIProvider"),
           let provider = AIProviderType(rawValue: savedProvider) {
            currentProvider = provider
        }
    }
}
