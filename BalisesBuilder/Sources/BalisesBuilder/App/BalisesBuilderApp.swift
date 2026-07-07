import SwiftUI

/// Point d'entrée de l'application « Balises ».
///
/// Un constructeur d'applications où l'on assemble des **balises** (écrans,
/// textes, boutons, variables, conditions…) au lieu d'écrire du code. Le
/// résultat s'exécute en direct dans l'onglet Aperçu.
@main
struct BalisesBuilderApp: App {
    @StateObject private var projet = Projet()

    var body: some Scene {
        WindowGroup {
            VuePrincipale()
                .environmentObject(projet)
        }
    }
}
