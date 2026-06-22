// Contenu de l'application : questions de complicité et petits défis tendresse.
// Chaque entrée a un id stable (utilisé pour les favoris), un type et un thème.

export const QUESTIONS = [
  { id: 'q1', theme: 'Souvenirs', text: `Quel est ton souvenir préféré de nous deux depuis qu'on se connaît ?` },
  { id: 'q2', theme: 'Souvenirs', text: `Qu'est-ce qui t'a fait craquer pour moi au tout début ?` },
  { id: 'q3', theme: 'Rêves', text: `Si on pouvait s'évader tous les deux demain, où m'emmènerais-tu ?` },
  { id: 'q4', theme: 'Tendresse', text: `Quelle petite chose que je fais te rend le plus heureux·se ?` },
  { id: 'q5', theme: 'Avenir', text: `Comment imagines-tu notre vie dans dix ans ?` },
  { id: 'q6', theme: 'Complicité', text: `Quel moment de cette semaine t'a fait penser à moi ?` },
  { id: 'q7', theme: 'Complicité', text: `Quelle est la qualité que tu préfères chez moi ?` },
  { id: 'q8', theme: 'Rêves', text: `Y a-t-il un rêve qu'on ne s'est jamais vraiment dit ?` },
  { id: 'q9', theme: 'Souvenirs', text: `Quel a été notre plus beau fou rire ensemble ?` },
  { id: 'q10', theme: 'Tendresse', text: `Qu'est-ce qui te fait te sentir le plus aimé·e par moi ?` },
  { id: 'q11', theme: 'Complicité', text: `Quelle tradition aimerais-tu qu'on crée rien qu'à nous deux ?` },
  { id: 'q12', theme: 'Rêves', text: `Quel voyage rêverais-tu de faire avec moi un jour ?` },
  { id: 'q13', theme: 'Souvenirs', text: `Quelle chanson te rappelle notre histoire ?` },
  { id: 'q14', theme: 'Complicité', text: `Quel est ton moment préféré d'une journée passée avec moi ?` },
  { id: 'q15', theme: 'Tendresse', text: `Si tu devais résumer notre amour en trois mots, lesquels ?` },
  { id: 'q16', theme: 'Complicité', text: `Qu'est-ce que tu admires le plus dans ma façon d'être ?` },
  { id: 'q17', theme: 'Souvenirs', text: `Quel défi avons-nous traversé qui nous a rendus plus forts ?` },
  { id: 'q18', theme: 'Rêves', text: `Quelle surprise rêverais-tu de recevoir de ma part ?` },
  { id: 'q19', theme: 'Tendresse', text: `Quand t'es-tu senti·e le plus proche de moi récemment ?` },
  { id: 'q20', theme: 'Complicité', text: `Qu'aimerais-tu qu'on fasse plus souvent ensemble ?` },
  { id: 'q21', theme: 'Gratitude', text: `Quel petit geste du quotidien compte le plus pour toi ?` },
  { id: 'q22', theme: 'Complicité', text: `Quelle est ta version préférée de moi ?` },
  { id: 'q23', theme: 'Tendresse', text: `Qu'est-ce qui te manque le plus quand on est séparés ?` },
  { id: 'q24', theme: 'Tendresse', text: `Quel compliment aimerais-tu entendre plus souvent ?` },
  { id: 'q25', theme: 'Rêves', text: `Quelle aventure un peu folle aimerais-tu vivre avec moi ?` },
  { id: 'q26', theme: 'Complicité', text: `Quel est, selon toi, notre plus grand point commun ?` },
  { id: 'q27', theme: 'Avenir', text: `Quelle chose nouvelle aimerais-tu apprendre à mes côtés ?` },
  { id: 'q28', theme: 'Souvenirs', text: `Quel souvenir aimerais-tu qu'on recrée un jour ?` },
  { id: 'q29', theme: 'Souvenirs', text: `À quel moment as-tu su que tu tenais vraiment à moi ?` },
  { id: 'q30', theme: 'Complicité', text: `Quelle est ta façon préférée qu'on se réconcilie après une dispute ?` },
  { id: 'q31', theme: 'Tendresse', text: `Qu'est-ce qui te rassure le plus dans notre relation ?` },
  { id: 'q32', theme: 'Rêves', text: `Quel serait notre dimanche parfait, du matin au soir ?` },
  { id: 'q33', theme: 'Tendresse', text: `Quelle part de toi n'oses-tu pas toujours me montrer ?` },
  { id: 'q34', theme: 'Avenir', text: `Qu'est-ce que tu aimerais qu'on améliore tous les deux ?` },
  { id: 'q35', theme: 'Gratitude', text: `Quel est le plus beau cadeau que je t'aie offert, objet ou non ?` },
  { id: 'q36', theme: 'Tendresse', text: `Comment puis-je mieux te soutenir au quotidien ?` },
  { id: 'q37', theme: 'Gratitude', text: `Quel petit bonheur simple aimes-tu partager avec moi ?` },
  { id: 'q38', theme: 'Tendresse', text: `Qu'est-ce qui te fait te sentir en sécurité avec moi ?` },
  { id: 'q39', theme: 'Avenir', text: `Quelle promesse aimerais-tu qu'on se fasse aujourd'hui ?` },
  { id: 'q40', theme: 'Rêves', text: `Si on écrivait notre histoire, quel serait le titre du chapitre actuel ?` },
  { id: 'q41', theme: 'Complicité', text: `Quel trait de mon caractère te fait sourire à coup sûr ?` },
  { id: 'q42', theme: 'Complicité', text: `Quel est ton endroit préféré pour qu'on soit juste tous les deux ?` },
  { id: 'q43', theme: 'Gratitude', text: `Qu'est-ce que tu espères qu'on n'oubliera jamais de notre histoire ?` },
  { id: 'q44', theme: 'Souvenirs', text: `Quelle est la chose la plus courageuse que tu m'aies vu·e faire ?` },
  { id: 'q45', theme: 'Complicité', text: `Quel moment « nous deux contre le monde » garderais-tu en mémoire ?` },
].map((q) => ({ ...q, type: 'question' }))

