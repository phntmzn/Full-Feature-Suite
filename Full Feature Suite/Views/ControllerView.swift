import SwiftUI

struct ControllerView: View {

    // MARK: - State
    @State private var ccValue: Double = 64
    @State private var noteValue: Double = 60
    @State private var isSustainEnabled: Bool = false

    var body: some View {
        VStack(spacing: 20) {

            Text("MIDI Controller Panel")
                .font(.largeTitle)
                .bold()

            // CC Slider
            VStack {
                Text("Control Change (CC7): \(Int(ccValue))")
                Slider(value: $ccValue, in: 0...127, step: 1)
                    .accentColor(.green)
            }
            .padding()

            // Note Slider
            VStack {
                Text("Note: \(Int(noteValue))")
                Slider(value: $noteValue, in: 0...127, step: 1)
                    .accentColor(.blue)
            }
            .padding()

            // Sustain Toggle
            Toggle(isOn: $isSustainEnabled) {
                Text(isSustainEnabled ? "Sustain Enabled" : "Sustain Disabled")
            }
            .padding()

            Spacer()
        }
        .padding()
    }
}

struct ControllerView_Previews: PreviewProvider {
    static var previews: some View {
        ControllerView()
    }
}
