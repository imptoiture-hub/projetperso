// ============================================================================
//  Balises — constructeur d'app sans code (VERSION 1 SEUL FICHIER)
//
//  Pour Swift Playgrounds (iPad) ou Xcode :
//  ouvrez le fichier qui contient @main (ex. « MyApp »), effacez tout,
//  et collez CE fichier entier. Il n'y a qu'un seul @main ici.
// ============================================================================

import SwiftUI
import Combine
import UniformTypeIdentifiers

// MARK: ===================== MODÈLE : la balise =============================

/// Bloc élémentaire de l'app : écran, texte, bouton, variable, condition…
struct Balise: Identifiable, Codable, Hashable {
    var id: UUID
    var type: TypeBalise
    var attributs: [String: String]
    var enfants: [Balise]

    init(id: UUID = UUID(), type: TypeBalise,
         attributs: [String: String] = [:], enfants: [Balise] = []) {
        self.id = id; self.type = type; self.attributs = attributs; self.enfants = enfants
    }

    var enfantsOptionnels: [Balise]? { enfants.isEmpty ? nil : enfants }
}

extension Balise {
    func trouver(_ cible: UUID) -> Balise? {
        if id == cible { return self }
        for e in enfants { if let t = e.trouver(cible) { return t } }
        return nil
    }

    @discardableResult
    mutating func modifier(_ cible: UUID, _ f: (inout Balise) -> Void) -> Bool {
        if id == cible { f(&self); return true }
        for i in enfants.indices where enfants[i].modifier(cible, f) { return true }
        return false
    }

    @discardableResult
    mutating func supprimer(_ cible: UUID) -> Bool {
        if let i = enfants.firstIndex(where: { $0.id == cible }) { enfants.remove(at: i); return true }
        for i in enfants.indices where enfants[i].supprimer(cible) { return true }
        return false
    }

    @discardableResult
    mutating func inserer(_ nouvelle: Balise, dans parent: UUID) -> Bool {
        if id == parent { enfants.append(nouvelle); return true }
        for i in enfants.indices where enfants[i].inserer(nouvelle, dans: parent) { return true }
        return false
    }

    func parent(de cible: UUID) -> UUID? {
        for e in enfants {
            if e.id == cible { return id }
            if let p = e.parent(de: cible) { return p }
        }
        return nil
    }

    @discardableResult
    mutating func deplacer(_ cible: UUID, decalage: Int) -> Bool {
        if let i = enfants.firstIndex(where: { $0.id == cible }) {
            let d = i + decalage
            guard d >= 0, d < enfants.count else { return true }
            enfants.swapAt(i, d); return true
        }
        for i in enfants.indices where enfants[i].deplacer(cible, decalage: decalage) { return true }
        return false
    }
}

// MARK: ===================== CATALOGUE ======================================

enum Categorie: String, CaseIterable, Identifiable {
    case structure, contenu, logique
    var id: String { rawValue }
    var libelle: String {
        switch self {
        case .structure: return "Structure & navigation"
        case .contenu:   return "Contenu"
        case .logique:   return "Données & logique"
        }
    }
    var couleur: Color {
        switch self {
        case .structure: return .blue
        case .contenu:   return .green
        case .logique:   return .orange
        }
    }
}

enum TypeBalise: String, Codable, CaseIterable, Hashable {
    case application, ecran, pile
    case titre, texte, image, bouton, champ, interrupteur, liste, espace
    case etat, condition
}

enum GenreAttribut: Hashable {
    case texte, nombre, booleen, expression, action, couleur
    case choix([String])
}

struct SpecAttribut: Identifiable, Hashable {
    let clef: String; let libelle: String; let genre: GenreAttribut; let defaut: String
    var id: String { clef }
}

struct MetaBalise {
    let libelle: String; let symbole: String; let descriptif: String
    let categorie: Categorie; let accepteEnfants: Bool; let attributs: [SpecAttribut]
}

