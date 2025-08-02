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
        Image(systemName: "wand.and.stars")
            .font(.system(size: 60))
            .foregroundColor(.yellow)
            .rotationEffect(.degrees(animationPhase * 360))
            .scaleEffect(1.0 + sin(animationPhase * .pi * 2) * 0.1)
    }
    
    private var magicTitle: some View {
        Text("✨ Creating Magic ✨")
            .font(.largeTitle)
            .fontWeight(.bold)
            .foregroundColor(.white)
            .opacity(0.5 + sin(animationPhase * .pi * 4) * 0.5)
    }
    
    private var storyDetailsSection: some View {
        VStack(spacing: 12) {
            Text("Weaving a tale about \(theme.displayName.lowercased())...")
                .font(.headline)
                .foregroundColor(.white.opacity(0.8))
            
            if let childName = childName, !childName.isEmpty {
                Text("Just for \(childName)")
                    .font(.subheadline)
                    .foregroundColor(.white.opacity(0.6))
                    .italic()
            }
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
}

#Preview {
    LoadingView(theme: .mouse, childName: "Sophie")
}