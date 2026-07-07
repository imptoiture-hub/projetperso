import Foundation

/// Erreurs d'analyse présentées en clair au client dans l'éditeur de balises.
enum ErreurBalises: LocalizedError {
    case vide
    case finInattendue
    case attendu(String)
    case typeInconnu(String)
    case balisesMalAppariees(ouverte: String, fermee: String)

    var errorDescription: String? {
        switch self {
        case .vide:
            return "Le texte est vide."
        case .finInattendue:
            return "Fin de texte inattendue : une balise n’est pas fermée."
        case .attendu(let symbole):
            return "« \(symbole) » attendu."
        case .typeInconnu(let nom):
            return "Balise inconnue : « \(nom) »."
        case .balisesMalAppariees(let ouverte, let fermee):
            return "La balise <\(ouverte)> est fermée par </\(fermee)>."
        }
    }
}

/// Transforme un texte de balises (type XML simplifié) en arbre de `Balise`.
///
/// Grammaire volontairement simple : des éléments `<nom attribut="valeur">…</nom>`
/// ou auto-fermants `<nom .../>`. Le texte libre entre balises est ignoré ;
/// tout le contenu passe par des attributs.
final class AnalyseurBalises {

    private let cs: [Character]
    private var i = 0

    private init(_ texte: String) {
        self.cs = Array(texte)
    }

    static func analyser(_ texte: String) throws -> Balise {
        let analyseur = AnalyseurBalises(texte)
        analyseur.sauterBlancs()
        guard analyseur.i < analyseur.cs.count else { throw ErreurBalises.vide }
        return try analyseur.lireElement()
    }

    // MARK: - Analyse récursive

    private func lireElement() throws -> Balise {
        sauterBlancs()
        try consommer("<")
        let nom = lireNom()
        guard let type = TypeBalise(rawValue: nom) else { throw ErreurBalises.typeInconnu(nom) }

        let attributs = try lireAttributs()
        sauterBlancs()
        guard i < cs.count else { throw ErreurBalises.finInattendue }

        // Balise auto-fermante : <nom .../>
        if cs[i] == "/" {
            i += 1
            sauterBlancs()
            try consommer(">")
            return Balise(type: type, attributs: attributs)
        }

        try consommer(">")

        // Contenu : enfants jusqu'à la balise fermante </nom>
        var enfants: [Balise] = []
        while true {
            sauterBlancs()
            guard i < cs.count else { throw ErreurBalises.finInattendue }

            if cs[i] == "<" {
                if i + 1 < cs.count, cs[i + 1] == "/" {
                    i += 2
                    let fermante = lireNom()
                    sauterBlancs()
                    try consommer(">")
                    guard fermante == nom else {
                        throw ErreurBalises.balisesMalAppariees(ouverte: nom, fermee: fermante)
                    }
                    break
                }
                enfants.append(try lireElement())
            } else {
                // Texte libre entre balises : ignoré.
                while i < cs.count, cs[i] != "<" { i += 1 }
            }
        }
        return Balise(type: type, attributs: attributs, enfants: enfants)
    }

    private func lireAttributs() throws -> [String: String] {
        var attributs: [String: String] = [:]
        while true {
            sauterBlancs()
            guard i < cs.count else { throw ErreurBalises.finInattendue }
            if cs[i] == ">" || cs[i] == "/" { break }

            let clef = lireNom()
            guard !clef.isEmpty else { throw ErreurBalises.attendu("nom d’attribut") }
            sauterBlancs()
            try consommer("=")
            sauterBlancs()
            try consommer("\"")

            var valeur = ""
            while i < cs.count, cs[i] != "\"" {
                valeur.append(cs[i])
                i += 1
            }
            guard i < cs.count else { throw ErreurBalises.finInattendue }
            i += 1 // guillemet fermant
            attributs[clef] = desechapper(valeur)
        }
        return attributs
    }

    // MARK: - Outils bas niveau

    private func sauterBlancs() {
        while i < cs.count, cs[i].isWhitespace { i += 1 }
    }

    private func lireNom() -> String {
        var nom = ""
        while i < cs.count {
            let c = cs[i]
            if c.isLetter || c.isNumber || c == "_" || c == "-" {
                nom.append(c)
                i += 1
            } else {
                break
            }
        }
        return nom
    }

    private func consommer(_ car: Character) throws {
        guard i < cs.count, cs[i] == car else { throw ErreurBalises.attendu(String(car)) }
        i += 1
    }

    private func desechapper(_ valeur: String) -> String {
        valeur
            .replacingOccurrences(of: "&lt;", with: "<")
            .replacingOccurrences(of: "&gt;", with: ">")
            .replacingOccurrences(of: "&quot;", with: "\"")
            .replacingOccurrences(of: "&apos;", with: "'")
            .replacingOccurrences(of: "&#39;", with: "'")
            .replacingOccurrences(of: "&amp;", with: "&")
    }
}
