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
import OSLog

class ThoughtRepository: ObservableObject {
  @Published var thoughts: [Thought] = []
  @Published var syncError: String?
  @Published var isSyncing: Bool = false

  private let coreDataStack: CoreDataStack
  private let syncManager: SyncManager
  private let webSocketService: WebSocketService
  private var cancellables = Set<AnyCancellable>()
  private let logger = Logger(subsystem: "com.thoughts.app", category: "ThoughtRepository")
  
  private var pendingOperationIds: Set<UUID> = []
  
  private var hasConnectedBefore: Bool = false

  init(coreDataStack: CoreDataStack = .shared, syncManager: SyncManager = .shared, webSocketService: WebSocketService = .shared) {
    self.coreDataStack = coreDataStack
    self.syncManager = syncManager
    self.webSocketService = webSocketService
    
    syncManager.$isSyncing
      .assign(to: &$isSyncing)
    
    syncManager.$lastSyncError
      .assign(to: &$syncError)
    
    syncManager.onSyncComplete = { [weak self] in
      self?.fetchThoughts()
    }
    
    setupWebSocketSubscriptions()
    
    webSocketService.connect()
    
    Task {
      await syncManager.performInitialSync(verbose: true)
      await MainActor.run {
        fetchThoughts()
      }
    }
    
    fetchThoughts()
  }
  
  private func setupWebSocketSubscriptions() {
    webSocketService.eventPublisher
      .receive(on: DispatchQueue.main)
      .sink { [weak self] event in
        guard let self = self else { return }
        self.handleWebSocketEvent(event)
      }
      .store(in: &cancellables)
  }
  
  private func handleWebSocketEvent(_ event: WebSocketEvent) {
    switch event {
    case .thoughtCreated(let serverThought):
      handleRemoteCreate(serverThought)
    case .thoughtUpdated(let serverThought):
      handleRemoteUpdate(serverThought)
    case .thoughtDeleted(let serverId):
      handleRemoteDelete(serverId)
    case .connected:
      logger.debug("WebSocket connected")
      if hasConnectedBefore {
        logger.debug("WebSocket reconnected, syncing and fetching...")
        Task {
          await syncManager.syncPendingAndFetch()
          await MainActor.run {
            fetchThoughts()
          }
        }
      } else {
        hasConnectedBefore = true
        logger.debug("WebSocket first connection, syncing pending operations...")
        Task {
          await syncManager.syncPendingOnly()
          await MainActor.run {
            fetchThoughts()
          }
        }
      }
    case .disconnected:
      logger.debug("WebSocket disconnected")
    case .error(let error):
      logger.error("WebSocket error: \(error.localizedDescription)")
    }
  }
  
  private func handleRemoteCreate(_ serverThought: ServerThought) {
    let formatter = ISO8601DateFormatter()
    guard let serverId = UUID(uuidString: serverThought.id.lowercased()) else {
      logger.error("Invalid server ID in WebSocket event: \(serverThought.id)")
      return
    }
    
    let context = coreDataStack.persistentContainer.viewContext
    let request: NSFetchRequest<ThoughtEntity> = ThoughtEntity.fetchRequest()
    request.predicate = NSPredicate(format: "serverId == %@ OR id == %@", serverId as CVarArg, serverId as CVarArg)
    
    if let existing = try? context.fetch(request).first {
      logger.debug("Thought already exists locally, skipping create: \(serverThought.id)")
      return
    }
    
    let thought = Thought(
      id: UUID(),
      serverId: serverId,
      timestamp: formatter.date(from: serverThought.timestamp) ?? Date(),
      title: serverThought.title,
      content: serverThought.content,
      mood: serverThought.mood,
      topic: serverThought.topic,
      intensity: serverThought.intensity,
      updatedAt: formatter.date(from: serverThought.updatedAt) ?? Date(),
      syncStatus: .synced
    )
    
    _ = ThoughtEntity.create(from: thought, in: context)
    coreDataStack.saveContext()
    fetchThoughts()
    logger.debug("Created thought from WebSocket: \(serverThought.id)")
  }
  
  private func handleRemoteUpdate(_ serverThought: ServerThought) {
    let formatter = ISO8601DateFormatter()
    guard let serverId = UUID(uuidString: serverThought.id.lowercased()) else {
      logger.error("Invalid server ID in WebSocket event: \(serverThought.id)")
      return
    }
    
    let context = coreDataStack.persistentContainer.viewContext
    let request: NSFetchRequest<ThoughtEntity> = ThoughtEntity.fetchRequest()
    request.predicate = NSPredicate(format: "serverId == %@", serverId as CVarArg)
    
    if let entity = try? context.fetch(request).first {
      if pendingOperationIds.contains(entity.id ?? UUID()) {
        logger.debug("Ignoring WebSocket update for own pending operation: \(serverThought.id)")
        pendingOperationIds.remove(entity.id ?? UUID())
        // Sync status already updated by syncUpdate, just refresh UI
        fetchThoughts()
        return
      }
      
      let updatedThought = Thought(
        id: entity.id ?? UUID(),
        serverId: serverId,
        timestamp: formatter.date(from: serverThought.timestamp) ?? Date(),
        title: serverThought.title,
        content: serverThought.content,
        mood: serverThought.mood,
        topic: serverThought.topic,
        intensity: serverThought.intensity,
        updatedAt: formatter.date(from: serverThought.updatedAt) ?? Date(),
        syncStatus: .synced
      )
      
      entity.update(from: updatedThought)
      coreDataStack.saveContext()
      fetchThoughts()
      logger.debug("Updated thought from WebSocket: \(serverThought.id)")
    } else {
      handleRemoteCreate(serverThought)
    }
  }
  