enum Catalogue {
    static func meta(_ type: TypeBalise) -> MetaBalise {
        switch type {
        case .application:
            return MetaBalise(libelle: "Application", symbole: "app.badge.fill",
                descriptif: "La racine de votre application.",
                categorie: .structure, accepteEnfants: true,
                attributs: [SpecAttribut(clef: "titre", libelle: "Titre de l’app", genre: .texte, defaut: "Mon application")])
        case .ecran:
            return MetaBalise(libelle: "Écran", symbole: "rectangle.portrait.on.rectangle.portrait.fill",
                descriptif: "Une page. On passe d’un écran à l’autre avec l’action « Aller à l’écran ».",
                categorie: .structure, accepteEnfants: true,
                attributs: [SpecAttribut(clef: "nom", libelle: "Nom de l’écran", genre: .texte, defaut: "Écran")])
        case .pile:
            return MetaBalise(libelle: "Pile (groupe)", symbole: "square.stack.3d.up.fill",
                descriptif: "Regroupe des balises, à la verticale ou à l’horizontale.",
                categorie: .structure, accepteEnfants: true,
                attributs: [SpecAttribut(clef: "sens", libelle: "Sens", genre: .choix(["vertical", "horizontal"]), defaut: "vertical")])
        case .titre:
            return MetaBalise(libelle: "Titre", symbole: "textformat.size.larger",
                descriptif: "Un grand texte de titre.",
                categorie: .contenu, accepteEnfants: false,
                attributs: [SpecAttribut(clef: "contenu", libelle: "Texte", genre: .texte, defaut: "Titre")])
        case .texte:
            return MetaBalise(libelle: "Texte", symbole: "text.alignleft",
                descriptif: "Un paragraphe. {nom_de_variable} affiche une valeur en direct.",
                categorie: .contenu, accepteEnfants: false,
                attributs: [
                    SpecAttribut(clef: "contenu", libelle: "Texte", genre: .texte, defaut: "Votre texte"),
                    SpecAttribut(clef: "taille", libelle: "Taille", genre: .choix(["petite", "normale", "grande"]), defaut: "normale"),
                    SpecAttribut(clef: "gras", libelle: "Gras", genre: .booleen, defaut: "faux"),
                    SpecAttribut(clef: "couleur", libelle: "Couleur", genre: .couleur, defaut: "défaut"),
                ])
        case .image:
            return MetaBalise(libelle: "Image (symbole)", symbole: "photo.fill",
                descriptif: "Une icône du système (ex : star.fill, heart.fill, cart.fill).",
                categorie: .contenu, accepteEnfants: false,
                attributs: [
                    SpecAttribut(clef: "systeme", libelle: "Nom du symbole", genre: .texte, defaut: "star.fill"),
                    SpecAttribut(clef: "taille", libelle: "Taille", genre: .nombre, defaut: "48"),
                    SpecAttribut(clef: "couleur", libelle: "Couleur", genre: .couleur, defaut: "défaut"),
                ])
        case .bouton:
            return MetaBalise(libelle: "Bouton", symbole: "hand.tap.fill",
                descriptif: "Déclenche une action au clic : navigation, calcul, variable…",
                categorie: .contenu, accepteEnfants: false,
                attributs: [
                    SpecAttribut(clef: "titre", libelle: "Texte du bouton", genre: .texte, defaut: "Bouton"),
                    SpecAttribut(clef: "action", libelle: "Action", genre: .action, defaut: "rien"),
                ])
        case .champ:
            return MetaBalise(libelle: "Champ de saisie", symbole: "character.cursor.ibeam",
                descriptif: "Une zone de texte enregistrée dans une variable.",
                categorie: .contenu, accepteEnfants: false,
                attributs: [
                    SpecAttribut(clef: "etiquette", libelle: "Étiquette", genre: .texte, defaut: "Étiquette"),
                    SpecAttribut(clef: "variable", libelle: "Variable liée", genre: .texte, defaut: "champ"),
                    SpecAttribut(clef: "indice", libelle: "Texte d’aide", genre: .texte, defaut: "Saisir…"),
                ])
        case .interrupteur:
            return MetaBalise(libelle: "Interrupteur", symbole: "switch.2",
                descriptif: "Un bouton oui/non lié à une variable.",
                categorie: .contenu, accepteEnfants: false,
                attributs: [
                    SpecAttribut(clef: "etiquette", libelle: "Étiquette", genre: .texte, defaut: "Activer"),
                    SpecAttribut(clef: "variable", libelle: "Variable liée", genre: .texte, defaut: "actif"),
                ])
        case .liste:
            return MetaBalise(libelle: "Liste", symbole: "list.bullet",
                descriptif: "Une liste encadrée. Ajoutez des balises à l’intérieur.",
                categorie: .contenu, accepteEnfants: true,
                attributs: [SpecAttribut(clef: "titre", libelle: "Titre", genre: .texte, defaut: "Liste")])
        case .espace:
            return MetaBalise(libelle: "Espace", symbole: "arrow.up.and.down",
                descriptif: "Ajoute de l’espace entre deux balises.",
                categorie: .contenu, accepteEnfants: false, attributs: [])
        case .etat:
            return MetaBalise(libelle: "Variable (état)", symbole: "cylinder.split.1x2.fill",
                descriptif: "Déclare une donnée mémorisée : compteur, prénom, oui/non…",
                categorie: .logique, accepteEnfants: false,
                attributs: [
                    SpecAttribut(clef: "nom", libelle: "Nom", genre: .texte, defaut: "compteur"),
                    SpecAttribut(clef: "valeur", libelle: "Valeur de départ", genre: .texte, defaut: "0"),
                    SpecAttribut(clef: "typeDonnee", libelle: "Type", genre: .choix(["texte", "nombre", "booleen"]), defaut: "nombre"),
                ])
        case .condition:
            return MetaBalise(libelle: "Condition (si…)", symbole: "arrow.triangle.branch",
                descriptif: "Affiche son contenu seulement si la condition est vraie. Ex : compteur != 0",
                categorie: .logique, accepteEnfants: true,
                attributs: [SpecAttribut(clef: "si", libelle: "Condition", genre: .expression, defaut: "actif")])
        }
    }

