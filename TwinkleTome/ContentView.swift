//
//  ContentView.swift
//  TwinkleTome
//
//  Created by Felix Devasia on 7/30/25.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationView {
            VStack {
                Image(systemName: "star.fill")
                    .imageScale(.large)
                    .foregroundStyle(.yellow)
                Text("Welcome to TwinkleTome")
                    .font(.title)
                Text("Your magical bedtime story creator")
                    .font(.headline)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .navigationTitle("TwinkleTome")
        }
    }
}

#Preview {
    ContentView()
}
