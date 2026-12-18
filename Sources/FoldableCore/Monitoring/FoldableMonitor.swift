//
//  FoldableMonitor.swift
//  FoldableCore
//
//  Created by David Giménez on 18/12/2026.
//

import Foundation

/// Monitors the physical posture and hinge state of foldable iOS devices.
public final class FoldableMonitor: @unchecked Sendable {
    
    private let lock: NSLock = NSLock()
    private var currentState: FoldState
    private var onStateChange: (@Sendable (FoldState) -> Void)?
    private var isMonitoring: Bool = false
    
    public init(initialState: FoldState = .flatFallback) {
        self.currentState = initialState
    }
    
    /// Returns the most recent known fold state.
    public func getCurrentState() -> FoldState {
        var state: FoldState = FoldState.flatFallback
        
        lock.lock()
        state = currentState
        lock.unlock()
        
        return state
    }
    
    /// Indicates whether the current OS version supports fold state detection.
    public func isFoldableSupported() -> Bool {
        var supported: Bool = false
        
        if #available(iOS 27.1, *) {
            supported = true
        }
        
        return supported
    }
    
    /// Starts observing fold state changes and invokes the handler when the state changes.
    public func startMonitoring(onChange: @escaping @Sendable (FoldState) -> Void) {
        lock.lock()
        
        onStateChange = onChange
        
        let shouldStart: Bool = !isMonitoring
        if(shouldStart) {
            isMonitoring = true
        }
        
        lock.unlock()
        
        if(shouldStart) {
            if #available(iOS 27.1, *) {
                notifyIfChanged(getCurrentState())
            }
            else {
                notifyIfChanged(.flatFallback)
            }
        }
    }
    
    /// Stops observing fold state changes and clears the active handler.
    public func stopMonitoring() {
        lock.lock()
        
        isMonitoring = false
        onStateChange = nil
        
        lock.unlock()
    }
    
    /// Updates the monitor with a newly detected fold state.
    public func updateState(_ newState: FoldState) {
        notifyIfChanged(newState)
    }
    
    /// Updates the internal state and notifies the listener only if the value changed.
    internal func notifyIfChanged(_ newState: FoldState) {
        var callback: (@Sendable (FoldState) -> Void)?
        
        lock.lock()
        
        if(currentState != newState) {
            currentState = newState
            callback = onStateChange
        }
        
        lock.unlock()
        
        if let callback: (@Sendable (FoldState) -> Void) = callback {
            callback(newState)
        }
    }
}