    static func types(_ c: Categorie) -> [TypeBalise] {
        TypeBalise.allCases.filter { $0 != .application && meta($0).categorie == c }
    }
    static func accepteEnfants(_ t: TypeBalise) -> Bool { meta(t).accepteEnfants }
    static func baliseParDefaut(_ t: TypeBalise) -> Balise {
        var a: [String: String] = [:]
        for s in meta(t).attributs where !s.defaut.isEmpty { a[s.clef] = s.defaut }
        return Balise(type: t, attributs: a)
    }
}

enum Palette {
    static let noms = ["défaut", "rouge", "orange", "jaune", "vert", "bleu", "violet", "rose", "gris"]
    static func couleur(_ nom: String) -> Color {
        switch nom {
        case "rouge":  return .red
        case "orange": return .orange
        case "jaune":  return .yellow
        case "vert":   return .green
        case "bleu":   return .blue
        case "violet": return .purple
        case "rose":   return .pink
        case "gris":   return .gray
        default:       return .primary
        }
    }
}

enum Modeles {
    static func exempleDemo() -> Balise {
        b(.application, ["titre": "Ma première app"], [
            b(.ecran, ["nom": "Accueil"], [
                b(.etat, ["nom": "compteur", "valeur": "0", "typeDonnee": "nombre"]),
                b(.titre, ["contenu": "Bienvenue 👋"]),
                b(.texte, ["contenu": "Vous avez appuyé {compteur} fois.", "taille": "normale"]),
                b(.bouton, ["titre": "Appuyer", "action": "incrementer:compteur"]),
                b(.condition, ["si": "compteur != 0"], [
                    b(.texte, ["contenu": "Bravo, continuez !", "couleur": "vert", "gras": "vrai"]),
                    b(.bouton, ["titre": "Remettre à zéro", "action": "definir:compteur=0"]),
                ]),
                b(.espace),
                b(.bouton, ["titre": "Aller aux réglages", "action": "naviguer:Réglages"]),
            ]),
            b(.ecran, ["nom": "Réglages"], [
                b(.etat, ["nom": "prenom", "valeur": "", "typeDonnee": "texte"]),
                b(.etat, ["nom": "notifications", "valeur": "vrai", "typeDonnee": "booleen"]),
                b(.titre, ["contenu": "Réglages"]),
                b(.champ, ["etiquette": "Votre prénom", "variable": "prenom", "indice": "Ex : Alex"]),
                b(.condition, ["si": "prenom != "], [
                    b(.texte, ["contenu": "Bonjour {prenom} !", "couleur": "bleu", "taille": "grande", "gras": "vrai"]),
                ]),
                b(.interrupteur, ["etiquette": "Activer les notifications", "variable": "notifications"]),
                b(.condition, ["si": "notifications"], [
                    b(.texte, ["contenu": "🔔 Notifications activées.", "couleur": "vert"]),
                ]),
                b(.espace),
                b(.bouton, ["titre": "Retour à l’accueil", "action": "naviguer:Accueil"]),
            ]),
        ])
    }
    static func projetVide() -> Balise {
        b(.application, ["titre": "Nouvelle app"], [
            b(.ecran, ["nom": "Accueil"], [ b(.titre, ["contenu": "Nouvel écran"]) ]),
        ])
    }
    private static func b(_ t: TypeBalise, _ a: [String: String] = [:], _ e: [Balise] = []) -> Balise {
        Balise(type: t, attributs: a, enfants: e)
    }
}

// MARK: ===================== BALISES : texte <-> arbre ======================

enum ErreurBalises: LocalizedError {
    case vide, finInattendue
    case attendu(String), typeInconnu(String)
    case balisesMalAppariees(ouverte: String, fermee: String)
    var errorDescription: String? {
        switch self {
        case .vide: return "Le texte est vide."
        case .finInattendue: return "Fin de texte inattendue : une balise n’est pas fermée."
        case .attendu(let s): return "« \(s) » attendu."
        case .typeInconnu(let n): return "Balise inconnue : « \(n) »."
        case .balisesMalAppariees(let o, let f): return "La balise <\(o)> est fermée par </\(f)>."
        }
    }
}

