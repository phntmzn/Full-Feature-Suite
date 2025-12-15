

import SwiftUI

struct DeviceListView: View {

    // Example device names for demonstration
    @State private var devices: [String] = ["MIDI Keyboard", "Synth A", "Synth B"]

    var body: some View {
        VStack(alignment: .leading) {
            Text("Connected MIDI Devices")
                .font(.title2)
                .bold()
                .padding(.bottom, 10)

            List(devices, id: \.self) { device in
                HStack {
                    Image(systemName: "music.note.list")
                        .foregroundColor(.blue)
                    Text(device)
                    Spacer()
                    Button(action: {
                        // Remove device example action
                        if let index = devices.firstIndex(of: device) {
                            devices.remove(at: index)
                        }
                    }) {
                        Image(systemName: "minus.circle.fill")
                            .foregroundColor(.red)
                    }
                }
                .padding(.vertical, 5)
            }
        }
        .padding()
    }
}

struct DeviceListView_Previews: PreviewProvider {
    static var previews: some View {
        DeviceListView()
    }
}