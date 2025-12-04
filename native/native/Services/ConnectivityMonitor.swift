//
//  ConnectivityMonitor.swift
//  native
//
//  Created by Vasile Draguta on 11/24/25.
//

import Foundation
import Network
import Combine

class ConnectivityMonitor: ObservableObject {
    @Published var isConnected: Bool = false
    
    private let monitor = NWPathMonitor()
    private let queue = DispatchQueue(label: "ConnectivityMonitor")
    private var debounceWorkItem: DispatchWorkItem?
    
    init() {
        startMonitoring()
    }
    
    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            guard let self = self else { return }
            
            self.debounceWorkItem?.cancel()
            let workItem = DispatchWorkItem { [weak self] in
                DispatchQueue.main.async {
                    self?.isConnected = path.status == .satisfied
                }
            }
            self.debounceWorkItem = workItem
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: workItem)
        }
        monitor.start(queue: queue)
    }
    
    deinit {
        debounceWorkItem?.cancel()
        monitor.cancel()
    }
}

