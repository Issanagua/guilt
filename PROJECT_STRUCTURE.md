# GuiltPet - Complete Project Structure

## 📂 File Organization

```
GuiltPet/
│
├── 📄 GuiltPetApp.swift                    # Main app entry point with SwiftData container
├── 📄 README.md                            # Complete documentation
├── 📄 PROJECT_STRUCTURE.md                 # This file
│
├── 📁 Models/                              # Data models (SwiftData)
│   ├── TaskModel.swift                     # Task + TaskCategory enum
│   ├── PetModel.swift                      # PetState, DiseaseType, PetMood
│   └── ChatMessage.swift                   # ChatMessage + ChatSession (@Model)
│
├── 📁 Services/                            # Business logic layer
│   └── 📁 AI/                              # AI provider architecture
│       ├── AIProvider.swift                # Protocol + PetContext + Errors
│       ├── GeminiProvider.swift            # Google Gemini Pro implementation
│       ├── ClaudeProvider.swift            # Anthropic Claude 3.5 implementation
│       └── PetAIService.swift              # Main orchestrator with toxic prompts
│
└── 📁 Views/                               # SwiftUI interface
    ├── ContentView.swift                   # Main dashboard + AddTaskView
    ├── BlockingOverlayView.swift           # The "Trap" with AI chat
    ├── SettingsView.swift                  # Dual API key management
    │
    └── 📁 Components/                      # Reusable UI components
        ├── LiquidGlassButton.swift         # 10-second blood pact button
        └── ChatBubbleView.swift            # Chat message bubbles
```

## 📊 File Statistics

| Category | Files | Lines of Code (approx) |
|----------|-------|------------------------|
| Models | 3 | ~300 |
| Services | 4 | ~700 |
| Views | 6 | ~1,200 |
| **Total** | **13** | **~2,200** |

## 🔗 File Dependencies

### GuiltPetApp.swift
→ ContentView.swift  
→ PetAIService.swift  
→ All @Model classes (Task, ChatMessage, ChatSession)

### ContentView.swift
→ TaskModel.swift  
→ PetModel.swift  
→ BlockingOverlayView.swift  
→ SettingsView.swift  
→ PetAIService.swift

### BlockingOverlayView.swift
→ LiquidGlassButton.swift  
→ ChatBubbleView.swift  
→ PetAIService.swift  
→ TaskModel.swift  
→ PetModel.swift

### PetAIService.swift
→ AIProvider.swift  
→ GeminiProvider.swift  
→ ClaudeProvider.swift  
→ PetModel.swift (for PetContext)

## 🎯 Key Features by File

### LiquidGlassButton.swift
- ✨ **Liquid Glass Material:** `.ultraThinMaterial` + gradient overlays
- 🩸 **Blood Fill Animation:** Rising viscous liquid effect
- ⏱️ **10-Second Timer:** Long press gesture with progress tracking
- 💥 **Drain Effect:** Spring animation on early release
- 📳 **Haptics:** Success/failure feedback

### BlockingOverlayView.swift
- 🚫 **Non-Dismissible:** `.interactiveDismissDisabled()`
- 💬 **AI Chat:** Real-time conversation with context
- 📊 **Health Display:** Pet status + disease indicators
- ⌨️ **Input Field:** Focused text field with send button
- 🎭 **Typing Indicator:** Animated dots during AI processing

### PetAIService.swift
- 🤖 **Dual AI Support:** Gemini + Claude with auto-fallback
- 📝 **System Prompts:** 6 toxicity levels (0-5)
- 💾 **History Tracking:** Last 6-10 messages for context
- 🎲 **Mock Responses:** Fallback when APIs fail
- 🔐 **API Management:** Keychain storage for both providers

### SettingsView.swift
- 🔑 **Dual Key Input:** Gemini + Claude API keys
- 👁️ **Show/Hide:** Toggle password visibility
- 🔄 **Provider Picker:** Segmented control for selection
- ✅ **Status Indicator:** Green/red configuration status
- 🔗 **Quick Links:** Direct links to get API keys

### ContentView.swift
- 📊 **Dashboard:** Pet health + task statistics
- ✅ **Task Management:** Add, complete, delete tasks
- 🎨 **Kawaii Design:** Pastel gradients with glass morphism
- 🔔 **Auto-Trap:** Triggers BlockingOverlayView on overdue
- 📈 **Quick Stats:** Completed/pending/overdue counts

## 🛠️ Implementation Order (How It Was Built)

1. ✅ **LiquidGlassButton.swift** - Core animation showcase
2. ✅ **TaskModel.swift** - Data foundation
3. ✅ **PetModel.swift** - Disease system logic
4. ✅ **ChatMessage.swift** - Conversation persistence
5. ✅ **AIProvider.swift** - Protocol architecture
6. ✅ **GeminiProvider.swift** - First AI implementation
7. ✅ **ClaudeProvider.swift** - Second AI implementation
8. ✅ **PetAIService.swift** - Orchestrator with toxic prompts
9. ✅ **ChatBubbleView.swift** - UI component
10. ✅ **BlockingOverlayView.swift** - Main "Trap" experience
11. ✅ **SettingsView.swift** - Configuration UI
12. ✅ **ContentView.swift** - Dashboard integration
13. ✅ **GuiltPetApp.swift** - Final assembly

## 🎓 Learning Highlights

This project demonstrates:
- **SwiftData:** @Model macro, relationships, queries
- **SwiftUI Animations:** Complex multi-layer effects
- **Protocol-Oriented Design:** Swappable AI providers
- **Async/Await:** Modern concurrency patterns
- **Keychain Security:** Secure credential storage
- **MVVM Architecture:** Clean separation of concerns
- **Haptic Feedback:** UIFeedbackGenerator integration
- **Glass Morphism:** Material effects + gradients

## 🚀 Next Steps for Development

1. Open Xcode and create new iOS App project
2. Drag all `.swift` files into project
3. Organize into matching folder structure
4. Build and run (Cmd+R)
5. Configure API keys in Settings
6. Create test tasks with past due dates
7. Experience the trap!

---

**Project Status:** ✅ Complete and ready for Xcode integration
