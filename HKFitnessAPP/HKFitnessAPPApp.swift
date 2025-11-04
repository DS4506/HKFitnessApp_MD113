
import SwiftUI

@main
struct HKFitnessAPPApp: App {
    @StateObject private var vm = HeartRateViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(vm)
                .onAppear {
                    vm.requestAuthorization()
                }
        }
    }
}
