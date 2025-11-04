
import Foundation
import HealthKit

struct HeartRateSample: Identifiable, Hashable {
    let id = UUID()
    let bpm: Double
    let date: Date

    init(bpm: Double, date: Date) {
        self.bpm = bpm
        self.date = date
    }

    init?(hkSample: HKQuantitySample) {
        guard hkSample.quantityType == HKQuantityType.quantityType(forIdentifier: .heartRate) else { return nil }
        let bpmUnit = HKUnit.count().unitDivided(by: .minute())
        self.bpm = hkSample.quantity.doubleValue(for: bpmUnit)
        self.date = hkSample.startDate
    }
}
