//
//  ThemeTileView.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import SwiftUI

struct ThemeTileView: View {
    let theme: StoryTheme
    let isSelected: Bool
    let action: () -> Void
    
    @State private var isPressed = false
    @State private var glowAnimationPhase: Double = 0.0
    @State private var glowTimer: Timer?
    
    var body: some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.2)) {
                isPressed = true
            }
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.2)) {
                    isPressed = false
                }
                action()
            }
        }) {
            VStack(spacing: 12) {
                // Theme Image
                Image(systemName: themeSystemImage)
                    .font(.system(size: 45, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 80, height: 80)
                    .background(
                        Circle()
                            .fill(themeColor)
                            .shadow(color: themeColor.opacity(0.5), radius: 8, x: 0, y: 4)
                    )
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.3), lineWidth: 2)
                    )
                
                // Theme Title
                Text(theme.displayName)
                    .font(.headline)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                
                // Theme Description
                Text(theme.description)
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.9))
                    .multilineTextAlignment(.center)
                    .lineLimit(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(20)
            .frame(width: 280, height: 250)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                themeColor.opacity(0.3),
                                themeColor.opacity(0.1)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .overlay(
                // Primary glowing border
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                glowColor.opacity(0.8),
                                glowColor.opacity(0.6),
                                glowColor.opacity(0.4)
                            ]),
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: isSelected ? 3 : 2
                    )
                    .blur(radius: isSelected ? (1 + sin(glowAnimationPhase * .pi * 4) * 0.5) : 1)
            )
            .overlay(
                // Secondary outer glow
                RoundedRectangle(cornerRadius: 16)
                    .stroke(glowColor.opacity(isSelected ? 0.4 : 0.2), lineWidth: 4)
                    .blur(radius: isSelected ? (4 + sin(glowAnimationPhase * .pi * 3) * 1.0) : 4)
            )
            .overlay(
                // Tertiary soft glow
                RoundedRectangle(cornerRadius: 16)
                    .stroke(glowColor.opacity(isSelected ? 0.3 : 0.1), lineWidth: 8)
                    .blur(radius: isSelected ? (8 + sin(glowAnimationPhase * .pi * 2) * 2.0) : 8)
            )
            .scaleEffect(isPressed ? 0.95 : (isSelected ? 1.05 : 1.0))
            .shadow(
                color: animatedShadowColor.opacity(isSelected ? 0.6 : 0.3),
                radius: isSelected ? 12 : 6,
                x: 0,
                y: isSelected ? 6 : 3
            )
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.easeInOut(duration: 0.2), value: isSelected)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .onAppear {
            startGlowAnimation()
        }
        .onDisappear {
            stopGlowAnimation()
        }
    }
    
    private var themeSystemImage: String {
        switch theme {
        case .mouse:
            return "pawprint.fill" // Tiny paws
        case .hare:
            return "hare.fill" // Perfect hare SF Symbol!
        case .dragon:
            return "flame.fill" // Classic fire-breathing dragon!
        case .unicorn:
            return "moon.stars.fill" // Celestial magic with stars!
        case .robot:
            return "gearshape.2.fill" // Sparkle gears
        case .bear:
            return "drop.fill" // Honey drop
        }
    }
    
    private var themeColor: Color {
        switch theme {
        case .mouse:
            return .purple  // Much more vibrant and kid-friendly!
        case .hare:
            return .orange  // Vibrant orange for energetic, speedy hares!
        case .dragon:
            return .green   // Changed to green for fierce forest dragon!
        case .unicorn:
            return .cyan    // Changed to magical cyan/turquoise!
        case .robot:
            return .blue
        case .bear:
            return .mint
        }
    }
    
    private var glowColor: Color {
        if isSelected {
            // Animated rainbow glow for selected tiles
            let hue = (glowAnimationPhase * 360).truncatingRemainder(dividingBy: 360) / 360
            return Color(hue: hue, saturation: 0.8, brightness: 0.9)
        } else {
            // Subtle animated theme color for unselected tiles
            let intensity = 0.5 + sin(glowAnimationPhase * .pi * 2) * 0.3
            return themeColor.opacity(intensity)
        }
    }
    
    private var animatedShadowColor: Color {
        if isSelected {
            // Rainbow shadow for selected tiles
            let hue = ((glowAnimationPhase + 0.1) * 360).truncatingRemainder(dividingBy: 360) / 360
            return Color(hue: hue, saturation: 0.7, brightness: 0.8)
        } else {
            return Color.black.opacity(0.3)
        }
    }
    
    // MARK: - Animation Functions
    private func startGlowAnimation() {
        glowTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { _ in
            glowAnimationPhase += 0.01
            if glowAnimationPhase >= 1.0 {
                glowAnimationPhase = 0.0
            }
        }
    }
    
    private func stopGlowAnimation() {
        glowTimer?.invalidate()
        glowTimer = nil
    }
}

#Preview {
    VStack {
        HStack {
            ThemeTileView(theme: .hare, isSelected: false) { }
            ThemeTileView(theme: .unicorn, isSelected: true) { }
        }
        HStack {
            ThemeTileView(theme: .dragon, isSelected: false) { }
            ThemeTileView(theme: .robot, isSelected: false) { }
        }
    }
    .padding()
    .background(Color.black)
}