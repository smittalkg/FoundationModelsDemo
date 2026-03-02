//
//  ContentView.swift
//  FoundationModelsDemo
//
//  Created by Sanchit Mittal on 24/02/26.
//

import SwiftUI
import FoundationModels

struct ContentView: View {
    private var model = SystemLanguageModel.default

    var body: some View {
        switch model.availability {
        case .available:
            GenerativeViews()
        case .unavailable(.deviceNotEligible):
            Text("Show an alternative UI.")
        case .unavailable(.appleIntelligenceNotEnabled):
            Text("Ask the person to turn on Apple Intelligence.")
        case .unavailable(.modelNotReady):
            Text("The model isn't ready because it's downloading or because of other system reasons")
        case .unavailable:
            Text("Unavailable")
        }
    }
}

struct GenerativeViews: View {
    var body: some View {
        NavigationStack {
            List {
                NavigationLink("Basic Prompt", destination: Lab1View())
                NavigationLink("Generable Macro", destination: Lab2View())
                NavigationLink("Tools", destination: Lab3View())
                NavigationLink("Transcript", destination: Lab4View())
            }
            .navigationTitle(Text("Demo App"))
        }
    }
}

#Preview {
    ContentView()
}
