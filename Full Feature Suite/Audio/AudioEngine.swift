import Foundation
import AVFoundation
import CoreMIDI

/// AudioEngine
/// Full-featured audio engine with AVAudioEngine and MIDI integration
final class AudioEngine {

    // MARK: - Audio
    let engine = AVAudioEngine()
    let sampler = AVAudioUnitSampler()
    private let mixer: AVAudioMixerNode

    // MARK: - MIDI
    private var midiClient = MIDIClientRef()
    private var inputPort = MIDIPortRef()

    // MARK: - Init
    init() {
        self.mixer = engine.mainMixerNode
        setupAudio()
        setupMIDI()
    }

    // MARK: - Audio Setup
    private func setupAudio() {
        engine.attach(sampler)
        engine.connect(sampler, to: mixer, format: nil)

        do {
            try engine.start()
            print("Audio engine started")
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }

    // MARK: - MIDI Setup
    private func setupMIDI() {
        let status = MIDIClientCreate("FullFeatureAudioMIDISwiftClient" as CFString, nil, nil, &midiClient)
        guard status == noErr else {
            print("Failed to create MIDI client")
            return
        }

        let inputStatus = MIDIInputPortCreate(
            midiClient,
            "InputPort" as CFString,
            midiReadCallback,
            Unmanaged.passUnretained(self).toOpaque(),
            &inputPort
        )

        guard inputStatus == noErr else {
            print("Failed to create MIDI input port")
            return
        }

        let sourceCount = MIDIGetNumberOfSources()
        for i in 0..<sourceCount {
            let source = MIDIGetSource(i)
            MIDIPortConnectSource(inputPort, source, nil)
        }

        print("MIDI input connected")
    }

    // MARK: - MIDI Handling
    private let midiReadCallback: MIDIReadProc = { packetList, refCon, _ in
        let engine = Unmanaged<AudioEngine>.fromOpaque(refCon!).takeUnretainedValue()
        let packets = packetList.pointee

        var packet = packets.packet
        for _ in 0..<packets.numPackets {
            let status = packet.data.0 & 0xF0
            let note = packet.data.1
            let velocity = packet.data.2

            switch status {
            case 0x90 where velocity > 0:
                engine.noteOn(note: note, velocity: velocity)
            case 0x80, 0x90:
                engine.noteOff(note: note)
            default:
                break
            }

            packet = MIDIPacketNext(&packet).pointee
        }
    }

    // MARK: - Sampler Control
    func noteOn(note: UInt8, velocity: UInt8) {
        sampler.startNote(note, withVelocity: velocity, onChannel: 0)
    }

    func noteOff(note: UInt8) {
        sampler.stopNote(note, onChannel: 0)
    }

    // MARK: - Sound Loading
    func loadSoundFont(url: URL) {
        do {
            try sampler.loadSoundBankInstrument(
                at: url,
                program: 0,
                bankMSB: UInt8(kAUSampler_DefaultMelodicBankMSB),
                bankLSB: 0
            )
            print("SoundFont loaded")
        } catch {
            print("Failed to load SoundFont: \(error)")
        }
    }
}
