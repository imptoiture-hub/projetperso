import SwiftUI

// ============================================================================
//  Modele.swift
//  Le cœur des données : la balise, le catalogue des types, les couleurs et
//  le projet d'exemple. Rien d'interface ici.
// ============================================================================

// MARK: - Balise (le bloc de construction)

/// Une **balise** est le bloc élémentaire d'une application : écran, texte,
/// bouton, variable, condition… Elle a un `type`, des `attributs` et, pour les
/// conteneurs, des `enfants`. L'application entière est un arbre de balises.
struct Balise: Identifiable, Codable, Hashable {
    var id: UUID
    var type: TypeBalise
    var attributs: [String: String]
    var enfants: [Balise]

    init(id: UUID = UUID(),
         type: TypeBalise,
         attributs: [String: String] = [:],
         enfants: [Balise] = []) {
        self.id = id
        self.type = type
        self.attributs = attributs
        self.enfants = enfants
    }

    /// Utilisé par `OutlineGroup` : `nil` = pas de flèche de dépliage.
    var enfantsOptionnels: [Balise]? { enfants.isEmpty ? nil : enfants }
}

extension Balise {

    func trouver(_ cible: UUID) -> Balise? {
        if id == cible { return self }
        for enfant in enfants {
            if let trouvee = enfant.trouver(cible) { return trouvee }
        }
        return nil
    }

    @discardableResult
    mutating func modifier(_ cible: UUID, _ transformation: (inout Balise) -> Void) -> Bool {
        if id == cible {
            transformation(&self)
            return true
        }
        for index in enfants.indices where enfants[index].modifier(cible, transformation) {
            return true
        }
        return false
    }

    @discardableResult
    mutating func supprimer(_ cible: UUID) -> Bool {
        if let index = enfants.firstIndex(where: { $0.id == cible }) {
            enfants.remove(at: index)
            return true
        }
        for index in enfants.indices where enfants[index].supprimer(cible) {
            return true
        }
        return false
    }

    @discardableResult
    mutating func inserer(_ nouvelle: Balise, dans parent: UUID) -> Bool {
        if id == parent {
            enfants.append(nouvelle)
            return true
        }
        for index in enfants.indices where enfants[index].inserer(nouvelle, dans: parent) {
            return true
        }
        return false
    }

    func parent(de cible: UUID) -> UUID? {
        for enfant in enfants {
            if enfant.id == cible { return id }
            if let trouve = enfant.parent(de: cible) { return trouve }
        }
        return nil
    }

    @discardableResult
    mutating func deplacer(_ cible: UUID, decalage: Int) -> Bool {
        if let index = enfants.firstIndex(where: { $0.id == cible }) {
            let destination = index + decalage
            guard destination >= 0, destination < enfants.count else { return true }
            enfants.swapAt(index, destination)
            return true
        }
        for index in enfants.indices where enfants[index].deplacer(cible, decalage: decalage) {
            return true
        }
        return false
    }
}

// MARK: - Catégories et types de balises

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

/// Le catalogue des balises. La valeur brute sert de nom dans le format texte.
enum TypeBalise: String, Codable, CaseIterable, Hashable {
    case application, ecran, pile                       // Structure
    case titre, texte, image, bouton, champ, interrupteur, liste, espace  // Contenu
    case etat, condition                                // Données & logique
}

// MARK: - Description des attributs (pilote l'inspecteur)

enum GenreAttribut: Hashable {
    case texte, nombre, booleen, expression, action, couleur
    case choix([String])
}

struct SpecAttribut: Identifiable, Hashable {
    let clef: String
    let libelle: String
    let genre: GenreAttribut
    let defaut: String
    var id: String { clef }
}

struct MetaBalise {
    let libelle: String
    let symbole: String
    let descriptif: String
    let categorie: Categorie
    let accepteEnfants: Bool
    let attributs: [SpecAttribut]
}

// MARK: - Le catalogue central (palette + inspecteur + aperçu)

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
                descriptif: "Une page de l’application. On passe d’un écran à l’autre avec l’action « Aller à l’écran ».",
                categorie: .structure, accepteEnfants: true,
                attributs: [SpecAttribut(clef: "nom", libelle: "Nom de l’écran", genre: .texte, defaut: "Écran")])

        case .pile:
            return MetaBalise(libelle: "Pile (groupe)", symbole: "square.stack.3d.up.fill",
                descriptif: "Regroupe plusieurs balises, à la verticale ou à l’horizontale.",
                categorie: .structure, accepteEnfants: true,
                attributs: [SpecAttribut(clef: "sens", libelle: "Sens", genre: .choix(["vertical", "horizontal"]), defaut: "vertical")])

        case .titre:
            return MetaBalise(libelle: "Titre", symbole: "textformat.size.larger",
                descriptif: "Un grand texte de titre.",
                categorie: .contenu, accepteEnfants: false,
                attributs: [SpecAttribut(clef: "contenu", libelle: "Texte", genre: .texte, defaut: "Titre")])

        case .texte:
            return MetaBalise(libelle: "Texte", symbole: "text.alignleft",
                descriptif: "Un paragraphe. Écrivez {nom_de_variable} pour afficher une valeur en direct.",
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
                descriptif: "Déclenche une action au clic : navigation, calcul, changement de variable…",
                categorie: .contenu, accepteEnfants: false,
                attributs: [
                    SpecAttribut(clef: "titre", libelle: "Texte du bouton", genre: .texte, defaut: "Bouton"),
                    SpecAttribut(clef: "action", libelle: "Action", genre: .action, defaut: "rien"),
                ])

        case .champ:
            return MetaBalise(libelle: "Champ de saisie", symbole: "character.cursor.ibeam",
                descriptif: "Une zone de texte dont le contenu est enregistré dans une variable.",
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
                descriptif: "Une liste encadrée. Ajoutez des balises à l’intérieur pour former ses lignes.",
                categorie: .contenu, accepteEnfants: true,
                attributs: [SpecAttribut(clef: "titre", libelle: "Titre", genre: .texte, defaut: "Liste")])

        case .espace:
            return MetaBalise(libelle: "Espace", symbole: "arrow.up.and.down",
                descriptif: "Ajoute de l’espace flexible entre deux balises.",
                categorie: .contenu, accepteEnfants: false, attributs: [])

        case .etat:
            return MetaBalise(libelle: "Variable (état)", symbole: "cylinder.split.1x2.fill",
                descriptif: "Déclare une donnée mémorisée par l’app : compteur, prénom, oui/non…",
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

    static func types(_ categorie: Categorie) -> [TypeBalise] {
        TypeBalise.allCases.filter { $0 != .application && meta($0).categorie == categorie }
    }

    static func accepteEnfants(_ type: TypeBalise) -> Bool { meta(type).accepteEnfants }

    static func baliseParDefaut(_ type: TypeBalise) -> Balise {
        var attributs: [String: String] = [:]
        for spec in meta(type).attributs where !spec.defaut.isEmpty {
            attributs[spec.clef] = spec.defaut
        }
        return Balise(type: type, attributs: attributs)
    }
}

// MARK: - Palette de couleurs nommées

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

// MARK: - Projets prêts à l'emploi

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
            b(.ecran, ["nom": "Accueil"], [
                b(.titre, ["contenu": "Nouvel écran"]),
            ]),
        ])
    }

    private static func b(_ type: TypeBalise,
                          _ attributs: [String: String] = [:],
                          _ enfants: [Balise] = []) -> Balise {
        Balise(type: type, attributs: attributs, enfants: enfants)
    }
}
