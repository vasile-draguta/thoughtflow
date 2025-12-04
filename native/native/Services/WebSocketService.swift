//
//  WebSocketService.swift
//  native
//
//  Created by Vasile Draguta on 11/24/25.
//

import Foundation
import Combine
import OSLog
import SocketIO

enum WebSocketEvent {
    case thoughtCreated(ServerThought)
    case thoughtUpdated(ServerThought)
    case thoughtDeleted(String)
    case connected
    case disconnected
    case error(Error)
}

class WebSocketService: ObservableObject {
    static let shared = WebSocketService()
    
    @Published var isConnected: Bool = false
    
    private var socketManager: SocketManager?
    private var socket: SocketIOClient?
    
    private let logger = Logger(subsystem: "com.thoughts.app", category: "WebSocketService")
    private let eventSubject = PassthroughSubject<WebSocketEvent, Never>()
    var eventPublisher: AnyPublisher<WebSocketEvent, Never> {
        eventSubject.eraseToAnyPublisher()
    }
    
    private let baseURL: String
    
    #if targetEnvironment(simulator)
    init(baseURL: String = "http://127.0.0.1:3000") {
        self.baseURL = baseURL
    }
    #else
    init(baseURL: String = "http://192.168.1.129:3000") {
        self.baseURL = baseURL
    }
    #endif
    
    func connect() {
        logger.debug("Attempting to connect WebSocket to \(self.baseURL)")
        
        
        guard let url = URL(string: baseURL) else {
            logger.error("Invalid WebSocket URL")
            return
        }
        
        let config = SocketIOClientConfiguration(
            arrayLiteral: .log(true),
            .compress,
            .connectParams([:])
        )
        
        socketManager = SocketManager(socketURL: url, config: config)
        socket = socketManager?.defaultSocket
        
        socket?.on(clientEvent: .connect) { [weak self] data, ack in
            guard let self = self else { return }
            self.logger.debug("WebSocket connected")
            DispatchQueue.main.async {
                self.isConnected = true
                self.eventSubject.send(.connected)
            }
        }
        
        socket?.on(clientEvent: .disconnect) { [weak self] data, ack in
            guard let self = self else { return }
            self.logger.debug("WebSocket disconnected")
            DispatchQueue.main.async {
                self.isConnected = false
                self.eventSubject.send(.disconnected)
            }
        }
        
        socket?.on(clientEvent: .error) { [weak self] data, ack in
            guard let self = self else { return }
            if let error = data.first as? Error {
                self.logger.error("WebSocket error: \(error.localizedDescription)")
                self.eventSubject.send(.error(error))
            }
        }
        
        socket?.on("thought:created") { [weak self] data, ack in
            guard let self = self else { return }
            self.logger.debug("Received thought:created event")
            if let jsonData = data.first as? [String: Any],
               let json = try? JSONSerialization.data(withJSONObject: jsonData),
               let serverThought = try? JSONDecoder().decode(ServerThought.self, from: json) {
                self.eventSubject.send(.thoughtCreated(serverThought))
            }
        }
        
        socket?.on("thought:updated") { [weak self] data, ack in
            guard let self = self else { return }
            self.logger.debug("Received thought:updated event")
            if let jsonData = data.first as? [String: Any],
               let json = try? JSONSerialization.data(withJSONObject: jsonData),
               let serverThought = try? JSONDecoder().decode(ServerThought.self, from: json) {
                self.eventSubject.send(.thoughtUpdated(serverThought))
            }
        }
        
        socket?.on("thought:deleted") { [weak self] data, ack in
            guard let self = self else { return }
            self.logger.debug("Received thought:deleted event")
            if let jsonData = data.first as? [String: Any],
               let id = jsonData["id"] as? String {
                self.eventSubject.send(.thoughtDeleted(id))
            }
        }
        
        socket?.connect()
        
        
        logger.debug("WebSocket connection attempted (SocketIO package required)")
    }
    
    func disconnect() {
        logger.debug("Disconnecting WebSocket")
                
        socket?.disconnect()
        socket = nil
        socketManager = nil
        
        
        DispatchQueue.main.async {
            self.isConnected = false
            self.eventSubject.send(.disconnected)
        }
    }
    
    deinit {
        disconnect()
    }
}
