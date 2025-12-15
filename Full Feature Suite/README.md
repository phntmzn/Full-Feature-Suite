

# Full Feature Suite

A comprehensive **Swift-based audio and MIDI toolkit** including:
- Real-time audio engine with AVAudioEngine and sampler support
- CoreMIDI input and output management
- MIDI message parsing and routing
- Step sequencer and MIDI controller UI components
- Automation recording and playback

---

## Features

- 🎧 Full audio engine with sampler and SoundFont support
- 🎹 CoreMIDI input handling and typed MIDIMessage parsing
- 🔄 MIDI output routing and sending
- 🛠 Step sequencer for MIDI programming
- 📊 Automation recording and playback
- 📱 SwiftUI-based UI components for controllers and device lists

---

## Project Structure

```
Full Feature Suite/
├── Audio/
│   └── AudioEngine.swift
├── MIDI/
│   ├── InputHandler.swift
│   ├── OutputHandler.swift
│   ├── MIDIManager.swift
│   └── (router and capture modules)
├── Views/
│   ├── ControllerView.swift
│   ├── DeviceListView.swift
│   └── SequencerView.swift
├── README.md
└── FullFeatureSuite.xcodeproj
```

---

## Usage

### 1. Initialize Audio Engine
```swift
let audioEngine = AudioEngine()
audioEngine.loadSoundFont(url: Bundle.main.url(forResource: "Piano", withExtension: "sf2")!)
```

### 2. Initialize MIDI Manager
```swift
let midiManager = MIDIManager()
midiManager.onNoteOn = { note, velocity, channel in
    audioEngine.noteOn(note: note, velocity: velocity)
}
midiManager.onNoteOff = { note, channel in
    audioEngine.noteOff(note: note)
}
```

### 3. Use UI Components
```swift
ControllerView()
DeviceListView()
SequencerView()
```

### 4. Automation Recording
```swift
let automationManager = AutomationManager()
automationManager.startRecording()
// Record events...
automationManager.stopRecording()
automationManager.playback { event in
    // Send events to MIDI output
}
```

---

## Roadmap

- Multi-channel routing and splitting
- Advanced automation and sequence layering
- MIDI clock sync and tempo adjustments
- Expandable UI modules and themes

---

## License

MIT License

Full-featured audio and MIDI toolkit for Swift applications.