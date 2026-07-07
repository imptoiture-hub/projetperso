import SwiftUI
import Combine

/// Le moteur qui fait « tourner » l'application décrite par les balises.
///
/// C'est lui qui distingue ce constructeur d'un simple éditeur d'interface :
/// il tient les variables (l'état), exécute les actions des boutons, évalue les
/// conditions et interpole le texte. L'aperçu est donc une vraie mini-app
/// interactive, pas une maquette figée.
final class MoteurExecution: ObservableObject {

    /// L'état vivant de l'application : nom de variable → valeur (toujours du texte).
    @Published var variables: [String: String] = [:]

    /// L'écran actuellement affiché (par son nom).
    @Published var ecranActuel: String = ""

    // MARK: - Démarrage

    /// (Re)initialise l'exécution à partir de l'arbre : collecte les variables
    /// déclarées par les balises `<etat>` et se place sur le premier écran.
    func demarrer(depuis racine: Balise) {
        variables = [:]
        collecterEtats(racine)
        ecranActuel = premierEcran(racine) ?? ""
    }

    private func collecterEtats(_ balise: Balise) {
        if balise.type == .etat, let nom = balise.attributs["nom"], !nom.isEmpty {
            variables[nom] = balise.attributs["valeur"] ?? ""
        }
        for enfant in balise.enfants {
            collecterEtats(enfant)
        }
    }

    private func premierEcran(_ racine: Balise) -> String? {
        racine.enfants.first { $0.type == .ecran }?.attributs["nom"]
    }

    // MARK: - Lecture des variables

    func lire(_ nom: String) -> String {
        variables[nom.trimmingCharacters(in: .whitespaces)] ?? ""
    }

    private func entier(_ nom: String) -> Int {
        Int(lire(nom)) ?? 0
    }

    /// Vérité d'une variable : vraie sauf si vide, « faux », « non », « 0 »…
    func verite(_ nom: String) -> Bool {
        let valeur = lire(nom).lowercased()
        return !(valeur.isEmpty || valeur == "faux" || valeur == "non" || valeur == "0" || valeur == "false")
    }

    // MARK: - Actions (le mini-langage des boutons)

    /// Exécute une action de la forme `verbe:paramètre`.
    /// Verbes : naviguer, incrementer, decrementer, basculer, definir, rien.
    func executer(_ action: String) {
        let texte = action.trimmingCharacters(in: .whitespaces)
        guard !texte.isEmpty, texte != "rien" else { return }

        let verbe: String
        let param: String
        if let separateur = texte.firstIndex(of: ":") {
            verbe = String(texte[..<separateur])
            param = String(texte[texte.index(after: separateur)...])
        } else {
            verbe = texte
            param = ""
        }

        let cle = param.trimmingCharacters(in: .whitespaces)
        switch verbe {
        case "naviguer":
            ecranActuel = cle
        case "incrementer":
            variables[cle] = String(entier(cle) + 1)
        case "decrementer":
            variables[cle] = String(entier(cle) - 1)
        case "basculer":
            variables[cle] = verite(cle) ? "faux" : "vrai"
        case "definir":
            let morceaux = param.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            if morceaux.count == 2 {
                let nom = morceaux[0].trimmingCharacters(in: .whitespaces)
                variables[nom] = interpoler(String(morceaux[1]))
            }
        default:
            break
        }
    }

    // MARK: - Interpolation « {variable} »

    func interpoler(_ texte: String) -> String {
        var resultat = ""
        var index = texte.startIndex
        while index < texte.endIndex {
            if texte[index] == "{", let fin = texte[index...].firstIndex(of: "}") {
                let nom = String(texte[texte.index(after: index)..<fin])
                resultat += lire(nom)
                index = texte.index(after: fin)
            } else {
                resultat.append(texte[index])
                index = texte.index(after: index)
            }
        }
        return resultat
    }

    // MARK: - Évaluation des conditions

    /// Évalue une condition : `variable`, `!variable`, `variable == valeur`,
    /// `variable != valeur`. Une condition vide est toujours vraie.
    func evaluer(_ expression: String) -> Bool {
        let e = expression.trimmingCharacters(in: .whitespacesAndNewlines)
        if e.isEmpty { return true }

        if let plage = e.range(of: "!=") {
            let gauche = lire(String(e[..<plage.lowerBound]).trimmingCharacters(in: .whitespaces))
            let droite = interpoler(String(e[plage.upperBound...]).trimmingCharacters(in: .whitespaces))
            return gauche != droite
        }
        if let plage = e.range(of: "==") {
            let gauche = lire(String(e[..<plage.lowerBound]).trimmingCharacters(in: .whitespaces))
            let droite = interpoler(String(e[plage.upperBound...]).trimmingCharacters(in: .whitespaces))
            return gauche == droite
        }
        if e.hasPrefix("!") {
            return !verite(String(e.dropFirst()))
        }
        return verite(e)
    }

    // MARK: - Liaisons pour les champs et interrupteurs

    func liaisonTexte(_ nom: String) -> Binding<String> {
        Binding(
            get: { self.variables[nom] ?? "" },
            set: { self.variables[nom] = $0 }
        )
    }

    func liaisonBool(_ nom: String) -> Binding<Bool> {
        Binding(
            get: { self.verite(nom) },
            set: { self.variables[nom] = $0 ? "vrai" : "faux" }
        )
    }
}
