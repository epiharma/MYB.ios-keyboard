enum RotationInterval: Int, CaseIterable {
    case off = 0
    case five = 5
    case ten = 10
    case fifteen = 15
    case thirty = 30
    case sixty = 60

    static let defaultValue: Self = .ten

    var seconds: Int? { self == .off ? nil : rawValue }
    var label: String { self == .off ? "Off" : "\(rawValue)s" }
}

enum KeyboardPage: CaseIterable {
    case letters
    case symbols

    static let rowCount = 3
    static let columnCount = 10

    var characters: [Character] {
        switch self {
        case .letters: Array("abcdefghijklmnopqrstuvwxyz.,?!")
        case .symbols: Array("0123456789.,?!:;'\"-_/\\@#&()$%+")
        }
    }
}
