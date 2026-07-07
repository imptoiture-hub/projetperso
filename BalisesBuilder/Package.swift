// swift-tools-version: 5.9
import PackageDescription

// L'app cible d'abord iOS / iPad. Ce manifeste sert aussi à ouvrir/organiser
// le code dans Xcode et à le lancer rapidement sur un Mac (`swift run`) — le
// même code SwiftUI fonctionne sur les deux plateformes.
let package = Package(
    name: "BalisesBuilder",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
    ],
    targets: [
        .executableTarget(
            name: "BalisesBuilder",
            path: "Sources/BalisesBuilder"
        )
    ]
)
