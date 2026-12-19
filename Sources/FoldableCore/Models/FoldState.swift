//
//  FoldState.swift
//  FoldableCore
//
//  Created by David Giménez on 18/12/2026.
//

import CoreGraphics

/// Snapshot of the foldable device state at a given moment.
public struct FoldState: Sendable, Equatable {
    
    /// Current physical posture of the device.
    public let posture: FoldPosture
    
    /// Active fold region in view coordinates, or `.zero` when no division is active.
    public let foldRect: CGRect
    
    /// Current hinge angle in radians.
    public let hingeAngle: Double
    
    /// Orientation of the active fold line, or `.unknown` when no division is active.
    public let hingeOrientation: HingeOrientation
    
    /// Whether the folding feature creates a logical separation on screen.
    public let isSeparating: Bool
    
    public init(posture: FoldPosture = .unknown, foldRect: CGRect = .zero, hingeAngle: Double = -1.0, hingeOrientation: HingeOrientation = .unknown, isSeparating: Bool = false) {
        self.posture = posture
        self.foldRect = foldRect
        self.hingeAngle = hingeAngle
        self.hingeOrientation = hingeOrientation
        self.isSeparating = isSeparating
    }
    
    /// Default state for non-foldable devices or unsupported OS versions.
    public static let flatFallback: FoldState = FoldState(
        posture: .flat,
        foldRect: .zero,
        hingeAngle: .pi,
        hingeOrientation: .unknown,
        isSeparating: false
    )
    
    /// Initial state before the first real posture or sensor reading is received.
    public static let unknown: FoldState = FoldState(
        posture: .unknown,
        foldRect: .zero,
        hingeAngle: -1.0,
        hingeOrientation: .unknown,
        isSeparating: false
    )
}
