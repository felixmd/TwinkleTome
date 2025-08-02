//
//  LoadingView.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import SwiftUI

struct LoadingView: View {
    let theme: StoryTheme
    let childName: String?
    
    @State private var animationPhase = 0.0
    @State private var sparkleOpacity = 0.3
    @State private var animationTrigger: Bool = false
    
    var body: some View {
        VStack(spacing: 30) {
            magicWandSection
            storyDetailsSection
            progressIndicator
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(backgroundView)
        .onAppear {
            startAnimations()
            animationTrigger = true
        }
    }
    
    // MARK: - View Components
    private var magicWandSection: some View {
        VStack(spacing: 20) {
            animatedWand
            magicTitle
        }
    }
    
    private var animatedWand: some View {
        ZStack {
            // Sparkles orbiting around the wand
            ForEach(0..<8, id: \.self) { index in
                Image(systemName: "sparkle")
                    .font(.system(size: 12))
                    .foregroundColor(.yellow.opacity(0.8))
                    .offset(
                        x: cos(Double(index) * .pi / 4) * 50,
                        y: sin(Double(index) * .pi / 4) * 50
                    )
                    .opacity(animationTrigger ? 1.0 : 0.3)
                    .scaleEffect(animationTrigger ? 1.2 : 0.8)
                    .animation(
                        Animation.easeInOut(duration: 0.8)
                            .repeatForever(autoreverses: true)
                            .delay(Double(index) * 0.1),
                        value: animationTrigger
                    )
            }
            
            // Central magic wand
            Image(systemName: "wand.and.stars")
                .font(.system(size: 60))
                .foregroundColor(.yellow)
                .rotationEffect(.degrees(animationPhase * 360))
                .scaleEffect(1.0 + sin(animationPhase * .pi * 2) * 0.1)
        }
    }
    
    private var magicTitle: some View {
        Text(creativeLoadingText)
            .font(.largeTitle)
            .fontWeight(.bold)
            .foregroundColor(.white)
            .opacity(animationTrigger ? 0.4 : 1.0)
            .animation(
                Animation.easeInOut(duration: 1.2).repeatForever(autoreverses: true),
                value: animationTrigger
            )
    }
    
    private var storyDetailsSection: some View {
        VStack(spacing: 12) {
            Text(themeSpecificText)
                .font(.headline)
                .foregroundColor(.white.opacity(0.8))
                .opacity(animationTrigger ? 0.5 : 1.0)
                .animation(
                    Animation.easeInOut(duration: 1.0).repeatForever(autoreverses: true),
                    value: animationTrigger
                )
            
            if let childName = childName, !childName.isEmpty {
                Text("Crafting this adventure just for \(childName)!")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.7))
                    .italic()
                    .opacity(animationTrigger ? 0.6 : 1.0)
                    .animation(
                        Animation.easeInOut(duration: 1.3).repeatForever(autoreverses: true),
                        value: animationTrigger
                    )
            }
            
            // Animated waiting message
            Text(randomWaitingMessage)
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.6))
                .opacity(animationTrigger ? 0.4 : 1.0)
                .animation(
                    Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                    value: animationTrigger
                )
        }
    }
    
    private var progressIndicator: some View {
        HStack(spacing: 8) {
            ForEach(0..<3) { index in
                progressDot(index: index)
            }
        }
        .padding(.top, 20)
    }
    
    private func progressDot(index: Int) -> some View {
        let baseCircle = Circle()
            .fill(Color.white.opacity(sparkleOpacity))
            .frame(width: 12, height: 12)
        
        let scaleValue = 1.0 + sin(animationPhase * .pi * 2 + Double(index) * .pi * 0.5) * 0.5
        
        let animatedCircle = baseCircle
            .scaleEffect(scaleValue)
        
        return animatedCircle
            .animation(
                .easeInOut(duration: 1.5)
                .repeatForever(autoreverses: true)
                .delay(Double(index) * 0.2),
                value: animationPhase
            )
    }
    
    private var backgroundView: some View {
        gradientBackground
            .overlay(twinklingStars)
            .edgesIgnoringSafeArea(.all)
    }
    
    private var gradientBackground: some View {
        LinearGradient(
            gradient: Gradient(colors: [.black.opacity(0.9), .purple.opacity(0.4)]),
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    private var twinklingStars: some View {
        ForEach(0..<15, id: \.self) { _ in
            Circle()
                .fill(Color.white.opacity(Double.random(in: 0.2...0.6)))
                .frame(width: 2, height: 2)
                .position(
                    x: CGFloat.random(in: 0...600),
                    y: CGFloat.random(in: 0...800)
                )
                .opacity(sparkleOpacity)
        }
    }
    
    private func startAnimations() {
        withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
            animationPhase = 1.0
        }
        withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
            sparkleOpacity = 0.8
        }
    }
    
    // MARK: - Creative Text Properties
    private var creativeLoadingText: String {
        switch theme {
        case .mouse:
            return "🐭 Awakening Tiny Adventures 🐭"
        case .hare:
            return "🐰 Racing Through Magical Meadows 🌾"
        case .dragon:
            return "🐉 Igniting Fire & Forest Magic 🔥"
        case .unicorn:
            return "🦄 Weaving Starlight Dreams ✨"
        case .robot:
            return "🤖 Computing Robotic Wonders 🔧"
        case .bear:
            return "🐻 Stirring Honey-Sweet Stories 🍯"
        }
    }
    
    private var themeSpecificText: String {
        switch theme {
        case .mouse:
            return "Gathering tiny paws and big courage..."
        case .hare:
            return "Bounding through fields with swift grace..."
        case .dragon:
            return "Breathing life into emerald flames..."
        case .unicorn:
            return "Collecting moonbeams and stardust..."
        case .robot:
            return "Calibrating circuits and friendship..."
        case .bear:
            return "Mixing honey with woodland wisdom..."
        }
    }
    
    private var randomWaitingMessage: String {
        let messages = [
            "Sprinkling extra magic dust...",
            "Adding a dash of wonder...",
            "Polishing the perfect ending...",
            "Summoning story spirits...",
            "Painting with imagination...",
            "Gathering enchanted words..."
        ]
        return messages.randomElement() ?? "Weaving pure magic..."
    }
}

#Preview {
    LoadingView(theme: .hare, childName: "Sophie")
}