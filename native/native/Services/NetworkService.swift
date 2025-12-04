//
//  NetworkService.swift
//  native
//
//  Created by Vasile Draguta on 11/24/25.
//

import Foundation
import OSLog

enum NetworkError: LocalizedError {
    case invalidURL
    case noData
    case decodingError(Error)
    case serverError(Int, String?)
    case networkError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid server URL"
        case .noData:
            return "No data received from server"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .serverError(let code, let message):
            return "Server error (\(code)): \(message ?? "Unknown error")"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}

struct ServerThought: Codable {
    let id: String
    let timestamp: String
    let title: String
    let content: String
    let mood: String
    let topic: String
    let intensity: Int
    let updatedAt: String
}

struct CreateThoughtRequest: Codable {
    let timestamp: String
    let title: String
    let content: String
    let mood: String
    let topic: String
    let intensity: Int
}

class NetworkService {
    static let shared = NetworkService()
    
    private let baseURL: String
    private let logger = Logger(subsystem: "com.thoughts.app", category: "NetworkService")
    

    #if targetEnvironment(simulator)
    init(baseURL: String = "http://127.0.0.1:3000") {
        self.baseURL = baseURL
    }
    #else
    init(baseURL: String = "http://192.168.1.129:3000") {
        self.baseURL = baseURL
    }
    #endif
    
    func configure(baseURL: String) {}
    
    func fetchAllThoughts() async throws -> [ServerThought] {
        guard let url = URL(string: "\(baseURL)/api/thoughts") else {
            logger.error("Invalid URL for fetching thoughts")
            throw NetworkError.invalidURL
        }
        
        logger.debug("Fetching all thoughts from server")
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.networkError(NSError(domain: "NetworkService", code: -1))
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8)
                logger.error("Server error: \(httpResponse.statusCode)")
                throw NetworkError.serverError(httpResponse.statusCode, errorMessage)
            }
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let thoughts = try decoder.decode([ServerThought].self, from: data)
            
            logger.debug("Successfully fetched \(thoughts.count) thoughts")
            return thoughts
        } catch let error as NetworkError {
            logger.error("Network error fetching thoughts: \(error.localizedDescription)")
            throw error
        } catch {
            logger.error("Error fetching thoughts: \(error.localizedDescription)")
            throw NetworkError.networkError(error)
        }
    }
    
    func fetchThought(id: String) async throws -> ServerThought {
        guard let url = URL(string: "\(baseURL)/api/thoughts/\(id)") else {
            logger.error("Invalid URL for fetching thought")
            throw NetworkError.invalidURL
        }
        
        logger.debug("Fetching thought with id: \(id)")
        
        do {
            let (data, response) = try await URLSession.shared.data(from: url)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.networkError(NSError(domain: "NetworkService", code: -1))
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8)
                logger.error("Server error: \(httpResponse.statusCode)")
                throw NetworkError.serverError(httpResponse.statusCode, errorMessage)
            }
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let thought = try decoder.decode(ServerThought.self, from: data)
            
            logger.debug("Successfully fetched thought: \(id)")
            return thought
        } catch let error as NetworkError {
            logger.error("Network error fetching thought: \(error.localizedDescription)")
            throw error
        } catch {
            logger.error("Error fetching thought: \(error.localizedDescription)")
            throw NetworkError.networkError(error)
        }
    }
    
    func createThought(_ thought: Thought) async throws -> ServerThought {
        guard let url = URL(string: "\(baseURL)/api/thoughts") else {
            logger.error("Invalid URL for creating thought")
            throw NetworkError.invalidURL
        }
        
        let formatter = ISO8601DateFormatter()
        let requestBody = CreateThoughtRequest(
            timestamp: formatter.string(from: thought.timestamp),
            title: thought.title,
            content: thought.content,
            mood: thought.mood,
            topic: thought.topic,
            intensity: thought.intensity
        )
        
        logger.debug("Creating thought on server: \(thought.title)")
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONEncoder().encode(requestBody)
        } catch {
            logger.error("Error encoding request: \(error.localizedDescription)")
            throw NetworkError.networkError(error)
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.networkError(NSError(domain: "NetworkService", code: -1))
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8)
                logger.error("Server error: \(httpResponse.statusCode)")
                throw NetworkError.serverError(httpResponse.statusCode, errorMessage)
            }
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let serverThought = try decoder.decode(ServerThought.self, from: data)
            
            logger.debug("Successfully created thought: \(serverThought.id)")
            return serverThought
        } catch let error as NetworkError {
            logger.error("Network error creating thought: \(error.localizedDescription)")
            throw error
        } catch {
            logger.error("Error creating thought: \(error.localizedDescription)")
            throw NetworkError.networkError(error)
        }
    }
    
    func updateThought(_ thought: Thought) async throws -> ServerThought {
        guard let serverId = thought.serverId,
              let url = URL(string: "\(baseURL)/api/thoughts/\(serverId.uuidString.lowercased())") else {
            logger.error("Invalid URL or missing serverId for updating thought")
            throw NetworkError.invalidURL
        }
        
        let formatter = ISO8601DateFormatter()
        var requestBody: [String: Any] = [
            "timestamp": formatter.string(from: thought.timestamp),
            "title": thought.title,
            "content": thought.content,
            "mood": thought.mood,
            "topic": thought.topic,
            "intensity": thought.intensity
        ]
        
        logger.debug("Updating thought on server: \(serverId)")
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            logger.error("Error encoding request: \(error.localizedDescription)")
            throw NetworkError.networkError(error)
        }
        
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.networkError(NSError(domain: "NetworkService", code: -1))
            }
            
            guard (200...299).contains(httpResponse.statusCode) else {
                let errorMessage = String(data: data, encoding: .utf8)
                logger.error("Server error: \(httpResponse.statusCode)")
                throw NetworkError.serverError(httpResponse.statusCode, errorMessage)
            }
            
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let serverThought = try decoder.decode(ServerThought.self, from: data)
            
            logger.debug("Successfully updated thought: \(serverThought.id)")
            return serverThought
        } catch let error as NetworkError {
            logger.error("Network error updating thought: \(error.localizedDescription)")
            throw error
        } catch {
            logger.error("Error updating thought: \(error.localizedDescription)")
            throw NetworkError.networkError(error)
        }
    }
    
    func deleteThought(serverId: String) async throws {
        guard let url = URL(string: "\(baseURL)/api/thoughts/\(serverId)") else {
            logger.error("Invalid URL for deleting thought")
            throw NetworkError.invalidURL
        }
        
        logger.debug("Deleting thought on server: \(serverId)")
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.networkError(NSError(domain: "NetworkService", code: -1))
            }
            
            guard (200...299).contains(httpResponse.statusCode) || httpResponse.statusCode == 204 else {
                logger.error("Server error: \(httpResponse.statusCode)")
                throw NetworkError.serverError(httpResponse.statusCode, nil)
            }
            
            logger.debug("Successfully deleted thought: \(serverId)")
        } catch let error as NetworkError {
            logger.error("Network error deleting thought: \(error.localizedDescription)")
            throw error
        } catch {
            logger.error("Error deleting thought: \(error.localizedDescription)")
            throw NetworkError.networkError(error)
        }
    }
}

