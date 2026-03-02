//
//  Lab2View.swift
//  FoundationModelsDemo
//
//  Created by Sanchit Mittal on 24/02/26.
//

import SwiftUI
import FoundationModels

@Generable
struct CalendarEvent: Equatable {
    @Guide(description: "The main title of the event")
    var title: String
    
    @Guide(description: "A short 1-sentence description")
    var details: String
    
    @Guide(description: "The duration in minutes")
    var duration: Int
}

struct Lab2View: View {
    @State private var userInput: String = "Meeting with Sarah tomorrow at 2pm for an hour to discuss the new project logo."
    
    @State private var standardOutput: String = ""
    
    @State private var structuredOutput: CalendarEvent.PartiallyGenerated?
    @State private var isGenerating = false

    var body: some View {
        List {
            Section("Input Text") {
                TextEditor(text: $userInput)
                    .frame(height: 100)
            }
            
            Section {
                Button("Generate") {
                    Task { await runDemo() }
                }
                .disabled(isGenerating)
            }

            Section("Standard Response") {
                Text(standardOutput.isEmpty ? "No output yet" : standardOutput)
                    .italic()
            }
            
            Section("Structured Response") {
                if let event = structuredOutput {
                    LabeledContent("Title", value: event.title ?? "Identifying...")
                    LabeledContent("Details", value: event.details ?? "Identifying...")
                    LabeledContent("Duration", value: "\(event.duration ?? 0) mins")
                } else {
                    Text("No structured data yet")
                }
            }
        }
        .navigationTitle("Lab 2: Generable Macro")
    }

    @MainActor
    func runDemo() async {
        isGenerating = true
        let session = LanguageModelSession()
        
        do {
            let standardResult = try await session.respond(to: "Summarize this: \(userInput)")
            standardOutput = standardResult.content
        } catch {
            standardOutput = "Error: \(error.localizedDescription)"
        }

        do {
            let stream = session.streamResponse(
                to: "Extract event details from: \(userInput)",
                generating: CalendarEvent.self
            )
            
            for try await partial in stream {
                self.structuredOutput = partial.content
            }
        } catch {
            print("Structured generation failed: \(error)")
        }
        
        isGenerating = false
    }
}

#Preview {
    Lab2View()
}
