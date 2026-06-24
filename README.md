# 💍 Jour J

> Organisez votre mariage de A à Z — et créez le site internet de votre mariage —
> au même endroit, simplement et en toute confidentialité.

**Jour J** est une application web complète pour les futur·es marié·es. Elle
réunit tout ce qu’il faut pour préparer le grand jour sans stress : un
rétroplanning détaillé, le suivi du budget, la liste des invités et leurs
réponses, le carnet de prestataires, le plan de table, le déroulé de la journée…
et un **site de mariage** élégant à partager avec vos invités.

Tout est **100 % privé** : vos données restent dans votre navigateur, rien
n’est envoyé en ligne. Une fonction de **sauvegarde / restauration** vous permet
de les exporter et de les retrouver sur un autre appareil.

## ✨ Fonctionnalités

### L’application d’organisation
- **Tableau de bord** — compte à rebours jusqu’au jour J, progression du
  rétroplanning, budget engagé, invités confirmés et prochaines tâches.
- **Rétroplanning** — une checklist pré-remplie de ~40 tâches classiques,
  organisées par échéance (de « 12 mois avant » au « jour J »). Cochez,
  ajoutez et supprimez vos propres tâches.
- **Budget** — suivez chaque poste de dépense (estimé / réel / acompte versé),
  visualisez la répartition et ce qu’il reste à régler.
- **Invités** — gérez votre liste par foyer, suivez les réponses (RSVP),
  les accompagnants, la participation aux moments (vin d’honneur, repas, brunch)
  et les régimes alimentaires.
- **Prestataires** — centralisez vos contacts, devis et statuts de réservation
  (lieu, traiteur, photographe, DJ, fleuriste…).
- **Plan de table** — créez vos tables et répartissez vos invités confirmés.
- **Déroulé du jour J** — composez la timeline de votre journée.

### Le site internet du mariage
- Une **page publique élégante** générée à partir de vos infos : prénoms, date,
  lieu, mot d’accueil, votre histoire, le programme, le déroulé, les
  informations pratiques, le dress code et le RSVP.
- **Aperçu en direct** pendant l’édition.
- Un **lien partageable** qui embarque vos informations : vos invités voient le
  site même sans rien installer (l’app ne nécessite aucun serveur).

## 🚀 Démarrage

Prérequis : [Node.js](https://nodejs.org/) 18 ou plus.

```bash
# Installer les dépendances
npm install

# Lancer le serveur de développement
npm run dev

# Construire la version de production
npm run build

# Prévisualiser la version de production
npm run preview
```

Le serveur de développement démarre sur http://localhost:5173.

## 🛠️ Stack technique

- [React 18](https://react.dev/)
- [Vite](https://vitejs.dev/) (outil de build)
- [Tailwind CSS](https://tailwindcss.com/) (styles)

Aucune base de données, aucun backend : tout est stocké en local
(`localStorage`) dans un unique objet, ce qui rend la sauvegarde et la
restauration triviales.

## 📁 Structure du projet

```
src/
├── components/        # Interfaces des différentes sections
│   ├── Onboarding.jsx     # Première configuration
│   ├── Nav.jsx            # Navigation (barre latérale / onglets)
│   ├── Dashboard.jsx      # Tableau de bord
│   ├── Checklist.jsx      # Rétroplanning
│   ├── Budget.jsx         # Budget
│   ├── Guests.jsx         # Invités & RSVP
│   ├── Vendors.jsx        # Prestataires
│   ├── Seating.jsx        # Plan de table
│   ├── Schedule.jsx       # Déroulé du jour J
│   ├── WebsiteSection.jsx # Éditeur du site de mariage
│   ├── PublicSite.jsx     # Page publique (aperçu + plein écran)
│   └── ui.jsx             # Composants réutilisables (cartes, modale…)
├── data/
│   └── wedding.js     # Phases, checklist type, catégories…
├── hooks/
│   └── useLocalStorage.js
├── lib/
│   ├── date.js        # Compte à rebours et formats de date
│   ├── format.js      # Montants en euros, identifiants
│   ├── stats.js       # Calculs agrégés (budget, invités…)
│   └── share.js       # Lien partageable du site public
├── store/
│   └── wedding.jsx    # État global du mariage (contexte + localStorage)
├── App.jsx            # Routage et mise en page
└── main.jsx           # Point d’entrée
```

## 💡 Personnaliser le contenu

Pour adapter la checklist par défaut, les catégories de budget ou de
prestataires, modifiez les tableaux correspondants dans
[`src/data/wedding.js`](src/data/wedding.js).

## 🔒 Confidentialité & sauvegarde

Vos données ne quittent jamais votre appareil. Depuis l’onglet **Réglages**,
vous pouvez à tout moment **exporter** une sauvegarde (fichier `.json`) et la
**restaurer** sur un autre navigateur ou appareil.

---

Fait avec 💛 pour que l’organisation de votre mariage reste un plaisir.
