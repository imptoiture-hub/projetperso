import SwiftUI
import Combine

// ============================================================================
//  Projet.swift
//  L'état partagé de l'éditeur + la lecture/écriture du format « balises »
//  (analyseur, sérialiseur) + la sauvegarde automatique.
// ============================================================================

// MARK: - Erreurs d'analyse

enum ErreurBalises: LocalizedError {
    case vide
    case finInattendue
    case attendu(String)
    case typeInconnu(String)
    case balisesMalAppariees(ouverte: String, fermee: String)

    var errorDescription: String? {
        switch self {
        case .vide:                       return "Le texte est vide."
        case .finInattendue:              return "Fin de texte inattendue : une balise n’est pas fermée."
        case .attendu(let symbole):       return "« \(symbole) » attendu."
        case .typeInconnu(let nom):       return "Balise inconnue : « \(nom) »."
        case .balisesMalAppariees(let o, let f): return "La balise <\(o)> est fermée par </\(f)>."
        }
    }
}

// MARK: - Analyseur : texte → arbre de balises

/// Grammaire simple, façon XML : `<nom attribut="valeur">…</nom>` ou auto-fermant
/// `<nom .../>`. Le texte libre entre balises est ignoré.
final class AnalyseurBalises {
    private let cs: [Character]
    private var i = 0

    private init(_ texte: String) { self.cs = Array(texte) }

    static func analyser(_ texte: String) throws -> Balise {
        let a = AnalyseurBalises(texte)
        a.sauterBlancs()
        guard a.i < a.cs.count else { throw ErreurBalises.vide }
        return try a.lireElement()
    }

    private func lireElement() throws -> Balise {
        sauterBlancs()
        try consommer("<")
        let nom = lireNom()
        guard let type = TypeBalise(rawValue: nom) else { throw ErreurBalises.typeInconnu(nom) }

        let attributs = try lireAttributs()
        sauterBlancs()
        guard i < cs.count else { throw ErreurBalises.finInattendue }

        if cs[i] == "/" {                    // auto-fermante
            i += 1
            sauterBlancs()
            try consommer(">")
            return Balise(type: type, attributs: attributs)
        }
        try consommer(">")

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
                while i < cs.count, cs[i] != "<" { i += 1 }   // texte libre ignoré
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
            sauterBlancs(); try consommer("=")
            sauterBlancs(); try consommer("\"")

            var valeur = ""
            while i < cs.count, cs[i] != "\"" { valeur.append(cs[i]); i += 1 }
            guard i < cs.count else { throw ErreurBalises.finInattendue }
            i += 1
            attributs[clef] = desechapper(valeur)
        }
        return attributs
    }

    private func sauterBlancs() { while i < cs.count, cs[i].isWhitespace { i += 1 } }

    private func lireNom() -> String {
        var nom = ""
        while i < cs.count {
            let c = cs[i]
            if c.isLetter || c.isNumber || c == "_" || c == "-" { nom.append(c); i += 1 } else { break }
        }
        return nom
    }

    private func consommer(_ car: Character) throws {
        guard i < cs.count, cs[i] == car else { throw ErreurBalises.attendu(String(car)) }
        i += 1
    }

    private func desechapper(_ v: String) -> String {
        v.replacingOccurrences(of: "&lt;", with: "<")
         .replacingOccurrences(of: "&gt;", with: ">")
         .replacingOccurrences(of: "&quot;", with: "\"")
         .replacingOccurrences(of: "&apos;", with: "'")
         .replacingOccurrences(of: "&#39;", with: "'")
         .replacingOccurrences(of: "&amp;", with: "&")
    }
}

// MARK: - Sérialiseur : arbre de balises → texte

enum SerialiseurBalises {

    static func serialiser(_ racine: Balise) -> String {
        var sortie = ""
        ecrire(racine, niveau: 0, dans: &sortie)
        return sortie
    }

