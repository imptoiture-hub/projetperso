import SwiftUI
import UniformTypeIdentifiers

// ============================================================================
//  Constructeur.swift
//  Le constructeur sans code : arborescence, palette, inspecteur, éditeurs
//  d'attributs, et l'éditeur de balises (mode avancé).
// ============================================================================

// MARK: - Arborescence (onglet « Construire »)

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
                            surModifier: { projet.selection = balise.id; idInspecte = balise.id })
                    }
                } footer: {
                    Label("La prochaine balise ira dans : \(projet.nomConteneurCible())",
                          systemImage: "plus.circle").font(.caption)
                }
            }
            .navigationTitle("Constructeur")
            .toolbar {
                ToolbarItemGroup(placement: .primaryAction) {
                    menuOptions
                    Button { montrerPalette = true } label: { Label("Ajouter une balise", systemImage: "plus") }
                }
            }
            .sheet(isPresented: $montrerPalette) {
                VuePalette { type in projet.ajouter(type); montrerPalette = false }
            }
            .sheet(isPresented: Binding(get: { idInspecte != nil },
                                        set: { if !$0 { idInspecte = nil } })) {
                if let id = idInspecte {
                    NavigationStack {
                        VueInspecteur(id: id, surFermeture: { idInspecte = nil })
                    }
                    .presentationDetents([.medium, .large])
                }
            }
            .fileExporter(isPresented: $exportPresente,
                          document: TexteDocument(projet.texteBalises()),
                          contentType: .plainText,
                          defaultFilename: "mon-app.balises") { _ in }
            .fileImporter(isPresented: $importPresente,
                          allowedContentTypes: [.plainText, .xml, .data],
                          allowsMultipleSelection: false) { resultat in
                importerFichier(resultat)
            }
        }
    }

    private var menuOptions: some View {
        Menu {
            Toggle(isOn: $projet.modeAvance) {
                Label("Mode avancé (éditer les balises)", systemImage: "chevron.left.forwardslash.chevron.right")
            }
            Divider()
            Button { projet.chargerExemple() } label: { Label("Charger l’exemple", systemImage: "sparkles") }
            Button { projet.nouveauProjet() } label: { Label("Nouveau projet vide", systemImage: "doc") }
            Divider()
            Button { exportPresente = true } label: { Label("Exporter les balises…", systemImage: "square.and.arrow.up") }
            Button { importPresente = true } label: { Label("Importer des balises…", systemImage: "square.and.arrow.down") }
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

/// Une ligne de l'arborescence : icône colorée, nom, résumé, bouton réglages.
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
                            Text(resume).font(.caption).foregroundStyle(.secondary).lineLimit(1)
                        }
                    }
                    Spacer(minLength: 0)
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            Button(action: surModifier) { Image(systemName: "slider.horizontal.3") }
                .buttonStyle(.borderless)
                .foregroundStyle(.tint)
        }
        .listRowBackground(selectionne ? Color.accentColor.opacity(0.12) : Color.clear)
    }

    private var resume: String? {
        let a = balise.attributs
        switch balise.type {
        case .application:          return a["titre"]
        case .ecran:                return a["nom"]
        case .titre, .texte:        return a["contenu"]
        case .bouton:               return a["titre"]
        case .champ, .interrupteur: return a["etiquette"]
        case .image:                return a["systeme"]
        case .liste:                return a["titre"]
        case .pile:                 return a["sens"]
        case .etat:                 return "\(a["nom"] ?? "") = \(a["valeur"] ?? "")"
        case .condition:            return "si \(a["si"] ?? "")"
        case .espace:               return nil
        }
    }
}

// MARK: - Palette (feuille modale)

