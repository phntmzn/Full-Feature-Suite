import Foundation
import CoreMIDI

/// InputHandler
/// Handles incoming MIDI messages and forwards them to a callback
final class InputHandler {

    // MARK: - Callback
    var onMessage: ((MIDIMessage) -> Void)?

    // MARK: - CoreMIDI
    private var midiClient = MIDIClientRef()
    private var inputPort = MIDIPortRef()

    // MARK: - Init
    init(clientName: String = "FullFeatureInputHandler") {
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
            print("InputHandler: Failed to create MIDI client")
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
            print("InputHandler: Failed to create MIDI input port")
        }
    }

    private func connectAllSources() {
        let sourceCount = MIDIGetNumberOfSources()
        for index in 0..<sourceCount {
            let source = MIDIGetSource(index)
            MIDIPortConnectSource(inputPort, source, nil)
        }
        print("InputHandler: Connected \(sourceCount) MIDI sources")
    }

    // MARK: - MIDI Callback
    private let midiReadCallback: MIDIReadProc = { packetList, refCon, _ in
        guard let refCon else { return }
        let handler = Unmanaged<InputHandler>.fromOpaque(refCon).takeUnretainedValue()

        let packets = packetList.pointee
        var packet = packets.packet

        for _ in 0..<packets.numPackets {
            let status = packet.data.0
            let data1 = packet.data.1
            let data2 = packet.length > 2 ? packet.data.2 : nil

            if let message = MIDIMessage(status: status, data1: data1, data2: data2) {
                handler.onMessage?(message)
            }

            packet = MIDIPacketNext(&packet).pointee
        }
    }
}
