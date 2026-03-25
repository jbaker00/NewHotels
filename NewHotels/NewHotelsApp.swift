import SwiftUI
import Firebase

@main
struct NewHotelsApp: App {
    @StateObject private var viewModel = HotelViewModel()

    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
        }
    }
}
