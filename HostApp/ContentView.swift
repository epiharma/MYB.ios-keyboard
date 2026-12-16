import SwiftUI

struct ContentView: View {
    @Environment(\.scenePhase) private var scenePhase
    @State private var testText = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Text("Mind Your Business shuffles the positions of letters, numbers, and punctuation so the same tap location can produce different characters.")
                }

                OnboardingView()

                Section("Try the keyboard") {
                    TextEditor(text: $testText)
                        .frame(minHeight: 110)
                        .accessibilityLabel("Keyboard test area")
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .privacySensitive()
                    Button("Clear test text") { testText = "" }
                        .disabled(testText.isEmpty)
                }

                Section("Privacy") {
                    Text("MYB works without Full Access. It processes taps on your device and sends characters to the active text field. This test area clears when the app goes to the background.")
                }

                Section("Security limits") {
                    Text("Shuffling disrupts guesses based on fixed key positions. Someone who can see the labels may still recover what you type. Timing and language patterns can remain visible, and the automatic shuffle schedule is predictable.")
                    Text("iOS can use the system keyboard for secure or restricted fields. Apps can also block third-party keyboards.")
                }
            }
            .navigationTitle("MYB Keyboard")
            .onChange(of: scenePhase) { phase in
                if phase == .background { testText = "" }
            }
        }
    }
}
