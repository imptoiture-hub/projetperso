import SwiftUI

/// L'onglet « Aperçu » : exécute l'application décrite par les balises.
/// Le client voit et manipule directement le résultat de sa construction.
struct VueApercu: View {
    let racine: Balise
    @StateObject private var moteur = MoteurExecution()

    private var ecrans: [Balise] {
        racine.enfants.filter { $0.type == .ecran }
    }

    private var ecranActuel: Balise? {
        ecrans.first { $0.attributs["nom"] == moteur.ecranActuel } ?? ecrans.first
    }

    var body: some View {
        VStack(spacing: 0) {
            enTete
            Divider()
            contenu
        }
        .environmentObject(moteur)
        .onAppear {
            if moteur.ecranActuel.isEmpty {
                moteur.demarrer(depuis: racine)
            }
        }
    }

    @ViewBuilder
    private var contenu: some View {
        if let ecran = ecranActuel {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    ForEach(ecran.enfants) { RenduBalise(balise: $0) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
            }
        } else {
            VStack(spacing: 12) {
                Image(systemName: "rectangle.on.rectangle.slash")
                    .font(.largeTitle)
                    .foregroundStyle(.secondary)
                Text("Ajoutez un écran dans l’onglet Construire pour voir votre app ici.")
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.secondary)
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var enTete: some View {
        HStack {
            if ecrans.count > 1 {
                Menu {
                    ForEach(ecrans) { ecran in
                        let nom = ecran.attributs["nom"] ?? "Écran"
                        Button(nom) { moteur.ecranActuel = nom }
                    }
                } label: {
                    Label(moteur.ecranActuel.isEmpty ? "Écran" : moteur.ecranActuel,
                          systemImage: "rectangle.on.rectangle")
                }
            } else {
                Label(ecranActuel?.attributs["nom"] ?? "Aperçu",
                      systemImage: "rectangle.on.rectangle")
                    .foregroundStyle(.secondary)
            }

            Spacer()

            Button {
                moteur.demarrer(depuis: racine)
            } label: {
                Label("Redémarrer", systemImage: "arrow.clockwise")
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}
