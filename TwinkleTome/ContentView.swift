//
//  ContentView.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/30/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ThemeSelectionView()
                .navigationTitle("TwinkleTome")
        }
    }
}

#Preview {
    ContentView()
}
