import SwiftUI

struct OnboardingView: View {
    var body: some View {
        Section("Enable the keyboard") {
            Text("In Settings, open General → Keyboard → Keyboards → Add New Keyboard and select MYB Keyboard.")
            Text("Tap the test area, then touch and hold the globe or keyboard switch key to choose MYB Keyboard.")
            Text("Tap the shuffle button to move the keys. Choose an automatic interval in the top row, or tap Off.")
        }
    }
}
