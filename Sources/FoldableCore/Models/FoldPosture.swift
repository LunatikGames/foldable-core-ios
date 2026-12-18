//
//  FoldPosture.swift
//  FoldableCore
//
//  Created by David Giménez on 18/12/2026.
//

/// Physical posture of the foldable device.
public enum FoldPosture: String, Sendable, Equatable {
    
    case flat
    case book
    case tableTop = "table_top"
    case closed
    case unknown
    
}
