import SwiftUI
import AppKit

struct ContentView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "calendar")
                .font(.system(size: 64))
                .foregroundStyle(.tint)
            Text("macCalendarWidget")
                .font(.largeTitle.bold())
            Text("Open Notification Center → Edit Widgets\nand add \"Three Month Calendar\".\n\nTapping the widget opens Calendar.")
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
        .frame(minWidth: 420, minHeight: 260)
    }
}

#Preview {
    ContentView()
}
