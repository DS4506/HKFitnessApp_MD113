
import SwiftUI

struct MonitorView: View {
    @EnvironmentObject var vm: HeartRateViewModel

    var body: some View {
        ZStack {
            LinearGradient(colors: [.bgStart, .bgEnd], startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("Real-Time Heart Rate")
                    .font(.system(.title, design: .rounded)).bold()
                    .foregroundColor(.primaryText)

                GaugeRing(bpm: vm.currentBPM, color: vm.statusColor)

                VStack(spacing: 8) {
                    Text(vm.statusMessage)
                        .foregroundColor(.secondaryText)
                        .multilineTextAlignment(.center)

                    if let date = vm.lastUpdated {
                        Text("Updated \(date.formatted(date: .omitted, time: .standard))")
                            .font(.footnote)
                            .foregroundColor(.secondaryText.opacity(0.8))
                    }
                }

                HStack(spacing: 16) {
                    ThresholdPill(label: "Low", value: vm.lowThreshold, color: .zoneLow)
                    ThresholdPill(label: "High", value: vm.highThreshold, color: .zoneHigh)
                }

                Button {
                    vm.refreshHistory()
                } label: {
                    Label("Refresh History", systemImage: "arrow.clockwise.circle.fill")
                        .font(.headline)
                        .padding(.horizontal, 16).padding(.vertical, 10)
                        .background(RoundedRectangle(cornerRadius: 14).fill(Color.brandAccent))
                        .foregroundColor(.white)
                        .shadow(color: .black.opacity(0.15), radius: 6, x: 0, y: 4)
                }

                Spacer(minLength: 0)
            }
            .padding()
        }
    }
}

private struct ThresholdPill: View {
    let label: String
    let value: Double
    let color: Color

    var body: some View {
        HStack(spacing: 8) {
            Circle().fill(color).frame(width: 10, height: 10)
            Text("\(label): \(Int(value)) bpm")
                .font(.subheadline).foregroundColor(.primaryText)
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(RoundedRectangle(cornerRadius: 12).fill(Color.white.opacity(0.12)))
    }
}

private struct GaugeRing: View {
    let bpm: Double?
    let color: Color
    private let minBPM: Double = 30
    private let maxBPM: Double = 190

    var progress: Double {
        let v = bpm ?? minBPM
        return max(0, min(1, (v - minBPM) / (maxBPM - minBPM)))
    }

    var display: String {
        if let bpm { return "\(Int(bpm))" }
        return "--"
    }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.white.opacity(0.12), lineWidth: 22)
                .frame(width: 220, height: 220)

            Circle()
                .trim(from: 0, to: progress)
                .stroke(color, style: StrokeStyle(lineWidth: 22, lineCap: .round))
                .frame(width: 220, height: 220)
                .rotationEffect(.degrees(-90))
                .shadow(color: color.opacity(0.4), radius: 8, x: 0, y: 6)

            VStack(spacing: 4) {
                Text(display)
                    .font(.system(size: 56, weight: .bold, design: .rounded))
                    .foregroundColor(.primaryText)
                Text("bpm")
                    .foregroundColor(.secondaryText)
                    .opacity(0.9)
            }
        }
        .padding(.vertical, 12)
    }
}
