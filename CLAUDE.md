# Mi Madrid — instructions projet

App Flutter de suivi du **Real Madrid**, toutes compétitions. Android principal
(cible : Galaxy S21 SM_G991U en USB / adb). Toujours répondre en français.

## Principe directeur

Même logique que WC4ME (`~/wc4me`) : l'app fait **une seule chose** — suivre le
Real Madrid — et rien d'autre. Pas d'autres clubs à suivre, pas de fil d'actu
généraliste, pas de partage social, pas de pub. Devant un arbitrage, retirer
plutôt qu'ajouter.

## Données — API publique ESPN (gratuite, sans clé)

Real Madrid = **team id 86**. Saison ESPN = année de début (2026 = 2026-27).

Le calendrier complet demande **deux appels par compétition**, car le `schedule`
par défaut ne renvoie que les matchs **joués** :

- joués : `site/v2/sports/soccer/<comp>/teams/86/schedule?season=<année>`
- à venir : le même avec **`?fixture=true`**

Les compétitions dont la saison n'est pas encore publiée renvoient les données
d'une saison antérieure — `_loadCompetition` les écarte en comparant
`season.year` à l'année demandée. C'est normal en début de saison : la C1 et la
Coupe du Roi n'apparaissent qu'une fois les tirages faits.

Autres endpoints utilisés :
- effectif : `.../esp.1/teams/86/roster` (30 joueurs)
- classement : `apis/v2/sports/soccer/<comp>/standings`
- feuille de match : `.../<comp>/summary?event=<id>`

Pièges rencontrés :
- Le score est un **objet** (`{value, displayValue}`) dans `schedule` mais une
  **chaîne** dans `scoreboard` — `_scoreOf` gère les deux.
- `scoreboard?dates=…` plafonne à **100 événements** quelle que soit la plage :
  inutilisable pour une saison entière, d'où l'approche `schedule`.
- ESPN **n'a pas de portraits** pour les joueurs de football ; le roster fournit
  en revanche un drapeau de nationalité, utilisé sur les cartes joueur. Les
  portraits viennent des fichiers fournis par l'utilisateur.
- ESPN renvoie parfois du HTML au lieu du JSON : `EspnClient` retente une fois
  puis rend `null` plutôt que de planter.

## Design system

Inspiré de maquettes Dribbble (Geex Arts / Slava Kornilov) retenues par
l'utilisateur, transposé au club. Principe qu'il a formulé lui-même : **peu
d'éléments, mais qui osent**. Devant un arbitrage, retirer plutôt qu'ajouter,
et grossir plutôt qu'adoucir.

### Couleurs — `lib/theme/app_colors.dart`

| rôle | valeur |
|---|---|
| bleu Real | `#004996` — **réservé à la Ligue des champions** |
| jaune Real | `#FCBF00` — couleur de service par défaut |
| teintes claires | `blueSoft`, `blueSofter`, `yellowSoft`, `yellowSofter`, `greySoft` |
| fond | blanc `#FFFFFF` |
| encre | `#0A0A0A`, secondaire `#6E6A63`, effacée `#A8A39B` |

`AppColors.onBlock(color)` choisit noir ou blanc selon la luminance : à
utiliser partout plutôt que de coder la couleur de texte en dur.

Le fond de l'affiche vient de `Competition.posterBackground` : blanc partout,
bleu pour la C1. Une soirée de C1 doit se voir au premier coup d'œil.

### Typographie — `lib/theme/app_theme.dart`

**Sora** (Bold 700 / ExtraBold 800), embarquée dans `assets/fonts`, seule
famille de l'app. `ThemeData` porte un `fontFamily` par défaut : sans lui,
tout `Text` sans style explicite retombe silencieusement sur Roboto.

- `AppTheme.display(size)` — titres, noms, chiffres géants
- `AppTheme.numeric(size)` — chiffres tabulaires (compteurs qui ne tressautent pas)
- `AppTheme.label` / `labelOn(color)` — petites capitales espacées
- `AppTheme.body(size)` — texte d'interface

