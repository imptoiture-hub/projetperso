import SwiftUI

/// Transforme récursivement une balise en vraie vue SwiftUI interactive.
/// Branché sur le `MoteurExecution`, il rend l'aperçu vivant : les boutons
/// agissent, les champs se lient à des variables, les conditions apparaissent
/// et disparaissent en direct.
struct RenduBalise: View {
    let balise: Balise
    @EnvironmentObject private var moteur: MoteurExecution

    var body: some View {
        contenu
    }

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
            Button(attr("titre", "Bouton")) {
                moteur.executer(attr("action", "rien"))
            }
            .buttonStyle(.borderedProminent)

        case .champ:
            VStack(alignment: .leading, spacing: 4) {
                if !attr("etiquette", "").isEmpty {
                    Text(attr("etiquette", "")).font(.caption).foregroundStyle(.secondary)
                }
                TextField(attr("indice", "Saisir…"),
                          text: moteur.liaisonTexte(attr("variable", "champ")))
                    .textFieldStyle(.roundedBorder)
            }
            .frame(maxWidth: .infinity, alignment: .leading)

        case .interrupteur:
            Toggle(attr("etiquette", "Activer"),
                   isOn: moteur.liaisonBool(attr("variable", "actif")))

        case .espace:
            Spacer(minLength: 12)

        case .pile:
            pile

        case .liste:
            VStack(alignment: .leading, spacing: 6) {
                if !attr("titre", "").isEmpty {
                    Text(attr("titre", "")).font(.headline)
                }
                ForEach(balise.enfants) { enfant in
                    RenduBalise(balise: enfant)
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
                }
            }

        case .condition:
            if moteur.evaluer(attr("si", "")) {
                ForEach(balise.enfants) { enfant in
                    RenduBalise(balise: enfant)
                }
            }

        case .application, .ecran, .etat:
            // Non rendus directement : gérés en amont (écran courant, variables).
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

    // MARK: - Accès aux attributs

    private func attr(_ clef: String, _ defaut: String) -> String {
        balise.attributs[clef] ?? defaut
    }

    private func booleen(_ clef: String) -> Bool {
        (balise.attributs[clef] ?? "") == "vrai"
    }

    private func nombre(_ clef: String, _ defaut: Double) -> Double {
        Double(balise.attributs[clef] ?? "") ?? defaut
    }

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
