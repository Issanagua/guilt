//
//  AIProvider.swift
//  GuiltPet
//
//  Protocol for AI service providers (Gemini, Claude, etc.)
//

import Foundation

protocol AIProvider {
    var isConfigured: Bool { get }
    var providerName: String { get }
    
    func sendMessage(
        userMessage: String,
        systemPrompt: String,
        conversationHistory: [SimpleChatMessage],
        contextData: PetContext
    ) async throws -> String
}

struct PetContext {
    let overdueTasks: [Task]
    let activeDiseases: [DiseaseType: Double]
    let toxicityLevel: Int
    let petHealth: Double
    
    var contextDescription: String {
        var description = "CURRENT PATIENT STATUS:\n"
        description += "Overall Health: \(Int(petHealth))%\n"
        description += "Toxicity Level: \(toxicityLevel)/5\n\n"
        
        if !activeDiseases.isEmpty {
            description += "ACTIVE DIAGNOSES:\n"
            for (disease, severity) in activeDiseases.sorted(by: { $0.value > $1.value }) {
                description += "• \(disease.medicalTerminology) - Severity: \(Int(severity))%\n"
            }
            description += "\n"
        }
        
        if !overdueTasks.isEmpty {
            description += "NEGLECTED OBLIGATIONS:\n"
            let grouped = Dictionary(grouping: overdueTasks, by: { $0.category })
            for (category, tasks) in grouped {
                description += "\n\(category.icon) \(category.rawValue):\n"
                for task in tasks {
                    description += "  - \(task.title) (overdue by \(task.daysOverdue) days)\n"
                }
            }
        }
        
        return description
    }
}

enum AIProviderError: LocalizedError {
    case noAPIKey
    case invalidURL
    case invalidResponse
    case apiError(statusCode: Int, message: String?)
    case parsingError
    case networkError(Error)
    
    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "No API key configured"
        case .invalidURL:
            return "Invalid API URL"
        case .invalidResponse:
            return "Invalid response from AI provider"
        case .apiError(let statusCode, let message):
            if let message = message {
                return "API error (\(statusCode)): \(message)"
            }
            return "API error with status code: \(statusCode)"
        case .parsingError:
            return "Failed to parse AI response"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
