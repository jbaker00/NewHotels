import SwiftUI

struct ContentView: View {
    @EnvironmentObject var viewModel: HotelViewModel

    init() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.systemBackground

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        UITabBar.appearance().tintColor = UIColor(red: 26/255, green: 82/255, blue: 118/255, alpha: 1)
    }

    var body: some View {
        TabView {
            DiscoverView()
                .tabItem {
                    Label("Discover", systemImage: "building.2.fill")
                }

            CountriesView()
                .tabItem {
                    Label("Countries", systemImage: "map.fill")
                }

            SavedView()
                .tabItem {
                    Label("Saved", systemImage: "heart.fill")
                }
        }
        .accentColor(Color.oceanBlueHex)
    }
}
