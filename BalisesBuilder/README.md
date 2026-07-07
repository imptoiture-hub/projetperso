# 🧱 Balises — le constructeur d'apps sans code

**Balises** est une application **iOS / iPad** (SwiftUI) qui permet de
construire une véritable application… **sans toucher au code**.

Au lieu d'écrire du Swift, le client assemble des **balises** : des écrans, des
textes, des boutons, mais aussi des **variables**, des **actions** et des
**conditions**. Ce n'est donc pas un simple constructeur d'interface : la
logique de l'app (navigation, calculs, affichage conditionnel) se décrit elle
aussi avec des balises, et le résultat **tourne pour de vrai** dans l'onglet
Aperçu.

Un éditeur de balises « texte » existe (le mode avancé), mais il est **masqué
par défaut** : la construction normale se fait entièrement à la souris/au doigt.

## ✨ Principe

Toute l'application est un simple **arbre de balises**. Exemple :

```xml
<application titre="Ma première app">
  <ecran nom="Accueil">
    <etat nom="compteur" valeur="0" typeDonnee="nombre"/>
    <titre contenu="Bienvenue 👋"/>
    <texte contenu="Vous avez appuyé {compteur} fois."/>
    <bouton titre="Appuyer" action="incrementer:compteur"/>
    <condition si="compteur != 0">
      <texte contenu="Bravo, continuez !" couleur="vert" gras="vrai"/>
    </condition>
    <bouton titre="Aller aux réglages" action="naviguer:Réglages"/>
  </ecran>
</application>
```

Le client ne voit jamais ce texte : il manipule ces balises via **la palette**,
**l'arborescence** et **l'inspecteur**. Le texte ci-dessus n'est que la
représentation interne (visible seulement si l'on active le mode avancé).

## 🧩 Les balises disponibles

| Catégorie | Balises |
|---|---|
| **Structure & navigation** | `application`, `ecran`, `pile` (groupe vertical/horizontal) |
| **Contenu** | `titre`, `texte`, `image`, `bouton`, `champ`, `interrupteur`, `liste`, `espace` |
| **Données & logique** | `etat` (variable), `condition` (si…) |

### Ce qui va au-delà d'un constructeur d'UI

- **`etat`** déclare une variable mémorisée par l'app (compteur, prénom, oui/non).
- **`{variable}`** dans un texte affiche la valeur en direct.
- **`condition`** n'affiche son contenu que si une expression est vraie
  (`compteur != 0`, `notifications`, `prenom != `…).
- Les **actions** de bouton forment un mini-langage :
  `naviguer:Écran`, `incrementer:compteur`, `decrementer:compteur`,
  `basculer:actif`, `definir:prenom=Alex`, `rien`.

## 🖐️ Utilisation (sans code)

1. **Construire** — choisissez une balise dans l'arborescence (elle définit *où*
   le prochain ajout se place), puis touchez **＋** pour ouvrir la **palette** et
   ajouter une balise. Touchez l'icône **réglages** d'une ligne pour ouvrir
   l'**inspecteur** et régler ses attributs (menus, interrupteurs, sélecteurs de
   couleur, éditeur d'action — jamais de code).
2. **Aperçu** — l'application tourne réellement : les boutons agissent, les
   champs se remplissent, les conditions apparaissent/disparaissent. « Redémarrer »
   réinitialise les variables.
3. **Balises** (optionnel) — via **Options ▸ Mode avancé**, un onglet apparaît
   pour éditer directement le texte des balises. Désactivé par défaut.

Le projet est **sauvegardé automatiquement** et peut être **exporté / importé**
depuis le menu Options.

## 📁 Arborescence du projet

```
BalisesBuilder/
├── Package.swift
└── Sources/BalisesBuilder/
    ├── App/
    │   ├── BalisesBuilderApp.swift   # point d'entrée @main
    │   ├── VuePrincipale.swift        # les 3 onglets
    │   └── TexteDocument.swift        # export/import de fichiers
    ├── Modele/
    │   ├── Balise.swift               # le nœud de l'arbre + opérations
    │   ├── TypeBalise.swift           # types de balises + catégories
    │   ├── Catalogue.swift            # métadonnées (palette + inspecteur)
    │   ├── Palette.swift              # couleurs nommées
    │   ├── Modeles.swift              # projet d'exemple
    │   └── Projet.swift               # état partagé (source de vérité)
    ├── Analyseur/
    │   ├── AnalyseurBalises.swift     # texte → arbre
    │   └── SerialiseurBalises.swift   # arbre → texte
    ├── Moteur/
    │   └── MoteurExecution.swift      # variables, actions, conditions
    ├── Apercu/
    │   ├── RenduBalise.swift          # balise → vue SwiftUI vivante
    │   └── VueApercu.swift            # l'app qui tourne
    ├── Constructeur/
    │   ├── VueArborescence.swift      # le plan + la palette + options
    │   ├── VuePalette.swift           # ajouter une balise
    │   ├── VueInspecteur.swift        # régler une balise
    │   └── EditeurAttribut.swift      # éditeurs par type d'attribut
    ├── Editeur/
    │   └── VueEditeurCode.swift       # éditeur de balises (mode avancé)
    └── Stockage/
        └── StockageLocal.swift        # sauvegarde automatique
```

## 🚀 Lancer

### Sur iPhone / iPad (recommandé, avec Xcode 15+)

1. Dans Xcode : **File ▸ New ▸ Project… ▸ App** (interface *SwiftUI*).
2. Supprimez les fichiers générés `ContentView.swift` et `…App.swift`.
3. Glissez le dossier **`Sources/BalisesBuilder`** dans le projet
   (cochez « Copy items if needed »).
4. Choisissez un simulateur iPhone/iPad et lancez (**⌘R**).

### Aperçu rapide sur Mac

```bash
cd BalisesBuilder
swift run
```

Le même code SwiftUI s'ouvre dans une fenêtre macOS.

> Cible minimale : iOS 16 / macOS 13 (Xcode 15 ou plus).

---

Construit pour que **le client assemble son app avec des balises**, sans jamais
écrire de code — tout en gardant, pour les curieux, un éditeur de balises en
option.
