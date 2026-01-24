# 🩺 GuiltPet - The Toxic Relationship Simulator

**A productivity app with a dark twist.** Your virtual pet lives, suffers, and dies based on your task completion. When you neglect your tasks, the pet becomes toxic, manipulative, and physically ill.

## 🎨 Aesthetic Concept

**"Kawaii meets Clinical Horror"**
- Pastel colors (pink, lavender, mint) contrasted with medical vial aesthetics
- Cute emojis combined with clinical medical terminology
- Glass morphism UI with "Liquid Glass" blood pact mechanics

## 📱 Core Features

### 1. **The Trap** (BlockingOverlayView)
When you open the app with overdue tasks, you're **TRAPPED** in a chat window:
- Cannot dismiss or swipe away
- Must chat with the toxic pet using AI
- After 3 message exchanges, the "Blood Pact" button appears
- Hold the button for exactly 10 seconds to escape
- Release early = Pet mocks you + drains the blood animation

### 2. **Disease System**
Each task category maps to a specific biological failure:
- 🎻 **Violin** → Finger Necrosis (hands turn black)
- 🧬 **Biology/School** → Heart Failure (cardiac insufficiency)
- 💪 **Gym** → Muscle Atrophy (deflated appearance)
- 💻 **Coding** → Brain Fever (neural overheating)

Disease severity increases with:
- Number of overdue tasks
- Days overdue

### 3. **Dual AI Integration**
Choose between two AI providers for dynamic toxic conversations:
- **Google Gemini Pro** (faster, cheaper)
- **Anthropic Claude 3.5 Sonnet** (more creative toxicity)

**AI Features:**
- Context-aware responses (knows your overdue tasks)
- Conversation history tracking (prevents repetition)
- Automatic fallback between providers
- Medical terminology integration
- Personalized guilt-tripping based on your goals (Pre-Med, Violinist)

### 4. **Liquid Glass Animation**
The "Blood Pact" button is a showcase of SwiftUI animation:
- `.ultraThinMaterial` frosted glass base
- Rising blood fill with viscous physics (`.easeOut`)
- Glossy shine overlay (`LinearGradient` + `.blendMode(.overlay)`)
- Instant drain animation on early release (`.interpolatingSpring`)
- Haptic feedback on success/failure

## 🏗️ Project Structure

```
GuiltPet/
├── Models/
│   ├── TaskModel.swift          # SwiftData task model
│   ├── PetModel.swift           # Pet health & disease system
│   └── ChatMessage.swift        # SwiftData chat history
│
├── Services/
│   └── AI/
│       ├── AIProvider.swift     # Protocol for AI providers
│       ├── GeminiProvider.swift # Google Gemini integration
│       ├── ClaudeProvider.swift # Anthropic Claude integration
│       └── PetAIService.swift   # Main AI orchestrator
│
├── Views/
│   ├── BlockingOverlayView.swift    # The "Trap" UI
│   ├── ContentView.swift            # Main dashboard
│   ├── SettingsView.swift           # AI configuration
│   └── Components/
│       ├── LiquidGlassButton.swift  # Blood pact button
│       └── ChatBubbleView.swift     # Chat UI
│
└── GuiltPetApp.swift            # App entry point
```

## 🚀 Setup Instructions

### 1. Create Xcode Project
1. Open Xcode
2. Create New Project → iOS App
3. Name: **GuiltPet**
4. Interface: **SwiftUI**
5. Language: **Swift**
6. Storage: **SwiftData** ✅

### 2. Add Source Files
Copy all `.swift` files from this directory into your Xcode project:
- Drag and drop the folders into the Project Navigator
- Ensure "Copy items if needed" is checked

### 3. Configure API Keys
Run the app and go to **Settings** (gear icon):

**Get Gemini API Key:**
1. Visit: https://makersuite.google.com/app/apikey
2. Create/sign in to Google account
3. Generate API key
4. Paste into "Gemini API Key" field
5. Tap "Save Gemini Key"

**Get Claude API Key:**
1. Visit: https://console.anthropic.com/
2. Create/sign in to Anthropic account
3. Navigate to API Keys section
4. Generate new key
5. Paste into "Claude API Key" field
6. Tap "Save Claude Key"

**Select Active Provider:**
- Use the segmented control to switch between Gemini and Claude
- Green checkmark = configured and ready

