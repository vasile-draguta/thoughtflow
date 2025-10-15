//
//  Create.swift
//  native
//
//  Created by Vasile Draguta on 10/15/25.
//

import SwiftUI

struct Create: View {
    @Environment(ModelData.self) var modelData
    @Environment(\.dismiss) var dismiss
    @State private var title: String = ""
    @State private var content: String = ""
    @State private var mood: String = ""
    @State private var topic: String = ""
    @State private var intensity: Int = 3
    @State private var showErrorAlert: Bool = false
    @State private var validationErrors: [String] = []

    private func validate() {
        if title.isEmpty {
            validationErrors.append("Title is required")
        }
        if title.count < 3 && !title.isEmpty {
            validationErrors.append("Title must be at least 3 characters long")
        }
        if content.isEmpty {
            validationErrors.append("Content is required")
        }
        if content.count < 3 && !content.isEmpty {
            validationErrors.append(
                "Content must be at least 3 characters long"
            )
        }
        if mood.isEmpty {
            validationErrors.append("Mood is required")
        }
        if mood.count < 3 && !mood.isEmpty {
            validationErrors.append("Mood must be at least 3 characters long")
        }
        if topic.isEmpty {
            validationErrors.append("Topic is required")
        }
        if topic.count < 3 && !topic.isEmpty {
            validationErrors.append("Topic must be at least 3 characters long")
        }
    }

    var body: some View {
        Form {
            Section {
                //Title
                HStack {
                    TextField("Title", text: $title)
                    if !title.isEmpty {
                        Button(
                            action: { title = "" },
                            label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray).opacity(0.5)
                            }
                        )
                    }
                }

                //Content
                ZStack {
                    TextEditor(text: $content)
                        .frame(height: 150)

                    if content.isEmpty {
                        VStack {
                            HStack {
                                Text("Elaborate yout thought here...")
                                    .foregroundStyle(.tertiary)
                                    .padding(.top, 8)
                                    .padding(.leading, 5)
                                Spacer()
                            }

                            Spacer()
                        }
                    }
                }

                //Mood
                HStack {
                    TextField("Mood", text: $mood)
                    if !mood.isEmpty {
                        Button(
                            action: { mood = "" },
                            label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray).opacity(0.5)
                            }
                        )
                    }
                }

                //Topic
                HStack {
                    TextField("Topic", text: $topic)
                    if !topic.isEmpty {
                        Button(
                            action: { topic = "" },
                            label: {
                                Image(systemName: "xmark.circle.fill")
                                    .foregroundColor(.gray).opacity(0.5)
                            }
                        )
                    }
                }

                //Intensity
                Stepper(
                    "Intensity: \(intensity)",
                    value: $intensity,
                    in: 1...5
                )

            }

        }
        .navigationTitle("Add a thought")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Create") {
                    validationErrors = []
                    validate()
                    if validationErrors.isEmpty {
                        let newThought = Thought(
                            id: UUID(),
                            timestamp: Date(),
                            title: title,
                            content: content,
                            mood: mood,
                            topic: topic,
                            intensity: intensity
                        )
                        modelData.thoughts.append(newThought)
                        dismiss()
                    } else {
                        showErrorAlert = true
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.blue)
            }
        }
        .alert("Validation Errors", isPresented: $showErrorAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(validationErrors.map { "• \($0)" }.joined(separator: "\n"))
        }
    }
}

#Preview {
    Create().environment(ModelData())
}
