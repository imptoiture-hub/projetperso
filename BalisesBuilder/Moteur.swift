import SwiftUI
import Combine

// ============================================================================
//  Moteur.swift
//  Fait « tourner » l'app décrite par les balises : variables (état), actions
//  des boutons, conditions et interpolation {variable}. C'est ce qui distingue
//  ce constructeur d'un simple éditeur d'interface.
// ============================================================================

final class MoteurExecution: ObservableObject {

    /// L'état vivant : nom de variable → valeur (toujours du texte).
    @Published var variables: [String: String] = [:]

    /// L'écran actuellement affiché (par son nom).
    @Published var ecranActuel: String = ""

    // MARK: Démarrage

    func demarrer(depuis racine: Balise) {
        variables = [:]
        collecterEtats(racine)
        ecranActuel = premierEcran(racine) ?? ""
    }

    private func collecterEtats(_ balise: Balise) {
        if balise.type == .etat, let nom = balise.attributs["nom"], !nom.isEmpty {
            variables[nom] = balise.attributs["valeur"] ?? ""
        }
        for enfant in balise.enfants { collecterEtats(enfant) }
    }

    private func premierEcran(_ racine: Balise) -> String? {
        racine.enfants.first { $0.type == .ecran }?.attributs["nom"]
    }

    // MARK: Lecture

    func lire(_ nom: String) -> String { variables[nom.trimmingCharacters(in: .whitespaces)] ?? "" }
    private func entier(_ nom: String) -> Int { Int(lire(nom)) ?? 0 }

    func verite(_ nom: String) -> Bool {
        let v = lire(nom).lowercased()
        return !(v.isEmpty || v == "faux" || v == "non" || v == "0" || v == "false")
    }

    // MARK: Actions (le mini-langage des boutons)

    /// Action de la forme `verbe:paramètre`.
    /// Verbes : naviguer, incrementer, decrementer, basculer, definir, rien.
    func executer(_ action: String) {
        let texte = action.trimmingCharacters(in: .whitespaces)
        guard !texte.isEmpty, texte != "rien" else { return }

        let verbe: String, param: String
        if let sep = texte.firstIndex(of: ":") {
            verbe = String(texte[..<sep]); param = String(texte[texte.index(after: sep)...])
        } else {
            verbe = texte; param = ""
        }

        let cle = param.trimmingCharacters(in: .whitespaces)
        switch verbe {
        case "naviguer":    ecranActuel = cle
        case "incrementer": variables[cle] = String(entier(cle) + 1)
        case "decrementer": variables[cle] = String(entier(cle) - 1)
        case "basculer":    variables[cle] = verite(cle) ? "faux" : "vrai"
        case "definir":
            let morceaux = param.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            if morceaux.count == 2 {
                let nom = morceaux[0].trimmingCharacters(in: .whitespaces)
                variables[nom] = interpoler(String(morceaux[1]))
            }
        default: break
        }
    }

    // MARK: Interpolation « {variable} »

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

    // MARK: Conditions

    /// `variable`, `!variable`, `variable == valeur`, `variable != valeur`.
    /// Une condition vide est toujours vraie.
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
        if e.hasPrefix("!") { return !verite(String(e.dropFirst())) }
        return verite(e)
    }

    // MARK: Liaisons (champs et interrupteurs)

    func liaisonTexte(_ nom: String) -> Binding<String> {
        Binding(get: { self.variables[nom] ?? "" }, set: { self.variables[nom] = $0 })
    }

    func liaisonBool(_ nom: String) -> Binding<Bool> {
        Binding(get: { self.verite(nom) }, set: { self.variables[nom] = $0 ? "vrai" : "faux" })
    }
}
