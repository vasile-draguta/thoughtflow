//
//  SyncManager.swift
//  native
//
//  Created by Vasile Draguta on 11/24/25.
//

import Foundation
import CoreData
import Combine
import OSLog

enum PendingOperation {
    case create(Thought)
    case update(Thought)
    case delete(UUID, String?)
}

class SyncManager: ObservableObject {
    static let shared = SyncManager()
    
    @Published var isSyncing: Bool = false
    @Published var lastSyncError: String?
    
    private let networkService = NetworkService.shared
    private let connectivityMonitor = ConnectivityMonitor()
    private let coreDataStack: CoreDataStack
    private let logger = Logger(subsystem: "com.thoughts.app", category: "SyncManager")
    private var cancellables = Set<AnyCancellable>()
    private var pendingOperations: [PendingOperation] = []
    
    private var syncDebounceWorkItem: DispatchWorkItem?
    
    var onSyncComplete: (() -> Void)?
    
    init(coreDataStack: CoreDataStack = .shared) {
        self.coreDataStack = coreDataStack
        
        connectivityMonitor.$isConnected
            .dropFirst()
            .removeDuplicates()
            .sink { [weak self] isConnected in
                guard let self = self else { return }
                if isConnected {
                    self.syncDebounceWorkItem?.cancel()
                    let workItem = DispatchWorkItem { [weak self] in
                        self?.syncPendingOperationsOnReconnect()
                    }
                    self.syncDebounceWorkItem = workItem
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0, execute: workItem)
                }
            }
            .store(in: &cancellables)
    }
    
    private func syncPendingOperationsOnReconnect() {
        guard connectivityMonitor.isConnected, !isSyncing, !pendingOperations.isEmpty else {
            return
        }
        
        logger.debug("Connectivity restored, syncing \(self.pendingOperations.count) pending operations")
        
        Task {
            await syncPendingOperationsAsync()
            await MainActor.run {
                onSyncComplete?()
            }
        }
    }
    
    func syncPendingAndFetch() async {
        guard connectivityMonitor.isConnected, !isSyncing else {
            return
        }
        
        if !pendingOperations.isEmpty {
            logger.debug("WebSocket reconnected, syncing \(self.pendingOperations.count) pending operations")
            await syncPendingOperationsAsync()
        }
        
        logger.debug("WebSocket reconnected, fetching latest from server")
        await performInitialSync(verbose: false, showErrors: false)
    }
    
    func syncPendingOnly() async {
        guard connectivityMonitor.isConnected, !isSyncing else {
            return
        }
        
        if !pendingOperations.isEmpty {
            logger.debug("First WebSocket connect, syncing \(self.pendingOperations.count) pending operations")
            await syncPendingOperationsAsync()
            await MainActor.run {
                onSyncComplete?()
            }
        }
    }
    
    func performInitialSync(verbose: Bool = false, showErrors: Bool = true) async {
        guard connectivityMonitor.isConnected else {
            if verbose {
                logger.debug("No connection, skipping initial sync")
            }
            return
        }
        
        isSyncing = true
        if showErrors {
            lastSyncError = nil
        }
        
        if verbose {
            logger.debug("Starting initial sync")
        }
        
        do {
            let serverThoughts = try await networkService.fetchAllThoughts()
            await mergeServerThoughts(serverThoughts)
            if verbose {
                logger.debug("Initial sync completed successfully")
            }
        } catch {
            let errorMessage = error.localizedDescription
            if verbose {
                logger.error("Initial sync failed: \(errorMessage)")
            }
            if showErrors {
                lastSyncError = errorMessage
            }
        }
        
        isSyncing = false
    }
    
    private func mergeServerThoughts(_ serverThoughts: [ServerThought]) async {
        let context = coreDataStack.newBackgroundContext()

        await context.perform {
            let formatter = ISO8601DateFormatter()

            let serverThoughtIds = Set(serverThoughts.map { UUID(uuidString: $0.id.lowercased()) ?? UUID() })

            for serverThought in serverThoughts {
                let request: NSFetchRequest<ThoughtEntity> = ThoughtEntity.fetchRequest()
                let serverUUID = UUID(uuidString: serverThought.id.lowercased()) ?? UUID()
                request.predicate = NSPredicate(format: "serverId == %@ OR id == %@",
                                               serverUUID as CVarArg,
                                               serverUUID as CVarArg)

                if let entity = try? context.fetch(request).first {
                    if let localUpdatedAt = entity.updatedAt,
                       let serverUpdatedAt = formatter.date(from: serverThought.updatedAt) {
                        if serverUpdatedAt > localUpdatedAt {
                            entity.update(from: self.convertServerThought(serverThought))
                            self.logger.debug("Updated local thought from server: \(serverThought.id)")
                        } else {
                            self.logger.debug("Kept local thought (newer): \(serverThought.id)")
                        }
                    } else {
                        entity.update(from: self.convertServerThought(serverThought))
                    }
                } else {
                    _ = ThoughtEntity.create(from: self.convertServerThought(serverThought), in: context)
                    self.logger.debug("Created local thought from server: \(serverThought.id)")
                }
            }

            let allLocalThoughtsRequest: NSFetchRequest<ThoughtEntity> = ThoughtEntity.fetchRequest()
            if let allLocalThoughts = try? context.fetch(allLocalThoughtsRequest) {
                for localThought in allLocalThoughts {
                    if let serverId = localThought.serverId, serverThoughtIds.contains(serverId) {
                        continue
                    } else if localThought.syncStatus == "pending" {
                        self.logger.debug("Keeping pending local thought: \(localThought.id?.uuidString ?? "unknown")")
                        continue
                    } else {
                        context.delete(localThought)
                        self.logger.debug("Deleted local thought not present on server: \(localThought.id?.uuidString ?? "unknown")")
                    }
                }
            }

            do {
                try context.save()
            } catch {
                self.logger.error("Error saving merged thoughts: \(error.localizedDescription)")
            }
        }
    }
    
    func syncCreate(_ thought: Thought) async throws {
        guard connectivityMonitor.isConnected else {
            logger.debug("Offline, queueing create operation")
            pendingOperations.append(.create(thought))
            return
        }
        
        logger.debug("Syncing create operation for thought: \(thought.title)")
        
        do {
            let serverThought = try await networkService.createThought(thought)
            
            let context = coreDataStack.persistentContainer.viewContext
            let request: NSFetchRequest<ThoughtEntity> = ThoughtEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", thought.id as CVarArg)
            
            if let entity = try? context.fetch(request).first {
                entity.serverId = UUID(uuidString: serverThought.id)
                entity.syncStatus = "synced"
                if let updatedAt = ISO8601DateFormatter().date(from: serverThought.updatedAt) {
                    entity.updatedAt = updatedAt
                }
                coreDataStack.saveContext()
                logger.debug("Updated local thought with server ID and sync status: \(serverThought.id)")
            }
        } catch {
            logger.error("Error syncing create: \(error.localizedDescription)")
            pendingOperations.append(.create(thought))
            throw error
        }
    }
    
    func syncUpdate(_ thought: Thought) async throws {
        guard let serverId = thought.serverId else {
            logger.debug("No serverId, queueing update operation")
            pendingOperations.append(.update(thought))
            return
        }
        
        guard connectivityMonitor.isConnected else {
            logger.debug("Offline, queueing update operation")
            pendingOperations.append(.update(thought))
            return
        }
        
        logger.debug("Syncing update operation for thought: \(serverId)")
        
        do {
            let serverThought = try await networkService.updateThought(thought)
            
            let context = coreDataStack.persistentContainer.viewContext
            let request: NSFetchRequest<ThoughtEntity> = ThoughtEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", thought.id as CVarArg)
            
            if let entity = try? context.fetch(request).first,
               let updatedAt = ISO8601DateFormatter().date(from: serverThought.updatedAt) {
                entity.updatedAt = updatedAt
                entity.syncStatus = "synced"
                coreDataStack.saveContext()
                logger.debug("Updated local thought timestamp and sync status: \(serverThought.id)")
            }
        } catch {
            logger.error("Error syncing update: \(error.localizedDescription)")
            pendingOperations.append(.update(thought))
            throw error
        }
    }
    
    func syncDelete(_ thought: Thought) async throws {
        guard let serverId = thought.serverId else {
            logger.debug("No serverId, queueing delete operation")
            pendingOperations.append(.delete(thought.id, nil))
            return
        }
        
        guard connectivityMonitor.isConnected else {
            logger.debug("Offline, queueing delete operation")
            pendingOperations.append(.delete(thought.id, serverId.uuidString.lowercased()))
            return
        }
        
        logger.debug("Syncing delete operation for thought: \(serverId)")
        
        do {
            try await networkService.deleteThought(serverId: serverId.uuidString.lowercased())
            logger.debug("Successfully deleted thought on server: \(serverId)")
        } catch let error as NetworkError {
            if case .serverError(let code, _) = error, code == 404 {
                logger.info("Thought already deleted on server (idempotent): \(serverId)")
                return
            }
            logger.error("Error syncing delete: \(error.localizedDescription)")
            pendingOperations.append(.delete(thought.id, serverId.uuidString.lowercased()))
            throw error
        } catch {
            logger.error("Error syncing delete: \(error.localizedDescription)")
            pendingOperations.append(.delete(thought.id, serverId.uuidString.lowercased()))
            throw error
        }
    }
    
    private func syncPendingOperationsAsync() async {
        guard connectivityMonitor.isConnected, !pendingOperations.isEmpty else {
            return
        }
        
        logger.debug("Syncing \(self.pendingOperations.count) pending operations")
        
        isSyncing = true
        
        var remainingOperations: [PendingOperation] = []
        
        for operation in pendingOperations {
            do {
                switch operation {
                case .create(let thought):
                    try await syncCreate(thought)
                case .update(let thought):
                    if let freshThought = await fetchFreshThought(id: thought.id) {
                        try await syncUpdate(freshThought)
                    } else {
                        logger.debug("Thought no longer exists locally, skipping update: \(thought.id)")
                    }
                case .delete(_, let serverIdString):
                    if let serverIdString = serverIdString {
                        do {
                            try await networkService.deleteThought(serverId: serverIdString.lowercased())
                        } catch let error as NetworkError {
                            if case .serverError(let code, _) = error, code == 404 {
                                self.logger.info("Thought already deleted (idempotent): \(serverIdString)")
                                continue
                            }
                            throw error
                        }
                    } else {
                        remainingOperations.append(operation)
                    }
                }
            } catch {
                logger.error("Failed to sync operation: \(error.localizedDescription)")
                remainingOperations.append(operation)
            }
        }
        
        pendingOperations = remainingOperations
        isSyncing = false
        
        if !remainingOperations.isEmpty {
            logger.debug("\(remainingOperations.count) operations remain pending")
        } else {
            logger.debug("All pending operations synced successfully")
        }
    }
    
    func syncPendingOperations() {
        Task {
            await syncPendingOperationsAsync()
        }
    }
    
    private func fetchFreshThought(id: UUID) async -> Thought? {
        return await MainActor.run {
            let context = coreDataStack.persistentContainer.viewContext
            let request: NSFetchRequest<ThoughtEntity> = ThoughtEntity.fetchRequest()
            request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
            
            if let entity = try? context.fetch(request).first {
                return entity.toThought()
            }
            return nil
        }
    }
    
    private func convertServerThought(_ serverThought: ServerThought) -> Thought {
        let formatter = ISO8601DateFormatter()
        let normalizedId = serverThought.id.lowercased()
        return Thought(
            id: UUID(uuidString: normalizedId) ?? UUID(),
            serverId: UUID(uuidString: normalizedId),
            timestamp: formatter.date(from: serverThought.timestamp) ?? Date(),
            title: serverThought.title,
            content: serverThought.content,
            mood: serverThought.mood,
            topic: serverThought.topic,
            intensity: serverThought.intensity,
            updatedAt: formatter.date(from: serverThought.updatedAt) ?? Date()
        )
    }
}

