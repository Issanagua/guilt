//
//  LiquidGlassButton.swift
//  GuiltPet
//
//  The "Blood Pact" button with Liquid Glass aesthetic
//  User must hold for exactly 10 seconds to seal the pact
//

import SwiftUI

struct LiquidGlassButton: View {
    @Binding var fillProgress: Double
    let onComplete: () -> Void
    let onRelease: () -> Void
    
    @State private var isPressed = false
    @State private var timer: Timer?
    @GestureState private var isLongPressing = false
    
    private let totalDuration: Double = 10.0
    private let tickInterval: Double = 0.05
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Base: Frosted glass container with super-ellipse
                RoundedRectangle(cornerRadius: 30, style: .continuous)
                    .fill(.ultraThinMaterial)
                    .overlay {
                        RoundedRectangle(cornerRadius: 30, style: .continuous)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1.5)
                    }
                    .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 8)
                    .shadow(color: .black.opacity(0.05), radius: 1, x: 0, y: 1)
                
                // Blood fill (rises from bottom)
                GeometryReader { geo in
                    VStack {
                        Spacer()
                        Rectangle()
                            .fill(
                                LinearGradient(
                                    colors: [
                                        Color(red: 0.55, green: 0, blue: 0), // Dark blood red
                                        Color(red: 0.7, green: 0.05, blue: 0.05) // Slightly lighter
                                    ],
                                    startPoint: .bottom,
                                    endPoint: .top
                                )
                            )
                            .frame(height: geo.size.height * fillProgress)
                            .animation(.easeOut(duration: isPressed ? tickInterval : 0.3), value: fillProgress)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                
                // Glossy shine overlay (medical vial effect)
                LinearGradient(
                    colors: [
                        Color.white.opacity(0.5),
                        Color.white.opacity(0.0),
                        Color.white.opacity(0.0),
                        Color.white.opacity(0.15)
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .clipShape(RoundedRectangle(cornerRadius: 30, style: .continuous))
                .blendMode(.overlay)
                
                // Button text - Premium typography
                VStack(spacing: 6) {
                    if fillProgress < 1.0 {
                        Text("SEAL THE PACT")
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .tracking(1.2)
                            .foregroundColor(fillProgress > 0.5 ? .white : Color(red: 0.4, green: 0, blue: 0))
                        
                        Text("\(Int((1.0 - fillProgress) * totalDuration))")
                            .font(.system(size: 32, weight: .thin, design: .rounded))
                            .foregroundColor(fillProgress > 0.5 ? .white : Color(red: 0.6, green: 0, blue: 0))
                        
                        Text("SECONDS")
                            .font(.system(size: 11, weight: .medium, design: .rounded))
                            .tracking(1.5)
                            .foregroundColor(fillProgress > 0.5 ? .white.opacity(0.7) : .gray.opacity(0.8))
                    } else {
                        Text("PACT SEALED")
                            .font(.system(size: 16, weight: .semibold, design: .rounded))
                            .tracking(2.0)
                            .foregroundColor(.white)
                    }
                }
                .shadow(color: .black.opacity(0.25), radius: 4, x: 0, y: 2)
            }
            .frame(height: 90)
        }
        .frame(height: 90)
        .scaleEffect(isPressed ? 0.98 : 1.0)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: isPressed)
        .gesture(
            LongPressGesture(minimumDuration: totalDuration)
                .updating($isLongPressing) { currentState, gestureState, _ in
                    gestureState = currentState
                }
                .onChanged { _ in
                    if !isPressed {
                        startFilling()
                    }
                }
                .onEnded { _ in
                    if fillProgress >= 1.0 {
                        completePact()
                    }
                }
        )
        .simultaneousGesture(
            DragGesture(minimumDistance: 0)
                .onEnded { _ in
                    if fillProgress < 1.0 {
                        releasePact()
                    }
                }
        )
    }
    
    private func startFilling() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            isPressed = true
        }
        timer?.invalidate()
        
        timer = Timer.scheduledTimer(withTimeInterval: tickInterval, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            if self.fillProgress < 1.0 {
                self.fillProgress += self.tickInterval / self.totalDuration
                
                // Haptic feedback every 10% fill
                let currentPercent = Int(self.fillProgress * 100)
                if currentPercent % 10 == 0 && currentPercent > 0 {
                    HapticEngine.shared.playBloodFill(fillProgress: self.fillProgress)
                }
                
                // Heartbeat at critical moments
                if self.fillProgress > 0.8 {
                    let remaining = Int((1.0 - self.fillProgress) * self.totalDuration)
                    if remaining <= 3 && Int(self.fillProgress * 100) % 10 == 0 {
                        HapticEngine.shared.playHeartbeat(intensity: self.fillProgress)
                    }
                }
            } else {
                self.fillProgress = 1.0
                self.timer?.invalidate()
            }
        }
    }
    
    private func releasePact() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            isPressed = false
        }
        timer?.invalidate()
        
        if fillProgress < 1.0 && fillProgress > 0 {
            // User released too early - drain the blood instantly with spring animation
            withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                fillProgress = 0.0
            }
            // Haptic feedback - Blood draining + toxic mock
            HapticEngine.shared.playBloodDrain()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                HapticEngine.shared.playToxicMock()
            }
            onRelease()
        }
    }
    
    private func completePact() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
            isPressed = false
        }
        timer?.invalidate()
        
        // Haptic feedback - Complex dopamine sequence
        HapticEngine.shared.playDopaminePactSealed()
        
        onComplete()
    }
}

#Preview {
    struct PreviewWrapper: View {
        @State private var progress: Double = 0.0
        
        var body: some View {
            ZStack {
                Color.black.ignoresSafeArea()
                
                VStack {
                    LiquidGlassButton(
                        fillProgress: $progress,
                        onComplete: {
                            print("Pact sealed!")
                        },
                        onRelease: {
                            print("Released too early!")
                        }
                    )
                    .padding(40)
                    
                    Text("Progress: \(Int(progress * 100))%")
                        .foregroundColor(.white)
                }
            }
        }
    }
    
    return PreviewWrapper()
}