struct VuePalette: View {
    let surChoix: (TypeBalise) -> Void
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                ForEach(Categorie.allCases) { categorie in
                    Section(categorie.libelle) {
                        ForEach(Catalogue.types(categorie), id: \.self) { type in
                            Button { surChoix(type) } label: {
                                let meta = Catalogue.meta(type)
                                HStack(spacing: 12) {
                                    Image(systemName: meta.symbole)
                                        .foregroundStyle(categorie.couleur).frame(width: 30)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(meta.libelle).foregroundStyle(.primary)
                                        Text(meta.descriptif).font(.caption).foregroundStyle(.secondary)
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
            .toolbar { ToolbarItem(placement: .primaryAction) { Button("Fermer") { dismiss() } } }
        }
    }
}

// MARK: - Inspecteur (régler la balise sélectionnée)

struct VueInspecteur: View {
    @EnvironmentObject var projet: Projet
    let id: UUID
    var surFermeture: () -> Void = {}

    var body: some View {
        Form {
            if let balise = projet.balise(id) {
                let meta = Catalogue.meta(balise.type)

                Section {
                    Label(meta.libelle, systemImage: meta.symbole).font(.headline)
                    Text(meta.descriptif).font(.caption).foregroundStyle(.secondary)
                }

                if !meta.attributs.isEmpty {
                    Section("Réglages") {
                        ForEach(meta.attributs) { spec in EditeurAttribut(id: id, spec: spec) }
                    }
                }

                Section("Position") {
                    Button { projet.deplacer(id, -1) } label: { Label("Monter", systemImage: "arrow.up") }
                    Button { projet.deplacer(id, 1) } label: { Label("Descendre", systemImage: "arrow.down") }
                    if meta.accepteEnfants {
                        Text("Cette balise peut en contenir d’autres. Fermez, gardez-la sélectionnée, puis appuyez sur « + » pour ajouter à l’intérieur.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                }

                if id != projet.racine.id {
                    Section {
                        Button(role: .destructive) { projet.supprimer(id); surFermeture() } label: {
                            Label("Supprimer cette balise", systemImage: "trash")
                        }
                    }
                }
            } else {
                Text("Cette balise n’existe plus.").foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Modifier")
        .toolbar { ToolbarItem(placement: .primaryAction) { Button("OK") { surFermeture() } } }
        .onAppear { projet.selection = id }
    }
}

// MARK: - Éditeur d'un attribut (selon son genre)

struct EditeurAttribut: View {
    @EnvironmentObject var projet: Projet
    let id: UUID
    let spec: SpecAttribut

    private var liaison: Binding<String> {
        Binding(
            get: { projet.balise(id)?.attributs[spec.clef] ?? spec.defaut },
            set: { valeur in projet.modifier(id) { $0.attributs[spec.clef] = valeur } }
        )
    }

    var body: some View {
        switch spec.genre {
        case .texte, .nombre, .expression:
            VStack(alignment: .leading, spacing: 4) {
                Text(spec.libelle).font(.caption).foregroundStyle(.secondary)
                TextField(spec.libelle, text: liaison).textFieldStyle(.roundedBorder)
            }

        case .booleen:
            Toggle(spec.libelle, isOn: Binding(
                get: { liaison.wrappedValue == "vrai" },
                set: { liaison.wrappedValue = $0 ? "vrai" : "faux" }))

        case .choix(let options):
            Picker(spec.libelle, selection: liaison) {
                ForEach(options, id: \.self) { Text($0.capitalized).tag($0) }
            }

        case .couleur:
            Picker(spec.libelle, selection: liaison) {
                ForEach(Palette.noms, id: \.self) { nom in
                    Label { Text(nom.capitalized) } icon: {
                        Circle().fill(Palette.couleur(nom)).frame(width: 14, height: 14)
                    }.tag(nom)
                }
            }

        case .action:
            EditeurAction(valeur: liaison)
        }
    }
}

/// Éditeur d'action : un menu pour le verbe + un champ pour son paramètre.
/// Stocké sous la forme `verbe:paramètre`.
struct EditeurAction: View {
    @Binding var valeur: String

    private struct Verbe { let cle, libelle, invite: String; let aParametre: Bool }

    private let verbes: [Verbe] = [
        Verbe(cle: "rien",        libelle: "Ne rien faire",              invite: "",                     aParametre: false),
        Verbe(cle: "naviguer",    libelle: "Aller à l’écran",           invite: "Nom de l’écran",       aParametre: true),
        Verbe(cle: "incrementer", libelle: "Ajouter 1 à la variable",   invite: "Nom de la variable",   aParametre: true),
        Verbe(cle: "decrementer", libelle: "Retirer 1 à la variable",   invite: "Nom de la variable",   aParametre: true),
        Verbe(cle: "basculer",    libelle: "Inverser (oui / non)",      invite: "Nom de la variable",   aParametre: true),
        Verbe(cle: "definir",     libelle: "Définir variable = valeur", invite: "variable=valeur",      aParametre: true),
    ]

    var body: some View {
        let courant = decouper(valeur)
        VStack(alignment: .leading, spacing: 8) {
            Text("Action au clic").font(.caption).foregroundStyle(.secondary)

            Picker("Action", selection: Binding(
                get: { courant.verbe },
                set: { nouveau in valeur = recomposer(nouveau, courant.param) })) {
                ForEach(verbes, id: \.cle) { Text($0.libelle).tag($0.cle) }
            }
            .pickerStyle(.menu)

            if let def = verbes.first(where: { $0.cle == courant.verbe }), def.aParametre {
                TextField(def.invite, text: Binding(
                    get: { courant.param },
                    set: { p in valeur = recomposer(courant.verbe, p) }))
                    .textFieldStyle(.roundedBorder)
            }
        }
    }

    private func decouper(_ valeur: String) -> (verbe: String, param: String) {
        let texte = valeur.trimmingCharacters(in: .whitespaces)
        guard let sep = texte.firstIndex(of: ":") else { return (texte.isEmpty ? "rien" : texte, "") }
        return (String(texte[..<sep]), String(texte[texte.index(after: sep)...]))
    }

    private func recomposer(_ verbe: String, _ param: String) -> String {
        (verbe == "rien" || param.isEmpty) ? verbe : "\(verbe):\(param)"
    }
}

// MARK: - Éditeur de balises (mode avancé ; masqué par défaut)

struct VueEditeurCode: View {
    @EnvironmentObject var projet: Projet

    @State private var texte: String = ""
    @State private var message: String?
    @State private var estErreur = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 8) {
                if let message {
                    Text(message).font(.caption)
                        .foregroundStyle(estErreur ? .red : .green).padding(.horizontal)
                }
                TextEditor(text: $texte)
                    .font(.system(.body, design: .monospaced))
                    .autocorrectionDisabled(true)
                    .padding(6)
                    .background(RoundedRectangle(cornerRadius: 8).stroke(.secondary.opacity(0.3)))
                    .padding(.horizontal)
                Text("Décrivez votre app avec des balises, puis « Appliquer ».\nExemple : <bouton titre=\"Suivant\" action=\"naviguer:Accueil\"/>")
                    .font(.caption).foregroundStyle(.secondary)
                    .padding(.horizontal).padding(.bottom, 8)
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

    private func recharger() { texte = projet.texteBalises(); message = nil; estErreur = false }

    private func appliquer() {
        do {
            try projet.importer(texte)
            message = "Aperçu mis à jour ✓"; estErreur = false
        } catch {
            message = "Erreur : \(error.localizedDescription)"; estErreur = true
        }
    }
}
