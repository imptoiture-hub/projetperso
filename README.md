# 🔥 Flamme

> Une question ou un petit défi chaque jour pour entretenir la complicité de votre couple.

**Flamme** est une application web légère, pensée pour les couples qui veulent
garder la flamme vivante au quotidien. Chaque jour, l'application propose une
**question de complicité** ou un **petit défi tendresse**. Les deux partenaires
voient la même proposition le même jour : il suffit de prendre un instant
ensemble, puis de cocher « C'est fait » pour faire grandir votre série de jours.

## ✨ Fonctionnalités

- **Question / défi du jour** — une proposition différente chaque jour, choisie
  de façon déterministe pour que les deux partenaires aient la même.
- **Trois modes** — *Surprise* (mélange), *Question* ou *Défi*.
- **Série de jours (🔥 streak)** — entretenez la flamme jour après jour.
- **Favoris** — gardez vos questions et défis préférés sous la main.
- **Personnalisation** — vos prénoms et votre date de début, avec un compteur
  de « jours ensemble ».
- **100 % local & privé** — toutes les données restent dans votre navigateur,
  rien n'est envoyé en ligne.
- **Adaptée mobile** — interface responsive, agréable sur téléphone comme sur
  ordinateur.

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

## 📁 Structure du projet

```
src/
├── components/      # Composants d'interface (carte du jour, favoris, en-tête…)
├── data/
│   └── prompts.js   # Les questions et défis
├── hooks/
│   └── useLocalStorage.js
├── lib/
│   └── daily.js     # Dates et sélection quotidienne déterministe
├── App.jsx          # Composant racine
└── main.jsx         # Point d'entrée
```

## 💡 Personnaliser le contenu

Pour ajouter vos propres questions ou défis, modifiez les tableaux `QUESTIONS`
et `DEFIS` dans [`src/data/prompts.js`](src/data/prompts.js). Donnez à chaque
entrée un `id` unique (pour les favoris), un `theme` et un `text`.

---

Fait avec 💛 pour entretenir les belles histoires.
