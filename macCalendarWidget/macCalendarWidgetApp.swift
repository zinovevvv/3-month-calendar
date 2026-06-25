import SwiftUI
import WidgetKit

@main
struct macCalendarWidgetApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onAppear {
                    // Delay so WidgetKit extension has time to register before reload
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        WidgetCenter.shared.reloadAllTimelines()
                    }
                }
                .onOpenURL { _ in
                    openCalendar()
                }
        }
    }

    private func openCalendar() {
        let url = NSWorkspace.shared.urlForApplication(withBundleIdentifier: "com.apple.iCal")
            ?? URL(fileURLWithPath: "/System/Applications/Calendar.app")
        NSWorkspace.shared.open(url)
    }
}
