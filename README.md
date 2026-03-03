# AudioTrimmer

An iOS app for selecting and previewing a time range within an audio track.

| Settings | Trimmer |
|----------|---------|
| <img src="assets/settings.png" width="300"> | <img src="assets/trimmer.gif" width="300"> |

---

> **Note — this branch (`chore/tryTCA`) is not the submission version.**
>
> I asked an AI to rewrite the app using TCA-inspired patterns so I could learn
> how State / Action / Reducer / Effect work in practice. The code here is for
> study purposes only. The original MVVM implementation lives on `main`.

---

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

This branch replaces MVVM with a hand-rolled TCA-inspired architecture (no external packages). The four core concepts are:

| Concept | Role |
|---|---|
| **State** | A plain struct — a snapshot of everything the screen needs at a given moment |
| **Action** | An enum — the complete list of events that can occur on a screen |
| **Reducer** | A pure function `(inout State, Action) -> Effect` — updates State synchronously |
| **Effect** | A description of async work to run after the Reducer finishes |

Data flows in one direction only:

```
View → store.send(Action) → Reducer updates State → Store executes Effect
                                                           ↓
                                         Effect sends another Action back → loop
```

### File Structure

```
AudioTrimmer/
├── Store/                       TCA infrastructure — unrelated to business logic
│   ├── Effect.swift               Describes side effects (.none / .run / .cancel)
│   └── Store.swift                Orchestrator: holds State, calls Reducer, runs Effects
│
├── Features/                    One file per screen — State + Action + Reducer
│   ├── SettingsFeature.swift       Settings screen (all synchronous, no Effects)
│   └── AudioTrimmerFeature.swift   Trimmer screen (includes async tick loop Effect)
│
├── Views/                       UI only — reads store.state, calls store.send()
│   ├── SettingsView.swift
│   ├── AudioTrimmerView.swift
│   ├── WaveformView.swift          ┐
│   ├── MusicTimelineView.swift     │  Unchanged from main branch
│   ├── KeyTimeSelectionView.swift  ┘
│   └── ActionButton.swift
│
├── ViewModels/                  Engine layer — no state, no Observable
│   ├── PlaybackEngineProtocol.swift   Protocol: play / pause / reset / syncToSelection
│   └── MockPlaybackEngine.swift       No-op implementation for development
│
├── Models/                      Pure data structs — unchanged from main branch
│   ├── AudioTrimmerConfig.swift
│   ├── KeyTimePoint.swift
│   ├── WaveformLayout.swift
│   └── WaveformState.swift
│
├── Theme/
│   └── DesignTokens.swift         Colors, spacing, and sizing constants
│
└── ContentView.swift            Composition root — creates the engine and wires up navigation
```

### Suggested Reading Order

**1. `Store/Effect.swift`** — Start here. It's the shortest file (~50 lines) and defines the three possible outcomes a Reducer can return: `.none`, `.run`, and `.cancel`.

**2. `Store/Store.swift`** — Read `send()` and `handle()` together. This is the complete data flow: View sends an Action → Reducer updates State → Store executes the Effect.

**3. `Features/SettingsFeature.swift`** — A simpler Feature with no async work. Almost every Reducer case returns `.none`. Good for understanding the State / Action / Reducer structure before async comes in.

**4. `Features/AudioTrimmerFeature.swift`** — The full picture. Read the State struct first (notice that `currentTime` and `isPlaying` now live here, not in the engine), then focus on `togglePlayPause` and `playbackTick` — these two cases show the complete TCA closed loop most clearly. Finish with `makeTickEffect()`.

**5. `Views/SettingsView.swift`** — Notice the `Binding(get:set:)` pattern that replaces the old `$viewModel.property` two-way binding.

**6. `Views/AudioTrimmerView.swift`** — Every method call from the old ViewModel (`viewModel.togglePlayPause()`) is now `store.send(.togglePlayPause)`.

**7. `ContentView.swift`** — See how the Store is assembled and the engine is injected.

### Things to Notice While Reading

**Every Reducer case ends with a `return`.**
It's always `return .none`, `return .run(...)`, or `return .cancel(...)`. This makes it easy to scan what async work each action triggers.

**`.playbackTick` is not triggered by the user.**
It's the only Action in `AudioTrimmerFeature` sent by the system — fired every 50ms by the tick Effect loop. The View never calls `store.send(.playbackTick)` directly.

**`.cancel(id:)` is always safe.**
Several Reducer cases return `.cancel(id: "playback")` even when the tick loop might not be running (e.g. during a drag when already paused). This is intentional — calling `.cancel` on a non-existent Task is a no-op.

**Sending `.run(id:)` with the same id replaces the old Task.**
The Store cancels any existing Task under that id before starting the new one. This is why `selectKeyTime` and `dragEnded` can return `makeTickEffect()` without first explicitly cancelling the previous tick.

**`store.send()` is the only way to change State.**
There is no setter, no direct mutation. This single entry point is what makes the data flow unidirectional.

## Testing

Tests directly exercise the Reducer as a pure function — no `async`, no running Effects.

```swift
var state = AudioTrimmerFeature.State(...)
let reducer = AudioTrimmerFeature.reducer(engine: MockPlaybackEngine())

_ = reducer(&state, .dragChanged(-100))

#expect(state.selectionStartPercentage > 0)
```

**`AudioTrimmerReducerTests`** — drag interaction, boundary clamping, key time snapping, waveform layout correctness

**`SettingsReducerTests`** — track length validation, key time add/remove constraints, config building with deduplication
