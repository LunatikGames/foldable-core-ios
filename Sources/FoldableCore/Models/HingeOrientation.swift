//
//  HingeOrientation.swift
//  FoldableCore
//
//  Created by David Giménez on 18/12/2026.
//

/// Orientation of the active fold line on screen.
/// Returns `unknown` when there is no active division (such as when the device is fully open or closed).
public enum HingeOrientation: String, Sendable, Equatable {
    
    case horizontal
    case vertical
    case unknown
    
}
