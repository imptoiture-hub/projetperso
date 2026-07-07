import SwiftUI

// ============================================================================
//  Apercu.swift
//  Le rendu vivant : transforme les balises en vraies vues SwiftUI et exécute
//  l'application dans l'onglet Aperçu.
// ============================================================================

/// Transforme récursivement une balise en vue SwiftUI interactive.
struct RenduBalise: View {
    let balise: Balise
    @EnvironmentObject private var moteur: MoteurExecution

    var body: some View { contenu }

    @ViewBuilder
    private var contenu: some View {
        switch balise.type {

        case .titre:
            Text(moteur.interpoler(attr("contenu", "Titre")))
                .font(.title2).bold()
                .frame(maxWidth: .infinity, alignment: .leading)

        case .texte:
            Text(moteur.interpoler(attr("contenu", "")))
                .font(police)
                .fontWeight(booleen("gras") ? .bold : .regular)
                .foregroundStyle(Palette.couleur(attr("couleur", "défaut")))
                .frame(maxWidth: .infinity, alignment: .leading)

        case .image:
            Image(systemName: attr("systeme", "star.fill"))
                .font(.system(size: nombre("taille", 48)))
                .foregroundStyle(couleurImage)

        case .bouton:
            Button(attr("titre", "Bouton")) { moteur.executer(attr("action", "rien")) }
                .buttonStyle(.borderedProminent)

        case .champ:
            VStack(alignment: .leading, spacing: 4) {
                if !attr("etiquette", "").isEmpty {
                    Text(attr("etiquette", "")).font(.caption).foregroundStyle(.secondary)
                }
                TextField(attr("indice", "Saisir…"), text: moteur.liaisonTexte(attr("variable", "champ")))
                    .textFieldStyle(.roundedBorder)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

        case .interrupteur:
            Toggle(attr("etiquette", "Activer"), isOn: moteur.liaisonBool(attr("variable", "actif")))

        case .espace:
            Spacer(minLength: 12)

        case .pile:
            pile

        case .liste:
            VStack(alignment: .leading, spacing: 6) {
                if !attr("titre", "").isEmpty { Text(attr("titre", "")).font(.headline) }
                ForEach(balise.enfants) { enfant in
                    RenduBalise(balise: enfant)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
                }
            }

        case .condition:
            if moteur.evaluer(attr("si", "")) {
                ForEach(balise.enfants) { RenduBalise(balise: $0) }
            }

        case .application, .ecran, .etat:
            EmptyView()
        }
    }

    @ViewBuilder
    private var pile: some View {
        if attr("sens", "vertical") == "horizontal" {
            HStack(alignment: .center, spacing: 10) {
                ForEach(balise.enfants) { RenduBalise(balise: $0) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(balise.enfants) { RenduBalise(balise: $0) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func attr(_ clef: String, _ defaut: String) -> String { balise.attributs[clef] ?? defaut }
    private func booleen(_ clef: String) -> Bool { (balise.attributs[clef] ?? "") == "vrai" }
    private func nombre(_ clef: String, _ defaut: Double) -> Double { Double(balise.attributs[clef] ?? "") ?? defaut }

    private var police: Font {
        switch attr("taille", "normale") {
        case "petite": return .callout
        case "grande": return .title3
        default:       return .body
        }
    }

    private var couleurImage: Color {
        let nom = attr("couleur", "défaut")
        return nom == "défaut" ? .accentColor : Palette.couleur(nom)
    }
}

/// L'onglet « Aperçu » : exécute l'application décrite par les balises.
struct VueApercu: View {
    let racine: Balise
    @StateObject private var moteur = MoteurExecution()

    private var ecrans: [Balise] { racine.enfants.filter { $0.type == .ecran } }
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
        .onAppear { if moteur.ecranActuel.isEmpty { moteur.demarrer(depuis: racine) } }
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
                    .font(.largeTitle).foregroundStyle(.secondary)
                Text("Ajoutez un écran dans l’onglet Construire pour voir votre app ici.")
                    .multilineTextAlignment(.center).foregroundStyle(.secondary)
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
                Label(ecranActuel?.attributs["nom"] ?? "Aperçu", systemImage: "rectangle.on.rectangle")
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button { moteur.demarrer(depuis: racine) } label: {
                Label("Redémarrer", systemImage: "arrow.clockwise")
            }
        }
        .padding(.horizontal).padding(.vertical, 8)
    }
}
