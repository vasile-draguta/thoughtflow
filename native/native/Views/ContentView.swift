//
//  ContentView.swift
//  native
//
//  Created by Vasile Draguta on 10/14/25.
//

import SwiftUI

struct ContentView: View {
    @Environment(ModelData.self) var modelData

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
                        Button(role: .destructive) {
                            if let index = modelData.thoughts.firstIndex(
                                where: { $0.id == thought.id })
                            {
                                modelData.thoughts.remove(at: index)
                            }
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }

                        NavigationLink(destination: Edit(thought: thought)) {
                            Label("Edit", systemImage: "pencil")
                        }
                        .tint(.yellow)
                    }
                }
            }
            .listStyle(.insetGrouped)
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