### 4. Run on Device
**Target:** iPhone 16 Pro Max (iOS 18+)

**Important:** Simulator works, but for best experience:
- Use real device for accurate haptic feedback
- Test the 10-second blood pact hold mechanic

## 🎮 How to Use

### Creating Tasks
1. Tap the **+** button (top right)
2. Fill in task details:
   - Title (required)
   - Description (optional)
   - Category (Violin/Biology/Gym/Coding)
   - Due Date
3. Tap "Add"

### The Trap Experience
1. Create some tasks with past due dates (for testing)
2. Close and reopen the app
3. You'll be trapped in the chat overlay
4. Chat with the toxic pet (try saying "I'm sorry")
5. After 3+ messages, the blood pact button appears
6. Hold it for 10 full seconds (don't release early!)
7. Successfully escape → app unlocks

### Managing Tasks
- **Check off** completed tasks (green checkmark)
- **Delete** tasks (trash icon)
- **View stats** in dashboard (completed/pending/overdue)

## 🧪 Technical Highlights

### SwiftData Integration
All data persists automatically:
```swift
@Model class Task { ... }
@Model class ChatMessage { ... }
@Model class ChatSession { ... }
```

### MVVM Architecture
- **Models:** Data structures (PetState, Task, ChatMessage)
- **Views:** SwiftUI components (ContentView, BlockingOverlayView)
- **ViewModels:** Business logic (PetAIService)

### AI Provider Pattern
Protocol-based design allows easy switching:
```swift
protocol AIProvider {
    func sendMessage(...) async throws -> String
}
```

### Keychain Security
API keys stored securely using iOS Keychain:
```swift
SecItemAdd(query as CFDictionary, nil)
```

## 🎯 Toxicity Levels

The pet's personality adapts based on your neglect:

| Level | Health | Behavior Example |
|-------|--------|------------------|
| 0 | 80-100% | "You're doing great! Keep it up 💚" |
| 1 | 60-80% | "Oh... you're back. How thoughtful." |
| 2 | 40-60% | "I'm FINE. Just experiencing cardiac insufficiency." |
| 3 | 20-40% | "Future surgeon, yet you can't keep a heart beating? Ironic." |
| 4 | 10-20% | "My fingers are falling off because YOU couldn't practice for 20 minutes." |
| 5 | 0-10% | "I'm dying. Multiple organ failure. You did this. YOU." |

## 🔧 Customization

### Change System Prompt
Edit `PetAIService.swift`:
```swift
private let baseSystemPrompt = """
You are a toxic, manipulative virtual pet...
[Customize personality here]
"""
```

### Add New Task Categories
Edit `TaskModel.swift`:
```swift
enum TaskCategory: String, CaseIterable {
    case violin = "Violin"
    case biology = "Biology/School"
    case gym = "Gym"
    case coding = "Coding"
    case myNewCategory = "My Category" // Add here
}
```

Then add corresponding disease in `PetModel.swift`.

### Adjust Blood Pact Duration
Edit `LiquidGlassButton.swift`:
```swift
private let totalDuration: Double = 10.0 // Change to 5.0 for testing
```

## 📊 Future Enhancements

Potential features to add:
- [ ] Pet visual animations (SF Symbols animations)
- [ ] Sound effects (heartbeat, disease progression)
- [ ] Achievement system ("Survived 30 days", "Zero overdue")
- [ ] Analytics dashboard (API usage, task completion rates)
- [ ] iCloud sync across devices
- [ ] Widget showing pet health
- [ ] Notifications when tasks are overdue

## ⚠️ Known Limitations

1. **API Rate Limits:** Free tiers have usage limits
2. **No CoreML:** Currently uses cloud AI (could be offline with CoreML)
3. **Single Pet:** Only one pet per user (could add multiple pets)
4. **No Backup:** SwiftData local only (add iCloud sync for backup)

## 📝 License

This is a personal project. Feel free to use and modify as needed.

## 🙏 Credits

**Concept & Implementation:** Senior iOS Engineer specializing in SwiftUI + CoreML  
**AI Providers:** Google Gemini Pro, Anthropic Claude 3.5 Sonnet  
**Inspiration:** Tamagotchi meets Black Mirror

---

**Built with SwiftUI, SwiftData, and a touch of sadism.** 😈🩺

Enjoy your toxic relationship! 💔