export const DEFIS = [
  { id: 'd1', theme: 'Tendresse', text: `Faites-vous un câlin de 20 secondes, sans rien dire, juste présents.` },
  { id: 'd2', theme: 'Surprise', text: `Écris un petit mot doux et cache-le là où l'autre le trouvera.` },
  { id: 'd3', theme: 'Complicité', text: `Regardez-vous dans les yeux pendant deux minutes, sans parler.` },
  { id: 'd4', theme: 'Surprise', text: `Envoie un message qui rappelle un de vos beaux souvenirs.` },
  { id: 'd5', theme: 'Complicité', text: `Préparez ensemble votre boisson préférée et trinquez à vous deux.` },
  { id: 'd6', theme: 'Tendresse', text: `Dites-vous trois choses que vous aimez chez l'autre, à voix haute.` },
  { id: 'd7', theme: 'Aventure', text: `Dansez sur une chanson, même dans le salon, même maladroitement.` },
  { id: 'd8', theme: 'Complicité', text: `Partagez un repas ce soir sans téléphone, juste vous deux.` },
  { id: 'd9', theme: 'Tendresse', text: `Offre un compliment sincère que tu n'as encore jamais formulé.` },
  { id: 'd10', theme: 'Souvenirs', text: `Reproduisez la pose de votre photo préférée et prenez-en une nouvelle.` },
  { id: 'd11', theme: 'Aventure', text: `Faites une promenade de 15 minutes en vous tenant la main.` },
  { id: 'd12', theme: 'Rêves', text: `Racontez-vous votre journée idéale ensemble, dans les détails.` },
  { id: 'd13', theme: 'Tendresse', text: `Massez les épaules de l'autre pendant cinq minutes.` },
  { id: 'd14', theme: 'Souvenirs', text: `Choisis une chanson qui te fait penser à nous et fais-la écouter.` },
  { id: 'd15', theme: 'Rêves', text: `Écrivez chacun un souhait pour le couple, puis échangez-les.` },
  { id: 'd16', theme: 'Surprise', text: `Prépare le petit-déjeuner ou le café de l'autre demain matin.` },
  { id: 'd17', theme: 'Souvenirs', text: `Remémorez-vous votre premier rendez-vous, étape par étape.` },
  { id: 'd18', theme: 'Tendresse', text: `Faites-vous un bisou qui dure un peu plus longtemps que d'habitude.` },
  { id: 'd19', theme: 'Aventure', text: `Planifiez ensemble une petite sortie pour la semaine prochaine.` },
  { id: 'd20', theme: 'Gratitude', text: `Dites une chose pour laquelle vous êtes reconnaissant·e aujourd'hui.` },
  { id: 'd21', theme: 'Complicité', text: `Éteignez les écrans une heure ce soir et discutez, simplement.` },
  { id: 'd22', theme: 'Souvenirs', text: `Prenez une photo de vous deux, juste pour le plaisir du moment.` },
  { id: 'd23', theme: 'Surprise', text: `Surprends l'autre avec sa petite douceur préférée.` },
  { id: 'd24', theme: 'Souvenirs', text: `Recréez votre premier rendez-vous, version maison.` },
  { id: 'd25', theme: 'Gratitude', text: `Écris trois raisons pour lesquelles tu es fier·e de nous.` },
  { id: 'd26', theme: 'Tendresse', text: `Regardez le coucher de soleil (ou le ciel) ensemble, en silence.` },
  { id: 'd27', theme: 'Jeu', text: `Apprenez ensemble un mot tendre dans une nouvelle langue.` },
  { id: 'd28', theme: 'Surprise', text: `Faites un câlin par surprise dans la journée, sans prévenir.` },
  { id: 'd29', theme: 'Complicité', text: `Partagez un dessert dans la même assiette, une seule cuillère.` },
  { id: 'd30', theme: 'Rêves', text: `Dressez ensemble une liste de rêves à réaliser à deux.` },
  { id: 'd31', theme: 'Surprise', text: `Laisse un message vocal tendre que l'autre découvrira plus tard.` },
  { id: 'd32', theme: 'Tendresse', text: `Complimentez-vous sur une qualité invisible de l'autre.` },
  { id: 'd33', theme: 'Complicité', text: `Rangez une pièce ensemble, en musique, comme un jeu.` },
  { id: 'd34', theme: 'Souvenirs', text: `Rappelez-vous votre plus beau voyage, ou rêvez du prochain.` },
  { id: 'd35', theme: 'Tendresse', text: `Offrez-vous un moment calme et parlez de votre semaine.` },
  { id: 'd36', theme: 'Jeu', text: `Faites une partie d'un jeu à deux : le perdant offre un câlin.` },
  { id: 'd37', theme: 'Rêves', text: `Écrivez une mini-lettre d'amour à relire dans un an.` },
  { id: 'd38', theme: 'Communication', text: `Demandez à l'autre : « De quoi as-tu besoin de moi en ce moment ? »` },
  { id: 'd39', theme: 'Complicité', text: `Créez une playlist « nous deux » avec trois titres chacun.` },
  { id: 'd40', theme: 'Tendresse', text: `Offrez-vous un moment sans rien faire, juste blottis l'un contre l'autre.` },
  { id: 'd41', theme: 'Aventure', text: `Lancez un projet minuscule ensemble : une plante, un dessin, une recette.` },
  { id: 'd42', theme: 'Souvenirs', text: `Redites-vous votre tout premier « je t'aime », ou imaginez-le.` },
  { id: 'd43', theme: 'Surprise', text: `Surprends l'autre avec un café au lit ou une attention matinale.` },
  { id: 'd44', theme: 'Aventure', text: `Faites une balade nocturne et comptez les étoiles (ou les lampadaires).` },
  { id: 'd45', theme: 'Gratitude', text: `Terminez la journée en vous disant chacun votre moment préféré.` },
].map((d) => ({ ...d, type: 'defi' }))

export const ALL = [...QUESTIONS, ...DEFIS]

const BY_ID = new Map(ALL.map((p) => [p.id, p]))

export function getPromptById(id) {
  return BY_ID.get(id) || null
}

export function poolForMode(mode) {
  if (mode === 'question') return QUESTIONS
  if (mode === 'defi') return DEFIS
  return ALL
}
