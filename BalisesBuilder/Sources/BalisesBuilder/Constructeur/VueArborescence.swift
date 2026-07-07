import SwiftUI
import UniformTypeIdentifiers

/// L'onglet « Construire » : l'arborescence de l'app sous forme de plan.
/// Le client sélectionne une balise (pour choisir où ajouter), ouvre son
/// inspecteur pour la régler, et ajoute de nouvelles balises via la palette.
/// Tout se fait à la souris/au doigt — jamais dans du code.
struct VueArborescence: View {
    @EnvironmentObject var projet: Projet

    @State private var montrerPalette = false
    @State private var idInspecte: UUID?
    @State private var exportPresente = false
    @State private var importPresente = false

    var body: some View {
        NavigationStack {
            List {
                Section {
                    OutlineGroup(projet.racine, children: \.enfantsOptionnels) { balise in
                        LigneBalise(
                            balise: balise,
                            selectionne: projet.selection == balise.id,
                            surSelection: { projet.selection = balise.id },
                            surModifier: {
                                projet.selection = balise.id
                                idInspecte = balise.id
                            })
                    }
                } footer: {
                    Label("La prochaine balise ira dans : \(projet.nomConteneurCible())",
                          systemImage: "plus.circle")
                        .font(.caption)
                }
            }
            .navigationTitle("Constructeur")
            .toolbar {
                ToolbarItemGroup(placement: .primaryAction) {
                    menuReglages
                    Button {
                        montrerPalette = true
                    } label: {
                        Label("Ajouter une balise", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $montrerPalette) {
                VuePalette { type in
                    projet.ajouter(type)
                    montrerPalette = false
                }
            }
            .sheet(isPresented: Binding(
                get: { idInspecte != nil },
                set: { if !$0 { idInspecte = nil } })) {
                if let id = idInspecte {
                    NavigationStack {
                        VueInspecteur(id: id, surFermeture: { idInspecte = nil })
                    }
                    .presentationDetents([.medium, .large])
                }
            }
            .fileExporter(
                isPresented: $exportPresente,
                document: TexteDocument(projet.texteBalises()),
                contentType: .plainText,
                defaultFilename: "mon-app.balises"
            ) { _ in }
            .fileImporter(
                isPresented: $importPresente,
                allowedContentTypes: [.plainText, .xml, .data],
                allowsMultipleSelection: false
            ) { resultat in
                importerFichier(resultat)
            }
        }
    }

    private var menuReglages: some View {
        Menu {
            Toggle(isOn: $projet.modeAvance) {
                Label("Mode avancé (éditer les balises)", systemImage: "chevron.left.forwardslash.chevron.right")
            }
            Divider()
            Button {
                projet.chargerExemple()
            } label: {
                Label("Charger l’exemple", systemImage: "sparkles")
            }
            Button {
                projet.nouveauProjet()
            } label: {
                Label("Nouveau projet vide", systemImage: "doc")
            }
            Divider()
            Button {
                exportPresente = true
            } label: {
                Label("Exporter les balises…", systemImage: "square.and.arrow.up")
            }
            Button {
                importPresente = true
            } label: {
                Label("Importer des balises…", systemImage: "square.and.arrow.down")
            }
        } label: {
            Label("Options", systemImage: "ellipsis.circle")
        }
    }

    private func importerFichier(_ resultat: Result<[URL], Error>) {
        guard case .success(let urls) = resultat, let url = urls.first else { return }
        let acces = url.startAccessingSecurityScopedResource()
        defer { if acces { url.stopAccessingSecurityScopedResource() } }
        if let texte = try? String(contentsOf: url, encoding: .utf8) {
            try? projet.importer(texte)
        }
    }
}

/// Une ligne de l'arborescence : icône colorée par catégorie, nom, résumé,
/// et un bouton « réglages » qui ouvre l'inspecteur.
struct LigneBalise: View {
    let balise: Balise
    let selectionne: Bool
    let surSelection: () -> Void
    let surModifier: () -> Void

    var body: some View {
        HStack(spacing: 8) {
            Button(action: surSelection) {
                HStack(spacing: 10) {
                    Image(systemName: Catalogue.meta(balise.type).symbole)
                        .foregroundStyle(Catalogue.meta(balise.type).categorie.couleur)
                        .frame(width: 24)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(Catalogue.meta(balise.type).libelle)
                        if let resume {
                            Text(resume)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button(action: surModifier) {
                Image(systemName: "slider.horizontal.3")
            }
            .buttonStyle(.borderless)
            .foregroundStyle(.tint)
        }
        .listRowBackground(selectionne ? Color.accentColor.opacity(0.12) : Color.clear)
    }

    private var resume: String? {
        let a = balise.attributs
        switch balise.type {
        case .application:  return a["titre"]
        case .ecran:        return a["nom"]
        case .titre, .texte: return a["contenu"]
        case .bouton:       return a["titre"]
        case .champ, .interrupteur: return a["etiquette"]
        case .image:        return a["systeme"]
        case .liste:        return a["titre"]
        case .pile:         return a["sens"]
        case .etat:         return "\(a["nom"] ?? "") = \(a["valeur"] ?? "")"
        case .condition:    return "si \(a["si"] ?? "")"
        case .espace:       return nil
        }
    }
}
