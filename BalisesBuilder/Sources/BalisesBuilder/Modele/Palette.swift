import SwiftUI

/// Palette de couleurs nommées, en français, proposées dans l'inspecteur.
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
