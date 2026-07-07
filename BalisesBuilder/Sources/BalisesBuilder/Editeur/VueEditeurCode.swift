import SwiftUI

/// L'éditeur de balises (le « code »). Il n'apparaît QUE si le client active le
/// mode avancé — jamais par défaut. La construction normale se fait entièrement
/// à la palette/inspecteur ; cet éditeur est là pour les utilisateurs avertis.
struct VueEditeurCode: View {
    @EnvironmentObject var projet: Projet

    @State private var texte: String = ""
    @State private var message: String?
    @State private var estErreur = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 8) {
                if let message {
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(estErreur ? .red : .green)
                        .padding(.horizontal)
                }

                TextEditor(text: $texte)
                    .font(.system(.body, design: .monospaced))
                    .autocorrectionDisabled(true)
                    .padding(6)
                    .background(RoundedRectangle(cornerRadius: 8).stroke(.secondary.opacity(0.3)))
                    .padding(.horizontal)

                Text("Décrivez votre app avec des balises, puis « Appliquer ».\nExemple : <bouton titre=\"Suivant\" action=\"naviguer:Accueil\"/>")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal)
                    .padding(.bottom, 8)
            }
            .navigationTitle("Balises")
            .toolbar {
                ToolbarItemGroup(placement: .primaryAction) {
                    Button("Recharger") { recharger() }
                    Button("Appliquer") { appliquer() }
                }
            }
            .onAppear { if texte.isEmpty { recharger() } }
        }
    }

    private func recharger() {
        texte = projet.texteBalises()
        message = nil
        estErreur = false
    }

    private func appliquer() {
        do {
            try projet.importer(texte)
            message = "Aperçu mis à jour ✓"
            estErreur = false
        } catch {
            message = "Erreur : \(error.localizedDescription)"
            estErreur = true
        }
    }
}
