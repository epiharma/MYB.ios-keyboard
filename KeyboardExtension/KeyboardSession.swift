@MainActor
final class KeyboardSession {
    struct Presentation: Equatable {
        let page: KeyboardPage
        let isShifted: Bool
        let keys: [Character]
    }

    let rotation: RotationEngine
    private let makeLayout: (KeyboardPage) -> [Character]
    private var page: KeyboardPage = .letters
    private var isShifted = false
    private var layout: [Character] = []

    private(set) var presentation: Presentation?
    var onPresentationChange: ((Presentation) -> Void)?

    init(
        rotation: RotationEngine,
        makeLayout: @escaping (KeyboardPage) -> [Character] = LayoutEngine().makeLayout(for:)
    ) {
        self.rotation = rotation
        self.makeLayout = makeLayout
        rotation.onLayoutChange = { [weak self] shuffle in
            self?.publishLayout(shuffle: shuffle)
        }
    }

    func start() {
        guard !rotation.isActive else { return }
        page = .letters
        isShifted = false
        rotation.start()
        rotation.requestShuffle()
    }

    func stop() {
        rotation.stop()
        presentation = nil
        layout.removeAll()
    }

    func switchPage() {
        guard let presentation else { return }
        page = presentation.page == .letters ? .symbols : .letters
        isShifted = false
        rotation.requestRefresh()
    }

    func toggleShift() {
        guard page == .letters, let presentation, presentation.page == .letters else { return }
        isShifted = !presentation.isShifted
        rotation.requestRefresh()
    }

    func characterForPress(at index: Int) -> Character? {
        guard let presentation, presentation.keys.indices.contains(index) else { return nil }
        let character = presentation.keys[index]
        if presentation.isShifted && isShifted && character.isLetter {
            isShifted = false
            rotation.requestRefresh()
        }
        return character
    }

    private func publishLayout(shuffle: Bool) {
        if shuffle || page != presentation?.page {
            layout = makeLayout(page)
        }
        let next = Presentation(
            page: page,
            isShifted: isShifted,
            keys: isShifted ? layout.map { Character($0.uppercased()) } : layout
        )
        guard next != presentation else { return }
        presentation = next
        onPresentationChange?(next)
    }
}
