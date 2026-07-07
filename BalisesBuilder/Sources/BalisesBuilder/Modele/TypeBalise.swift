import SwiftUI

/// Les grandes familles de balises, affichées comme sections dans la palette.
enum Categorie: String, CaseIterable, Identifiable {
    case structure
    case contenu
    case logique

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

/// Le catalogue de toutes les balises disponibles.
///
/// La valeur brute (`rawValue`) sert de nom de balise dans le format texte,
/// par exemple `<bouton …/>`.
enum TypeBalise: String, Codable, CaseIterable, Hashable {
    // Structure & navigation
    case application
    case ecran
    case pile

    // Contenu
    case titre
    case texte
    case image
    case bouton
    case champ
    case interrupteur
    case liste
    case espace

    // Données & logique
    case etat
    case condition
}
