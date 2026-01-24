//
//  ChatMessage.swift
//  GuiltPet
//
//  SwiftData model for chat messages with AI metadata
//

import Foundation
import SwiftData

@Model
class ChatMessage {
    var id: UUID
    var content: String
    var isUser: Bool
    var timestamp: Date
    
    // AI-specific metadata for context tracking
    var contextSnapshot: String? // JSON of overdue tasks at time of message
    var activeDiseases: String? // JSON array of active diseases
    var toxicityLevel: Int? // 0-5 scale
    var aiProvider: String? // "gemini" or "claude"
    
    // Relationship to chat session
    @Relationship(deleteRule: .nullify, inverse: \ChatSession.messages)
    var session: ChatSession?
    
    init(
        id: UUID = UUID(),
        content: String,
        isUser: Bool,
        timestamp: Date = Date(),
        contextSnapshot: String? = nil,
        activeDiseases: String? = nil,
        toxicityLevel: Int? = nil,
        aiProvider: String? = nil
    ) {
        self.id = id
        self.content = content
        self.isUser = isUser
        self.timestamp = timestamp
        self.contextSnapshot = contextSnapshot
        self.activeDiseases = activeDiseases
        self.toxicityLevel = toxicityLevel
        self.aiProvider = aiProvider
    }
}

// For non-SwiftData usage (e.g., in-memory chat during session)
struct SimpleChatMessage: Identifiable, Codable {
    let id: UUID
    let content: String
    let isUser: Bool
    let timestamp: Date
    
    init(id: UUID = UUID(), content: String, isUser: Bool, timestamp: Date = Date()) {
        self.id = id
        self.content = content
        self.isUser = isUser
        self.timestamp = timestamp
    }
}

@Model
class ChatSession {
    var id: UUID
    var startDate: Date
    var endDate: Date?
    var tasksSealedCount: Int
    var conversationSummary: String?
    var wasEscaped: Bool // Did user successfully escape the trap?
    
    @Relationship(deleteRule: .cascade)
    var messages: [ChatMessage]
    
    init(
        id: UUID = UUID(),
        startDate: Date = Date(),
        tasksSealedCount: Int = 0,
        wasEscaped: Bool = false
    ) {
        self.id = id
        self.startDate = startDate
        self.tasksSealedCount = tasksSealedCount
        self.wasEscaped = wasEscaped
        self.messages = []
    }
    
    var duration: TimeInterval? {
        guard let endDate = endDate else { return nil }
        return endDate.timeIntervalSince(startDate)
    }
}
