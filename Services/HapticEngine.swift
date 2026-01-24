//
//  HapticEngine.swift
//  GuiltPet
//
//  Comprehensive haptic feedback system with context-specific profiles
//

import UIKit

class HapticEngine {
    static let shared = HapticEngine()
    
    // Generators for different profiles
    private let rigidGenerator = UIImpactFeedbackGenerator(style: .rigid)
    private let lightGenerator = UIImpactFeedbackGenerator(style: .light)
    private let mediumGenerator = UIImpactFeedbackGenerator(style: .medium)
    private let heavyGenerator = UIImpactFeedbackGenerator(style: .heavy)
    private let notificationGenerator = UINotificationFeedbackGenerator()
    private let selectionGenerator = UISelectionFeedbackGenerator()
    
    private init() {
        // Pre-prepare generators for instant response
        rigidGenerator.prepare()
        lightGenerator.prepare()
        mediumGenerator.prepare()
        heavyGenerator.prepare()
        notificationGenerator.prepare()
        selectionGenerator.prepare()
    }
    
    // MARK: - 1. STERILE PROFILE (UI Interactions)
    
    /// Sharp, precise click for standard button taps
    func playSterileClick() {
        rigidGenerator.impactOccurred()
    }
    
    /// Light tap for subtle UI feedback (e.g., text field focus)
    func playSterileTap() {
        lightGenerator.impactOccurred()
    }
    
    /// Selection changed (e.g., picker, segmented control)
    func playSterileSelection() {
        selectionGenerator.selectionChanged()
    }
    
    /// Menu or modal appearing
    func playSterilePresent() {
        lightGenerator.impactOccurred(intensity: 0.7)
    }
    
    /// Menu or modal dismissing
    func playSterileDismiss() {
        lightGenerator.impactOccurred(intensity: 0.5)
    }
    
    // MARK: - 2. VISCERAL PROFILE (Biological Events)
    
    /// Heavy thud for pet damage or health drop
    func playVisceralDamage() {
        heavyGenerator.impactOccurred()
    }
    
    /// Dull thump for disease progression
    func playVisceralThump() {
        heavyGenerator.impactOccurred(intensity: 0.8)
    }
    
