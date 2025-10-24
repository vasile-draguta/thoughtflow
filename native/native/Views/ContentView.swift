//
//  ContentView.swift
//  native
//
//  Created by Vasile Draguta on 10/14/25.
//

import SwiftUI

struct ContentView: View {
    @Environment(ModelData.self) var modelData
    @State private var thoughtToDelete: Thought?
    @State private var showDeleteConfirmation = false
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(modelData.thoughts) { thought in
                    NavigationLink(
                        destination: ThoughtDetailView(thought: thought)
                    ) {
                        ThoughtRow(thought: thought)
                    }
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(action: {
                            thoughtToDelete = thought
                            showDeleteConfirmation = true
                        }) {
                            Label("Delete", systemImage: "trash")
                        }
                        .tint(.red)
                        
                        NavigationLink(destination: Edit(thought: thought)) {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.yellow)
                    }
                }
            }
            .listStyle(.insetGrouped)
            .alert("Delete Thought", isPresented: $showDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    withAnimation {
                        if let thought = thoughtToDelete {
                            modelData.thoughts.removeAll(where: { $0.id == thought.id })
                            thoughtToDelete = nil
                        }
                    }
                }
                Button("Cancel", role: .cancel) {
                    thoughtToDelete = nil
                }
            } message: {
                Text("Are you sure you want to delete this thought? This action cannot be undone.")
            }
            .navigationTitle("Your Thoughts")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink(destination: Create()) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundStyle(Color.blue)
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView().environment(ModelData())
}