final class AnalyseurBalises {
    private let cs: [Character]; private var i = 0
    private init(_ t: String) { cs = Array(t) }

    static func analyser(_ texte: String) throws -> Balise {
        let a = AnalyseurBalises(texte)
        a.sauterBlancs()
        guard a.i < a.cs.count else { throw ErreurBalises.vide }
        return try a.lireElement()
    }

    private func lireElement() throws -> Balise {
        sauterBlancs(); try consommer("<")
        let nom = lireNom()
        guard let type = TypeBalise(rawValue: nom) else { throw ErreurBalises.typeInconnu(nom) }
        let attributs = try lireAttributs()
        sauterBlancs()
        guard i < cs.count else { throw ErreurBalises.finInattendue }
        if cs[i] == "/" { i += 1; sauterBlancs(); try consommer(">"); return Balise(type: type, attributs: attributs) }
        try consommer(">")
        var enfants: [Balise] = []
        while true {
            sauterBlancs()
            guard i < cs.count else { throw ErreurBalises.finInattendue }
            if cs[i] == "<" {
                if i + 1 < cs.count, cs[i + 1] == "/" {
                    i += 2; let fermante = lireNom(); sauterBlancs(); try consommer(">")
                    guard fermante == nom else { throw ErreurBalises.balisesMalAppariees(ouverte: nom, fermee: fermante) }
                    break
                }
                enfants.append(try lireElement())
            } else { while i < cs.count, cs[i] != "<" { i += 1 } }
        }
        return Balise(type: type, attributs: attributs, enfants: enfants)
    }

    private func lireAttributs() throws -> [String: String] {
        var d: [String: String] = [:]
        while true {
            sauterBlancs()
            guard i < cs.count else { throw ErreurBalises.finInattendue }
            if cs[i] == ">" || cs[i] == "/" { break }
            let clef = lireNom()
            guard !clef.isEmpty else { throw ErreurBalises.attendu("nom d’attribut") }
            sauterBlancs(); try consommer("=")
            sauterBlancs(); try consommer("\"")
            var v = ""
            while i < cs.count, cs[i] != "\"" { v.append(cs[i]); i += 1 }
            guard i < cs.count else { throw ErreurBalises.finInattendue }
            i += 1
            d[clef] = desechapper(v)
        }
        return d
    }

    private func sauterBlancs() { while i < cs.count, cs[i].isWhitespace { i += 1 } }
    private func lireNom() -> String {
        var n = ""
        while i < cs.count { let c = cs[i]
            if c.isLetter || c.isNumber || c == "_" || c == "-" { n.append(c); i += 1 } else { break } }
        return n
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

enum SerialiseurBalises {
    static func serialiser(_ racine: Balise) -> String {
        var s = ""; ecrire(racine, niveau: 0, dans: &s); return s
    }
    private static func ecrire(_ balise: Balise, niveau: Int, dans s: inout String) {
        let ind = String(repeating: "  ", count: niveau)
        let nom = balise.type.rawValue
        let attrs = balise.attributs.keys.sorted().map { " \($0)=\"\(echapper(balise.attributs[$0] ?? ""))\"" }.joined()
        if balise.enfants.isEmpty { s += "\(ind)<\(nom)\(attrs)/>\n" }
        else {
            s += "\(ind)<\(nom)\(attrs)>\n"
            for e in balise.enfants { ecrire(e, niveau: niveau + 1, dans: &s) }
            s += "\(ind)</\(nom)>\n"
        }
    }
    private static func echapper(_ v: String) -> String {
        v.replacingOccurrences(of: "&", with: "&amp;")
         .replacingOccurrences(of: "<", with: "&lt;")
         .replacingOccurrences(of: ">", with: "&gt;")
         .replacingOccurrences(of: "\"", with: "&quot;")
    }
}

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
        guard let url, let t = try? String(contentsOf: url, encoding: .utf8),
              let r = try? AnalyseurBalises.analyser(t) else { return nil }
        return r
    }
}

// MARK: ===================== PROJET (état partagé) ==========================

final class Projet: ObservableObject {
    @Published var racine: Balise
    @Published var selection: UUID?
    @Published var modeAvance: Bool = false   // éditeur de balises masqué par défaut

    init() { self.racine = StockageLocal.charger() ?? Modeles.exempleDemo() }

