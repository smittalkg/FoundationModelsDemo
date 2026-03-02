//
//  Lab4View.swift
//  FoundationModelsDemo
//
//  Created by Sanchit Mittal on 24/02/26.
//

import SwiftUI
import FoundationModels

struct SimpleEntry: Codable, Hashable {
    let role: String
    let content: String
}

struct Lab4View: View {
    @State private var session = LanguageModelSession()
    @State private var userInput = ""
    @State private var result: String = ""
    @State private var isLoading: Bool = false
    private let storageKey = "saved_ai_transcript"

    var body: some View {
        List {
            Section("Current Session State") {
                
                TextField("Tell the AI something personal...", text: $userInput)
                    .textFieldStyle(.roundedBorder)
                
                Button {
                    Task { await sendMessage() }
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
            }

            Section("Disk Persistence") {
                Button("Save to Disk") {
                    saveTranscriptToDisk()
                }
                .foregroundColor(.orange)

                Button("Load from Disk") {
                    loadTranscriptFromDisk()
                }
            }
        }
        .navigationTitle("Lab 4: Transcript")
    }

    func saveTranscriptToDisk() {
        let simpleEntries = session.transcript.compactMap { entry -> SimpleEntry? in
            switch entry {
            case .prompt(let p):
                if case .text(let segment) = p.segments.first {
                    return SimpleEntry(role: "user", content: segment.content)
                }
            case .response(let r):
                if case .text(let segment) = r.segments.first {
                    return SimpleEntry(role: "ai", content: segment.content)
                }
            default:
                break
            }
            return nil
        }
        
        if let data = try? JSONEncoder().encode(simpleEntries) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }

    func loadTranscriptFromDisk() {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let decoded = try? JSONDecoder().decode([SimpleEntry].self, from: data) else { return }
        
        let entries: [Transcript.Entry] = decoded.map { item in
            let textSegment = Transcript.TextSegment(content: item.content)
            
            let segment = Transcript.Segment.text(textSegment)
            
            if item.role == "user" {
                return .prompt(Transcript.Prompt(segments: [segment]))
            } else {
                return .response(Transcript.Response(assetIDs: [], segments: [segment]))
            }
        }
        
        let restoredTranscript = Transcript(entries: entries)
        session = LanguageModelSession(transcript: restoredTranscript)
    }

    func sendMessage() async {
        guard !userInput.isEmpty else { return }

        let fullContext = session.transcript.compactMap { entry -> String? in
            switch entry {
            case .prompt(let p):
                return p.segments.compactMap {
                    if case .text(let segment) = $0 { return segment.content }
                    return nil
                }.joined()
            case .response(let r):
                return r.segments.compactMap {
                    if case .text(let segment) = $0 { return segment.content }
                    return nil
                }.joined()
            default:
                return nil
            }
        }.joined(separator: "\n")

        let text = """
        Previous conversation:
        \(fullContext)

        New question:
        \(userInput)
        """

        isLoading = true
        userInput = ""

        do {
            let response = try await session.respond(to: text)
            await MainActor.run {
                result = response.content
            }
        } catch {
            print(error)
        }

        isLoading = false
    }
}

#Preview {
    Lab4View()
}
