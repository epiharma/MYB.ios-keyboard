struct LayoutEngine {
    func makeLayout(for page: KeyboardPage) -> [Character] {
        // Swift's system generator uses the operating system's secure RNG on Apple platforms.
        var generator = SystemRandomNumberGenerator()
        return page.characters.shuffled(using: &generator)
    }
}