    func balise(_ id: UUID) -> Balise? { racine.trouver(id) }
    func modifier(_ id: UUID, _ f: (inout Balise) -> Void) { racine.modifier(id, f) }
    func supprimer(_ id: UUID) {
        guard id != racine.id else { return }
        racine.supprimer(id); if selection == id { selection = nil }
    }
    func deplacer(_ id: UUID, _ decalage: Int) { racine.deplacer(id, decalage: decalage) }

    func ajouter(_ type: TypeBalise) {
        let n = Catalogue.baliseParDefaut(type)
        if type == .ecran { racine.enfants.append(n) }
        else { racine.inserer(n, dans: conteneurCible()) }
        selection = n.id
    }

    func conteneurCible() -> UUID {
        if let sel = selection, let b = balise(sel) {
            if Catalogue.accepteEnfants(b.type) { return sel }
            if let p = racine.parent(de: sel) { return p }
        }
        if let e = racine.enfants.first(where: { $0.type == .ecran }) { return e.id }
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

// MARK: ===================== MOTEUR (exécution) =============================

final class MoteurExecution: ObservableObject {
    @Published var variables: [String: String] = [:]
    @Published var ecranActuel: String = ""

    func demarrer(depuis racine: Balise) {
        variables = [:]; collecterEtats(racine)
        ecranActuel = premierEcran(racine) ?? ""
    }
    private func collecterEtats(_ b: Balise) {
        if b.type == .etat, let nom = b.attributs["nom"], !nom.isEmpty {
            variables[nom] = b.attributs["valeur"] ?? ""
        }
        for e in b.enfants { collecterEtats(e) }
    }
    private func premierEcran(_ r: Balise) -> String? {
        r.enfants.first { $0.type == .ecran }?.attributs["nom"]
    }

    func lire(_ nom: String) -> String { variables[nom.trimmingCharacters(in: .whitespaces)] ?? "" }
    private func entier(_ nom: String) -> Int { Int(lire(nom)) ?? 0 }
    func verite(_ nom: String) -> Bool {
        let v = lire(nom).lowercased()
        return !(v.isEmpty || v == "faux" || v == "non" || v == "0" || v == "false")
    }

    func executer(_ action: String) {
        let t = action.trimmingCharacters(in: .whitespaces)
        guard !t.isEmpty, t != "rien" else { return }
        let verbe: String, param: String
        if let s = t.firstIndex(of: ":") { verbe = String(t[..<s]); param = String(t[t.index(after: s)...]) }
        else { verbe = t; param = "" }
        let cle = param.trimmingCharacters(in: .whitespaces)
        switch verbe {
        case "naviguer":    ecranActuel = cle
        case "incrementer": variables[cle] = String(entier(cle) + 1)
        case "decrementer": variables[cle] = String(entier(cle) - 1)
        case "basculer":    variables[cle] = verite(cle) ? "faux" : "vrai"
        case "definir":
            let kv = param.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            if kv.count == 2 { variables[kv[0].trimmingCharacters(in: .whitespaces)] = interpoler(String(kv[1])) }
        default: break
        }
    }

    func interpoler(_ texte: String) -> String {
        var r = ""; var i = texte.startIndex
        while i < texte.endIndex {
            if texte[i] == "{", let f = texte[i...].firstIndex(of: "}") {
                r += lire(String(texte[texte.index(after: i)..<f]))
                i = texte.index(after: f)
            } else { r.append(texte[i]); i = texte.index(after: i) }
        }
        return r
    }

    func evaluer(_ expression: String) -> Bool {
        let e = expression.trimmingCharacters(in: .whitespacesAndNewlines)
        if e.isEmpty { return true }
        if let p = e.range(of: "!=") {
            return lire(String(e[..<p.lowerBound]).trimmingCharacters(in: .whitespaces))
                != interpoler(String(e[p.upperBound...]).trimmingCharacters(in: .whitespaces))
        }
        if let p = e.range(of: "==") {
            return lire(String(e[..<p.lowerBound]).trimmingCharacters(in: .whitespaces))
                == interpoler(String(e[p.upperBound...]).trimmingCharacters(in: .whitespaces))
        }
        if e.hasPrefix("!") { return !verite(String(e.dropFirst())) }
        return verite(e)
    }

    func liaisonTexte(_ nom: String) -> Binding<String> {
        Binding(get: { self.variables[nom] ?? "" }, set: { self.variables[nom] = $0 })
    }
    func liaisonBool(_ nom: String) -> Binding<Bool> {
        Binding(get: { self.verite(nom) }, set: { self.variables[nom] = $0 ? "vrai" : "faux" })
    }
}

// MARK: ===================== APERÇU (rendu vivant) ==========================

struct RenduBalise: View {
    let balise: Balise
    @EnvironmentObject private var moteur: MoteurExecution
    var body: some View { contenu }

    @ViewBuilder private var contenu: some View {
        switch balise.type {
        case .titre:
            Text(moteur.interpoler(attr("contenu", "Titre"))).font(.title2).bold()
                .frame(maxWidth: .infinity, alignment: .leading)
        case .texte:
            Text(moteur.interpoler(attr("contenu", "")))
                .font(police).fontWeight(booleen("gras") ? .bold : .regular)
                .foregroundStyle(Palette.couleur(attr("couleur", "défaut")))
                .frame(maxWidth: .infinity, alignment: .leading)
        case .image:
            Image(systemName: attr("systeme", "star.fill"))
                .font(.system(size: nombre("taille", 48))).foregroundStyle(couleurImage)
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
            }.frame(maxWidth: .infinity, alignment: .leading)
        case .interrupteur:
            Toggle(attr("etiquette", "Activer"), isOn: moteur.liaisonBool(attr("variable", "actif")))
        case .espace:
            Spacer(minLength: 12)
        case .pile:
            pile
        case .liste:
            VStack(alignment: .leading, spacing: 6) {
                if !attr("titre", "").isEmpty { Text(attr("titre", "")).font(.headline) }
                ForEach(balise.enfants) { e in
                    RenduBalise(balise: e).padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.quaternary, in: RoundedRectangle(cornerRadius: 10))
                }
            }
        case .condition:
            if moteur.evaluer(attr("si", "")) { ForEach(balise.enfants) { RenduBalise(balise: $0) } }
        case .application, .ecran, .etat:
            EmptyView()
        }
    }

