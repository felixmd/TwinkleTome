//
//  StoryDisplayView.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import SwiftUI

struct StoryDisplayView: View {
    let story: Story
    var navigationPath: Binding<NavigationPath>? = nil
    @State private var isStarred: Bool = false
    @State private var showingSaveConfirmation: Bool = false
    @State private var isSaving: Bool = false
    @State private var saveError: String? = nil
    @State private var showingTranslationMenu: Bool = false
    @State private var translationViewModel = TranslationViewModel()
    @State private var animationTrigger: Bool = false
    @State private var starOpacities: [Double] = Array(repeating: 0.5, count: 20)
    @State private var twinkleTimer: Timer?
    @Environment(\.dismiss) private var dismiss
    
    private let storyStorage = StoryStorageService.shared
    
    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 20) {
                    headerSection
                    storyContentSection
                    actionButtonsSection
                }
            }
            .background(backgroundView)
        }
        .alert("Story Saved!", isPresented: $showingSaveConfirmation) {
            Button("OK") { }
        } message: {
            Text("Your magical story has been saved successfully!")
        }
        .alert("Save Error", isPresented: .constant(saveError != nil)) {
            Button("OK") { 
                saveError = nil 
            }
        } message: {
            Text(saveError ?? "Unknown error occurred while saving the story.")
        }
        .alert("Translation Error", isPresented: .constant(translationViewModel.errorMessage != nil)) {
            Button("OK") { 
                translationViewModel.errorMessage = nil 
            }
        } message: {
            Text(translationViewModel.errorMessage ?? "Unknown translation error occurred")
        }
        .onAppear {
            startTwinkleTimer()
        }
        .onDisappear {
            stopTwinkleTimer()
        }
    }
    
    // MARK: - View Components
    private var headerSection: some View {
        VStack(spacing: 12) {
            navigationBar
            storyTitle
            storyMetadata
        }
    }
    
    private var navigationBar: some View {
        HStack {
            backButton
            Spacer()
            
            // Translation button
            translationButton
            
            StarButton(isStarred: $isStarred) {
                withAnimation(.spring()) {
                    isStarred.toggle()
                }
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 10)
    }
    
    private var backButton: some View {
        Button(action: {
            if let navigationPath = navigationPath {
                // Clear the navigation path to go back to theme selection
                navigationPath.wrappedValue.removeLast(navigationPath.wrappedValue.count)
            } else {
                dismiss()
            }
        }) {
            HStack(spacing: 8) {
                Image(systemName: "chevron.left")
                Text("Back")
            }
            .font(.headline)
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: 20)
                    .fill(Color.black.opacity(0.3))
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var storyTitle: some View {
        Text(story.displayTitle)
            .font(.storyTitle(size: 28))
            .foregroundColor(.white)
            .multilineTextAlignment(.center)
            .shadow(color: .black.opacity(0.3), radius: 2, x: 1, y: 1)
            .padding(.horizontal, 20)
    }
    
    private var storyMetadata: some View {
        HStack(spacing: 16) {
            if story.moral != .none {
                HStack(spacing: 4) {
                    Image(systemName: story.moral.iconName)
                        .foregroundColor(moralIconColor(for: story.moral))
                    Text(story.moral.displayName)
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            
            Text("• \(story.formattedDate)")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.6))
        }
    }
    
    private var storyContentSection: some View {
        VStack(spacing: 16) {
            storyTextWithGlow
                .overlay(
                    // Translation loading overlay
                    translationViewModel.isTranslating ? translationLoadingOverlay : nil
                )
        }
    }
    
    private var storyTextWithGlow: some View {
        VStack(spacing: 12) {
            // Translation header if translated content is shown
            if let language = translationViewModel.currentLanguage {
                translationHeader(for: language)
            }
            
            Text(displayedContent)
                .font(.storyBody(size: 18))
                .lineSpacing(12)
                .foregroundColor(Color(red: 0.2, green: 0.1, blue: 0.0))
                .padding(30)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(MagicalParchment())
                .overlay(
                    // Primary glowing border
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(
                            LinearGradient(
                                gradient: Gradient(colors: [
                                    Color.yellow.opacity(0.8),
                                    Color.orange.opacity(0.6),
                                    Color.yellow.opacity(0.4)
                                ]),
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2
                        )
                        .blur(radius: 1)
                )
                .overlay(
                    // Secondary outer glow
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.yellow.opacity(0.3), lineWidth: 4)
                        .blur(radius: 4)
                )
                .overlay(
                    // Tertiary soft glow
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.yellow.opacity(0.2), lineWidth: 8)
                        .blur(radius: 8)
                )
        }
        .padding(.horizontal, 20)
    }
    
    private var actionButtonsSection: some View {
        VStack(spacing: 12) {
            // Only show save button if story is not already saved
            if !isStorySaved {
                saveStoryButton
            }
            createAnotherStoryButton
        }
        .padding(.horizontal, 20)
        .padding(.bottom, 30)
    }
    
    private var saveStoryButton: some View {
        Button(action: {
            Task {
                await saveStory()
            }
        }) {
            saveButtonContent
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(isSaving)
    }
    
    private var saveButtonContent: some View {
        HStack(spacing: 12) {
            if isSaving {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                    .scaleEffect(0.8)
            } else {
                Image(systemName: "square.and.arrow.down")
                    .font(.system(size: 18, weight: .semibold))
            }
            Text(isSaving ? "Saving..." : "Save Story")
                .font(.headline)
                .fontWeight(.semibold)
        }
        .foregroundColor(.white)
        .padding(.vertical, 14)
        .padding(.horizontal, 32)
        .background(saveButtonBackground)
        .cornerRadius(12)
        .overlay(saveButtonOverlay)
        .shadow(color: saveButtonShadowColor.opacity(0.4), radius: 6, x: 0, y: 3)
        .shadow(color: saveButtonShadowColor.opacity(0.2), radius: 12, x: 0, y: 0)
    }
    
    private var saveButtonBackground: some View {
        LinearGradient(
            gradient: Gradient(colors: isSaving ? [.gray, .gray.opacity(0.8)] : [.green, .mint]),
            startPoint: .leading,
            endPoint: .trailing
        )
    }
    
    private var saveButtonOverlay: some View {
        RoundedRectangle(cornerRadius: 12)
            .stroke(saveButtonBorderColor.opacity(0.6), lineWidth: 2)
            .blur(radius: 2)
    }
    
    private var saveButtonBorderColor: Color {
        isSaving ? .gray : .green
    }
    
    private var saveButtonShadowColor: Color {
        isSaving ? .gray : .green
    }
    
    private var createAnotherStoryButton: some View {
        Button(action: {
            if let navigationPath = navigationPath {
                // Clear the navigation path to go back to theme selection
                navigationPath.wrappedValue.removeLast(navigationPath.wrappedValue.count)
            } else {
                dismiss()
            }
        }) {
            HStack(spacing: 12) {
                Image(systemName: "plus.circle")
                    .font(.system(size: 18, weight: .semibold))
                Text("Create Another Story")
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .padding(.vertical, 14)
            .padding(.horizontal, 32)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [.purple, .blue]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.purple.opacity(0.6), lineWidth: 2)
                    .blur(radius: 2)
            )
            .shadow(color: .purple.opacity(0.4), radius: 6, x: 0, y: 3)
            .shadow(color: .purple.opacity(0.2), radius: 12, x: 0, y: 0)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    private var backgroundView: some View {
        LinearGradient(
            gradient: Gradient(colors: [.black, .indigo]),
            startPoint: .top,
            endPoint: .bottom
        )
        .overlay(starryBackground)
        .edgesIgnoringSafeArea(.all)
    }
    
    private var starryBackground: some View {
        ForEach(0..<20, id: \.self) { index in
            Circle()
                .fill(Color.white)
                .frame(width: 2, height: 2)
                .position(
                    x: CGFloat.random(in: 0...800),
                    y: CGFloat.random(in: 0...1000)
                )
                .opacity(starOpacities[index])
        }
    }
    
    // MARK: - Computed Properties
    private var isStorySaved: Bool {
        return storyStorage.getStory(withId: story.id) != nil
    }
    
    private var displayedContent: String {
        return translationViewModel.translatedContent ?? story.content
    }
    
    private var translationButton: some View {
        Menu {
            Button("Show Original") {
                translationViewModel.clearTranslation()
            }
            .disabled(translationViewModel.currentLanguage == nil)
            
            Divider()
            
            ForEach(TranslationLanguage.allCases, id: \.self) { language in
                Button(action: {
                    Task {
                        await translationViewModel.translateStory(story.content, to: language)
                    }
                }) {
                    HStack {
                        Text(language.flag)
                            .font(.system(size: 18))
                        Text(language.displayName)
                            .fontWeight(.medium)
                    }
                }
                .disabled(translationViewModel.isTranslating)
            }
        } label: {
            HStack(spacing: 8) {
                if translationViewModel.isTranslating {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(0.9)
                } else {
                    Image(systemName: "globe")
                        .font(.system(size: 24, weight: .medium))
                }
                
                if let language = translationViewModel.currentLanguage {
                    Text(language.flag)
                        .font(.system(size: 18))
                }
            }
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [.blue.opacity(0.7), .purple.opacity(0.7)]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Color.white.opacity(0.4), lineWidth: 1.5)
            )
            .cornerRadius(22)
            .shadow(color: .blue.opacity(0.3), radius: 4, x: 0, y: 2)
        }
        .menuStyle(BorderlessButtonMenuStyle())
        .disabled(translationViewModel.isTranslating)
    }
    
    private func translationHeader(for language: TranslationLanguage) -> some View {
        HStack(spacing: 8) {
            Text(language.flag)
                .font(.system(size: 20))
            
            Text("Translated to \(language.displayName)")
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.white.opacity(0.8))
            
            Spacer()
            
            Button("Show Original") {
                withAnimation(.easeInOut(duration: 0.3)) {
                    translationViewModel.clearTranslation()
                }
            }
            .font(.caption)
            .foregroundColor(.blue.opacity(0.8))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.black.opacity(0.2))
        )
        .padding(.horizontal, 20)
    }
    
    private var translationLoadingOverlay: some View {
        ZStack {
            // Semi-transparent background with blur effect
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.black.opacity(0.8))
            
            // Loading content
            VStack(spacing: 20) {
                // Animated globe with sparkles
                ZStack {
                    // Sparkle animations around the globe
                    ForEach(0..<8, id: \.self) { index in
                        Image(systemName: "sparkle")
                            .font(.system(size: 12))
                            .foregroundColor(.yellow.opacity(0.8))
                            .offset(
                                x: cos(Double(index) * .pi / 4) * 40,
                                y: sin(Double(index) * .pi / 4) * 40
                            )
                            .opacity(animationTrigger ? 0.3 : 1.0)
                            .scaleEffect(animationTrigger ? 0.8 : 1.2)
                            .animation(
                                Animation.easeInOut(duration: 0.8)
                                    .repeatForever(autoreverses: true)
                                    .delay(Double(index) * 0.1),
                                value: animationTrigger
                            )
                    }
                    
                    // Central animated globe
                    ZStack {
                        Circle()
                            .stroke(Color.blue.opacity(0.3), lineWidth: 3)
                            .frame(width: 60, height: 60)
                        
                        Circle()
                            .trim(from: 0.0, to: 0.7)
                            .stroke(
                                LinearGradient(
                                    gradient: Gradient(colors: [.blue, .purple]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                style: StrokeStyle(lineWidth: 3, lineCap: .round)
                            )
                            .frame(width: 60, height: 60)
                            .rotationEffect(.degrees(animationTrigger ? 360 : 0))
                            .animation(
                                Animation.linear(duration: 2).repeatForever(autoreverses: false),
                                value: animationTrigger
                            )
                        
                        Image(systemName: "globe")
                            .font(.system(size: 28, weight: .medium))
                            .foregroundColor(.white)
                            .scaleEffect(animationTrigger ? 1.1 : 1.0)
                            .animation(
                                Animation.easeInOut(duration: 1).repeatForever(autoreverses: true),
                                value: animationTrigger
                            )
                    }
                }
                
                VStack(spacing: 12) {
                    Text("✨ Translating Story ✨")
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .opacity(animationTrigger ? 0.4 : 1.0)
                        .animation(
                            Animation.easeInOut(duration: 1.2).repeatForever(autoreverses: true),
                            value: animationTrigger
                        )
                    
                    if let targetLanguage = getTargetLanguage() {
                        HStack(spacing: 8) {
                            Text("to")
                                .font(.subheadline)
                                .foregroundColor(.white.opacity(0.8))
                            
                            Text(targetLanguage.flag)
                                .font(.system(size: 18))
                            
                            Text(targetLanguage.displayName)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.white.opacity(0.9))
                        }
                        .opacity(animationTrigger ? 0.5 : 1.0)
                        .animation(
                            Animation.easeInOut(duration: 1.0).repeatForever(autoreverses: true),
                            value: animationTrigger
                        )
                    }
                    
                    // Animated "please wait" message
                    animatedWaitingMessage
                }
            }
        }
        .transition(.opacity.combined(with: .scale))
        .animation(.easeInOut(duration: 0.3), value: translationViewModel.isTranslating)
        .onAppear {
            if translationViewModel.isTranslating {
                animationTrigger = true
            }
        }
        .onChange(of: translationViewModel.isTranslating) { _, isTranslating in
            if isTranslating {
                animationTrigger = true
            } else {
                animationTrigger = false
            }
        }
    }
    
    private var animatedWaitingMessage: some View {
        VStack(spacing: 6) {
            Text("Please wait while we work our magic...")
                .font(.subheadline)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .opacity(animationTrigger ? 0.5 : 1.0)
                .animation(
                    Animation.easeInOut(duration: 1.5).repeatForever(autoreverses: true),
                    value: animationTrigger
                )
            
            // Animated dots
            HStack(spacing: 4) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(Color.white.opacity(0.7))
                        .frame(width: 6, height: 6)
                        .scaleEffect(animationTrigger ? 1.2 : 0.8)
                        .opacity(animationTrigger ? 1.0 : 0.3)
                        .animation(
                            Animation.easeInOut(duration: 0.6)
                                .repeatForever(autoreverses: true)
                                .delay(Double(index) * 0.2),
                            value: animationTrigger
                        )
                }
            }
            .padding(.top, 4)
        }
    }
    
    private func getTargetLanguage() -> TranslationLanguage? {
        return translationViewModel.targetLanguage
    }
    
    // MARK: - Helper Functions
    private func saveStory() async {
        guard !isSaving else { return }
        
        withAnimation(.easeInOut(duration: 0.3)) {
            isSaving = true
        }
        
        do {
            await storyStorage.saveStory(story)
            
            // Success feedback with delay for better UX
            try await Task.sleep(nanoseconds: 500_000_000) // 0.5 second delay
            
            withAnimation(.spring()) {
                isSaving = false
                showingSaveConfirmation = true
            }
            
            // Check for any error from storage service
            if let error = storyStorage.errorMessage {
                saveError = error
                storyStorage.clearError()
            }
        } catch {
            // Handle Task.sleep cancellation or other errors
            withAnimation(.easeInOut(duration: 0.3)) {
                isSaving = false
            }
            
            saveError = "Save operation was interrupted"
        }
    }
    
    private func moralIconColor(for moral: Moral) -> Color {
        switch moral {
        case .kindness:
            return .red
        case .bravery:
            return .blue
        case .honesty:
            return .green
        case .friendship:
            return .purple
        case .sharing:
            return .orange
        case .none:
            return .gray
        }
    }
    
    // MARK: - Timer-based Twinkling
    private func startTwinkleTimer() {
        twinkleTimer = Timer.scheduledTimer(withTimeInterval: 0.4, repeats: true) { _ in
            // Randomly update 4-6 stars each cycle for natural twinkling
            let starsToUpdate = Int.random(in: 4...6)
            let indicesToUpdate = (0..<20).shuffled().prefix(starsToUpdate)
            
            withAnimation(.easeInOut(duration: 0.6)) {
                for index in indicesToUpdate {
                    starOpacities[index] = Double.random(in: 0.2...0.9)
                }
            }
        }
    }
    
    private func stopTwinkleTimer() {
        twinkleTimer?.invalidate()
        twinkleTimer = nil
    }
}

// MARK: - Star Button Component
struct StarButton: View {
    @Binding var isStarred: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: {
            action()
        }) {
            Image(systemName: isStarred ? "star.fill" : "star")
                .font(.system(size: 24, weight: .medium))
                .foregroundColor(isStarred ? .yellow : .white.opacity(0.7))
                .scaleEffect(isStarred ? 1.2 : 1.0)
                .rotationEffect(.degrees(isStarred ? 360 : 0))
        }
        .buttonStyle(PlainButtonStyle())
        .animation(.spring(response: 0.6, dampingFraction: 0.6), value: isStarred)
    }
}

#Preview {
    StoryDisplayView(story: Story.sampleStory)
}