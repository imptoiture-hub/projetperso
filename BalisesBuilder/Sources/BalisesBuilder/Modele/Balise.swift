import Foundation

/// Une **balise** est le bloc de construction élémentaire d'une application.
///
/// Tout est une balise : un écran, un texte, un bouton, une variable, une
/// condition… Une balise a un `type`, des `attributs` (paires clé/valeur) et,
/// pour les balises « conteneurs », des `enfants`. L'application entière est
/// donc un simple arbre de balises.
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

    /// Utilisé par `OutlineGroup` : `nil` signifie « pas de flèche de dépliage ».
    var enfantsOptionnels: [Balise]? { enfants.isEmpty ? nil : enfants }
}

// MARK: - Manipulation récursive de l'arbre

extension Balise {

    /// Renvoie la balise portant cet identifiant, où qu'elle soit dans l'arbre.
    func trouver(_ cible: UUID) -> Balise? {
        if id == cible { return self }
        for enfant in enfants {
            if let trouvee = enfant.trouver(cible) { return trouvee }
        }
        return nil
    }

    /// Applique une transformation à la balise ciblée, en place.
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

    /// Supprime la balise ciblée (jamais la racine elle-même via cet appel).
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

    /// Insère une nouvelle balise comme dernier enfant du conteneur ciblé.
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

    /// Identifiant du parent direct de la balise ciblée.
    func parent(de cible: UUID) -> UUID? {
        for enfant in enfants {
            if enfant.id == cible { return id }
            if let trouve = enfant.parent(de: cible) { return trouve }
        }
        return nil
    }

    /// Déplace une balise vers le haut (décalage négatif) ou le bas parmi ses voisines.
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
