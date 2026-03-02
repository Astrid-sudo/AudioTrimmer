# AudioTrimmer

An iOS app for selecting and previewing a time range within an audio track.

| Settings | Trimmer |
|----------|---------|
| <img src="assets/settings.png" width="300"> | <img src="assets/trimmer.gif" width="300"> |

## Features

**Settings screen**

Configure the session before entering the trimmer:

- Track length (in seconds)
- Timeline window size — how much of the track is visible at once, as a percentage
- Key times — 1 to 5 markers placed at specific positions along the track

**Trimmer screen**

- Drag the waveform to scroll through the track and adjust the selection window
- When the selection window aligns with a key time marker, the selection border changes colour and triggers haptic feedback
- Play / pause / reset within the selected range

## Requirements

- iOS 17+
- Xcode 16+

## How to Run

Clone the repo and open `AudioTrimmer.xcodeproj`. No external dependencies.

## Architecture

### MVVM + `@Observable`

The app uses Swift's `@Observable` macro rather than `@ObservableObject`. The key difference is tracking granularity — `@Observable` tracks at the property level, so a View re-renders only when the specific properties it reads change, not on every change to the object.

```
ContentView (Composition Root)
├── SettingsView ← SettingsViewModel
└── AudioTrimmerView ← AudioTrimmerViewModel<Engine>
```

### Layered File Structure

```
Models/          Pure structs — data, layout math, no @Observable
ViewModels/      @Observable classes — state, business logic
Views/           SwiftUI views — layout and user interaction only
Theme/           Design tokens — colors, spacing, sizing constants
```

### Design Tokens

All visual constants are centralised in `DesignTokens.swift`:

- **Colors** — adaptive light/dark palette via `UIColor(dynamicProvider:)`
- **Sizing** — waveform bar dimensions, selection window ratio (`1/3`), tap targets
- **Spacing / CornerRadius** — layout constants used across all views
- **`.cardPanel()`** — a `ViewModifier` that applies the shared card background style

### Selection Logic

The selection window is always `1/3` of the visible container width, centred on screen. Dragging the waveform changes `waveformOffset`, which is clamped to `[0, maxOffset]`. All derived values — start/end time, formatted strings, playback percentage — are computed properties off `waveformOffset`, so there is no duplicated state to sync.

## Testing

Unit tests cover ViewModel logic:

**AudioTrimmerViewModel** (using `MockPlaybackEngine`)
- Drag interaction and boundary clamping
- Key time snapping within tolerance
- Selection window never exceeds 100%
- Waveform layout correctness across iPhone and iPad widths

**SettingsViewModel**
- Track length validation and boundary fallbacks
- Key time add / remove constraints
- Config building with deduplication and sorting
