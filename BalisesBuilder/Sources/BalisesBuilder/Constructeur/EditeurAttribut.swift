import SwiftUI

/// Affiche le bon éditeur pour un attribut selon son genre (texte, nombre,
/// oui/non, menu de choix, couleur, action). C'est ce qui permet de tout
/// régler sans écrire une seule ligne.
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
                Text(spec.libelle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                TextField(spec.libelle, text: liaison)
                    .textFieldStyle(.roundedBorder)
            }

        case .booleen:
            Toggle(spec.libelle, isOn: Binding(
                get: { liaison.wrappedValue == "vrai" },
                set: { liaison.wrappedValue = $0 ? "vrai" : "faux" }))

        case .choix(let options):
            Picker(spec.libelle, selection: liaison) {
                ForEach(options, id: \.self) { option in
                    Text(option.capitalized).tag(option)
                }
            }

        case .couleur:
            Picker(spec.libelle, selection: liaison) {
                ForEach(Palette.noms, id: \.self) { nom in
                    Label {
                        Text(nom.capitalized)
                    } icon: {
                        Circle()
                            .fill(Palette.couleur(nom))
                            .frame(width: 14, height: 14)
                    }
                    .tag(nom)
                }
            }

        case .action:
            EditeurAction(valeur: liaison)
        }
    }
}

/// Éditeur dédié aux actions de bouton : un menu pour choisir le verbe
/// (aller à l'écran, ajouter 1, inverser…) et un champ pour son paramètre.
/// L'action est stockée sous la forme `verbe:paramètre`.
struct EditeurAction: View {
    @Binding var valeur: String

    private struct Verbe {
        let cle: String
        let libelle: String
        let aParametre: Bool
        let invite: String
    }

    private let verbes: [Verbe] = [
        Verbe(cle: "rien",        libelle: "Ne rien faire",              aParametre: false, invite: ""),
        Verbe(cle: "naviguer",    libelle: "Aller à l’écran",           aParametre: true,  invite: "Nom de l’écran"),
        Verbe(cle: "incrementer", libelle: "Ajouter 1 à la variable",   aParametre: true,  invite: "Nom de la variable"),
        Verbe(cle: "decrementer", libelle: "Retirer 1 à la variable",   aParametre: true,  invite: "Nom de la variable"),
        Verbe(cle: "basculer",    libelle: "Inverser (oui / non)",      aParametre: true,  invite: "Nom de la variable"),
        Verbe(cle: "definir",     libelle: "Définir variable = valeur", aParametre: true,  invite: "variable=valeur"),
    ]

    var body: some View {
        let courant = decouper(valeur)
        VStack(alignment: .leading, spacing: 8) {
            Text("Action au clic")
                .font(.caption)
                .foregroundStyle(.secondary)

            Picker("Action", selection: Binding(
                get: { courant.verbe },
                set: { nouveau in valeur = recomposer(nouveau, courant.param) })) {
                ForEach(verbes, id: \.cle) { verbe in
                    Text(verbe.libelle).tag(verbe.cle)
                }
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
        guard let separateur = texte.firstIndex(of: ":") else {
            return (texte.isEmpty ? "rien" : texte, "")
        }
        return (String(texte[..<separateur]), String(texte[texte.index(after: separateur)...]))
    }

    private func recomposer(_ verbe: String, _ param: String) -> String {
        (verbe == "rien" || param.isEmpty) ? verbe : "\(verbe):\(param)"
    }
}
