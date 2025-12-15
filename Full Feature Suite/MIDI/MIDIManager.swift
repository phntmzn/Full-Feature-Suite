import Foundation
import CoreMIDI

/// MIDIManager
/// Handles CoreMIDI input and dispatches typed MIDIMessage events
final class MIDIManager {

    // MARK: - Types
    typealias NoteOnHandler = (_ note: UInt8, _ velocity: UInt8, _ channel: UInt8) -> Void
    typealias NoteOffHandler = (_ note: UInt8, _ channel: UInt8) -> Void

    // MARK: - Properties
    private var midiClient = MIDIClientRef()
    private var inputPort = MIDIPortRef()

    var onNoteOn: NoteOnHandler?
    var onNoteOff: NoteOffHandler?

    // MARK: - Init
    init(clientName: String = "FullFeatureMIDIClient") {
        createClient(name: clientName)
        createInputPort()
        connectAllSources()
    }

    deinit {
        MIDIPortDispose(inputPort)
        MIDIClientDispose(midiClient)
    }

    // MARK: - Setup
    private func createClient(name: String) {
        let status = MIDIClientCreate(name as CFString, nil, nil, &midiClient)
        if status != noErr {
            print("MIDIManager: Failed to create MIDI client")
        }
    }

    private func createInputPort() {
        let status = MIDIInputPortCreate(
            midiClient,
            "InputPort" as CFString,
            midiReadCallback,
            Unmanaged.passUnretained(self).toOpaque(),
            &inputPort
        )

        if status != noErr {
            print("MIDIManager: Failed to create input port")
        }
    }

    private func connectAllSources() {
        let sourceCount = MIDIGetNumberOfSources()
        for index in 0..<sourceCount {
            let source = MIDIGetSource(index)
            MIDIPortConnectSource(inputPort, source, nil)
        }
        print("MIDIManager: Connected \(sourceCount) MIDI sources")
    }

    // MARK: - MIDI Callback
    private let midiReadCallback: MIDIReadProc = { packetList, refCon, _ in
        guard let refCon else { return }
        let manager = Unmanaged<MIDIManager>.fromOpaque(refCon).takeUnretainedValue()

        let packets = packetList.pointee
        var packet = packets.packet

        for _ in 0..<packets.numPackets {
            let statusByte = packet.data.0
            let type = statusByte & 0xF0
            let channel = statusByte & 0x0F
            let data1 = packet.data.1
            let data2 = packet.data.2

            switch type {
            case 0x90 where data2 > 0:
                manager.onNoteOn?(data1, data2, channel)
            case 0x80, 0x90:
                manager.onNoteOff?(data1, channel)
            default:
                break
            }

            packet = MIDIPacketNext(&packet).pointee
        }
    }
}
