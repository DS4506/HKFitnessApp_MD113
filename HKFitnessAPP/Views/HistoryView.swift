
import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var vm: HeartRateViewModel
    @State private var hours: Int = 6

    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: [.bgStart, .bgEnd]),
                           startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()

            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Heart Rate History")
                        .font(.title2.bold())
                        .foregroundColor(.primaryText)
                    Spacer()
                    Stepper("\(hours)h", value: $hours, in: 1...48) { _ in
                        vm.refreshHistory(hoursBack: hours)
                    }
                    .labelsHidden()
                }

                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(vm.history) { sample in
                            HStack {
                                Text("\(Int(sample.bpm)) bpm")
                                    .foregroundColor(.primaryText)
                                Spacer()
                                Text(sample.date.formatted(date: .omitted, time: .shortened))
                                    .font(.footnote)
                                    .foregroundColor(.secondaryText)
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 8)
                            .background(Color.white.opacity(0.06))
                            .cornerRadius(12)
                        }
                    }
                }

                Spacer()
            }
            .padding()
        }
        .onAppear { vm.refreshHistory(hoursBack: hours) }
    }
}
