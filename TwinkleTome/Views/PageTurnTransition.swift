//
//  PageTurnTransition.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 8/2/25.
//

import SwiftUI

// MARK: - Page Turn Transition
struct PageTurnTransition: Transition {
    let isPresenting: Bool
    
    static var pageTurn: PageTurnTransition {
        PageTurnTransition(isPresenting: true)
    }
    
    static var pageBack: PageTurnTransition {
        PageTurnTransition(isPresenting: false)
    }
    
    func body(content: Content, phase: TransitionPhase) -> some View {
        content
            .rotation3DEffect(
                Angle.degrees(rotationAngle(for: phase)),
                axis: (x: 0, y: 1, z: 0),
                anchor: isPresenting ? .leading : .trailing,
                perspective: 0.5
            )
            .opacity(opacity(for: phase))
            .scaleEffect(scale(for: phase))
    }
    
    private func rotationAngle(for phase: TransitionPhase) -> Double {
        switch phase {
        case .willAppear:
            return isPresenting ? -90 : 90
        case .identity:
            return 0
        case .didDisappear:
            return isPresenting ? 90 : -90
        }
    }
    
    private func opacity(for phase: TransitionPhase) -> Double {
        switch phase {
        case .willAppear:
            return 0.3
        case .identity:
            return 1.0
        case .didDisappear:
            return 0.3
        }
    }
    
    private func scale(for phase: TransitionPhase) -> Double {
        switch phase {
        case .willAppear:
            return 0.8
        case .identity:
            return 1.0
        case .didDisappear:
            return 0.8
        }
    }
}

// MARK: - Convenience Extension
extension View {
    func pageTurnTransition(isPresenting: Bool = true) -> some View {
        self.transition(
            isPresenting 
                ? PageTurnTransition.pageTurn
                : PageTurnTransition.pageBack
        )
    }
}

// MARK: - Alternative Implementations
extension AnyTransition {
    static var bookPageTurn: AnyTransition {
        .asymmetric(
            insertion: .move(edge: .trailing)
                .combined(with: .scale(scale: 0.8))
                .combined(with: .opacity),
            removal: .move(edge: .leading)
                .combined(with: .scale(scale: 0.8))
                .combined(with: .opacity)
        )
    }
    
    static var magicalPageTurn: AnyTransition {
        .asymmetric(
            insertion: .scale(scale: 0.1, anchor: .bottom)
                .combined(with: .opacity),
            removal: .scale(scale: 0.1, anchor: .top)
                .combined(with: .opacity)
        )
    }
    
    static var storyBookFlip: AnyTransition {
        .asymmetric(
            insertion: .modifier(
                active: PageFlipModifier(angle: -90, opacity: 0),
                identity: PageFlipModifier(angle: 0, opacity: 1)
            ),
            removal: .modifier(
                active: PageFlipModifier(angle: 90, opacity: 0),
                identity: PageFlipModifier(angle: 0, opacity: 1)
            )
        )
    }
}

// MARK: - Page Flip Modifier
struct PageFlipModifier: ViewModifier {
    let angle: Double
    let opacity: Double
    
    func body(content: Content) -> some View {
        content
            .rotation3DEffect(
                Angle.degrees(angle),
                axis: (x: 0, y: 1, z: 0),
                anchor: .center,
                perspective: 0.6
            )
            .opacity(opacity)
    }
}