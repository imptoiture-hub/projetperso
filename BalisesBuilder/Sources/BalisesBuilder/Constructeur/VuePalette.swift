import SwiftUI

/// La palette de balises, présentée en feuille modale.
/// Chaque catégorie est une section ; toucher une balise l'ajoute au projet.
struct VuePalette: View {
    let surChoix: (TypeBalise) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(Categorie.allCases) { categorie in
                    Section(categorie.libelle) {
                        ForEach(Catalogue.types(categorie), id: \.self) { type in
                            Button {
                                surChoix(type)
                            } label: {
                                let meta = Catalogue.meta(type)
                                HStack(spacing: 12) {
                                    Image(systemName: meta.symbole)
                                        .foregroundStyle(categorie.couleur)
                                        .frame(width: 30)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(meta.libelle)
                                            .foregroundStyle(.primary)
                                        Text(meta.descriptif)
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer(minLength: 0)
                                }
                                .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .navigationTitle("Palette de balises")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Fermer") { dismiss() }
                }
            }
        }
    }
}
