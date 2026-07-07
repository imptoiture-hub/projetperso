import SwiftUI

/// La vue principale : trois onglets.
///
/// - **Construire** : le constructeur sans code (palette + arborescence + inspecteur).
/// - **Aperçu** : l'application en train de tourner.
/// - **Balises** : l'éditeur de code — présent uniquement en mode avancé,
///   donc masqué par défaut, exactement comme demandé.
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
