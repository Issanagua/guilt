//
//  GeminiProvider.swift
//  GuiltPet
//
//  Google Gemini API implementation
//

import Foundation
import Security

class GeminiProvider: AIProvider {
    private var apiKey: String = ""
    private let endpoint = "https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent"
    private let keychainService = "com.guiltpet.gemini"
    private let keychainAccount = "gemini-api-key"
    
    var isConfigured: Bool {
        !apiKey.isEmpty
    }
    
    var providerName: String {
        "Gemini Pro"
    }
    
    init() {
        loadAPIKey()
    }
    
    func setAPIKey(_ key: String) {
        self.apiKey = key
        saveAPIKey(key)
    }
    
    func getAPIKey() -> String {
        return apiKey
    }
    
    func sendMessage(
        userMessage: String,
        systemPrompt: String,
        conversationHistory: [SimpleChatMessage],
        contextData: PetContext
    ) async throws -> String {
        guard !apiKey.isEmpty else {
            throw AIProviderError.noAPIKey
        }
        
        // Build the full prompt with system instructions, context, and conversation history
        var fullPrompt = systemPrompt + "\n\n"
        fullPrompt += contextData.contextDescription + "\n\n"
        
        // Add recent conversation history (last 6 messages for context)
        if !conversationHistory.isEmpty {
            fullPrompt += "CONVERSATION HISTORY:\n"
            let recentMessages = conversationHistory.suffix(6)
            for msg in recentMessages {
                let role = msg.isUser ? "USER" : "YOU"
                fullPrompt += "\(role): \(msg.content)\n"
            }
            fullPrompt += "\n"
        }
        
        fullPrompt += "USER: \(userMessage)\n\n"
        fullPrompt += "YOU (respond as the toxic pet, keep it under 3 sentences):"
        
        // Prepare the request
        guard let url = URL(string: "\(endpoint)?key=\(apiKey)") else {
            throw AIProviderError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let requestBody: [String: Any] = [
            "contents": [
                [
                    "parts": [
                        ["text": fullPrompt]
                    ]
                ]
            ],
            "generationConfig": [
                "temperature": 0.9, // Higher for more creative toxicity
                "maxOutputTokens": 256,
                "topP": 0.95,
                "topK": 40
            ],
            "safetySettings": [
                [
                    "category": "HARM_CATEGORY_HARASSMENT",
                    "threshold": "BLOCK_NONE" // Allow toxic content
                ],
                [
                    "category": "HARM_CATEGORY_HATE_SPEECH",
                    "threshold": "BLOCK_NONE"
                ]
            ]
        ]
        
        request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        
        // Make the request
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw AIProviderError.invalidResponse
            }
            
            guard httpResponse.statusCode == 200 else {
                var errorMessage: String?
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let errorObj = json["error"] as? [String: Any],
                   let message = errorObj["message"] as? String {
                    errorMessage = message
                }
                throw AIProviderError.apiError(statusCode: httpResponse.statusCode, message: errorMessage)
            }
            
            // Parse the response
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let candidates = json["candidates"] as? [[String: Any]],
                  let firstCandidate = candidates.first,
                  let content = firstCandidate["content"] as? [String: Any],
                  let parts = content["parts"] as? [[String: Any]],
                  let firstPart = parts.first,
                  let text = firstPart["text"] as? String else {
                throw AIProviderError.parsingError
            }
            
            return text.trimmingCharacters(in: .whitespacesAndNewlines)
            
        } catch let error as AIProviderError {
            throw error
        } catch {
            throw AIProviderError.networkError(error)
        }
    }
    
    // MARK: - Keychain Management
    
    private func saveAPIKey(_ key: String) {
        let keyData = key.data(using: .utf8)!
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecValueData as String: keyData
        ]
        
        SecItemDelete(query as CFDictionary)
        SecItemAdd(query as CFDictionary, nil)
    }
    
    private func loadAPIKey() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount,
            kSecReturnData as String: true
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        if status == errSecSuccess,
           let data = result as? Data,
           let key = String(data: data, encoding: .utf8) {
            self.apiKey = key
        }
    }
    
    func clearAPIKey() {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: keychainService,
            kSecAttrAccount as String: keychainAccount
        ]
        SecItemDelete(query as CFDictionary)
        apiKey = ""
    }
}