    @ViewBuilder private var pile: some View {
        if attr("sens", "vertical") == "horizontal" {
            HStack(alignment: .center, spacing: 10) { ForEach(balise.enfants) { RenduBalise(balise: $0) } }
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            VStack(alignment: .leading, spacing: 10) { ForEach(balise.enfants) { RenduBalise(balise: $0) } }
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    private func attr(_ k: String, _ d: String) -> String { balise.attributs[k] ?? d }
    private func booleen(_ k: String) -> Bool { (balise.attributs[k] ?? "") == "vrai" }
    private func nombre(_ k: String, _ d: Double) -> Double { Double(balise.attributs[k] ?? "") ?? d }
    private var police: Font {
        switch attr("taille", "normale") {
        case "petite": return .callout
        case "grande": return .title3
        default:       return .body
        }
    }
    private var couleurImage: Color {
        let n = attr("couleur", "défaut"); return n == "défaut" ? .accentColor : Palette.couleur(n)
    }
}

struct VueApercu: View {
    let racine: Balise
    @StateObject private var moteur = MoteurExecution()
    private var ecrans: [Balise] { racine.enfants.filter { $0.type == .ecran } }
    private var ecranActuel: Balise? {
        ecrans.first { $0.attributs["nom"] == moteur.ecranActuel } ?? ecrans.first
    }

    var body: some View {
        VStack(spacing: 0) {
            enTete; Divider(); contenu
        }
        .environmentObject(moteur)
        .onAppear { if moteur.ecranActuel.isEmpty { moteur.demarrer(depuis: racine) } }
    }

    @ViewBuilder private var contenu: some View {
        if let ecran = ecranActuel {
            ScrollView {
                VStack(alignment: .leading, spacing: 12) { ForEach(ecran.enfants) { RenduBalise(balise: $0) } }
                    .frame(maxWidth: .infinity, alignment: .leading).padding()
            }
        } else {
            VStack(spacing: 12) {
                Image(systemName: "rectangle.on.rectangle.slash").font(.largeTitle).foregroundStyle(.secondary)
                Text("Ajoutez un écran dans l’onglet Construire pour voir votre app ici.")
                    .multilineTextAlignment(.center).foregroundStyle(.secondary)
            }.padding().frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    private var enTete: some View {
        HStack {
            if ecrans.count > 1 {
                Menu {
                    ForEach(ecrans) { e in
                        let nom = e.attributs["nom"] ?? "Écran"
                        Button(nom) { moteur.ecranActuel = nom }
                    }
                } label: {
                    Label(moteur.ecranActuel.isEmpty ? "Écran" : moteur.ecranActuel, systemImage: "rectangle.on.rectangle")
                }
            } else {
                Label(ecranActuel?.attributs["nom"] ?? "Aperçu", systemImage: "rectangle.on.rectangle")
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Button { moteur.demarrer(depuis: racine) } label: { Label("Redémarrer", systemImage: "arrow.clockwise") }
        }.padding(.horizontal).padding(.vertical, 8)
    }
}

// MARK: ===================== CONSTRUCTEUR (sans code) =======================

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
                        LigneBalise(balise: balise,
                                    selectionne: projet.selection == balise.id,
                                    surSelection: { projet.selection = balise.id },
                                    surModifier: { projet.selection = balise.id; idInspecte = balise.id })
                    }
                } footer: {
                    Label("La prochaine balise ira dans : \(projet.nomConteneurCible())", systemImage: "plus.circle").font(.caption)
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
            .sheet(isPresented: Binding(get: { idInspecte != nil }, set: { if !$0 { idInspecte = nil } })) {
                if let id = idInspecte {
                    NavigationStack { VueInspecteur(id: id, surFermeture: { idInspecte = nil }) }
                        .presentationDetents([.medium, .large])
                }
            }
            .fileExporter(isPresented: $exportPresente, document: TexteDocument(projet.texteBalises()),
                          contentType: .plainText, defaultFilename: "mon-app.balises") { _ in }
            .fileImporter(isPresented: $importPresente, allowedContentTypes: [.plainText, .xml, .data],
                          allowsMultipleSelection: false) { r in importerFichier(r) }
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
        } label: { Label("Options", systemImage: "ellipsis.circle") }
    }

    private func importerFichier(_ resultat: Result<[URL], Error>) {
        guard case .success(let urls) = resultat, let url = urls.first else { return }
        let acces = url.startAccessingSecurityScopedResource()
        defer { if acces { url.stopAccessingSecurityScopedResource() } }
        if let texte = try? String(contentsOf: url, encoding: .utf8) { try? projet.importer(texte) }
    }
}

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
                        .foregroundStyle(Catalogue.meta(balise.type).categorie.couleur).frame(width: 24)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(Catalogue.meta(balise.type).libelle)
                        if let resume { Text(resume).font(.caption).foregroundStyle(.secondary).lineLimit(1) }
                    }
                    Spacer(minLength: 0)
                }.contentShape(Rectangle())
            }.buttonStyle(.plain)
            Button(action: surModifier) { Image(systemName: "slider.horizontal.3") }
                .buttonStyle(.borderless).foregroundStyle(.tint)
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
                                    Image(systemName: meta.symbole).foregroundStyle(categorie.couleur).frame(width: 30)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(meta.libelle).foregroundStyle(.primary)
                                        Text(meta.descriptif).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer(minLength: 0)
                                }.contentShape(Rectangle())
                            }.buttonStyle(.plain)
                        }
                    }
                }
            }
            .navigationTitle("Palette de balises")
            .toolbar { ToolbarItem(placement: .primaryAction) { Button("Fermer") { dismiss() } } }
        }
    }
}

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
                    Section("Réglages") { ForEach(meta.attributs) { spec in EditeurAttribut(id: id, spec: spec) } }
                }
                Section("Position") {
                    Button { projet.deplacer(id, -1) } label: { Label("Monter", systemImage: "arrow.up") }
                    Button { projet.deplacer(id, 1) } label: { Label("Descendre", systemImage: "arrow.down") }
                    if meta.accepteEnfants {
                        Text("Cette balise peut en contenir d’autres. Fermez, gardez-la sélectionnée, puis « + » pour ajouter à l’intérieur.")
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
            } else { Text("Cette balise n’existe plus.").foregroundStyle(.secondary) }
        }
        .navigationTitle("Modifier")
        .toolbar { ToolbarItem(placement: .primaryAction) { Button("OK") { surFermeture() } } }
        .onAppear { projet.selection = id }
    }
}

