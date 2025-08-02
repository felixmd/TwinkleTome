//
//  ContentView.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/30/25.
//

import SwiftUI

struct ContentView: View {
    @State private var navigationPath = NavigationPath()
    
    var body: some View {
        NavigationStack(path: $navigationPath) {
            ThemeSelectionView(navigationPath: $navigationPath)
                .navigationTitle("TwinkleTome")
        }
    }
}

#Preview {
    ContentView()
}
