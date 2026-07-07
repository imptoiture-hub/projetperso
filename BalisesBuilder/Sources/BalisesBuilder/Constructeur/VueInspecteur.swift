import SwiftUI

/// L'inspecteur : règle les attributs de la balise sélectionnée, la déplace
/// ou la supprime — le tout sans jamais écrire de code.
struct VueInspecteur: View {
    @EnvironmentObject var projet: Projet
    let id: UUID
    var surFermeture: () -> Void = {}

    var body: some View {
        Form {
            if let balise = projet.balise(id) {
                let meta = Catalogue.meta(balise.type)

                Section {
                    Label(meta.libelle, systemImage: meta.symbole)
                        .font(.headline)
                    Text(meta.descriptif)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                if !meta.attributs.isEmpty {
                    Section("Réglages") {
                        ForEach(meta.attributs) { spec in
                            EditeurAttribut(id: id, spec: spec)
                        }
                    }
                }

                Section("Position") {
                    Button {
                        projet.deplacer(id, -1)
                    } label: {
                        Label("Monter", systemImage: "arrow.up")
                    }
                    Button {
                        projet.deplacer(id, 1)
                    } label: {
                        Label("Descendre", systemImage: "arrow.down")
                    }
                    if meta.accepteEnfants {
                        Text("Cette balise peut contenir d’autres balises. Fermez, gardez-la sélectionnée, puis appuyez sur « + » pour ajouter à l’intérieur.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                }

                if id != projet.racine.id {
                    Section {
                        Button(role: .destructive) {
                            projet.supprimer(id)
                            surFermeture()
                        } label: {
                            Label("Supprimer cette balise", systemImage: "trash")
                        }
                    }
                }
            } else {
                Text("Cette balise n’existe plus.")
                    .foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Modifier")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("OK") { surFermeture() }
            }
        }
        .onAppear { projet.selection = id }
    }
}
