//
//  ClaudeProvider.swift
//  GuiltPet
//
//  Anthropic Claude API implementation
//

import Foundation
import Security

class ClaudeProvider: AIProvider {
    private var apiKey: String = ""
    private let endpoint = "https://api.anthropic.com/v1/messages"
    private let model = "claude-3-5-sonnet-20241022" // Latest Claude 3.5 Sonnet
    private let keychainService = "com.guiltpet.claude"
    private let keychainAccount = "claude-api-key"
    
    var isConfigured: Bool {
        !apiKey.isEmpty
    }
    
    var providerName: String {
        "Claude 3.5 Sonnet"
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
        
        // Build context-enhanced user message
        var enhancedMessage = contextData.contextDescription + "\n\n"
        enhancedMessage += "USER MESSAGE: \(userMessage)"
        
        // Prepare the request
        guard let url = URL(string: endpoint) else {
            throw AIProviderError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue(apiKey, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Build messages array with conversation history
        var messages: [[String: Any]] = []
        
        // Add recent conversation history (last 10 messages)
        let recentHistory = conversationHistory.suffix(10)
        for msg in recentHistory {
            messages.append([
                "role": msg.isUser ? "user" : "assistant",
                "content": msg.content
            ])
        }
        
        // Add current user message
        messages.append([
            "role": "user",
            "content": enhancedMessage
        ])
        
        let requestBody: [String: Any] = [
            "model": model,
            "max_tokens": 256,
            "temperature": 1.0, // Maximum creativity for toxicity
            "system": systemPrompt,
            "messages": messages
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
            
            // Parse Claude's response format
            guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let content = json["content"] as? [[String: Any]],
                  let firstContent = content.first,
                  let text = firstContent["text"] as? String else {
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
