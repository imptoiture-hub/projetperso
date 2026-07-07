# 🧱 Balises — le constructeur d'apps sans code

Application **iOS / iPad** (SwiftUI) pour construire une vraie application **sans
toucher au code** : on assemble des **balises** (écrans, textes, boutons, mais
aussi variables, actions et conditions). Ce n'est donc pas qu'un constructeur
d'interface — la logique (navigation, calculs, affichage conditionnel) se décrit
aussi avec des balises, et le résultat **tourne pour de vrai** dans l'onglet
Aperçu. Un éditeur de balises « texte » existe mais reste **masqué par défaut**.

## 📄 Les fichiers (à plat, aucun dossier)

| Fichier | Rôle |
|---|---|
| `Modele.swift` | La balise, le catalogue des types, les couleurs, le projet d'exemple |
| `Projet.swift` | État partagé + analyseur/sérialiseur du format balises + sauvegarde auto |
| `Moteur.swift` | Variables, actions des boutons, conditions, interpolation `{var}` |
| `Apercu.swift` | Rendu des balises en vues SwiftUI + l'onglet Aperçu |
| `Constructeur.swift` | Arborescence, palette, inspecteur, éditeur de balises (avancé) |
| `App.swift` | Point d'entrée `@main` + les 3 onglets + export |

## 🚀 Mettre dans Xcode (5 minutes)

1. **File ▸ New ▸ Project… ▸ App** (interface **SwiftUI**), nommez-le comme vous voulez.
2. **Supprimez** les 2 fichiers générés : `ContentView.swift` **et** `…App.swift`
   (ce dernier contient un `@main` qui entrerait en conflit avec `App.swift`).
3. **Ajoutez** les 6 fichiers ci-dessus (glissez-les, ou New File ▸ Swift File
   puis collez le contenu).
4. Choisissez un simulateur iPhone/iPad et lancez (**⌘R**).

> Cible minimale : iOS 16 (Xcode 15 ou plus).

## 🧩 Les balises

- **Structure** : `application`, `ecran`, `pile` (groupe vertical/horizontal)
- **Contenu** : `titre`, `texte`, `image`, `bouton`, `champ`, `interrupteur`, `liste`, `espace`
- **Données & logique** : `etat` (variable), `condition` (si…)

Actions de bouton : `naviguer:Écran`, `incrementer:compteur`, `decrementer:compteur`,
`basculer:actif`, `definir:prenom=Alex`, `rien`.
Dans un texte, `{variable}` affiche la valeur en direct.

## 🖐️ Utilisation

- **Construire** : sélectionnez une balise (elle définit *où* le prochain ajout
  se place), touchez **＋** pour la palette, touchez l'icône **réglages** d'une
  ligne pour l'inspecteur.
- **Aperçu** : l'app tourne (boutons, champs, conditions réagissent). « Redémarrer »
  réinitialise les variables.
- **Balises** : via **Options ▸ Mode avancé**, un onglet d'édition texte apparaît
  (désactivé par défaut).
