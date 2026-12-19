//
//  FoldStateObserverModifier.swift
//  FoldableCore
//
//  Created by David Giménez on 18/12/2026.
//

import SwiftUI

/// SwiftUI view modifier that forwards device hinge and fold region updates to a monitor.
@available(iOS 27.1, *)
private struct FoldStateObserverModifier: ViewModifier {
    
    let monitor: FoldableMonitor
    @State private var latestHinge: DeviceHinge? = nil
    @State private var latestDivisionFrame: CGRect = .zero
    
    func body(content: Content) -> some View {
        content
            .background(
                GeometryReader { proxy in
                    let divisionFrame: CGRect = proxy.reservedRegions(kind: .division).first?.frame ?? .zero
                    
                    Color.clear
                        .onAppear {
                            updateDivisionFrame(divisionFrame)
                        }
                        .onChange(of: divisionFrame) { _, newFrame in
                            updateDivisionFrame(newFrame)
                        }
                }
            )
            .onHingeChange { _, newContext in
                latestHinge = newContext.hinge
                publishState()
            }
    }
    
    private func updateDivisionFrame(_ newFrame: CGRect) {
        if(latestDivisionFrame != newFrame) {
            latestDivisionFrame = newFrame
            publishState()
        }
    }
    
    private func publishState() {
        let newState: FoldState = mapToFoldState(hinge: latestHinge, divisionFrame: latestDivisionFrame)
        monitor.updateState(newState)
    }
    
    private func mapToFoldState(hinge: DeviceHinge?, divisionFrame: CGRect) -> FoldState {
        var result: FoldState = FoldState.flatFallback
        
        if let hinge: DeviceHinge = hinge {
            let isActiveDivision: Bool = hinge.status == .partiallyOpen && divisionFrame != .zero
            let foldRect: CGRect = isActiveDivision ? divisionFrame : .zero
            let orientation: HingeOrientation = isActiveDivision ? resolveOrientation(from: divisionFrame) : .unknown
            let posture: FoldPosture = resolvePosture(status: hinge.status, orientation: orientation)
            
            result = FoldState(
                posture: posture,
                foldRect: foldRect,
                hingeAngle: hinge.angle.radians,
                hingeOrientation: orientation,
                isSeparating: isActiveDivision
            )
        }
        
        return result
    }
    
    private func resolveOrientation(from frame: CGRect) -> HingeOrientation {
        var orientation: HingeOrientation = HingeOrientation.unknown
        
        if(frame != .zero) {
            if(frame.height > frame.width) {
                orientation = .vertical
            }
            else {
                orientation = .horizontal
            }
        }
        
        return orientation
    }
    
    private func resolvePosture(status: DeviceHinge.Status, orientation: HingeOrientation) -> FoldPosture {
        var posture: FoldPosture = FoldPosture.unknown
        
        if(status == .fullyOpen) {
            posture = .flat
        }
        else if(status == .closed) {
            posture = .closed
        }
        else if(status == .partiallyOpen) {
            if(orientation == .vertical) {
                posture = .book
            }
            else if(orientation == .horizontal) {
                posture = .tableTop
            }
        }
        
        return posture
    }
}

public extension View {
    
    /// Observes foldable device posture and hinge updates and forwards them to the given monitor.
    func observeFoldState(with monitor: FoldableMonitor) -> some View {
        if #available(iOS 27.1, *) {
            return AnyView(self.modifier(FoldStateObserverModifier(monitor: monitor)))
        }
        else {
            return AnyView(self)
        }
    }
}
