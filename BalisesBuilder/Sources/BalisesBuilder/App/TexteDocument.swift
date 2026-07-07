import SwiftUI
import UniformTypeIdentifiers

/// Un document texte minimal, utilisé pour exporter les balises via la feuille
/// de partage/enregistrement du système (sans type de fichier personnalisé).
struct TexteDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.plainText] }

    var texte: String

    init(_ texte: String) {
        self.texte = texte
    }

    init(configuration: ReadConfiguration) throws {
        if let donnees = configuration.file.regularFileContents,
           let contenu = String(data: donnees, encoding: .utf8) {
            texte = contenu
        } else {
            texte = ""
        }
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(texte.utf8))
    }
}
