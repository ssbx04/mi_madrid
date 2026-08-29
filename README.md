# Mi Madrid

Suivi du Real Madrid, toutes compétitions — LaLiga, Ligue des champions, Coupe
du Roi, Supercoupes, Mondial des clubs et amicaux — dans une app Flutter qui ne
fait que ça.

## Écrans

- **Accueil** — match en cours ou prochain match avec compte à rebours, forme
  sur les cinq derniers matchs, dernier résultat, place au classement.
- **Matchs** — calendrier de la saison groupé par mois, filtrable par
  compétition.
- **Effectif** — les 30 joueurs, groupés par poste, avec numéro et nationalité.
- **Classement** — LaLiga et phase de ligue de C1, ligne du Real surlignée.
- **Feuille de match** — score, faits de jeu, statistiques et compositions.

## Données

API publique ESPN, gratuite et sans clé. Aucun compte, aucune configuration.

## Photos de l'effectif

Les portraits détourés des joueurs ne sont **pas versionnés** : ce sont des
visuels officiels du club. Déposez vos propres fichiers dans
`assets/players/` puis renseignez la correspondance joueur ↔ fichier dans
`lib/data/player_photos.dart`, qui associe chaque identifiant ESPN à son
image. Sans eux l'app fonctionne : une silhouette générique prend le relais.

## Lancer

```
flutter pub get
flutter run
```

Voir `CLAUDE.md` pour les détails d'architecture et les pièges de l'API.
