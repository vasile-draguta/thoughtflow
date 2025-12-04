//
//  Thought.swift
//  native
//
//  Created by Vasile Draguta on 10/15/25.
//

import Foundation

enum SyncStatus: String, Codable, Hashable {
    case synced
    case pending
    case conflict
}

struct Thought: Hashable, Codable, Identifiable {
    var id: UUID
    var serverId: UUID?
    var timestamp: Date
    var title: String
    var content: String
    var mood: String
    var topic: String
    var intensity: Int
    var updatedAt: Date
    var syncStatus: SyncStatus
    
    init(
        id: UUID,
        serverId: UUID? = nil,
        timestamp: Date,
        title: String,
        content: String,
        mood: String,
        topic: String,
        intensity: Int,
        updatedAt: Date? = nil,
        syncStatus: SyncStatus = .synced
    ) {
        self.id = id
        self.serverId = serverId
        self.timestamp = timestamp
        self.title = title
        self.content = content
        self.mood = mood
        self.topic = topic
        self.intensity = intensity
        self.updatedAt = updatedAt ?? Date()
        self.syncStatus = syncStatus
    }
}
