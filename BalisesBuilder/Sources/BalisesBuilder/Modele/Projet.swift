import SwiftUI
import Combine

/// L'état partagé de tout l'éditeur : l'arbre de balises en cours de
/// construction, la balise sélectionnée, et le mode avancé.
///
/// C'est la seule source de vérité. La palette, l'arborescence et l'inspecteur
/// la lisent et la modifient ; l'aperçu en fait une copie qu'il exécute.
final class Projet: ObservableObject {
    @Published var racine: Balise
    @Published var selection: UUID?

    /// Faux par défaut : l'éditeur de balises (le « code ») est masqué tant que
    /// le client ne l'active pas. Le client construit uniquement à la souris.
    @Published var modeAvance: Bool = false

    init() {
        self.racine = StockageLocal.charger() ?? Modeles.exempleDemo()
    }

    // MARK: Lecture

    func balise(_ id: UUID) -> Balise? { racine.trouver(id) }

    // MARK: Écriture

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

    /// Ajoute une nouvelle balise du type demandé, au bon endroit.
    func ajouter(_ type: TypeBalise) {
        let nouvelle = Catalogue.baliseParDefaut(type)
        if type == .ecran {
            // Un écran s'ajoute toujours directement dans l'application.
            racine.enfants.append(nouvelle)
        } else {
            racine.inserer(nouvelle, dans: conteneurCible())
        }
        selection = nouvelle.id
    }

    /// Détermine où la prochaine balise sera insérée :
    /// dans la sélection si elle accepte des enfants, sinon dans son parent,
    /// sinon dans le premier écran, sinon dans l'application.
    func conteneurCible() -> UUID {
        if let sel = selection, let b = balise(sel) {
            if Catalogue.accepteEnfants(b.type) { return sel }
            if let parent = racine.parent(de: sel) { return parent }
        }
        if let premierEcran = racine.enfants.first(where: { $0.type == .ecran }) {
            return premierEcran.id
        }
        return racine.id
    }

    func nomConteneurCible() -> String {
        guard let b = balise(conteneurCible()) else { return "?" }
        return b.attributs["nom"] ?? b.attributs["titre"] ?? Catalogue.meta(b.type).libelle
    }

    // MARK: Gestion de projet

    func nouveauProjet() {
        racine = Modeles.projetVide()
        selection = nil
    }

    func chargerExemple() {
        racine = Modeles.exempleDemo()
        selection = nil
    }

    func importer(_ texte: String) throws {
        racine = try AnalyseurBalises.analyser(texte)
        selection = nil
    }

    func texteBalises() -> String {
        SerialiseurBalises.serialiser(racine)
    }
}
