
import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var vm: HeartRateViewModel

    @State private var low: Double = 50
    @State private var high: Double = 120
    @State private var bg: Bool = false

    var body: some View {
        ZStack {
            LinearGradient(colors: [.bgStart, .bgEnd], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            Form {
                Section(header: Text("Thresholds")) {
                    HStack {
                        Text("Low")
                        Spacer()
                        Text("\(Int(low)) bpm")
                    }
                    Slider(value: $low, in: 30...100, step: 1)

                    HStack {
                        Text("High")
                        Spacer()
                        Text("\(Int(high)) bpm")
                    }
                    Slider(value: $high, in: 90...200, step: 1)

                    Button {
                        vm.lowThreshold = low
                        vm.highThreshold = high
                    } label: {
                        Label("Save Thresholds", systemImage: "externaldrive.badge.checkmark")
                    }
                }

                Section(header: Text("Background Monitoring")) {
                    Toggle(isOn: $bg) {
                        Text("Notify when out of range")
                    }
                    .onChange(of: bg) { on in
                        vm.toggleBackground(on)
                    }

                    Text("Enables HealthKit background delivery and local notifications so you are alerted when your heart rate stays too low or too high.")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }

                Section {
                    Button {
                        vm.requestAuthorization()
                    } label: {
                        Label("Re-Request Health Permission", systemImage: "heart.text.square")
                    }
                }
            }
            .scrollContentBackground(.hidden)
        }
        .onAppear {
            low = vm.lowThreshold
            high = vm.highThreshold
            bg = vm.backgroundOn
        }
    }
}