struct EditeurAttribut: View {
    @EnvironmentObject var projet: Projet
    let id: UUID
    let spec: SpecAttribut

    private var liaison: Binding<String> {
        Binding(get: { projet.balise(id)?.attributs[spec.clef] ?? spec.defaut },
                set: { v in projet.modifier(id) { $0.attributs[spec.clef] = v } })
    }

    var body: some View {
        switch spec.genre {
        case .texte, .nombre, .expression:
            VStack(alignment: .leading, spacing: 4) {
                Text(spec.libelle).font(.caption).foregroundStyle(.secondary)
                TextField(spec.libelle, text: liaison).textFieldStyle(.roundedBorder)
            }
        case .booleen:
            Toggle(spec.libelle, isOn: Binding(get: { liaison.wrappedValue == "vrai" },
                                               set: { liaison.wrappedValue = $0 ? "vrai" : "faux" }))
        case .choix(let options):
            Picker(spec.libelle, selection: liaison) { ForEach(options, id: \.self) { Text($0.capitalized).tag($0) } }
        case .couleur:
            Picker(spec.libelle, selection: liaison) {
                ForEach(Palette.noms, id: \.self) { nom in
                    Label { Text(nom.capitalized) } icon: { Circle().fill(Palette.couleur(nom)).frame(width: 14, height: 14) }.tag(nom)
                }
            }
        case .action:
            EditeurAction(valeur: liaison)
        }
    }
}

