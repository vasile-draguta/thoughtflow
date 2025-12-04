//
//  ThoughtEntity+Extensions.swift
//  native
//
//  Created by Vasile Draguta on 11/24/25.
//

import CoreData
import Foundation
import SwiftUI

extension ThoughtEntity {
  func toThought() -> Thought {
    let syncStatusString = syncStatus ?? SyncStatus.synced.rawValue
    let syncStatusEnum = SyncStatus(rawValue: syncStatusString) ?? .synced
    
    return Thought(
      id: id ?? UUID(),
      serverId: serverId,
      timestamp: timestamp ?? Date(),
      title: title ?? "",
      content: content ?? "",
      mood: mood ?? "",
      topic: topic ?? "",
      intensity: Int(intensity),
      updatedAt: updatedAt ?? Date(),
      syncStatus: syncStatusEnum
    )
  }

  func update(from thought: Thought) {
    self.id = thought.id
    self.serverId = thought.serverId
    self.timestamp = thought.timestamp
    self.title = thought.title
    self.content = thought.content
    self.mood = thought.mood
    self.topic = thought.topic
    self.intensity = Int32(thought.intensity)
    self.updatedAt = thought.updatedAt
    self.syncStatus = thought.syncStatus.rawValue
  }

  static func create(from thought: Thought, in context: NSManagedObjectContext) -> ThoughtEntity {
    let entity = ThoughtEntity(context: context)
    entity.update(from: thought)
    return entity
  }
}
