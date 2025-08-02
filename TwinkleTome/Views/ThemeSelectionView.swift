//
//  ThemeSelectionView.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/31/25.
//

import SwiftUI

struct ThemeSelectionView: View {
    @Binding var navigationPath: NavigationPath
    @State private var selectedTheme: StoryTheme?
    @State private var childName: String = ""
    @State private var selectedMoral: Moral = .none
    @State private var isPersonalizationExpanded: Bool = false
    
    @State private var viewModel = StoryGenerationViewModel()
    
    init(navigationPath: Binding<NavigationPath>) {
        self._navigationPath = navigationPath
    }
    
    let columns = [
        GridItem(.fixed(280), spacing: 40),
        GridItem(.fixed(280))
    ]
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.yellow)
                        
                        Text("Choose Your Story Theme")
                            .font(.title)
                            .fontWeight(.bold)
                        
                        Text("Pick a magical adventure to begin")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
                    .padding(.top, 20)
                    
                    // Personalization Section
                    VStack(spacing: 16) {
                        Button(action: {
                            withAnimation(.spring()) {
                                isPersonalizationExpanded.toggle()
                            }
                        }) {
                            HStack(spacing: 12) {
                                Image(systemName: "sparkles")
                                    .font(.system(size: 20))
                                    .foregroundColor(.yellow)
                                
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(personalizationHeaderText)
                                        .font(.headline)
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                    
                                    personalizedSummaryView
                                        .font(.subheadline)
                                        .foregroundColor(.white.opacity(0.8))
                                }
                                
                                Spacer()
                                
                                Image(systemName: isPersonalizationExpanded ? "chevron.up" : "chevron.down")
                                    .font(.system(size: 14))
                                    .foregroundColor(.white.opacity(0.6))
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.15))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                    )
                            )
                        }
                        .buttonStyle(PlainButtonStyle())
                        
                        if isPersonalizationExpanded {
                            VStack(spacing: 16) {
                                // Child Name Input
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Image(systemName: "person.fill")
                                            .foregroundColor(.blue)
                                        Text("What's Your Name?")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.white)
                                    }
                                    
                                    TextField("Enter name (optional)", text: $childName)
                                        .textFieldStyle(RoundedBorderTextFieldStyle())
                                        .font(.system(size: 14))
                                        .onChange(of: childName) { _, newValue in
                                            // Filter to only allow safe name characters
                                            let filteredValue = filterNameInput(newValue)
                                            if filteredValue != newValue {
                                                childName = filteredValue
                                            } else if newValue.count > 20 {
                                                childName = String(newValue.prefix(20))
                                            }
                                        }
                                }
                                
                                // Moral Selection
                                VStack(alignment: .leading, spacing: 8) {
                                    HStack {
                                        Image(systemName: "heart.fill")
                                            .foregroundColor(.pink)
                                        Text("Story Lesson")
                                            .font(.subheadline)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.white)
                                    }
                                    
                                    Picker("", selection: $selectedMoral) {
                                        ForEach(Moral.allCases, id: \.self) { moral in
                                            HStack {
                                                Image(systemName: moral.iconName)
                                                    .foregroundColor(moralIconColor(for: moral))
                                                Text(moral.displayName)
                                            }
                                            .tag(moral)
                                        }
                                    }
                                    .pickerStyle(MenuPickerStyle())
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .fill(
                                                LinearGradient(
                                                    gradient: Gradient(colors: [.purple.opacity(0.8), .blue.opacity(0.6)]),
                                                    startPoint: .topLeading,
                                                    endPoint: .bottomTrailing
                                                )
                                            )
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(Color.white.opacity(0.4), lineWidth: 1.5)
                                            )
                                    )
                                    .foregroundColor(.white)
                                }
                            }
                            .padding(16)
                            .background(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.white.opacity(0.1))
                            )
                            .transition(.opacity.combined(with: .scale))
                        }
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 20)
                    
                    // Theme Grid
                    LazyVGrid(columns: columns, spacing: 32) {
                        ForEach(StoryTheme.allCases, id: \.self) { theme in
                            ThemeTileView(
                                theme: theme,
                                isSelected: selectedTheme == theme
                            ) {
                                withAnimation(.easeInOut(duration: 0.5)) {
                                    selectedTheme = theme
                                }
                                
                                // Scroll to continue button after a brief delay
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                                    withAnimation(.easeInOut(duration: 0.8)) {
                                        proxy.scrollTo("continueButton", anchor: .center)
                                    }
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    
                    // Continue Button
                    if selectedTheme != nil {
                        Button(action: {
                            if let theme = selectedTheme {
                                navigationPath.append("loading")
                                Task {
                                    await viewModel.generateStory(
                                        theme: theme,
                                        childName: childName.isEmpty ? nil : childName,
                                        moral: selectedMoral
                                    )
                                    // Replace loading screen with story display
                                    if viewModel.generatedStory != nil {
                                        navigationPath.removeLast() // Remove "loading"
                                        navigationPath.append("story")
                                    }
                                }
                            }
                        }) {
                            HStack {
                                Image(systemName: "wand.and.stars")
                                Text("Create My Story")
                                    .fontWeight(.semibold)
                            }
                            .font(.headline)
                            .foregroundColor(.white)
                            .padding(.vertical, 16)
                            .padding(.horizontal, 32)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [.blue, .purple]),
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .cornerRadius(12)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.horizontal, 40)
                        .padding(.top, 20)
                        .transition(.scale.combined(with: .opacity))
                        .id("continueButton")
                    }
                }
                .padding(.bottom, 20)
            }
            .background(
                LinearGradient(
                    gradient: Gradient(colors: [.black.opacity(0.8), .blue.opacity(0.3)]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .edgesIgnoringSafeArea(.all)
            )
            .animation(.easeInOut(duration: 0.3), value: selectedTheme)
        }
        .navigationDestination(for: String.self) { destination in
            switch destination {
            case "loading":
                LoadingView(
                    theme: selectedTheme ?? .mouse,
                    childName: childName.isEmpty ? nil : childName
                )
                .navigationBarBackButtonHidden(true)
            case "story":
                if let story = viewModel.generatedStory {
                    StoryDisplayView(story: story, navigationPath: $navigationPath)
                        .navigationBarBackButtonHidden(true)
                } else {
                    ErrorView(message: "Story generation failed") {
                        navigationPath.removeLast(navigationPath.count)
                        viewModel.reset()
                    }
                }
            default:
                EmptyView()
            }
        }
    }
    
    private var personalizedSummaryView: some View {
        HStack(spacing: 4) {
            if childName.isEmpty && selectedMoral == .none {
                Text("Tap to add your name and a story lesson")
            } else {
                if !childName.isEmpty {
                    Text(childName)
                        .fontWeight(.bold)
                    
                    if selectedMoral != .none {
                        Text(" • ")
                    }
                }
                
                if selectedMoral != .none {
                    Text("\(moralEmoji(for: selectedMoral)) \(selectedMoral.displayName)")
                }
            }
        }
    }
    
    private var personalizationHeaderText: String {
        if !childName.isEmpty && selectedMoral != .none {
            return "Story time for \(childName) with a lesson on \(selectedMoral.displayName.lowercased())"
        } else if !childName.isEmpty {
            return "Story time for \(childName)"
        } else if selectedMoral != .none {
            return "Story time with a lesson on \(selectedMoral.displayName.lowercased())"
        } else {
            return "Make it Personal"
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
    
    private func moralEmoji(for moral: Moral) -> String {
        switch moral {
        case .kindness:
            return "❤️"
        case .bravery:
            return "🛡️"
        case .honesty:
            return "✅"
        case .friendship:
            return "👥"
        case .sharing:
            return "🎁"
        case .none:
            return "⚪"
        }
    }
    
    private func filterNameInput(_ input: String) -> String {
        // Only allow letters, spaces, hyphens, and apostrophes (common in names)
        // This prevents prompt injection with special characters, numbers, or symbols
        let allowedCharacters = CharacterSet.letters
            .union(CharacterSet.whitespaces)
            .union(CharacterSet(charactersIn: "-'"))
        
        let filtered = input.unicodeScalars.filter { allowedCharacters.contains($0) }
        let result = String(String.UnicodeScalarView(filtered))
        
        // Additional safety: remove any consecutive spaces and trim
        let trimmed = result
            .replacingOccurrences(of: #"\s+"#, with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        return trimmed
    }
}

// MARK: - Error View
struct ErrorView: View {
    let message: String
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 50))
                .foregroundColor(.orange)
            
            Text("Oops! Something went wrong")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.white)
            
            Text(message)
                .font(.body)
                .foregroundColor(.white.opacity(0.8))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 20)
            
            Button(action: onDismiss) {
                Text("Try Again")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding(.vertical, 12)
                    .padding(.horizontal, 24)
                    .background(Color.blue)
                    .cornerRadius(8)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(
            LinearGradient(
                gradient: Gradient(colors: [.black.opacity(0.9), .red.opacity(0.3)]),
                startPoint: .top,
                endPoint: .bottom
            )
            .edgesIgnoringSafeArea(.all)
        )
    }
}

#Preview {
    NavigationStack {
        ThemeSelectionView(navigationPath: .constant(NavigationPath()))
    }
}