    private static func ecrire(_ balise: Balise, niveau: Int, dans sortie: inout String) {
        let indentation = String(repeating: "  ", count: niveau)
        let nom = balise.type.rawValue
        let attributs = balise.attributs.keys.sorted().map { clef in
            " \(clef)=\"\(echapper(balise.attributs[clef] ?? ""))\""
        }.joined()

        if balise.enfants.isEmpty {
            sortie += "\(indentation)<\(nom)\(attributs)/>\n"
        } else {
            sortie += "\(indentation)<\(nom)\(attributs)>\n"
            for enfant in balise.enfants { ecrire(enfant, niveau: niveau + 1, dans: &sortie) }
            sortie += "\(indentation)</\(nom)>\n"
        }
    }

    private static func echapper(_ v: String) -> String {
        v.replacingOccurrences(of: "&", with: "&amp;")
         .replacingOccurrences(of: "<", with: "&lt;")
         .replacingOccurrences(of: ">", with: "&gt;")
         .replacingOccurrences(of: "\"", with: "&quot;")
    }
}

// MARK: - Sauvegarde automatique locale

enum StockageLocal {
    private static var url: URL? {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
            .first?.appendingPathComponent("projet-en-cours.balises")
    }

    static func enregistrer(_ racine: Balise) {
        guard let url else { return }
        try? SerialiseurBalises.serialiser(racine).write(to: url, atomically: true, encoding: .utf8)
    }

    static func charger() -> Balise? {
        guard let url,
              let texte = try? String(contentsOf: url, encoding: .utf8),
              let racine = try? AnalyseurBalises.analyser(texte)
        else { return nil }
        return racine
    }
}

// MARK: - Projet : la seule source de vérité

final class Projet: ObservableObject {
    @Published var racine: Balise
    @Published var selection: UUID?

    /// Faux par défaut : l'éditeur de balises (le « code ») reste masqué tant que
    /// le client ne l'active pas.
    @Published var modeAvance: Bool = false

    init() {
        self.racine = StockageLocal.charger() ?? Modeles.exempleDemo()
    }

    func balise(_ id: UUID) -> Balise? { racine.trouver(id) }

    func modifier(_ id: UUID, _ transformation: (inout Balise) -> Void) {
        racine.modifier(id, transformation)
    }

    func supprimer(_ id: UUID) {
        guard id != racine.id else { return }
        racine.supprimer(id)
        if selection == id { selection = nil }
    }

    func deplacer(_ id: UUID, _ decalage: Int) {
        racine.deplacer(id, decalage: decalage)
    }

    func ajouter(_ type: TypeBalise) {
        let nouvelle = Catalogue.baliseParDefaut(type)
        if type == .ecran {
            racine.enfants.append(nouvelle)     // un écran va toujours dans l'app
        } else {
            racine.inserer(nouvelle, dans: conteneurCible())
        }
        selection = nouvelle.id
    }

    /// Où la prochaine balise sera insérée.
    func conteneurCible() -> UUID {
        if let sel = selection, let b = balise(sel) {
            if Catalogue.accepteEnfants(b.type) { return sel }
            if let parent = racine.parent(de: sel) { return parent }
        }
        if let premierEcran = racine.enfants.first(where: { $0.type == .ecran }) { return premierEcran.id }
        return racine.id
    }

    func nomConteneurCible() -> String {
        guard let b = balise(conteneurCible()) else { return "?" }
        return b.attributs["nom"] ?? b.attributs["titre"] ?? Catalogue.meta(b.type).libelle
    }

    func nouveauProjet() { racine = Modeles.projetVide(); selection = nil }
    func chargerExemple() { racine = Modeles.exempleDemo(); selection = nil }
    func importer(_ texte: String) throws { racine = try AnalyseurBalises.analyser(texte); selection = nil }
    func texteBalises() -> String { SerialiseurBalises.serialiser(racine) }
}
