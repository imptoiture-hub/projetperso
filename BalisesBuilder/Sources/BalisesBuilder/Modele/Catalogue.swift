import Foundation

/// Le genre d'un attribut détermine l'éditeur affiché dans l'inspecteur
/// (champ texte, interrupteur, menu de choix, sélecteur de couleur, éditeur
/// d'action…). C'est ce qui rend l'inspecteur entièrement « sans code ».
enum GenreAttribut: Hashable {
    case texte
    case nombre
    case booleen
    case expression
    case action
    case couleur
    case choix([String])
}

/// La description d'un attribut réglable d'une balise.
struct SpecAttribut: Identifiable, Hashable {
    let clef: String
    let libelle: String
    let genre: GenreAttribut
    let defaut: String

    var id: String { clef }
}

/// Toutes les métadonnées d'un type de balise : nom lisible, icône, catégorie,
/// s'il accepte des enfants, et la liste de ses attributs réglables.
struct MetaBalise {
    let libelle: String
    let symbole: String
    let descriptif: String
    let categorie: Categorie
    let accepteEnfants: Bool
    let attributs: [SpecAttribut]
}

/// Le catalogue central : une seule source de vérité qui alimente la palette,
/// l'inspecteur et l'aperçu.
enum Catalogue {

    static func meta(_ type: TypeBalise) -> MetaBalise {
        switch type {
        case .application:
            return MetaBalise(
                libelle: "Application", symbole: "app.badge.fill",
                descriptif: "La racine de votre application.",
                categorie: .structure, accepteEnfants: true,
                attributs: [
                    SpecAttribut(clef: "titre", libelle: "Titre de l’app", genre: .texte, defaut: "Mon application"),
                ])

        case .ecran:
            return MetaBalise(
                libelle: "Écran", symbole: "rectangle.portrait.on.rectangle.portrait.fill",
                descriptif: "Une page de l’application. On passe d’un écran à l’autre avec l’action « Aller à l’écran ».",
                categorie: .structure, accepteEnfants: true,
                attributs: [
                    SpecAttribut(clef: "nom", libelle: "Nom de l’écran", genre: .texte, defaut: "Écran"),
                ])

        case .pile:
            return MetaBalise(
                libelle: "Pile (groupe)", symbole: "square.stack.3d.up.fill",
                descriptif: "Regroupe plusieurs balises, à la verticale ou à l’horizontale.",
                categorie: .structure, accepteEnfants: true,
                attributs: [
                    SpecAttribut(clef: "sens", libelle: "Sens", genre: .choix(["vertical", "horizontal"]), defaut: "vertical"),
                ])

        case .titre:
            return MetaBalise(
                libelle: "Titre", symbole: "textformat.size.larger",
                descriptif: "Un grand texte de titre.",
                categorie: .contenu, accepteEnfants: false,
                attributs: [
                    SpecAttribut(clef: "contenu", libelle: "Texte", genre: .texte, defaut: "Titre"),
                ])

        case .texte:
            return MetaBalise(
                libelle: "Texte", symbole: "text.alignleft",
                descriptif: "Un paragraphe. Écrivez {nom_de_variable} pour afficher une valeur en direct.",
                categorie: .contenu, accepteEnfants: false,
                attributs: [
                    SpecAttribut(clef: "contenu", libelle: "Texte", genre: .texte, defaut: "Votre texte"),
                    SpecAttribut(clef: "taille", libelle: "Taille", genre: .choix(["petite", "normale", "grande"]), defaut: "normale"),
                    SpecAttribut(clef: "gras", libelle: "Gras", genre: .booleen, defaut: "faux"),
                    SpecAttribut(clef: "couleur", libelle: "Couleur", genre: .couleur, defaut: "défaut"),
                ])

        case .image:
            return MetaBalise(
                libelle: "Image (symbole)", symbole: "photo.fill",
                descriptif: "Une icône du système (ex : star.fill, heart.fill, cart.fill).",
                categorie: .contenu, accepteEnfants: false,
                attributs: [
                    SpecAttribut(clef: "systeme", libelle: "Nom du symbole", genre: .texte, defaut: "star.fill"),
                    SpecAttribut(clef: "taille", libelle: "Taille", genre: .nombre, defaut: "48"),
                    SpecAttribut(clef: "couleur", libelle: "Couleur", genre: .couleur, defaut: "défaut"),
                ])

        case .bouton:
            return MetaBalise(
                libelle: "Bouton", symbole: "hand.tap.fill",
                descriptif: "Déclenche une action au clic : navigation, calcul, changement de variable…",
                categorie: .contenu, accepteEnfants: false,
                attributs: [
                    SpecAttribut(clef: "titre", libelle: "Texte du bouton", genre: .texte, defaut: "Bouton"),
                    SpecAttribut(clef: "action", libelle: "Action", genre: .action, defaut: "rien"),
                ])

        case .champ:
            return MetaBalise(
                libelle: "Champ de saisie", symbole: "character.cursor.ibeam",
                descriptif: "Une zone de texte dont le contenu est enregistré dans une variable.",
                categorie: .contenu, accepteEnfants: false,
                attributs: [
                    SpecAttribut(clef: "etiquette", libelle: "Étiquette", genre: .texte, defaut: "Étiquette"),
                    SpecAttribut(clef: "variable", libelle: "Variable liée", genre: .texte, defaut: "champ"),
                    SpecAttribut(clef: "indice", libelle: "Texte d’aide", genre: .texte, defaut: "Saisir…"),
                ])

        case .interrupteur:
            return MetaBalise(
                libelle: "Interrupteur", symbole: "switch.2",
                descriptif: "Un bouton oui/non lié à une variable.",
                categorie: .contenu, accepteEnfants: false,
                attributs: [
                    SpecAttribut(clef: "etiquette", libelle: "Étiquette", genre: .texte, defaut: "Activer"),
                    SpecAttribut(clef: "variable", libelle: "Variable liée", genre: .texte, defaut: "actif"),
                ])

        case .liste:
            return MetaBalise(
                libelle: "Liste", symbole: "list.bullet",
                descriptif: "Une liste encadrée. Ajoutez des balises à l’intérieur pour former ses lignes.",
                categorie: .contenu, accepteEnfants: true,
                attributs: [
                    SpecAttribut(clef: "titre", libelle: "Titre", genre: .texte, defaut: "Liste"),
                ])

        case .espace:
            return MetaBalise(
                libelle: "Espace", symbole: "arrow.up.and.down",
                descriptif: "Ajoute de l’espace flexible entre deux balises.",
                categorie: .contenu, accepteEnfants: false,
                attributs: [])

        case .etat:
            return MetaBalise(
                libelle: "Variable (état)", symbole: "cylinder.split.1x2.fill",
                descriptif: "Déclare une donnée mémorisée par l’app : compteur, prénom, oui/non…",
                categorie: .logique, accepteEnfants: false,
                attributs: [
                    SpecAttribut(clef: "nom", libelle: "Nom", genre: .texte, defaut: "compteur"),
                    SpecAttribut(clef: "valeur", libelle: "Valeur de départ", genre: .texte, defaut: "0"),
                    SpecAttribut(clef: "typeDonnee", libelle: "Type", genre: .choix(["texte", "nombre", "booleen"]), defaut: "nombre"),
                ])

        case .condition:
            return MetaBalise(
                libelle: "Condition (si…)", symbole: "arrow.triangle.branch",
                descriptif: "Affiche son contenu seulement si la condition est vraie. Ex : compteur != 0",
                categorie: .logique, accepteEnfants: true,
                attributs: [
                    SpecAttribut(clef: "si", libelle: "Condition", genre: .expression, defaut: "actif"),
                ])
        }
    }

    /// Les types proposés dans la palette pour une catégorie donnée
    /// (l'application-racine est exclue : elle existe déjà).
    static func types(_ categorie: Categorie) -> [TypeBalise] {
        TypeBalise.allCases.filter { $0 != .application && meta($0).categorie == categorie }
    }

    static func accepteEnfants(_ type: TypeBalise) -> Bool {
        meta(type).accepteEnfants
    }

    /// Fabrique une balise neuve avec ses valeurs par défaut.
    static func baliseParDefaut(_ type: TypeBalise) -> Balise {
        var attributs: [String: String] = [:]
        for spec in meta(type).attributs where !spec.defaut.isEmpty {
            attributs[spec.clef] = spec.defaut
        }
        return Balise(type: type, attributs: attributs)
    }
}
