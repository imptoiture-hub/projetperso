import SwiftUI
import UniformTypeIdentifiers

// ============================================================================
//  App.swift
//  Point d'entrée (@main), les 3 onglets, et le document texte pour l'export.
//
//  ⚠️ Dans Xcode : ce fichier contient déjà @main. Supprimez le fichier
//  « …App.swift » généré automatiquement pour éviter deux @main.
// ============================================================================

@main
struct BalisesBuilderApp: App {
    @StateObject private var projet = Projet()

    var body: some Scene {
        WindowGroup {
            VuePrincipale().environmentObject(projet)
        }
    }
}

/// Les trois onglets.
/// - Construire : le constructeur sans code.
/// - Aperçu     : l'application qui tourne.
/// - Balises    : l'éditeur de « code », visible seulement en mode avancé.
struct VuePrincipale: View {
    @EnvironmentObject var projet: Projet

    var body: some View {
        TabView {
            VueArborescence()
                .tabItem { Label("Construire", systemImage: "hammer.fill") }

            VueApercu(racine: projet.racine)
                .tabItem { Label("Aperçu", systemImage: "play.circle.fill") }

            if projet.modeAvance {
                VueEditeurCode()
                    .tabItem { Label("Balises", systemImage: "chevron.left.forwardslash.chevron.right") }
            }
        }
        .onChange(of: projet.racine) { nouvelle in
            StockageLocal.enregistrer(nouvelle)
        }
    }
}

/// Document texte minimal, pour exporter les balises via le système.
struct TexteDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.plainText] }
    var texte: String

    init(_ texte: String) { self.texte = texte }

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
