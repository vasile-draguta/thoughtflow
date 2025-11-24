//
//  ThoughtDetails.swift
//  native
//
//  Created by Vasile Draguta on 10/15/25.
//

import SwiftUI

struct ThoughtDetailView: View {
    let thought: Thought

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(spacing: 0) {
                    VStack(alignment: .leading, spacing: 16) {

                        VStack(spacing: 16) {
                            HStack(spacing: 12) {
                                HStack(spacing: 6) {
                                    Image(
                                        systemName: moodIcon(for: thought.mood)
                                    )
                                    .font(.system(size: 11))
                                    Text(thought.mood.capitalized)
                                        .font(.caption)
                                        .fontWeight(.medium)
                                }
                                .frame(height: 28)
                                .padding(.horizontal, 12)
                                .background(
                                    moodColor(for: thought.mood).opacity(0.15)
                                )
                                .foregroundColor(moodColor(for: thought.mood))
                                .cornerRadius(14)

                                HStack {
                                    HStack(spacing: 8) {
                                        Image(systemName: "flame.fill")
                                            .font(.system(size: 11))

                                        HStack(spacing: 6) {
                                            ForEach(1...5, id: \.self) {
                                                level in
                                                Circle()
                                                    .fill(
                                                        level
                                                            <= thought.intensity
                                                            ? Color.orange
                                                            : Color.gray
                                                                .opacity(0.3)
                                                    )
                                                    .frame(width: 8, height: 8)
                                            }
                                        }
                                    }
                                    .frame(height: 28)
                                    .padding(.horizontal, 16)
                                    .background(Color.orange.opacity(0.15))
                                    .foregroundColor(.orange)
                                    .cornerRadius(14)
                                }

                                HStack(spacing: 6) {
                                    Image(systemName: "tag.fill")
                                        .font(.system(size: 11))
                                    Text(thought.topic.capitalized)
                                        .font(.caption)
                                        .fontWeight(.medium)
                                }
                                .frame(height: 28)
                                .padding(.horizontal, 12)
                                .background(Color.blue.opacity(0.15))
                                .foregroundColor(.blue)
                                .cornerRadius(14)

                            }
                        }
                    }

                    VStack(alignment: .leading, spacing: 16) {
                        Divider()
                            .padding(.vertical, 8)

                        Text(thought.content)
                            .font(.body)
                            .lineSpacing(6)
                            .foregroundColor(.primary)

                        HStack(spacing: 6) {
                            Image(systemName: "clock.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Text(
                                thought.timestamp.formatted(
                                    date: .abbreviated,
                                    time: .shortened
                                )
                            )
                            .font(.caption)
                            .foregroundColor(.secondary)
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 24)
                    .padding(.bottom, 8)

                }
            }

            Spacer(minLength: 40)
        }
        #if os(iOS)
        .background(Color(uiColor: .systemGroupedBackground))
        #else
        .background(Color(nsColor: .windowBackgroundColor))
        #endif
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            ToolbarItem(placement: .principal) {
                Text(thought.title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.primary)
            }
        }
    }

    private func moodIcon(for mood: String) -> String {
        switch mood.lowercased() {
        case "happy", "joyful":
            return "face.smiling.fill"
        case "peaceful", "calm":
            return "leaf.fill"
        case "anxious", "worried":
            return "exclamationmark.triangle.fill"
        case "sad", "melancholic":
            return "cloud.rain.fill"
        case "excited":
            return "bolt.fill"
        case "grateful":
            return "heart.fill"
        default:
            return "circle.fill"
        }
    }

    private func moodColor(for mood: String) -> Color {
        switch mood.lowercased() {
        case "happy", "joyful":
            return .orange
        case "peaceful", "calm":
            return .green
        case "anxious", "worried":
            return .red
        case "sad", "melancholic":
            return .indigo
        case "excited":
            return .purple
        case "grateful":
            return .pink
        default:
            return .gray
        }
    }
}

#Preview {
    NavigationStack {
        ThoughtDetailView(
            thought: Thought(
                id: UUID(),
                timestamp: Date(),
                title: "Sample Title",
                content: "Sample content here",
                mood: "Happy",
                topic: "Life",
                intensity: 4
            )
        )
    }
    .environmentObject(ThoughtRepository.preview)
}
