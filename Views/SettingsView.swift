//
//  SettingsView.swift
//  GuiltPet
//
//  Settings for dual AI provider management
//

import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var aiService: PetAIService
    @State private var geminiKey: String = ""
    @State private var claudeKey: String = ""
    @State private var showGeminiKey: Bool = false
    @State private var showClaudeKey: Bool = false
    @State private var selectedProvider: PetAIService.AIProviderType = .gemini
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ZStack {
                // Kawaii gradient background
                LinearGradient(
                    colors: [
                        Color(red: 1.0, green: 0.7, blue: 0.85), // Pastel pink
                        Color(red: 0.78, green: 0.81, blue: 0.92) // Lavender
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // Header
                        headerSection
                        
                        // AI Provider Selection
                        providerSelectionSection
                        
                        // Gemini Configuration
                        geminiConfigSection
                        
                        // Claude Configuration
                        claudeConfigSection
                        
                        // Danger Zone
                        dangerZoneSection
                        
                        Spacer(minLength: 40)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .onAppear {
            loadKeys()
            selectedProvider = aiService.currentProvider
        }
    }
    
    // MARK: - UI Sections
    
    private var headerSection: some View {
        VStack(spacing: 12) {
            Text("🤖")
                .font(.system(size: 68))
            
            Text("AI Configuration")
                .font(.system(size: 28, weight: .medium, design: .rounded))
                .foregroundColor(.black.opacity(0.85))
            
            Text("CONFIGURE YOUR TOXIC PET'S AI BRAIN")
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .tracking(1.2)
                .foregroundColor(.black.opacity(0.45))
        }
        .padding(.top, 24)
    }
    
    private var providerSelectionSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("ACTIVE AI PROVIDER")
                .font(.system(size: 11, weight: .semibold, design: .rounded))
                .tracking(1.2)
                .foregroundColor(.black.opacity(0.6))
            
            Picker("Provider", selection: $selectedProvider) {
                ForEach(PetAIService.AIProviderType.allCases, id: \.self) { provider in
                    Text(provider.rawValue).tag(provider)
                }
            }
            .pickerStyle(.segmented)
            .onChange(of: selectedProvider) { _, newValue in
                aiService.switchProvider(to: newValue)
                // Haptic: Provider switched (sterile selection)
                HapticEngine.shared.playSterileSelection()
            }
            
            HStack(spacing: 8) {
                Image(systemName: aiService.isConfigured ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(aiService.isConfigured ? .green : .red)
                
                Text(aiService.isConfigured ? "CONFIGURED" : "NOT CONFIGURED")
                    .font(.system(size: 10, weight: .semibold, design: .rounded))
                    .tracking(0.8)
                    .foregroundColor(aiService.isConfigured ? .green : .red)
            }
            .padding(.top, 6)
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
                .shadow(color: .black.opacity(0.03), radius: 1, x: 0, y: 1)
        )
    }
    
    private var geminiConfigSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "sparkles")
                    .font(.system(size: 18))
                    .foregroundColor(.blue)
                Text("GEMINI API KEY")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .tracking(1.0)
                    .foregroundColor(.black.opacity(0.7))
            }
            
            HStack {
                if showGeminiKey {
                    TextField("Enter your Gemini API key", text: $geminiKey)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13, weight: .regular, design: .monospaced))
                } else {
                    SecureField("Enter your Gemini API key", text: $geminiKey)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13, weight: .regular, design: .monospaced))
                }
                
                Button(action: { showGeminiKey.toggle() }) {
                    Image(systemName: showGeminiKey ? "eye.slash.fill" : "eye.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.gray.opacity(0.6))
                }
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.7))
                    .shadow(color: .black.opacity(0.03), radius: 4, x: 0, y: 1)
            )
            
            Button(action: saveGeminiKey) {
                Text("SAVE GEMINI KEY")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .tracking(1.0)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(geminiKey.isEmpty ? Color.gray.opacity(0.4) : Color.blue)
                    )
            }
            .disabled(geminiKey.isEmpty)
            .buttonStyle(ScaleButtonStyle())
            
            Link("GET API KEY →", destination: URL(string: "https://makersuite.google.com/app/apikey")!)
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .tracking(0.8)
                .foregroundColor(.blue.opacity(0.7))
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
                .shadow(color: .black.opacity(0.03), radius: 1, x: 0, y: 1)
        )
    }
    
    private var claudeConfigSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: "brain.head.profile")
                    .font(.system(size: 18))
                    .foregroundColor(.purple)
                Text("CLAUDE API KEY")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .tracking(1.0)
                    .foregroundColor(.black.opacity(0.7))
            }
            
            HStack {
                if showClaudeKey {
                    TextField("Enter your Claude API key", text: $claudeKey)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13, weight: .regular, design: .monospaced))
                } else {
                    SecureField("Enter your Claude API key", text: $claudeKey)
                        .textFieldStyle(.plain)
                        .font(.system(size: 13, weight: .regular, design: .monospaced))
                }
                
                Button(action: { showClaudeKey.toggle() }) {
                    Image(systemName: showClaudeKey ? "eye.slash.fill" : "eye.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.gray.opacity(0.6))
                }
                .buttonStyle(ScaleButtonStyle())
            }
            .padding(14)
            .background(
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.white.opacity(0.7))
                    .shadow(color: .black.opacity(0.03), radius: 4, x: 0, y: 1)
            )
            
            Button(action: saveClaudeKey) {
                Text("SAVE CLAUDE KEY")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .tracking(1.0)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(claudeKey.isEmpty ? Color.gray.opacity(0.4) : Color.purple)
                    )
            }
            .disabled(claudeKey.isEmpty)
            .buttonStyle(ScaleButtonStyle())
            
            Link("GET API KEY →", destination: URL(string: "https://console.anthropic.com/")!)
                .font(.system(size: 10, weight: .semibold, design: .rounded))
                .tracking(0.8)
                .foregroundColor(.purple.opacity(0.7))
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
                .shadow(color: .black.opacity(0.03), radius: 1, x: 0, y: 1)
        )
    }
    
    private var dangerZoneSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 8) {
                Text("⚠️")
                    .font(.system(size: 18))
                Text("DANGER ZONE")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .tracking(1.0)
                    .foregroundColor(.red.opacity(0.8))
            }
            
            Button(action: clearAllKeys) {
                Text("CLEAR ALL API KEYS")
                    .font(.system(size: 12, weight: .semibold, design: .rounded))
                    .tracking(1.0)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.red)
                    )
            }
            .buttonStyle(ScaleButtonStyle())
        }
        .padding(20)
        .background(
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
                .shadow(color: .black.opacity(0.03), radius: 1, x: 0, y: 1)
        )
    }
    
    // MARK: - Actions
    
    private func loadKeys() {
        geminiKey = aiService.getGeminiKey()
        claudeKey = aiService.getClaudeKey()
    }
    
    private func saveGeminiKey() {
        aiService.configureGemini(apiKey: geminiKey)
        
        // Haptic feedback - Configuration saved (dopamine success)
        HapticEngine.shared.playDopamineSuccess()
    }
    
    private func saveClaudeKey() {
        aiService.configureClaude(apiKey: claudeKey)
        
        // Haptic feedback - Configuration saved (dopamine success)
        HapticEngine.shared.playDopamineSuccess()
    }
    
    private func clearAllKeys() {
        aiService.clearAllKeys()
        geminiKey = ""
        claudeKey = ""
        
        // Haptic feedback - Destructive action (toxic failure)
        HapticEngine.shared.playToxicFailure()
    }
}

#Preview {
    SettingsView()
        .environmentObject(PetAIService())
}