Graisses plafonnées à **700** : au-delà, Flutter grasseye synthétiquement.

Historique utile : Integral CF (version DEMO) a été essayée puis abandonnée —
elle **filigrane** certains caractères (`/`, `-`, chiffre `4`) et n'a aucun
glyphe accentué. Invisible dans la table de caractères, seulement à l'écran.

### Formes — les trois briques

- **`ArchPanel`** (`lib/widgets/arch_panel.dart`) — bord supérieur en arche
  asymétrique (`dipLeft` 78, `dipRight` 34) plus un contour fin décalé
  (`lift`). C'est la forme du panneau de l'accueil.
- **`CutCornerClipper`** (`lib/widgets/cut_corner.dart`) — coin haut-gauche
  biseauté, les trois autres arrondis. Silhouette des cartes joueur.
- **`DashedBadge` / `DashedCrest`** — carré arrondi à bordure pointillée.

Les aplats sont **pleine largeur et se touchent** ; pas de cartes flottantes à
bordure fine.

### Mouvement

- **`Reveal`** — apparition coordonnée par une **timeline unique** passée en
  paramètre, avec des fenêtres qui se chevauchent. Ne jamais donner un
  contrôleur par widget : l'enchaînement paraîtrait désordonné.
- **`GlitchText`** — dédoublement chromatique + tranches décalées, **une seule
  fois** à l'apparition. En boucle, c'est illisible et fatigant.
- **`LoadingScreen`** — chargement : l'écusson pulse, sans ornement autour.
  `Shimmer` reste disponible pour un squelette.

### Chargement

`_ImagesGate` (dans `home_screen.dart`) retient l'affiche tant que les écussons
des deux clubs, le logo de la compétition et la photo du joueur ne sont pas en
cache. Sans cela l'écran apparaît troué et se remplit image par image.

Deux règles apprises : `precacheImage` doit recevoir **`onError`** (un
`catchError` laisse l'échec remonter au gestionnaire global et casse les
tests), et un **plafond de 6 s** évite l'écran figé si le réseau ne répond pas.

### Photos de joueurs sur l'affiche

Un joueur est tiré **par match** (`PlayerPhotos.pickAthlete(match.id)`) : le
tirage est déterministe, donc stable d'un rafraîchissement à l'autre. Son
identifiant sert ensuite à retrouver nom et numéro dans l'effectif — le numéro
s'affiche en géant translucide derrière lui.

## Photos de joueurs

`assets/players/` — découpes officielles RGBA à fond transparent, 420 px de
large, cadrage identique. Fournies par l'utilisateur (realmadrid.com) : **ESPN
n'a aucun portrait pour le football**.

Elles sont **exclues du dépôt** (visuels officiels du club) : `.gitignore`
écarte `assets/players/*.webp` et `*.png`, seul `.gitkeep` est versionné —
sans le dossier, la déclaration d'assets du `pubspec` fait échouer le build
sur un clone frais. Les fichiers restent en local.

L'association joueur ↔ photo est **manuelle et par identifiant ESPN**
(`lib/data/player_photos.dart`). Un appariement automatique par nom se trompe
silencieusement — « BRAHIM » correspond aussi à *Ibrahima* Konaté. À reprendre
à chaque mercato.

Les photos doivent être **alignées par le haut** : les hauteurs varient (560 à
1059 px) alors que les têtes sont cadrées pareil. Une mise à l'échelle
« remplir » donnerait des têtes de tailles différentes d'un joueur à l'autre.

Sans photo à ce jour : Sergio Mestre, Mario Rivas, Jorge Cestero, Alexis Ciria
→ repli sur `assets/players/SILHOUETTE.png`.

## Captures de contrôle

