//
//  Lab2View.swift
//  FoundationModelsDemo
//
//  Created by Sanchit Mittal on 24/02/26.
//

import SwiftUI
import FoundationModels

struct ProjectLookupTool: Tool {
    let name = "get_project_status"
    let description = "Retrieves the current status and developer for a specific internal project."

    @Generable
    struct Arguments {
        @Guide(description: "The name of the project to look up")
        var projectName: String
    }

    func call(arguments: Arguments) async throws -> String {
        let mockDatabase = [
            "bluebird": "Status: In Progress. Dev: Ajay. Due: Feb 2026.",
            "phoenix": "Status: Delayed. Dev: Suraj.",
            "starlight": "Status: Completed. Dev: Shikha."
        ]
        
        let project = arguments.projectName.lowercased()
        return mockDatabase[project] ?? "Project '\(project)' not found in the local database."
    }
}

struct Lab3View: View {
    private let session = LanguageModelSession(tools: [ProjectLookupTool()])
    @State private var userInput = "Who is working on the project Bluebird and how is it going?"
    @State private var responseText = ""
    @State private var isChecking = false

    var body: some View {
        List {
            Section("Ask the Agent") {
                Text(userInput)
                Button("Ask AI") {
                    Task { await askAgent() }
                }
                .disabled(isChecking)
            }

            Section("AI Response") {
                if isChecking {
                    ProgressView("The model is deciding which tool to use...")
                }
                Text(responseText)
            }
        }
        .navigationTitle("Lab 3: Tools")
    }

    private func askAgent() async {
        isChecking = true
        responseText = ""
        
        do {
            let response = try await session.respond(to: userInput)
            responseText = response.content
        } catch {
            responseText = "Error: \(error.localizedDescription)"
        }
        
        isChecking = false
    }
}

#Preview {
    Lab3View()
}
