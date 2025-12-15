

import Foundation
import CoreMIDI

/// OutputHandler
/// Handles sending typed MIDIMessage instances to CoreMIDI output destinations
final class OutputHandler {

    // MARK: - CoreMIDI
    private var midiClient = MIDIClientRef()
    private var outputPort = MIDIPortRef()

    // MARK: - Init
    init(clientName: String = "FullFeatureOutputHandler") {
        createClient(name: clientName)
        createOutputPort()
    }

    deinit {
        MIDIPortDispose(outputPort)
        MIDIClientDispose(midiClient)
    }

    // MARK: - Setup
    private func createClient(name: String) {
        let status = MIDIClientCreate(name as CFString, nil, nil, &midiClient)
        if status != noErr {
            print("OutputHandler: Failed to create MIDI client")
        }
    }

    private func createOutputPort() {
        let status = MIDIOutputPortCreate(midiClient, "OutputPort" as CFString, &outputPort)
        if status != noErr {
            print("OutputHandler: Failed to create MIDI output port")
        }
    }

    // MARK: - Sending Messages
    func send(message: MIDIMessage) {
        let destinationCount = MIDIGetNumberOfDestinations()
        for index in 0..<destinationCount {
            let dest = MIDIGetDestination(index)

            let raw = message.rawBytes()
            var packet = MIDIPacket()
            packet.timeStamp = 0
            packet.length = raw.data2 == nil ? 2 : 3
            packet.data.0 = raw.status
            packet.data.1 = raw.data1
            packet.data.2 = raw.data2 ?? 0

            var packetList = MIDIPacketList(numPackets: 1, packet: packet)
            MIDISend(outputPort, dest, &packetList)
        }
    }
}