  private func handleRemoteDelete(_ serverId: String) {
    guard let uuid = UUID(uuidString: serverId.lowercased()) else {
      logger.error("Invalid server ID in WebSocket delete event: \(serverId)")
      return
    }
    
    let context = coreDataStack.persistentContainer.viewContext
    let request: NSFetchRequest<ThoughtEntity> = ThoughtEntity.fetchRequest()
    request.predicate = NSPredicate(format: "serverId == %@", uuid as CVarArg)
    
    if let entity = try? context.fetch(request).first {
      if pendingOperationIds.contains(entity.id ?? UUID()) {
        logger.debug("Ignoring WebSocket delete for own pending operation: \(serverId)")
        pendingOperationIds.remove(entity.id ?? UUID())
        return
      }
      
      context.delete(entity)
      coreDataStack.saveContext()
      fetchThoughts()
      logger.debug("Deleted thought from WebSocket: \(serverId)")
    }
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
        logger.debug("Fetched \(self.thoughts.count) thoughts from local storage")
    } catch {
      logger.error("Failed to fetch thoughts: \(error.localizedDescription)")
    }
  }

  func create(_ thought: Thought) {
    logger.debug("Creating thought locally: \(thought.title)")
    
    pendingOperationIds.insert(thought.id)
    
    let context = coreDataStack.persistentContainer.viewContext
    var thoughtToCreate = thought
    thoughtToCreate.syncStatus = .pending
    _ = ThoughtEntity.create(from: thoughtToCreate, in: context)
    coreDataStack.saveContext()
    fetchThoughts()
    
    Task {
      do {
        try await syncManager.syncCreate(thought)
        await MainActor.run {
          updateSyncStatus(for: thought.id, status: .synced)
          pendingOperationIds.remove(thought.id)
        }
      } catch {
        logger.error("Failed to sync create: \(error.localizedDescription)")
        await MainActor.run {
          syncError = "Failed to sync thought: \(error.localizedDescription)"
        }
      }
    }
  }

  func update(_ thought: Thought) {
    logger.debug("Updating thought locally: \(thought.id)")
    
    pendingOperationIds.insert(thought.id)
    
    let context = coreDataStack.persistentContainer.viewContext
    let request: NSFetchRequest<ThoughtEntity> = ThoughtEntity.fetchRequest()
    request.predicate = NSPredicate(format: "id == %@", thought.id as CVarArg)

    do {
      let entities = try context.fetch(request)
      if let entity = entities.first {
        var updatedThought = thought
        updatedThought.updatedAt = Date()
        updatedThought.syncStatus = .pending
        entity.update(from: updatedThought)
        coreDataStack.saveContext()
        fetchThoughts()
        
        Task {
          do {
            try await syncManager.syncUpdate(updatedThought)
            await MainActor.run {
              updateSyncStatus(for: thought.id, status: .synced)
              pendingOperationIds.remove(thought.id)
            }
          } catch {
            logger.error("Failed to sync update: \(error.localizedDescription)")
            await MainActor.run {
              syncError = "Failed to sync update: \(error.localizedDescription)"
            }
          }
        }
      }
    } catch {
      logger.error("Failed to update thought: \(error.localizedDescription)")
      pendingOperationIds.remove(thought.id)
    }
  }

  func delete(_ thought: Thought) {
    logger.debug("Deleting thought locally: \(thought.id)")
    
    pendingOperationIds.insert(thought.id)
    
    let context = coreDataStack.persistentContainer.viewContext
    let request: NSFetchRequest<ThoughtEntity> = ThoughtEntity.fetchRequest()
    request.predicate = NSPredicate(format: "id == %@", thought.id as CVarArg)

    do {
      let entities = try context.fetch(request)
      if let entity = entities.first {
        context.delete(entity)
        coreDataStack.saveContext()
        fetchThoughts()
        
        Task {
          do {
            try await syncManager.syncDelete(thought)
            logger.debug("Successfully synced delete for thought: \(thought.id)")
            await MainActor.run {
              pendingOperationIds.remove(thought.id)
            }
          } catch {
            logger.error("Failed to sync delete: \(error.localizedDescription)")
            await MainActor.run {
              syncError = "Failed to sync delete: \(error.localizedDescription)"
            }
          }
        }
      }
    } catch {
      logger.error("Failed to delete thought: \(error.localizedDescription)")
      pendingOperationIds.remove(thought.id)
    }
  }
  
  private func updateSyncStatus(for id: UUID, status: SyncStatus) {
    let context = coreDataStack.persistentContainer.viewContext
    let request: NSFetchRequest<ThoughtEntity> = ThoughtEntity.fetchRequest()
    request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
    
    do {
      if let entity = try context.fetch(request).first {
        entity.syncStatus = status.rawValue
        coreDataStack.saveContext()
        fetchThoughts()
      }
    } catch {
      logger.error("Failed to update sync status: \(error.localizedDescription)")
    }
  }
  
  func refreshFromServer() {
    Task {
      await syncManager.performInitialSync(verbose: true)
      await MainActor.run {
        fetchThoughts()
      }
    }
  }
}
