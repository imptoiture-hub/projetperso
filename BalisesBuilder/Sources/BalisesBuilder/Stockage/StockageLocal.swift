import Foundation

/// Sauvegarde automatique du projet en cours, au format balises lisible,
/// dans le dossier Documents de l'app. Rechargé au lancement suivant.
enum StockageLocal {

    private static var url: URL? {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)
            .first?
            .appendingPathComponent("projet-en-cours.balises")
    }

    static func enregistrer(_ racine: Balise) {
        guard let url else { return }
        let texte = SerialiseurBalises.serialiser(racine)
        try? texte.write(to: url, atomically: true, encoding: .utf8)
    }

    static func charger() -> Balise? {
        guard let url,
              let texte = try? String(contentsOf: url, encoding: .utf8),
              let racine = try? AnalyseurBalises.analyser(texte)
        else { return nil }
        return racine
    }
}
