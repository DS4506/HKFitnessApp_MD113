
import SwiftUI
import HealthKit
import Charts

struct HeartRateView: View {
    @ObservedObject var manager: HKManager

    var body: some View {
        VStack(spacing: 8) {
            if manager.heartRate.isEmpty {
                Text("There is no Heart Data to show right now")
                    .font(.headline)
            } else {
                Text("Heart Rate Chart")
                    .font(.headline)

                Chart(manager.heartRate, id: \.startDate) { sample in
                    LineMark(
                        x: .value("Time", sample.startDate),
                        y: .value(
                            "HR",
                            sample.quantity.doubleValue(
                                for: HKUnit.count().unitDivided(by: .minute())
                            )
                        )
                    )
                }
                .frame(height: 100)
                .animation(.easeInOut, value: manager.heartRate)
            }
        }
    }
}
