# FoldableCore

A lightweight Swift Package for monitoring foldable device state (posture, hinge angle, fold region, orientation, and separation) on iOS.

## Requirements

- iOS 15.0+ (deployment target)
- iOS 27.1+ for native `DeviceHinge` and `ReservedRegion` support
- On earlier OS versions or non-foldable devices, `FoldableCore` safely falls back to `FoldState.flatFallback`.

## Installation

Add `FoldableCore` as a Swift Package dependency in Xcode (`File → Add Package Dependencies...`) or in your `Package.swift`:

```swift
dependencies: [
    .package(url: "[https://github.com/LunatikGames/foldable-core-ios.git](https://github.com/LunatikGames/foldable-core-ios.git)", from: "0.2.0")
]
```

## Usage

Attach `.observeFoldState(with:)` to your root SwiftUI view and listen for updates through `FoldableMonitor`:

```swift
import SwiftUI
import FoldableCore

struct ContentView: View {
    
    @State private var monitor = FoldableMonitor()
    @State private var state = FoldState.unknown
    
    var body: some View {
        VStack(alignment: .leading) {
            Text("Posture: \(state.posture.rawValue)")
            Text("Separating: \(state.isSeparating ? "Yes" : "No")")
        }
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

`FoldState` reflects only **active** fold divisions (when the hinge is partially open with a non-zero `proxy.reservedRegions(kind: .division)` frame):

| Device state | `posture` | `hingeOrientation` | `foldRect` | `isSeparating` |
| --- | --- | --- | --- | --- |
| Fully open | `.flat` | `.unknown` | `.zero` | `false` |
| Closed | `.closed` | `.unknown` | `.zero` | `false` |
| Partially open (vertical fold) | `.book` | `.vertical` | Active division frame | `true` |
| Partially open (horizontal fold) | `.tableTop` | `.horizontal` | Active division frame | `true` |
| Initial / unknown | `.unknown` | `.unknown` | `.zero` | `false` |

Whenever the hinge is not partially open, `foldRect` is `.zero`, `hingeOrientation` is `.unknown`, and `isSeparating` is `false`. When the hinge angle is unavailable, `hingeAngle` defaults to `-1.0` so it is not confused with `0.0` (closed).

## License

See [LICENSE](LICENSE) for details.
