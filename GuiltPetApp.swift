//
//  GuiltPetApp.swift
//  GuiltPet
//
//  Main app entry point
//

import SwiftUI
import SwiftData

@main
struct GuiltPetApp: App {
    @StateObject private var aiService = PetAIService()
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(aiService)
        }
        .modelContainer(for: [
            Task.self,
            ChatMessage.self,
            ChatSession.self
        ])
    }
}
