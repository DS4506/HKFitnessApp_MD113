
import SwiftUI
import HealthKit
import Combine

struct AddHeartRateView: View {
    @ObservedObject var manager: HKManager
    @State private var heartRate: Double = 70.0

    var body: some View {
        VStack(spacing: 8) {
            Text("Heart Rate: \(Int(heartRate)) BPM")
                .focusable()
                .digitalCrownRotation(
                    $heartRate,
                    from: 30,
                    through: 200,
                    by: 1,
                    sensitivity: .medium,
                    isContinuous: false,
                    isHapticFeedbackEnabled: true
                )

            Button("Add Heart Rate") {
                manager.addHeartRate(heartRate)
                manager.fetchHeartRate()
            }
        }
        .padding()
        .navigationTitle("Heart Rate")
    }
}
