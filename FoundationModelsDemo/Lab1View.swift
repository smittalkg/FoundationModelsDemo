//
//  Lab1View.swift
//  FoundationModelsDemo
//
//  Created by Sanchit Mittal on 24/02/26.
//

import SwiftUI
import FoundationModels

struct Lab1View: View {
    private let session = LanguageModelSession()
    @State private var prompt = "Write a 1-sentence bio of a space-traveling cat."
    @State private var result: String = ""
    @State private var isLoading: Bool = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            VStack(alignment: .leading) {
                Text("Prompt")
                    .font(.caption).foregroundColor(.secondary)
                TextEditor(text: $prompt)
                    .frame(height: 80)
                    .padding(8)
                    .background(Color(.systemGray6))
                    .cornerRadius(8)
            }
            Button {
                generateResponse()
            } label: {
                if isLoading {
                    ProgressView().tint(.white)
                } else {
                    Text("Generate Response")
                        .frame(maxWidth: .infinity)
                }
            }
            .buttonStyle(.borderedProminent)
            .disabled(isLoading)
            
            if !result.isEmpty {
                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading) {
                        Text("Model Output")
                            .font(.caption).foregroundColor(.secondary)
                        Text(result)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(12)
                    }
                }
                .scrollDismissesKeyboard(.interactively)
            }
            
            Spacer()
        }
        .navigationTitle("Lab 1: Basic Prompt")
        .padding()
    }
    
    private func generateResponse() {
        Task {
            isLoading = true
            result = ""
            
            do {
                let options = GenerationOptions(temperature: 0)
                
                let response = try await session.respond(to: prompt, options: options)
                
                await MainActor.run {
                    result = response.content
                }
            } catch {
                await MainActor.run {
                    result = "Generation failed: \(error.localizedDescription)"
                }
            }
            isLoading = false
        }
    }
}

#Preview {
    Lab1View()
}
