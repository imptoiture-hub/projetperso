import Foundation

/// Transforme un arbre de `Balise` en texte de balises indenté et lisible.
/// C'est ce qui est affiché dans l'éditeur avancé et enregistré sur disque.
enum SerialiseurBalises {

    static func serialiser(_ racine: Balise) -> String {
        var sortie = ""
        ecrire(racine, niveau: 0, dans: &sortie)
        return sortie
    }

    private static func ecrire(_ balise: Balise, niveau: Int, dans sortie: inout String) {
        let indentation = String(repeating: "  ", count: niveau)
        let nom = balise.type.rawValue

        // Attributs triés pour un rendu stable (utile pour la sauvegarde/diff).
        let attributs = balise.attributs.keys.sorted().map { clef in
            " \(clef)=\"\(echapper(balise.attributs[clef] ?? ""))\""
        }.joined()

        if balise.enfants.isEmpty {
            sortie += "\(indentation)<\(nom)\(attributs)/>\n"
        } else {
            sortie += "\(indentation)<\(nom)\(attributs)>\n"
            for enfant in balise.enfants {
                ecrire(enfant, niveau: niveau + 1, dans: &sortie)
            }
            sortie += "\(indentation)</\(nom)>\n"
        }
    }

    private static func echapper(_ valeur: String) -> String {
        valeur
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
            .replacingOccurrences(of: "\"", with: "&quot;")
    }
}
