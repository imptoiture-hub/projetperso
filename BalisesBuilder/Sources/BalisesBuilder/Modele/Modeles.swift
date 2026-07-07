import Foundation

/// Projets prêts à l'emploi affichés au premier lancement, pour que le client
/// voie immédiatement une application qui fonctionne — avec de la navigation,
/// des variables et une condition, et pas seulement de l'interface.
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

    /// Raccourci de construction d'arbre.
    private static func b(_ type: TypeBalise,
                          _ attributs: [String: String] = [:],
                          _ enfants: [Balise] = []) -> Balise {
        Balise(type: type, attributs: attributs, enfants: enfants)
    }
}
