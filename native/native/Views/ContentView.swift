//
//  ContentView.swift
//  native
//
//  Created by Vasile Draguta on 10/14/25.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject var thoughtRepository: ThoughtRepository
    @State private var thoughtToDelete: Thought?
    @State private var showDeleteConfirmation = false
    
    private var toolbarPlacement: ToolbarItemPlacement {
        #if os(iOS)
        return .topBarTrailing
        #else
        return .automatic
        #endif
    }
    
    var body: some View {
        NavigationStack {
            List {
                ForEach(thoughtRepository.thoughts) { thought in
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
            .refreshable {
                await thoughtRepository.refreshFromServer()
            }
            #if os(iOS)
            .listStyle(.insetGrouped)
            #endif
            .alert("Delete Thought", isPresented: $showDeleteConfirmation) {
                Button("Delete", role: .destructive) {
                    withAnimation {
                        if let thought = thoughtToDelete {
                            thoughtRepository.delete(thought)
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
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
            .toolbar {
                ToolbarItem(placement: toolbarPlacement) {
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
