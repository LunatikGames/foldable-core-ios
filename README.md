# FoldableCore

A lightweight Swift Package for monitoring foldable device state (posture, hinge angle, fold region, and orientation) on iOS.

## Requirements

- iOS 15.0+ (deployment target)
- iOS 27.1+ for native `DeviceHinge` and `ReservedRegion` support
- On earlier OS versions or non-foldable devices, `FoldableCore` safely falls back to `FoldState.flatFallback`.

## Installation

Add `FoldableCore` as a Swift Package dependency in Xcode (`File → Add Package Dependencies...`) or in your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/LunatikGames/foldable-core-ios.git", from: "0.1.0")
]
```

## Usage

Attach `.observeFoldState(with:)` to your root SwiftUI view and listen for updates through `FoldableMonitor`:

```swift
import SwiftUI
import FoldableCore

struct ContentView: View {
    
    @State private var monitor = FoldableMonitor()
    @State private var state = FoldState.flatFallback
    
    var body: some View {
        Text("Posture: \(state.posture.rawValue)")
            .observeFoldState(with: monitor)
            .onAppear {
                monitor.startMonitoring { newState in
                    DispatchQueue.main.async {
                        state = newState
                    }
                }
            }
            .onDisappear {
                monitor.stopMonitoring()
            }
    }
}
```

## State Behavior

`FoldState` reflects only **active** fold divisions reported by the system (`proxy.reservedRegions(kind: .division)`):

| Device state | `posture` | `hingeOrientation` | `foldRect` |
| --- | --- | --- | --- |
| Fully open | `.flat` | `.unknown` | `.zero` |
| Closed | `.closed` | `.unknown` | `.zero` |
| Partially open (vertical fold) | `.book` | `.vertical` | Active division frame |
| Partially open (horizontal fold) | `.tableTop` | `.horizontal` | Active division frame |

Because inactive divisions are not queried, `foldRect` is `.zero` and `hingeOrientation` is `.unknown` whenever the device is flat or closed.

## License

See [LICENSE](LICENSE) for details.