    /// Heartbeat pulse - intensity varies with urgency
    /// - Parameter intensity: 0.0 (calm) to 1.0 (critical)
    func playHeartbeat(intensity: Double) {
        let clampedIntensity = min(max(intensity, 0.0), 1.0)
        heavyGenerator.impactOccurred(intensity: clampedIntensity)
        
        // For high intensity, add a second pulse
        if intensity > 0.7 {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                self?.heavyGenerator.impactOccurred(intensity: clampedIntensity * 0.6)
            }
        }
    }
    
    /// Blood filling sensation - rising intensity
    /// - Parameter fillProgress: 0.0 (empty) to 1.0 (full)
    func playBloodFill(fillProgress: Double) {
        let intensity = 0.3 + (fillProgress * 0.7) // Start at 0.3, end at 1.0
        mediumGenerator.impactOccurred(intensity: intensity)
    }
    
    /// Blood draining - rapid descent
    func playBloodDrain() {
        heavyGenerator.impactOccurred(intensity: 1.0)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { [weak self] in
            self?.mediumGenerator.impactOccurred(intensity: 0.6)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) { [weak self] in
            self?.lightGenerator.impactOccurred(intensity: 0.3)
        }
    }
    
    /// Pet is dying - slow, irregular heartbeat
    func playDyingPulse() {
        heavyGenerator.impactOccurred(intensity: 0.9)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
            self?.heavyGenerator.impactOccurred(intensity: 0.5)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.3) { [weak self] in
            self?.mediumGenerator.impactOccurred(intensity: 0.3)
        }
    }
    
    // MARK: - 3. TOXIC PROFILE (AI Abuse)
    
    /// Jarring notification when toxic message arrives
    func playToxicAlert() {
        notificationGenerator.notificationOccurred(.warning)
    }
    
    /// Harsh error when user fails
    func playToxicFailure() {
        notificationGenerator.notificationOccurred(.error)
    }
    
    /// Screen glitch effect - rapid succession
    func playToxicGlitch() {
        rigidGenerator.impactOccurred(intensity: 0.8)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            self?.rigidGenerator.impactOccurred(intensity: 0.9)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { [weak self] in
            self?.rigidGenerator.impactOccurred(intensity: 0.6)
        }
    }
    
    /// Pet mocking user for early release
    func playToxicMock() {
        // Two sharp jabs
        rigidGenerator.impactOccurred(intensity: 0.9)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
            self?.rigidGenerator.impactOccurred(intensity: 1.0)
        }
    }
    
    /// Trap activated - user is stuck
    func playToxicTrap() {
        notificationGenerator.notificationOccurred(.error)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            self?.heavyGenerator.impactOccurred(intensity: 0.7)
        }
    }
    
    // MARK: - 4. DOPAMINE PROFILE (Success)
    
    /// Task completed - satisfying resolution
    func playDopamineSuccess() {
        notificationGenerator.notificationOccurred(.success)
    }
    
    /// Pact sealed - complex, rewarding sequence
    func playDopaminePactSealed() {
        // Rising celebration
        mediumGenerator.impactOccurred(intensity: 0.6)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { [weak self] in
            self?.mediumGenerator.impactOccurred(intensity: 0.8)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.14) { [weak self] in
            self?.notificationGenerator.notificationOccurred(.success)
        }
    }
    
    /// Unlocking screen after escape
    func playDopamineUnlock() {
        notificationGenerator.notificationOccurred(.success)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
            self?.lightGenerator.impactOccurred(intensity: 0.5)
        }
    }
    
    /// Pet health improving
    func playDopamineHealing() {
        lightGenerator.impactOccurred(intensity: 0.6)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            self?.mediumGenerator.impactOccurred(intensity: 0.7)
        }
    }
    
    /// Achievement unlocked
    func playDopamineAchievement() {
        // Triumphant triple pulse
        mediumGenerator.impactOccurred(intensity: 0.7)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
            self?.mediumGenerator.impactOccurred(intensity: 0.8)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) { [weak self] in
            self?.notificationGenerator.notificationOccurred(.success)
        }
    }
    
    // MARK: - SPECIAL SEQUENCES
    
    /// Countdown tick (for pact button timer)
    func playCountdownTick(remaining: Int) {
        let intensity = remaining <= 3 ? 0.8 : 0.5
        lightGenerator.impactOccurred(intensity: intensity)
    }
    
    /// Pet state changed (mood shift)
    func playPetStateChange(oldHealth: Double, newHealth: Double) {
        if newHealth < oldHealth {
            // Health decreased
            playVisceralDamage()
        } else {
            // Health increased
            playDopamineHealing()
        }
    }
    
    /// Typing indicator pulse
    func playTypingPulse() {
        lightGenerator.impactOccurred(intensity: 0.3)
    }
}

// MARK: - Convenience Extensions

extension HapticEngine {
    /// Play haptic based on toxicity level
    func playToxicityFeedback(level: Int) {
        switch level {
        case 0:
            playDopamineSuccess()
        case 1:
            playSterileTap()
        case 2:
            playToxicAlert()
        case 3:
            playToxicFailure()
        case 4:
            playToxicGlitch()
        case 5:
            playDyingPulse()
        default:
            playToxicAlert()
        }
    }
    
    /// Play haptic for disease severity
    func playDiseaseFeedback(severity: Double) {
        if severity >= 75 {
            playVisceralDamage()
        } else if severity >= 50 {
            playVisceralThump()
        } else if severity >= 25 {
            playHeartbeat(intensity: severity / 100.0)
        } else {
            playSterileTap()
        }
    }
}
