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
    return Thought(
      id: id ?? UUID(),
      timestamp: timestamp ?? Date(),
      title: title ?? "",
      content: content ?? "",
      mood: mood ?? "",
      topic: topic ?? "",
      intensity: Int(intensity)
    )
  }

  func update(from thought: Thought) {
    self.id = thought.id
    self.timestamp = thought.timestamp
    self.title = thought.title
    self.content = thought.content
    self.mood = thought.mood
    self.topic = thought.topic
    self.intensity = Int32(thought.intensity)
  }

  static func create(from thought: Thought, in context: NSManagedObjectContext) -> ThoughtEntity {
    let entity = ThoughtEntity(context: context)
    entity.update(from: thought)
    return entity
  }
}