struct EditeurAction: View {
    @Binding var valeur: String
    private struct Verbe { let cle, libelle, invite: String; let aParametre: Bool }
    private let verbes: [Verbe] = [
        Verbe(cle: "rien",        libelle: "Ne rien faire",              invite: "",                   aParametre: false),
        Verbe(cle: "naviguer",    libelle: "Aller à l’écran",           invite: "Nom de l’écran",     aParametre: true),
        Verbe(cle: "incrementer", libelle: "Ajouter 1 à la variable",   invite: "Nom de la variable", aParametre: true),
        Verbe(cle: "decrementer", libelle: "Retirer 1 à la variable",   invite: "Nom de la variable", aParametre: true),
        Verbe(cle: "basculer",    libelle: "Inverser (oui / non)",      invite: "Nom de la variable", aParametre: true),
        Verbe(cle: "definir",     libelle: "Définir variable = valeur", invite: "variable=valeur",    aParametre: true),
    ]

    var body: some View {
        let courant = decouper(valeur)
        VStack(alignment: .leading, spacing: 8) {
            Text("Action au clic").font(.caption).foregroundStyle(.secondary)
            Picker("Action", selection: Binding(get: { courant.verbe },
                                                set: { n in valeur = recomposer(n, courant.param) })) {
                ForEach(verbes, id: \.cle) { Text($0.libelle).tag($0.cle) }
            }.pickerStyle(.menu)
            if let def = verbes.first(where: { $0.cle == courant.verbe }), def.aParametre {
                TextField(def.invite, text: Binding(get: { courant.param },
                                                    set: { p in valeur = recomposer(courant.verbe, p) }))
                    .textFieldStyle(.roundedBorder)
            }
        }
    }

    private func decouper(_ v: String) -> (verbe: String, param: String) {
        let t = v.trimmingCharacters(in: .whitespaces)
        guard let s = t.firstIndex(of: ":") else { return (t.isEmpty ? "rien" : t, "") }
        return (String(t[..<s]), String(t[t.index(after: s)...]))
    }
    private func recomposer(_ verbe: String, _ param: String) -> String {
        (verbe == "rien" || param.isEmpty) ? verbe : "\(verbe):\(param)"
    }
}

struct VueEditeurCode: View {
    @EnvironmentObject var projet: Projet
    @State private var texte: String = ""
    @State private var message: String?
    @State private var estErreur = false

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 8) {
                if let message {
                    Text(message).font(.caption).foregroundStyle(estErreur ? .red : .green).padding(.horizontal)
                }
                TextEditor(text: $texte)
                    .font(.system(.body, design: .monospaced)).autocorrectionDisabled(true)
                    .padding(6).background(RoundedRectangle(cornerRadius: 8).stroke(.secondary.opacity(0.3)))
                    .padding(.horizontal)
                Text("Décrivez votre app avec des balises, puis « Appliquer ».\nExemple : <bouton titre=\"Suivant\" action=\"naviguer:Accueil\"/>")
                    .font(.caption).foregroundStyle(.secondary).padding(.horizontal).padding(.bottom, 8)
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
        do { try projet.importer(texte); message = "Aperçu mis à jour ✓"; estErreur = false }
        catch { message = "Erreur : \(error.localizedDescription)"; estErreur = true }
    }
}

// MARK: ===================== DOCUMENT + APP (@main) =========================

struct TexteDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.plainText] }
    var texte: String
    init(_ texte: String) { self.texte = texte }
    init(configuration: ReadConfiguration) throws {
        if let d = configuration.file.regularFileContents, let s = String(data: d, encoding: .utf8) { texte = s }
        else { texte = "" }
    }
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        FileWrapper(regularFileWithContents: Data(texte.utf8))
    }
}

struct VuePrincipale: View {
    @EnvironmentObject var projet: Projet
    var body: some View {
        TabView {
            VueArborescence().tabItem { Label("Construire", systemImage: "hammer.fill") }
            VueApercu(racine: projet.racine).tabItem { Label("Aperçu", systemImage: "play.circle.fill") }
            if projet.modeAvance {
                VueEditeurCode().tabItem { Label("Balises", systemImage: "chevron.left.forwardslash.chevron.right") }
            }
        }
        .onChange(of: projet.racine) { nouvelle in StockageLocal.enregistrer(nouvelle) }
    }
}

@main
struct BalisesBuilderApp: App {
    @StateObject private var projet = Projet()
    var body: some Scene {
        WindowGroup { VuePrincipale().environmentObject(projet) }
    }
}
