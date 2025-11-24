//
//  ThoughtRepository.swift
//  native
//
//  Created by Vasile Draguta on 11/24/25.
//

import Combine
import CoreData
import Foundation
import SwiftUI

class ThoughtRepository: ObservableObject {
  @Published var thoughts: [Thought] = []

  private let coreDataStack: CoreDataStack
  private var cancellables = Set<AnyCancellable>()

  init(coreDataStack: CoreDataStack = .shared) {
    self.coreDataStack = coreDataStack
    fetchThoughts()
  }

  func fetchThoughts() {
    let context = coreDataStack.persistentContainer.viewContext
    let request: NSFetchRequest<ThoughtEntity> = ThoughtEntity.fetchRequest()
    request.sortDescriptors = [
      NSSortDescriptor(keyPath: \ThoughtEntity.timestamp, ascending: false)
    ]

    do {
      let entities = try context.fetch(request)
      thoughts = entities.map { $0.toThought() }
    } catch {
      print("Failed to fetch thoughts: \(error.localizedDescription)")
    }
  }

  func create(_ thought: Thought) {
    let context = coreDataStack.persistentContainer.viewContext
    _ = ThoughtEntity.create(from: thought, in: context)
    coreDataStack.saveContext()
    fetchThoughts()
  }

  func update(_ thought: Thought) {
    let context = coreDataStack.persistentContainer.viewContext
    let request: NSFetchRequest<ThoughtEntity> = ThoughtEntity.fetchRequest()
    request.predicate = NSPredicate(format: "id == %@", thought.id as CVarArg)

    do {
      let entities = try context.fetch(request)
      if let entity = entities.first {
        entity.update(from: thought)
        coreDataStack.saveContext()
        fetchThoughts()
      }
    } catch {
      print("Failed to update thought: \(error.localizedDescription)")
    }
  }

  func delete(_ thought: Thought) {
    let context = coreDataStack.persistentContainer.viewContext
    let request: NSFetchRequest<ThoughtEntity> = ThoughtEntity.fetchRequest()
    request.predicate = NSPredicate(format: "id == %@", thought.id as CVarArg)

    do {
      let entities = try context.fetch(request)
      if let entity = entities.first {
        context.delete(entity)
        coreDataStack.saveContext()
        fetchThoughts()
      }
    } catch {
      print("Failed to delete thought: \(error.localizedDescription)")
    }
  }
}
