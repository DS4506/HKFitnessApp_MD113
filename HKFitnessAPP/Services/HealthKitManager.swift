
import Foundation
import HealthKit

final class HealthKitManager {
    static let shared = HealthKitManager()
    private let healthStore = HKHealthStore()
    private var anchor: HKQueryAnchor?

    var isHealthDataAvailable: Bool {
        HKHealthStore.isHealthDataAvailable()
    }

    // MARK: - Authorization
    func requestAuthorization(completion: @escaping (Bool, Error?) -> Void) {
        guard isHealthDataAvailable,
              let heartRateType = HKObjectType.quantityType(forIdentifier: .heartRate) else {
            completion(false, nil)
            return
        }

        healthStore.requestAuthorization(toShare: [], read: [heartRateType]) { success, error in
            completion(success, error)
        }
    }

    // MARK: - Live updates (foreground)
    func startLiveHeartRateUpdates(
        onUpdate: @escaping ([HeartRateSample]) -> Void
    ) {
        guard let type = HKObjectType.quantityType(forIdentifier: .heartRate) else { return }

        let pred = HKQuery.predicateForSamples(withStart: Date.distantPast, end: Date(), options: [])
        let limit = HKObjectQueryNoLimit

        let anchored = HKAnchoredObjectQuery(
            type: type,
            predicate: pred,
            anchor: anchor,
            limit: limit
        ) { [weak self] (_, samplesOrNil, _, newAnchor, _) in
            self?.anchor = newAnchor
            let samples = (samplesOrNil as? [HKQuantitySample])?
                .compactMap(HeartRateSample.init(hkSample:)) ?? []
            onUpdate(samples)
        }

        anchored.updateHandler = { [weak self] _, samplesOrNil, _, newAnchor, _ in
            self?.anchor = newAnchor
            let samples = (samplesOrNil as? [HKQuantitySample])?
                .compactMap(HeartRateSample.init(hkSample:)) ?? []
            onUpdate(samples)
        }

        healthStore.execute(anchored)
    }

    func stop(query: HKQuery) {
        healthStore.stop(query)
    }

    // MARK: - Background delivery (optional)
    func enableBackgroundDelivery(completion: @escaping (Bool, Error?) -> Void) {
        guard let type = HKObjectType.quantityType(forIdentifier: .heartRate) else {
            completion(false, nil); return
        }
        healthStore.enableBackgroundDelivery(for: type, frequency: .immediate) { success, error in
            completion(success, error)
        }
    }

    func setObserverForHeartRate(_ handler: @escaping () -> Void) {
        guard let type = HKObjectType.quantityType(forIdentifier: .heartRate) else { return }

        let observer = HKObserverQuery(sampleType: type, predicate: nil) { [weak self] _, completionHandler, _ in
            handler()
            completionHandler()
            // Optionally re-fetch with a short anchored query if needed.
            _ = self // keep self captured
        }
        healthStore.execute(observer)
    }

    // MARK: - History
    func fetchRecentHeartRateSamples(
        hoursBack: Int,
        completion: @escaping ([HeartRateSample]) -> Void
    ) {
        guard let type = HKObjectType.quantityType(forIdentifier: .heartRate) else {
            completion([]); return
        }
        let end = Date()
        let start = Calendar.current.date(byAdding: .hour, value: -hoursBack, to: end) ?? end.addingTimeInterval(-3600)

        let predicate = HKQuery.predicateForSamples(withStart: start, end: end, options: .strictStartDate)
        let sort = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)

        let query = HKSampleQuery(sampleType: type, predicate: predicate, limit: HKObjectQueryNoLimit, sortDescriptors: [sort]) { _, result, _ in
            let samples = (result as? [HKQuantitySample])?.compactMap(HeartRateSample.init(hkSample:)) ?? []
            completion(samples)
        }
        healthStore.execute(query)
    }
}