`test/home_golden_test.dart` rend l'accueil avec des données de test et écrit
`test/goldens/home.png` — c'est le seul moyen de juger le rendu sans appareil
branché. Il **charge les vraies polices via `FontLoader`** : `flutter test` ne
charge pas celles déclarées dans `pubspec.yaml`, et sans ce chargement manuel
chaque glyphe est dessiné en rectangle plein.

**Piège** : la capture ne prouve donc **rien** sur la déclaration `pubspec`.
Elle affichera Anton même si le `pubspec` est cassé. La seule preuve que les
polices partent bien dans l'app est le contenu de l'APK :

```
unzip -p build/app/outputs/flutter-apk/app-release.apk \
  assets/flutter_assets/FontManifest.json
```

De même, **`ThemeData` doit porter un `fontFamily` par défaut** : sans lui, le
moindre `Text` sans style explicite retombe silencieusement sur Roboto. C'est
passé inaperçu une première fois précisément parce que la capture, elle, était
bonne.

Régénérer après un changement visuel :
`flutter --no-version-check test --update-goldens`

## Architecture

- `lib/data/` — `EspnClient` (HTTP + retry), `RealMadridApi` (agrégation
  multi-compétitions, classements, feuilles de match).
- `lib/models/` — `Match` (avec le point de vue Real : `madridAtHome`,
  `opponent`, `madridScore`, `result`), `Team` (club), `Player`, `Competition`
  (liste des compétitions suivies + couleurs), `MatchEvent`.
- `lib/state/app_state.dart` — chargement, filtres, détail à la demande,
  rafraîchissement automatique toutes les 45 s **uniquement si un match est en
  cours**.
- `lib/screens/` — 4 onglets : Accueil, Matchs, Effectif, Classement, plus la
  feuille de match et `loading_screen.dart`.
- `lib/widgets/` — les briques du design system : `ArchPanel`,
  `CutCornerClipper`, `DashedBadge`/`DashedCrest`, `PlayerCard`, `Reveal`,
  `GlitchText`, `Shimmer`, `AppNavBar`, `RemoteLogo`.
- `lib/util/clock.dart` — horloge injectable, indispensable pour figer les
  captures contenant un compte à rebours.

## Dépôt

`git@github.com-ssbx:ssbx04/mi_madrid.git`, branche `main`.

L'utilisateur a **deux identités SSH** : `github.com-ssbx` (perso, compte
`ssbx04`) et `github.com-refonte` (travail). L'URL du remote doit passer par
l'alias, sinon `github.com` prend la clé par défaut. Son identité git
**globale** est celle du travail : ce dépôt porte donc une identité **locale**
(`ssbx04` / `asacademique@gmail.com`).

## Build

`flutter analyze` → `flutter build apk --release` → `flutter install -d <device> --release`.

**Toujours passer `--no-version-check`** : sans lui, le contrôle de version
Flutter reste bloqué sur un `git remote-https` vers github.com dans cet
environnement.

La permission `INTERNET` a été ajoutée au manifeste principal : Flutter ne
l'inclut que dans les builds debug/profile, l'app release serait sans réseau.

## État au 2026-08-29

Terminés et conformes au design system : **Accueil** (affiche du prochain
match) et **Effectif** (cartes en grille). La barre de navigation et l'écran
de chargement aussi.

## Reste à faire

**Écran Matchs** — c'est le prochain chantier. L'écran actuel
(`matches_screen.dart`) date d'avant la refonte : il faut le reprendre avec le
design system ci-dessus. Les cartes de match de la référence portent : les deux
écussons en carré pointillé, la date (jour en gros, mois en petit), l'heure
bicolore (heure pleine, minutes atténuées) et les noms sur deux lignes
bicolores. `lib/widgets/match_row.dart` en contient déjà une première version.

Les écrans **Classement** et **Feuille de match** datent aussi d'avant la
refonte.

Notifications temps réel (buts, coups d'envoi). Le schéma est éprouvé dans
WC4ME : FCM + backend Node sur Render qui poll ESPN et pousse par topic.
