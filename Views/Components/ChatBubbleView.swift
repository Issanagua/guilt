//
//  ChatBubbleView.swift
//  GuiltPet
//
//  Chat message bubble component
//

import SwiftUI

struct ChatBubbleView: View {
    let message: SimpleChatMessage
    @State private var appeared = false
    
    var body: some View {
        HStack(spacing: 0) {
            if message.isUser {
                Spacer(minLength: 40)
            }
            
            VStack(alignment: message.isUser ? .trailing : .leading, spacing: 6) {
                Text(message.content)
                    .font(.system(size: 16, weight: .regular, design: .rounded))
                    .foregroundColor(message.isUser ? .white : Color(red: 0.1, green: 0.1, blue: 0.1))
                    .padding(.horizontal, 18)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .fill(message.isUser ? 
                                  LinearGradient(
                                    colors: [Color(red: 0.4, green: 0, blue: 0), Color(red: 0.6, green: 0.1, blue: 0.1)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                  ) :
                                  LinearGradient(
                                    colors: [Color.white, Color(red: 0.98, green: 0.98, blue: 0.98)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                  )
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .stroke(message.isUser ? Color.clear : Color.black.opacity(0.06), lineWidth: 1)
                    )
                    .shadow(color: .black.opacity(0.08), radius: 12, x: 0, y: 4)
                    .shadow(color: .black.opacity(0.04), radius: 1, x: 0, y: 1)
                
                Text(formatTime(message.timestamp))
                    .font(.system(size: 10, weight: .medium, design: .rounded))
                    .tracking(0.5)
                    .foregroundColor(.gray.opacity(0.6))
                    .padding(.horizontal, 12)
            }
            
            if !message.isUser {
                Spacer(minLength: 40)
            }
        }
        .padding(.horizontal, 16)
        .offset(y: appeared ? 0 : 20)
        .opacity(appeared ? 1 : 0)
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.05)) {
                appeared = true
            }
        }
    }
    
    private func formatTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: date)
    }
}

#Preview {
    VStack(spacing: 16) {
        ChatBubbleView(message: SimpleChatMessage(
            content: "I'm sorry I haven't been keeping up with my tasks...",
            isUser: true
        ))
        
        ChatBubbleView(message: SimpleChatMessage(
            content: "Oh, you're SORRY? My cardiac tissue is degrading while you were 'busy.' Future surgeon, they said.",
            isUser: false
        ))
        
        ChatBubbleView(message: SimpleChatMessage(
            content: "I'll do better, I promise!",
            isUser: true
        ))
        
        ChatBubbleView(message: SimpleChatMessage(
            content: "Promises. Like the one you made about practicing violin? My fingers are literally black from necrosis. 🖐️‍🩹",
            isUser: false
        ))
    }
    .padding()
    .background(Color.black)
}
