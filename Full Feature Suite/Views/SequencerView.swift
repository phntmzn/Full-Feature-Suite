

import SwiftUI

struct SequencerView: View {

    // MARK: - State
    @State private var steps: [Bool] = Array(repeating: false, count: 16)
    @State private var tempo: Double = 120.0

    var body: some View {
        VStack(spacing: 20) {

            Text("Step Sequencer")
                .font(.largeTitle)
                .bold()

            // Tempo control
            VStack {
                Text("Tempo: \(Int(tempo)) BPM")
                Slider(value: $tempo, in: 40...240, step: 1)
                    .accentColor(.orange)
            }
            .padding()

            // Sequencer grid
            HStack(spacing: 8) {
                ForEach(0..<steps.count, id: \.self) { index in
                    Button(action: {
                        steps[index].toggle()
                    }) {
                        Rectangle()
                            .fill(steps[index] ? Color.green : Color.gray)
                            .frame(width: 30, height: 30)
                            .cornerRadius(4)
                    }
                }
            }
            .padding()

            // Play / Stop buttons (placeholder)
            HStack(spacing: 40) {
                Button(action: {
                    // Start sequencer logic
                }) {
                    Text("Play")
                        .font(.headline)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }

                Button(action: {
                    // Stop sequencer logic
                }) {
                    Text("Stop")
                        .font(.headline)
                        .padding()
                        .background(Color.red)
                        .foregroundColor(.white)
                        .cornerRadius(8)
                }
            }

            Spacer()
        }
        .padding()
    }
}

struct SequencerView_Previews: PreviewProvider {
    static var previews: some View {
        SequencerView()
    }
}