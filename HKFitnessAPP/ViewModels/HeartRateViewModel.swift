
import Foundation
import Combine
import SwiftUI
import HealthKit

final class HeartRateViewModel: ObservableObject {
    // Live value
    @Published var currentBPM: Double? = nil
    @Published var lastUpdated: Date? = nil
    @Published var statusColor: Color = .zoneNormal

    // History
    @Published var history: [HeartRateSample] = []

    // Thresholds
    @AppStorage("lowThreshold") var lowThreshold: Double = 50
    @AppStorage("highThreshold") var highThreshold: Double = 120
    @AppStorage("backgroundOn") var backgroundOn: Bool = false

    // Alerts
    @Published var statusMessage: String = "Waiting for heart rate..."
    private var cancellables = Set<AnyCancellable>()

    private let hk = HealthKitManager.shared
    private var liveQueryStarted = false

    // Notifications
    private let notify = NotificationManager.shared

    // MARK: - Auth
    func requestAuthorization() {
        hk.requestAuthorization { [weak self] success, error in
            DispatchQueue.main.async {
                if success {
                    self?.startLive()
                    self?.refreshHistory()
                    if self?.backgroundOn == true {
                        self?.enableBackgroundDeliveryIfNeeded()
                    }
                } else {
                    self?.statusMessage = "Health permission not granted."
                }
            }
        }
    }

    // MARK: - Live streaming
    func startLive() {
        guard !liveQueryStarted else { return }
        liveQueryStarted = true

        hk.startLiveHeartRateUpdates { [weak self] samples in
            guard let self else { return }
            DispatchQueue.main.async {
                // Pick the most recent sample if multiple arrive
                if let last = samples.last {
                    self.currentBPM = last.bpm
                    self.lastUpdated = last.date
                    self.updateStatus(for: last.bpm)
                    self.history.append(last)
                }
            }
        }
    }

    private func updateStatus(for bpm: Double) {
        if bpm < lowThreshold {
            statusMessage = "Heart rate is low. Take a break and breathe."
            statusColor = .zoneLow
            maybeNotifyIfBackground("Low Heart Rate", body: "Current: \(Int(bpm)) bpm (below \(Int(lowThreshold))).")
        } else if bpm > highThreshold {
            statusMessage = "Heart rate is high. Slow down and hydrate."
            statusColor = .zoneHigh
            maybeNotifyIfBackground("High Heart Rate", body: "Current: \(Int(bpm)) bpm (above \(Int(highThreshold))).")
        } else {
            statusMessage = "Heart rate is in a normal range."
            statusColor = .zoneNormal
        }
    }

    // MARK: - Background delivery
    func toggleBackground(_ on: Bool) {
        backgroundOn = on
        if on {
            enableBackgroundDeliveryIfNeeded()
        } else {
            // Nothing specific to disable; HealthKit background delivery can remain enabled,
            // we simply stop issuing notifications by choice.
        }
    }

    private func enableBackgroundDeliveryIfNeeded() {
        notify.requestAuthorizationIfNeeded()
        hk.enableBackgroundDelivery { _, _ in }
        hk.setObserverForHeartRate { [weak self] in
            // When background delivery fires, refresh recent samples and evaluate thresholds.
            self?.refreshRecentAndEvaluate()
        }
    }

    private func refreshRecentAndEvaluate() {
        hk.fetchRecentHeartRateSamples(hoursBack: 1) { [weak self] samples in
            guard let self else { return }
            DispatchQueue.main.async {
                if let last = samples.last {
                    self.currentBPM = last.bpm
                    self.lastUpdated = last.date
                    self.updateStatus(for: last.bpm)
                }
            }
        }
    }

    // MARK: - History
    func refreshHistory(hoursBack: Int = 6) {
        hk.fetchRecentHeartRateSamples(hoursBack: hoursBack) { [weak self] samples in
            DispatchQueue.main.async {
                self?.history = samples
            }
        }
    }

    // MARK: - Helpers
    private func maybeNotifyIfBackground(_ title: String, body: String) {
        guard backgroundOn else { return }
        notify.sendLocalNotification(title: title, body: body)
    }
}
