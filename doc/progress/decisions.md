# Décisions — à ne JAMAIS perdre

> Règle : **seuls les faits marquants** sont consignés ici, avec leur support éventuel (maquette, paramètres exacts) dans le dépôt.
>
> **Ce qui mérite une décision.** Une entrée qui recopie le plan cible ou la documentation n'a pas sa place ici : ce serait
> une seconde copie, vite fausse. Avant d'écrire une entrée :
>
> - **Est-ce un choix majeur, déterminant pour l'application ?** Sinon, ce n'est pas une décision.
> - **Le choix est-il déjà déterminé ?** Alors il n'est pas nouveau. Il manque peut-être de la documentation : c'est elle
>   qu'on complète.
> - **Un choix de technologie contre une autre** est important.
> - **Le style d'affichage d'un message** ne l'est pas.
> - **Un choix d'algorithme non déterminant** ne l'est pas. **Un algorithme donné par l'opérateur, ou déterminant**, l'est
>   très probablement.
> - **Un choix déjà fait qui a posé problème** est important : jugé peu important au final, source d'un conflit entre
>   décisions, ou cause d'un défaut dans l'application. On le consigne sur l'entrée concernée quand elle existe.
>
> La liste n'est pas close : elle se complète quand un cas nouveau se présente.
> Ces fichiers vivent sur la machine — jamais uniquement dans une discussion ou un environnement éphémère.
>
> **D'où vient la décision.** Chaque entrée le dit sous son titre, parce que les deux n'ont pas le même poids :
> *Demandée par l'utilisateur* — elle vient d'une demande ou d'un arbitrage explicite, et ne se rediscute pas sans lui ;
> *Prise par l'agent* — choix technique assumé seul, qui peut être remis en cause par une simple remarque ;
> *Origine non tracée* — ancienne entrée dont le texte ne permet pas de trancher. À relire avant de s'en prévaloir.
>
> **Numérotation** : les décisions sont numérotées `Dnn`, définitivement. Un numéro
> n'est jamais réattribué, même si la décision est plus tard remplacée (on ajoute
> alors une nouvelle décision qui indique celle qu'elle remplace).
> Cette numérotation est **indépendante** de celle des questions (`Qn`, réutilisable
> une fois les questions répondues).

---

## Sommaire

Uniquement des renvois : les titres vivent plus bas, une seule fois. Ajouter une décision = ajouter son numéro à une
ligne — `scripts/dev/check-doc.ps1` refuse une décision absente d'ici.

- **Identité et nommage** — **D129** · D03 · D04 · D05 · D28 · D30 · D41 · D72 · D108 · D115
- **Structure du dépôt** — D29 · D32 · D33 · D35 · D55
- **Documentation** — D91 · D92 · D93 (revu) · D98 · D119 · D120
- **Configuration** — D15 · D18 · D56 · D57
- **Interface** — **D132** · **D130** · D127 · D01 · D02 · D08 · D09 · D19 · D20 · D23 · D25 · D26 · D27 · D37 · D38 · D42 · D45 · D46 · D48 · D49 · D50 · D58 · D59 · D66 · D68 · D69 · D70 · D71 · D88 · D89 · D94 · D95 · D102 · D105 · D114
- **Installation, déploiement et mise à jour** — D07 · D11 · D22 · D77 · D78 · D79 · D81 · D84 · D87 · D96 · D97 · D99 · D101 · D106 · D107 (revu) · D110 · D112 · D117 · D123
- **Sécurité, droits et multi-comptes** — **D131** · **D128** · D34 · D65 · D67 · D73 · D104 · D109
- **Sondes, actions et tâches de fond** — **D134** · D50bis · D53 · D54 · D60 · D61 · D80 · D82 · D83 · D85 · D113 · D124 · D125 · D126
- **Outillage** — **D133** · D06 · D21 · D24 · D40 · D44 · D47 · D52 · D64 · D75 · D86 · D90 · D116 · D118
- **Méthode de travail** — D10 · D12 · D13 · D14 · D16 · D17 · D31 · D36 · D39 · D43 · D51 · D62 · D63 · D74 · D76 · D100 · D103 · D121
---

## D01 — Icône du tray : « v1 — jauge à graduations »

*Demandée par l'utilisateur.*

**Nom de référence : `icône tray v1 — jauge à graduations`.**
Provenance historique : proposée comme « option B — Teinte 0,72 » dans la maquette
`doc/maquettes-validees/icone-tray_needle-liseres2.html`. Ce libellé d'option n'a plus
cours (voir **D04**) ; il n'est conservé ici que pour retrouver la maquette d'origine.

Caractéristiques (en fractions de la taille `s`) :
- anneau : rayon `0.45`, trait `0.024`, couleur du statut à opacité `0.35` ;
- piste (fond d'arc) : couleur `#30363d`, largeur `sw = 0.11`, extrémités rondes, de `135°` sur `270°` ;
- arc de valeur : couleur du statut, largeur `0.11`, de `135°` sur `frac*270°` ;
- **graduations** : **7** traits radiaux de `r*0.98` à `r*0.80`, `#8b949e` opacité `0.35`, largeur `0.02`,
  aux angles `135° + (i/6)×270°` pour `i = 0..6` — donc **7 traits**, bornes comprises.
  *(Corrigé le 2026-08-22 : cette ligne annonçait « 6 traits », en reprenant la borne `/6` de la
  boucle au lieu du nombre de traits. Vérifié dans la maquette validée (`for(let i=0;i<=6;i++)`)
  ET dans le générateur déployé (`range(0,7)`) : les deux en tracent bien 7. Le code était juste,
  c'est la décision qui était mal transcrite.)* ;
- aiguille : du **talon** `pt(-0.06, ang)` à la pointe `pt(r*0.92, ang)` ;
  - liseré : teinte foncée `darken(couleur, 0.72)` opacité `0.95`, largeur `0.098` ;
  - aiguille : couleur du statut, largeur `0.082` ;
- moyeu : couleur du statut, rayon `0.095` ; point central blanc `#f0f6fc` rayon `0.042` ;
- fractions du niveau : conforme `0.88`, à surveiller/démarrage `0.50`, erreur `0.14` ;
- couleurs : ok `#3fb950`, warn `#d29922`, err `#f85149`.

**Statut reflété** : celui de l'APP (via `/health`) — 3 états seulement : marche (vert) /
démarrage (orange) / erreur ou arrêt (rouge). Jamais l'état des composants.

**CONFIRMÉ par l'utilisateur** : on garde graduations + talon d'aiguille, fidèle à la maquette.

> Historique à ne pas perdre : le 21/08, graduations et talon avaient été **supprimés** (jugés
> « bruit à 16 px ») — `SUIVI.md` en garde la trace. Cette suppression a été **annulée** : la
> présente décision, plus récente, fait foi, et le code déployé la respecte.

## D02 — Reproduction de l'icône en `.ico` (déployée)

*Origine non tracée — relire avant de s'en prévaloir.*

- Générée à l'identique de **D01** par `apps/client/assets/generate-icons.ps1` (GDI+ ; c'était
  `generate-icons.py` et Pillow jusqu'au 07/10, où D41 a repris le dessus : un outil Windows s'écrit en PowerShell)
  → `ok.ico` / `warn.ico` / `error.ico` (multi-résolutions 16→256).
- Chargées par `tray.ps1` (fonction `setIcon`). *Mis à jour :* le repli GDI+ décrit ici a été
  **supprimé** (**D38**) ; en cas d'échec de lecture, un simple disque de la couleur du statut
  est dessiné et l'échec est journalisé.

## D03 — Nom du projet

*Demandée par l'utilisateur.*

- **Dépôt GitHub** : « Vigie Windows » (slug `vigie-windows`), https://github.com/Cartman34/vigie-windows
- **Interface** : nom court **« Vigie »**, affiché **à la place de « Control Panel »** (discret,
  pas en gros dans la barre). Le titre principal de la barre reste le **nom de la machine** (dynamique).

---

## D04 — Nommage des options validées : « vX — nom descriptif »

*Demandée par l'utilisateur.*

Une option retenue **perd son numéro d'option** (A/B/C…), qui n'a de sens que pendant
l'arbitrage. Elle est renommée « **vX — nom descriptif** » : la version tranche l'antériorité,
le nom dit de quoi il s'agit. Exemple : « icône tray v1 — jauge à graduations » (**D01**).
Le libellé d'origine peut rester mentionné comme simple provenance vers la maquette.

## D05 — « HYPERION » est le nom de la machine, pas celui du projet

*Demandée par l'utilisateur.*

Le projet s'appelle **Vigie**, le dépôt **vigie-windows**. « HYPERION » est le nom de la
machine de l'utilisateur : sa présence dans le code est un **nom de machine codé en dur**,
donc un défaut de généricité — pas un point cosmétique optionnel. Il est éliminé du projet
(code, identifiants techniques, documentation).

Renommages retenus :

| Avant | Après |
|---|---|
| Tâche planifiée `HyperionControlPanel` | `Vigie` |
| Raccourci bureau `HYPERION Control Panel.url` | `Vigie.url` |
| Mutex de l'app cliente `HyperionControlPanelTray` | `VigieClient` *(renommé le 30/09/2026, D108)* |
| Mutex `Local\HcpState_<sonde>` | `Local\VigieState_<sonde>` |
| Mutex `Local\HcpStateRecompute` | `Local\VigieStateRecompute` |
| Types .NET `HcpNative`, `HcpDarkColors` | `VigieNative`, `VigieDarkColors` |
| Variables d'environnement `HCP_BACKEND`, `HCP_TOKEN`, `HCP_PORT` | `VIGIE_BACKEND`, `VIGIE_TOKEN`, `VIGIE_PORT` |
| Titre `apps/backend-pode/api/openapi.yaml` « HYPERION Control Panel API » | « Vigie API » |
| `backend/demarrer-hyperion.vbs` | `scripts/start-vigie.vbs` |

**Exception** : `doc/maquettes-validees/` n'est pas retouché — c'est l'archive des supports
de décision, on n'y réécrit pas l'histoire.

## D06 — Validation du JS du front : navigateur, pas Node

*Demandée par l'utilisateur.*

**Node n'est pas installé** sur la machine et **n'est pas ajouté** : le projet n'a aucune
dépendance JS (pas de `package.json`, pas de build, un seul fichier HTML servi tel quel) ;
installer un runtime permanent pour une seule vérification syntaxique n'est pas justifié.

Validation retenue : charger `apps/frontend-web/index.html` en `file://` dans un navigateur et lire
la console. Cela couvre **plus** que `node --check` : erreurs de syntaxe, erreurs d'exécution,
rendu réel, et le repli sur la maquette `mock/state.json` qui est précisément le mode `file://`.
`node --check` sera réintroduit si le front acquiert un jour une vraie chaîne de build.

Le PowerShell reste validé par le Parser : `[System.Management.Automation.Language.Parser]::ParseFile(...)`.

## D07 — L'installation bascule sur le dépôt

*Origine non tracée — relire avant de s'en prévaloir.*

L'app installée (tâche planifiée) pointait encore sur l'ancien espace de travail
`C:\EspaceRestreint\Workspaces\AiTeam\LocalWork\hyperion-control-panel`, alors que les
sources vivent désormais dans `C:\EspaceRestreint\Workspaces\Git\vigie-windows`.
Vérifié : les deux copies étaient **identiques** (74 fichiers, aucun écart d'empreinte).

**État : NON FAIT au 2026-08-22** — exige un PowerShell administrateur, impossible depuis la
session de l'agent. Ce qui suit décrit la **cible**, pas l'existant.

- La tâche planifiée doit être repointée sur le **dépôt principal**
  (`C:\EspaceRestreint\Workspaces\Git\vigie-windows\backend\tray.ps1`) — **jamais** sur un
  worktree, qui est temporaire.
- L'ancien espace de travail est **renommé** (suffixe `.old`) et non supprimé ; sa suppression
  n'aura lieu qu'après confirmation explicite que tout fonctionne.
- Outil : `scripts/uninstall-legacy.ps1` (voir **D11**) retire la tâche et le raccourci hérités
  et met l'ancien dossier de côté. `scripts/install-autostart.ps1` enregistre la tâche courante.
  Les deux exigent un PowerShell **administrateur**.

## D08 — Écran de chargement (splash)

*Demandée par l'utilisateur.*

Un écran de chargement soigné affiche **« Vigie » en gros** au démarrage, **à chaque ouverture
de la fenêtre**, et s'efface dès le premier chargement réussi. Comportement régulier et
prévisible, plutôt qu'un affichage conditionnel au démarrage à froid du serveur.

## D09 — Lien GitHub retrouvable dans l'app

*Demandée par l'utilisateur.*

https://github.com/Cartman34/vigie-windows est accessible depuis **quatre** endroits :
le **splash**, une icône discrète dans la **topbar**, un **pied de page**, et l'entrée
**« À propos »** du menu du tray.

Les liens externes s'ouvrent dans une autre page ou un vrai navigateur (`target="_blank"`
+ `rel="noopener"`), jamais dans la fenêtre `--app` qui n'a pas de barre d'adresse.

## D10 — Branche de travail

*Demandée par l'utilisateur.*

Le travail se fait sur une branche dédiée (`claude/vigie-project-resume-*`), relue puis
fusionnée dans `main` par l'utilisateur. **La branche n'est pas supprimée à la fusion.**

## D11 — Un script de désinstallation dédié pour les vestiges

*Origine non tracée — relire avant de s'en prévaloir.*

Les installations antérieures au renommage laissent une tâche planifiée et un raccourci
**orphelins**. Les nettoyer suppose de connaître les anciens noms — ce que **D05** demande
justement d'éliminer du projet.

Arbitrage retenu : `scripts/uninstall-autostart.ps1` ne connaît **que** les noms courants,
et un script **dédié et jetable**, `scripts/uninstall-legacy.ps1`, porte seul les anciens noms.
Il est daté (vestiges antérieurs au 2026-08-22), idempotent, exige une session élevée
(il ne s'auto-élève pas, pour que son compte rendu reste lisible), supporte `-WhatIf`, et
**ne supprime jamais de dossier** : l'ancien espace de travail est seulement mis de côté
(suffixe `.old`). Le chemin de cet espace est un **paramètre sans valeur par défaut** —
un chemin de machine n'a rien à faire dans le code.

Une fois tous les postes migrés, ce fichier peut être supprimé : les anciens noms
disparaissent alors avec lui.

## D12 — `doc/en/agent-working/briefing.md` décrit l'environnement réel

*Demandée par l'utilisateur.*

La section « Contraintes environnement » décrivait une VM Linux éphémère (Cowork/`device_bash`,
« pas de pwsh », « git ne peut pas s'initialiser »). Elle est réécrite pour la machine réelle :
outils présents, outils volontairement absents (Node, cf. **D06**), méthode de validation de
chaque langage, privilèges (session non élevée), et ce qu'on ne committe jamais.

## D13 — `CHANGELOG.md` est tenu à jour

*Demandée par l'utilisateur.*

Le CHANGELOG s'était arrêté au 2026-08-19 alors que `SUIVI.md` journalisait les sessions
suivantes. Il est complété. Les deux fichiers ont des rôles distincts et sont conservés :
`SUIVI.md` = journal de travail détaillé (état courant, TODO, décisions techniques) ;
`CHANGELOG.md` = ce qui change **pour l'utilisateur de l'app**, par date.

## D14 — Rythme de commit et push (REMPLACE la version initiale)

*Demandée par l'utilisateur.*

Un commit unique par lot de travail terminé, sur la branche dédiée (**D10**),
**puis push immédiat sans demander**.

Ne **jamais** poser la question « est-ce que je pousse ? » : c'est une branche dédiée,
relue avant fusion (**D10**), donc pousser est sans risque et le demander est une
interruption inutile. La règle initiale « pas de push sans accord explicite » est
**annulée** par l'utilisateur.

## D15 — Une valeur unique n'est définie qu'à UN SEUL endroit

*Demandée par l'utilisateur.*

Règle générale, pas un cas particulier : toute valeur unique du produit (port,
adresse d'écoute, URL, chemin, nom, délai…) a **une seule** définition, dont tout
le reste dérive. Aucune recopie, aucun « en dur » qui doublonne une source existante.

Cas déclencheur : `install-autostart.ps1` écrivait `http://127.0.0.1:47600/` en dur
dans le raccourci bureau alors que `config.psd1` porte déjà `BindAddress` et `Port`
et que `Get-Config` existe — changer le port produisait un raccourci mort.

Corollaire déjà appliqué : l'URL du dépôt est une constante unique par langage
(`REPO_URL` / `$RepoUrl`, **D09**).

## D16 — Traiter tout le backlog, dans l'ordre reçu

*Demandée par l'utilisateur.*

Les sujets du backlog se traitent **tous**, **dans l'ordre**, l'un après l'autre.
Ne pas demander à l'utilisateur lequel prendre ensuite : l'ordre est déjà donné.
Un sujet réellement bloqué (droits, décision manquante) est signalé et **sauté**,
le suivant est traité — on ne s'arrête pas au blocage.

## D17 — Ne se charger que d'informations utiles

*Origine non tracée — relire avant de s'en prévaloir.*

Ne pas aller lire d'anciennes entrées, d'anciens fichiers ou d'anciennes sections
quand ce n'est pas nécessaire à la tâche en cours. Le contexte est une ressource :
le remplir d'informations inutiles dégrade le travail. Corollaire : ne pas soulever
de questions cosmétiques sur du contenu ancien qu'on n'avait aucune raison d'ouvrir.

## D18 — Configuration : un socle versionné générique + une surcharge locale

*Demandée par l'utilisateur.*

`apps/backend-pode/config/config.psd1` est **versionné et générique** : il porte LA définition de chaque
valeur et ne contient plus rien de propre à une machine. `ToolsPath` y vaut `''`.

`apps/backend-pode/config/config.local.psd1` est **ignoré par git**, optionnel, et surcharge les seules
valeurs qui ne peuvent pas être génériques (chemins d'une machine donnée).
`apps/backend-pode/config/config.local.sample.psd1` est le modèle versionné qui documente ce qu'on peut
y surcharger. `Get-Config` fusionne les deux, et **échoue avec un message explicite**
si le fichier local est illisible.

Toute valeur dérivée est calculée à UN endroit (**D15**), dans `lib/common.ps1` :
`Get-AppUrl`, `Get-ApiUrl`, `Get-ToolsPath`, `Get-AdminRoot`, et la réponse commune
`New-ToolsMissingResult`. Plus aucune URL ni port en dur ailleurs dans le code.

L'outillage externe est **optionnel** : `ToolsPath` vide ou introuvable → les actions qui
en dépendent rendent un message clair au lieu d'échouer obscurément. Un clone neuf
fonctionne donc sans configuration, avec ces actions désactivées.

> *Mis à jour :* « avec ces actions désactivées » n'était pas tenable pour la fonction
> **phare** du produit. Le verrouillage de Windows Update (`update-mode-on`,
> `update-mode-off`) et son audit (`run-audit`) sont désormais **natifs**, dans
> `lib/common.ps1` (`Set-UpdateLock`, `Invoke-UpdateAudit`, `Get-UpdateLockState`,
> `Get-UpdateTaskCatalog`) : une installation faite depuis GitHub dispose de la fonction
> entière. `ToolsPath` reste *préféré* s'il porte `update-mode.ps1`, jamais requis.
>
> *Mis à jour (suite) :* les bascules **VBS** et **intégrité mémoire** le sont aussi
> (`Set-DeviceGuardFeature`, `Get-DeviceGuardState`, `Get-DeviceGuardCatalog`).
> **Plus aucune fonction ne dépend de `ToolsPath`.** Seule `open-folder` l'utilise encore,
> et c'est légitime : elle ouvre un dossier *configuré*. Règle qui en découle — une action
> qui ne peut rien faire n'est **pas proposée** par sa sonde : un bouton mort est pire que
> pas de bouton.

**Exception assumée** : dans `server.ps1`, la liste blanche anti-CSRF garde `127.0.0.1` et
`localhost` en littéral. Ce n'est **pas** une copie de `BindAddress` mais la liste des
origines de **bouclage**, volontairement fixe : même si `BindAddress` changeait, seule une
origine locale doit être acceptée. Le port, lui, dérive bien de la config.

## D19 — Menu du tray : style Windows 11

*Demandée par l'utilisateur.*

Le menu contextuel de la barre système suit la référence « menu sombre arrondi type Win11 » :

- **Coins arrondis natifs** via DWM (`DwmSetWindowAttribute`, `DWMWA_WINDOW_CORNER_PREFERENCE`
  = `DWMWCP_ROUND`), et non par découpe de région : on conserve l'anticrénelage et l'ombre
  système. Couleur de bordure posée par `DWMWA_BORDER_COLOR`. Appliqué à chaque ouverture
  (idempotent, le menu peut recréer son handle).
- **Survol encarté et arrondi** (rayon 5 px, marge latérale 5 px) au lieu d'une bande pleine
  largeur — c'est la différence la plus visible avec le rendu WinForms par défaut.
- **Items de 32 px** (mesuré), séparateurs fins et encartés alignés sur les mêmes marges.
- Palette définie **une seule fois** dans `VigieMenuPalette` (**D15**) : la table de couleurs
  et le renderer y puisent tous les deux.
- Couleur et hauteur des items sont posées par **une seule boucle** sur `$menu.Items`, plus
  item par item.

Tout échec (compilation, DWM) retombe silencieusement sur le rendu par défaut : le menu reste
utilisable. Sur une version antérieure à Windows 11, l'appel DWM échoue sans dommage.

**Piège à retenir** : `System.Drawing` est scindé en plusieurs assemblages — `Color` vient de
`System.Drawing.Primitives`, `Graphics` et `GraphicsPath` de `System.Drawing.Common`. Un
`Add-Type` qui ne référence que le premier échoue sur `Drawing2D`.

## D20 — WSL inactif est signalé : champ ET carte en rouge

*Demandée par l'utilisateur.*

« WSL inactif » est un **état à signaler**, pas un état normal : le champ « Statut » **et**
la carte passent en rouge. La carte reçoit un lisere gauche rouge de 4 px et le badge
« Problème » ; le bouton « Démarrer » reste proposé.

Cela corrige au passage une **contradiction** : le champ était déjà rouge alors que la carte
restait neutre. Désormais les deux dérivent de la **même** variable, ils ne peuvent plus
diverger. WSL **non installé** reste neutre : on ne reproche pas à une machine de ne pas
l'avoir installé.

**Exigence explicite de l'utilisateur : ce choix doit rester trivial à rebasculer.**
Il tient donc en **une seule ligne**, en tête de `apps/backend-pode/probes/wsl/wsl.probe.ps1`, sous un
bandeau de commentaire qui énumère les valeurs possibles :

```powershell
$inactiveSeverity = 'error'   # 'error' rouge | 'warn' orange | 'neutral' gris
```

Aucune autre ligne n'est à toucher, et **rien** n'est à changer côté front : les trois valeurs
sont déjà rendues. Vérifié en exécutant la sonde réelle sur les **6** combinaisons
(3 sévérités × actif/inactif) : carte et champ concordent à chaque fois.

Ce réglage vit dans la sonde et non dans `config.psd1` : c'est une décision **produit**,
pas une valeur propre à une machine (**D18**).

## D21 — Le contrat accepte `neutral` comme statut de module

*Origine non tracée — relire avant de s'en prévaloir.*

`apps/backend-pode/api/openapi.yaml` déclarait `enum: [ok, warn, error]` pour le statut d'un module, alors que
`New-ModuleObject` accepte `neutral` et que les sondes en émettent (ex. WSL non installé).
Le contrat était faux : `neutral` y est ajouté et documenté. L'implémentation était juste.

## D22 — Jamais d'invite UAC « nue » : expliquer avant de demander

*Demandée par l'utilisateur.*

Quand un script de Vigie a besoin des droits administrateur, il affiche **d'abord** une
fenêtre qui dit ce qui va être modifié et pourquoi, **puis seulement** déclenche l'invite UAC.
Même principe qu'Android, qui explique une permission avant de la demander.

- L'utilisateur peut refuser **sans qu'aucune invite système n'apparaisse**.
- La fenêtre énumère les changements concrets (tâche, raccourci, dossier) et précise
  explicitement ce qui n'est **pas** touché.
- Échap et la croix **refusent** (`CancelButton`), jamais l'inverse.
- Sans interface graphique (session sans bureau, exécution automatisée), on explique en
  console et on **refuse par défaut** ; `-Yes` permet un lancement délibérément automatisé.

Implémentation partagée dans `lib/common.ps1` — chaque script avait auparavant **sa propre
copie** du bloc d'élévation :

| Fonction | Rôle |
|---|---|
| `Test-IsElevated` | le test d'élévation, rédigé une seule fois |
| `Show-ElevationRationale` | la fenêtre explicative, renvoie le consentement |
| `Invoke-ElevatedSelf` | relance le script en élevé **en conservant ses paramètres** et restitue sa sortie |
| `ConvertTo-PSLiteral` | échappement des apostrophes pour la ligne de commande élevée |
| `Set-WindowChrome` | barre de titre sombre / coins arrondis / couleur de bordure (DWM) |

Utilisé par `install-autostart.ps1`, `uninstall-autostart.ps1` et `uninstall-legacy.ps1`.
Code de retour **3** = refusé par l'utilisateur (distinct d'un échec).

**Point technique** : un processus lancé avec `-Verb RunAs` ne peut pas voir sa sortie
redirigée. `Invoke-ElevatedSelf` passe donc par `-Command` + un fichier journal, relu et
réaffiché par le processus appelant : le compte rendu n'est jamais perdu.

**Corollaire (D15)** : la signature P/Invoke `DwmSetWindowAttribute` n'est plus déclarée
qu'à un seul endroit (`Set-WindowChrome`). `tray.ps1` la déclarait de son côté pour les
coins arrondis de son menu (**D19**) ; il utilise désormais le helper partagé.

## D23 — Icône tray « v2 — jauge pleine à l'état conforme » (REMPLACE D01 sur ce point)

*Demandée par l'utilisateur.*

À l'état **conforme**, la jauge est **pleine** : fraction `1.00` au lieu de `0.88`.
Une jauge arrêtée avant la fin se lit comme « presque bon », ce qui n'est pas le message
voulu quand tout va bien.

- conforme : **1.00** (l'aiguille rejoint la fin de l'arc, en bas à droite) ;
- démarrage : `0.50` — inchangé ; erreur : `0.14` — inchangé.

Toute la géométrie de **D01** est conservée : seules les fractions changent.
Les `.ico` ont été **régénérés** (Pillow installé dans le scratchpad, pas dans le Python
de la machine).

> *Mis à jour :* cette décision exigeait de reporter la fraction à **deux** endroits
> (`generate-icons.py` et le repli GDI+ de `tray.ps1`). Le repli a depuis été **supprimé**
> (**D38**) : il n'existe plus qu'un seul endroit. La fraction d'erreur, elle, est passée
> à `0.17` (**D42**).

Le générateur est renommé `generer-icones_B.py` → **`generate-icons.py`** : la lettre
d'option ne survit pas à la validation (**D04**).

## D24 — Un atelier de validation visuelle, **servi** et outillé

*Origine non tracée — relire avant de s'en prévaloir.*

`apps/atelier/index.html` — page de validation visuelle, **servie par un petit serveur
local** (`apps/atelier/atelier.ps1`, serveur intégré de PHP), pas ouverte en double-clic.

**Pourquoi un serveur** : ouverte en `file://`, la page ne peut pas faire son travail. Les
chemins relatifs vers les `.ico` cassent dès qu'on déplace le fichier (images cassées), et le
navigateur refuse d'afficher `apps/frontend-web/index.html` dans un cadre (rectangle noir). Les deux
défauts ont été constatés en livrant la première version : **c'était une livraison
inutilisable**. Servie en `http`, la page fonctionne entièrement.

Elle reste ouvrable en `file://` mais **le dit** alors, au lieu d'afficher des cassures
silencieuses.

**Contenu** : la marque du tray avec un curseur de fraction (16 → 128 px, dont une bande
imitant la barre des tâches) ; les `.ico` **réellement livrés** à côté de la simulation ;
le **menu du tray** réglable, qui écrit les valeurs exactes à recopier dans
`VigieMenuPalette` ; l'écran de chargement en direct.

### L'Atelier lit les valeurs livrées, il ne les recopie pas

Les couleurs du menu étaient **recopiées à la main** dans la page. Elles ont divergé : fond
bleuté `#2b3038` dans l'Atelier contre gris neutre `#2c2c2c` dans le tray. L'Atelier
affichait donc autre chose que ce qui est livré — et ne servait plus à valider quoi que ce
soit, ce que cette décision interdit précisément.

`apps/atelier/palette.php` lit désormais les constantes **dans `apps/client/client.ps1`** et la
page en part au chargement. Le bloc de code sous l'aperçu indique s'il est *identique au
livré* ou combien de valeurs ont été modifiées. Une recopie finit toujours par diverger ; la
seule correction qui tienne est de supprimer la recopie.

Corollaire **D15** : la couleur du libellé actif, écrite en dur à deux endroits de
`tray.ps1`, a été remontée dans `VigieMenuPalette.Text`. Ce qui n'a pas de définition unique
ne peut pas être lu à la source.

En cas d'échec de lecture (page ouverte en `file://`, constante disparue), la page **avertit
en jaune** au lieu de replier silencieusement sur ses valeurs écrites en dur : une valeur
fausse mais plausible se ferait valider sans qu'on voie le problème.

**Exigences tenues** (demande explicite de l'utilisateur) :

| Exigence | Réponse |
|---|---|
| Configuration à un seul endroit | `BindAddress`, `Port` et `StartPage` dans `apps/atelier/config/config.psd1` — la config de **cette** app. L'URL en dérive, aucune recopie (**D15**). |
| Outils de gestion | `-Status`, `-Stop`, `-Background`, `-NoBrowser`. Idempotent. Codes de retour distincts. |
| Documentation | `apps/atelier/README.md` : démarrage, commandes, configuration, périmètre, tableau de dépannage. |
| Aide intégrée | Aide basée sur les commentaires : `Get-Help ./apps/atelier/atelier.ps1 -Full`. |

**Périmètre** : écoute strictement locale, **aucun droit administrateur**, port distinct de
celui du serveur applicatif — les deux cohabitent. Il ne sert aucune API, n'exécute aucune
sonde, n'a accès à aucun secret.

**Règle** : la géométrie de la page est une **reproduction** du code. Toute modification doit
être faite en miroir dans le code ET ici, sinon l'atelier devient trompeur — c'est
précisément ce qu'il sert à éviter.

## D25 — Un redémarrage demandé n'est pas une panne

*Demandée par l'utilisateur.*

Le tray affichait **rouge** dès que le serveur devenait injoignable, y compris pendant un
redémarrage que l'utilisateur venait lui-même de demander. L'orange « démarrage » ne
s'appliquait qu'au tout premier lancement : une fois `EverUp` vrai, il ne revenait jamais.

Désormais l'état porte un drapeau `Starting`, remis à vrai par **tout** démarrage voulu, avec
une fenêtre de tolérance de 25 secondes :

- démarrage en cours, dans la fenêtre → **orange** « Démarrage… » ;
- démarrage en cours, fenêtre dépassée → **rouge** « Échec de démarrage » ;
- pas de démarrage en cours et injoignable → **rouge** « Arrêtée / injoignable ».

« Redémarrer le serveur » passe l'icône en orange **immédiatement**, sans attendre le sondage
suivant (8 s) qui affichait un rouge injustifié. Conforme à **D01** : trois états, et le rouge
reste réservé à un vrai problème.

## D26 — Coins du menu : découpe de région, pas DWM

*Origine non tracée — relire avant de s'en prévaloir.*

**D19** arrondissait les coins du menu par DWM. Constaté à l'écran : ça ne fonctionne pas.
DWM n'arrondit pas les fenêtres **sans cadre standard**, ce qu'est un menu contextuel — le
menu restait à coins carrés alors que l'appel renvoyait pourtant `HRESULT 0`.

`Set-RoundedRegion` (dans `lib/common.ps1`) découpe le contrôle en rectangle arrondi : ça
s'applique **toujours**. L'appel DWM est conservé avant, sans dommage s'il est ignoré.
Contrepartie assumée : bords sans anticrénelage et ombre coupée au tracé.

Rayon dans `VigieMenuPalette.MenuRadius` (8 px), distinct de `CornerRadius` qui est celui du
**rectangle de survol** (5 px) — les deux étaient confondus dans le commentaire d'origine.

**Leçon** : un `HRESULT 0` prouve que l'appel a été **accepté**, pas qu'il a **produit** un
effet. Ce n'était donc pas une validation suffisante.

## D27 — Jauge pleine : surface unie, sans graduations

*Demandée par l'utilisateur.*

À l'état **conforme**, l'arc plein recouvre les graduations : la jauge est une **surface
unie**. C'est **volontaire et validé**. Les graduations réapparaissent dès que la jauge
n'est plus pleine, c'est-à-dire dès qu'il y a quelque chose à regarder.

Conséquence de **D23** (fraction portée à `1.00`) : l'arc de valeur est dessiné **après**
les graduations, donc il les masque. À `0.88` il en restait une visible ; à `1.00`, aucune.

L'ordre de dessin reste donc : anneau → piste → **graduations** → arc de valeur → aiguille
→ moyeu → point blanc. **Ne pas le réordonner** pour « récupérer » les graduations : elles
sont sous l'arc par construction, et c'est le rendu retenu.

Ceci **précise D01** sans l'annuler : les graduations restent au dessin (7 traits, mêmes
paramètres), simplement invisibles quand la jauge est pleine.

## D28 — Deux briques, deux noms : **Vigie** et **Atelier**

*Demandée par l'utilisateur.*

L'application et l'outil de développement ne doivent **jamais** être confondus, ni dans le
code, ni dans la documentation, ni dans les conversations.

|  | **Vigie** | **Atelier** |
|---|---|---|
| Nature | l'**application** livrée | **outil de développement** interne |
| Serveur | **PowerShell + Pode** | **PHP** (`php -S`) |
| Port | **47600** | **47610** |
| Élévation | **oui** (`RunLevel Highest`) | **non**, jamais |
| Lancement | tâche planifiée `Vigie` à l'ouverture de session | à la main, `apps/atelier/atelier.cmd` |
| Code | `apps/backend-pode/`, `apps/frontend-web/`, `apps/client/` | `apps/atelier/` |
| Sondes, actions, secrets | oui | **aucun accès** |
| Doit tourner pour l'utilisateur final | oui | non |

**PHP est cantonné à l'outillage** et n'entre pas dans l'application. Trois raisons
mesurées, pas des préférences :

1. **Élévation** — le verrouillage Windows Update pose des ACL (`icacls`/`takeown`),
   désactive des tâches et écrit dans `HKLM`. Ce qui sert l'API doit être élevé ; un
   serveur HTTP en administrateur est une surface d'attaque bien plus large.
2. **Concurrence** — `php -S` traite **une requête à la fois** (mesuré : 2 s seule,
   4,0 s à deux). L'interface rafraîchit carte par carte et interroge en boucle.
3. **Coût des processus** — un `pwsh` froid coûte **~350 ms**. À 12 sondes, un appel par
   sonde ferait **~4,2 s** de pur démarrage par rafraîchissement complet ; aujourd'hui
   `/health` répond en **65 ms** dans un runtime déjà chaud.

Documenté dans `README.md`, `doc/en/agent-working/briefing.md` et `apps/atelier/README.md`.

**Règle de travail associée** : en cas de doute sur l'appartenance d'un composant à l'une ou
l'autre brique, **demander à l'utilisateur avec une suggestion** plutôt que de trancher seul.

## D29 — Le dépôt contient plusieurs apps : `apps/` + `scripts/`

*Demandée par l'utilisateur.*

L'Atelier n'est pas un « outil » rangé dans `doc/` : c'est **une app du projet**, même si
elle ne sert qu'au développement. Le tray non plus n'est pas un morceau du backend : il a
son interface, ses icônes et son cycle de vie propres.

```
api/                 contrat REST partagé
apps/
  backend/           serveur Pode, sondes, actions, workers, lib, config
  frontend/          interface web
  client/            app cliente : client.ps1 + assets/ (icônes + générateur)   *renommée le 30/09/2026, D108*
  atelier/           app de développement : serveur php, page, sa config
scripts/             install, désinstall, run, migration
doc/                documentation transverse
logs/                journaux communs à toutes les apps
```

**Un dossier par app, un dossier par rôle.** `scripts/` sort les scripts de gestion du code
applicatif : installer, désinstaller, lancer et migrer ne sont pas des fonctions du backend.

### Règles qui en découlent

- **Chaque app est maîtresse de sa config.** L'Atelier a `apps/atelier/config/config.psd1` ; le
  backend garde `apps/backend-pode/config/config.psd1`. Cela **précise D15** : « une valeur, une
  définition » ne veut pas dire « un fichier pour toutes les valeurs ». `AtelierPort` a
  quitté la config du backend.
- **L'Atelier ne dépend pas de la bibliothèque du backend.** Il ne dot-source plus
  `common.ps1` : une app de développement qui s'appuie sur l'app livrée, c'est la frontière
  de **D28** percée dès le premier jour.
- **Le tray pilote le backend sans en faire partie.** Il résout `apps/backend-pode` comme une app
  **sœur** et ne garde que deux liens vers elle : la bibliothèque partagée et le démarrage
  du serveur.
- **Les chemins inter-apps sont calculés à un seul endroit** : `Get-RepoRoot`,
  `Get-AppsRoot`, `Get-AppPath` dans `apps/backend-pode/lib/common.ps1`. Aucun script ne
  recompose un chemin inter-apps à la main.
- **Les journaux sont communs**, à la racine : le serveur et le tray sont deux apps, mais on
  ne fait pas chercher l'utilisateur à deux endroits.

### Ce qui n'a pas bougé, et pourquoi

`backend` et `frontend` sont restés **voisins** sous `apps/`. Les quatre endroits qui
calculaient « dossier parent + `frontend` » (dont `server.ps1` et `Get-AppVersion`)
fonctionnent donc **sans une ligne de modification**. Les lanceurs `.cmd`/`.vbs` utilisent
`%~dp0` : ils trouvent leurs voisins dans `scripts/`.

### Question tranchée depuis

L'emplacement du contrat et le nommage des apps sont réglés par **D30**.

### Migration réalisée

Déplacements en `git mv` (historique préservé). Points à ne pas oublier lors d'un
déplacement analogue : les fichiers **ignorés par git** (`var/secrets/`, `var/cache/`,
`config.local.psd1`, `apps/*/var/log/`) ne suivent pas et se déplacent à la main, et la **tâche
planifiée** porte un chemin absolu — elle doit être réenregistrée, sans quoi l'app ne
démarre plus à l'ouverture de session.

## D30 — Les apps portent leur techno ; le contrat appartient au backend

*Demandée par l'utilisateur.*

### Nommage

| Dossier | Techno | Pourquoi ce suffixe |
|---|---|---|
| `apps/backend-pode` | PowerShell + **Pode** | implémentation **remplaçable** du contrat |
| `apps/frontend-web` | HTML/CSS/JS, sans framework ni build | idem, côté client |
| `apps/client` | WinForms | **pas de suffixe** |
| `apps/atelier` | PHP | **pas de suffixe** |

Le suffixe rend visible le principe directeur n°1 : le back et le front ne sont que des
**implémentations** du contrat. Un dossier `frontend` ne dit rien ; `frontend-web` annonce
qu'un autre pourrait exister à côté.

**Le tray et l'Atelier n'en portent pas**, et c'est délibéré : le suffixe signifie
« implémentation interchangeable d'un contrat ». Ces deux-là n'implémentent aucun contrat
et n'auront pas d'alternative ; un `client-winforms` promettrait un échange qui n'arrivera pas.

### Les noms ne vivent qu'à un seul endroit

`Get-AppPath -Role 'backend'|'frontend'|'client'|'atelier'` traduit un **rôle** en **dossier**.
Le code demande un rôle et ne connaît jamais le nom du dossier : renommer une implémentation
ne touche qu'une ligne de `common.ps1`.

**Exception inévitable : le bootstrap.** Un script qui doit *charger* `common.ps1` ne peut
pas encore appeler `Get-AppPath` — il faut savoir où est la bibliothèque avant de s'en
servir. Le nom `backend-pode` figure donc en clair dans `client.ps1` et `scripts/*.ps1`,
chaque fois signalé par un commentaire `BOOTSTRAP`.

### Le contrat

`api/openapi.yaml` → **`apps/backend-pode/api/openapi.yaml`**. Le contrat est fourni par le
backend, qui l'implémente et le publie.

**Réserve consignée** : avec plusieurs backends, chacun décrirait le sien, et deux
descriptions finissent toujours par diverger. Si un second backend apparaît, il faudra soit
désigner un contrat de référence, soit vérifier automatiquement que les implémentations
restent conformes. Ce n'est pas un problème aujourd'hui : il n'y a qu'un backend.

## D31 — La documentation est maintenue **en toute circonstance**

*Demandée par l'utilisateur.*

Une doc qui ment est pire qu'une doc absente : on la croit.

**Règle** : aucun état intermédiaire ne doit laisser un document affirmer le contraire de
la réalité. Si un changement rend une phrase fausse, elle est corrigée **dans le même
commit**, pas « plus tard ».

**Ce qui a déclenché cette règle** (manquements réels, à ne pas reproduire) :

- `doc/archives/migration-apps.md` a porté un avertissement « ⛔ ne pas fusionner » **après** que la
  fusion ait eu lieu. Lu tel quel, il aurait fait renoncer à une action déjà faite.
- **D29** et la note de migration ont gardé une section « question laissée ouverte » sur
  l'emplacement du contrat alors que **D30** l'avait tranchée.
- La section « Configuration » de l'Atelier décrivait encore une clé `AtelierPort` déplacée
  depuis.

**En pratique** :

1. Un renommage ou un déplacement se propage **dans le même commit** : code, doc, décisions.
2. Les fichiers **sans extension** (`.gitignore`, `.cmd`…) sont vérifiés à part : un
   remplacement filtré par extension les rate. C'est exactement ce qui a laissé passer
   `config.local.psd1` dans git.
3. Une décision remplacée n'est pas réécrite : la nouvelle indique celle qu'elle remplace,
   et l'ancienne renvoie vers la nouvelle. L'historique reste lisible, sans contradiction.
4. Un document de transition (note de reprise) décrit l'état **courant**, jamais l'état
   souhaité au moment où il a été écrit.
5. `CHANGELOG.md` fait exception aux propagations de chemins : ses entrées datées
   décrivent une réalité vraie à l'époque. On y ajoute, on n'y réécrit pas.

## D32 — Pas de dossier `_to_delete/` dans le projet

*Demandée par l'utilisateur.*

**Aucun dossier `_to_delete/` ne doit exister dans le projet versionné.** Ce qui est mort se
supprime ; git conserve l'historique, c'est son rôle. Une « corbeille » dans le dépôt est
du bruit qui survit toujours plus longtemps que prévu.

À l'application de cette décision : vérifié qu'il n'était **ni suivi, ni présent sur le
disque, ni dans aucun commit de l'historique**.

La règle `_to_delete/` a été **retirée de `.gitignore`**, et c'est délibéré : l'ignorer
revenait à tolérer la pratique en silence. Sans cette règle, un tel dossier apparaît dans
`git status` et se fait remarquer.

*(Origine : l'environnement d'édition d'origine ne pouvait pas supprimer de fichiers et les
déplaçait dans cette corbeille. Cette contrainte n'existe plus.)*

## D33 — `var/` par app, `config/` par app, `config/` commun à la racine

*Demandée par l'utilisateur.*

Convention **Symfony**, appliquée telle quelle.

### `var/` — tout ce que l'app génère ou gère en local

```
apps/<app>/var/
  cache/     état calculé : state-cache.json, netmeasure.json, pkgupdates.json
  log/       journaux de l'app
  secrets/   secrets GÉNÉRÉS à l'exécution : api.token
```

Pas seulement le cache : **tout** fichier temporaire, téléversé, ou local géré par l'app.
Remplace `.state/`, `.secrets/` et le `logs/` commun à la racine.

**Chaque app a son `var/`**, y compris le tray, qui écrit désormais dans
`apps/client/var/log/`. L'entrée « Ouvrir les journaux » du menu continue d'ouvrir ceux du
**serveur** : c'est ce qu'on veut voir pour diagnostiquer.

Le jeton d'API est dans `var/secrets/` et non dans `config/` : il est **généré par l'app**,
pas rédigé par un humain. C'est une donnée d'exécution.

### `config/` — ce qui est rédigé

```
config/common.psd1                     valeurs partagées par plusieurs apps
apps/<app>/config/config.psd1          config propre à l'app (versionnée)
apps/<app>/config/config.local.psd1    surcharge machine (ignorée par git)
apps/<app>/config/config.local.sample.psd1   le modèle (versionné)
```

**Fusion en trois couches**, de la plus générale à la plus spécifique : commune → app →
locale. La plus spécifique gagne.

`BindAddress` était **recopiée** dans les deux apps : elle vit maintenant dans
`config/common.psd1`, avec la plage de ports du projet. Chaque app y choisit **son** port,
dans sa propre config — Vigie 47600, Atelier 47610.

L'Atelier lit la config commune sans que cela contredise **D29** : lire un fichier de
config partagé n'est pas dépendre d'une **app**. Il ne charge toujours pas `common.ps1`.

### Dette remboursée au passage

Le chemin `.state\` était **recomposé à la main dans 8 fichiers** (actions, sondes,
workers, `common.ps1`). Tous passent désormais par
`Get-VarPath -Kind cache|log|secrets [-File <nom>]`, qui crée le dossier au besoin.
Le chemin n'est écrit qu'**une fois**, conformément à **D15**.

### `.gitignore`

`apps/*/var/` couvre d'un coup cache, journaux, état et secrets générés ; plus besoin
d'énumérer. `apps/*/config/config.local.psd1` reste ignoré, son `.sample` versionné.

## D34 — L'Atelier filtre ce qu'il sert

*Origine non tracée — relire avant de s'en prévaloir.*

**Défaut trouvé en testant** : l'Atelier sert la **racine du dépôt** — il lui faut des
fichiers de plusieurs apps (icônes du tray, frontend, contrat). Sans filtre, il exposait
donc aussi `apps/backend-pode/var/secrets/api.token`, **le jeton de l'API de Vigie**,
téléchargeable en HTTP.

`apps/atelier/router.php` refuse désormais, quel que soit le chemin :

| Refusé | Pourquoi |
|---|---|
| `var/` | données d'exécution : cache, journaux, **secrets générés** |
| `config/` | configurations, dont les surcharges machine |
| tout élément commençant par `.` | `.git`, `.gitignore`… |
| `.psd1`, `.log`, `.token` | par extension, où qu'ils soient |

**Liste de REFUS, pas d'autorisation** : une liste d'autorisation casserait dès qu'on
ajoute une ressource à la page, et la tentation serait de l'élargir jusqu'à ne plus rien
filtrer.

Les antislashs sont normalisés avant le test : sous Windows, un chemin écrit avec des
antislashs atteindrait le même fichier en contournant un motif qui ne testerait que les
slashs.

**`atelier.ps1` REFUSE de démarrer si `router.php` est absent.** Un filtre de sécurité
qu'on peut désactiver en supprimant un fichier n'en est pas un.

**Vérifié réellement** : jeton, cache, configs et `.gitignore` en **403** ; les 5
ressources légitimes en **200** ; et trois contournements (traversée `../`, encodage
`%2F`, double slash) tous en **403**.

**Portée du défaut** : l'Atelier écoute uniquement en local et ne tourne qu'à la demande,
donc l'exposition restait limitée aux processus de la machine — qui peuvent de toute façon
lire le fichier sur disque. Ce n'en était pas moins une fuite gratuite, et corrigée.

## D35 — Les réglages d'IDE ne sont pas versionnés

*Origine non tracée — relire avant de s'en prévaloir.*

`.idea/`, `.vscode/` et `*.code-workspace` sont ignorés **en entier**.

PhpStorm dépose lui-même un `.idea/.gitignore` qui exclut le volatil et le sensible
(`workspace.xml`, `dataSources*` — là où atterriraient des identifiants de base de
données). Git ne voyait donc que `vcs.xml` et ce `.gitignore`, tous deux inoffensifs :
vérifié, aucun mot de passe, jeton ni chemin machine.

On ignore malgré tout le dossier entier : l'IDE ne sert pas à éditer ce projet, et des
réglages d'éditeur versionnés finissent toujours par diverger d'un poste à l'autre.

Si un jour la config IDE doit être partagée, le sous-ensemble à versionner serait
`vcs.xml`, `modules.xml`, `*.iml` et `misc.xml` — **jamais** `workspace.xml` ni
`dataSources*`.

*(Note : `.claude/worktrees/` est exclu par `.git/info/exclude`, un mécanisme local au
dépôt et non versionné. C'est voulu : c'est de l'outillage propre à cette machine.)*

## D36 — Le contenu de fichier s'écrit avec l'outil d'édition, pas à travers un shell

*Demandée par l'utilisateur.*

**Défaut réel** : D34 et D35 ont été écrites en faisant passer du texte français dans une
here-string PowerShell. PowerShell y traite le backtick (`) comme caractère d'échappement :
`` `a `` et `` `v `` ont été **avalés**, `` `r `` est devenu un retour chariot. Résultat :
« `apps/...` » affichait « pps/... », « `var/` » affichait « ar/ », et toutes les
apostrophes étaient doublées. Le texte était faux **et** illisible — dans le fichier censé
faire autorité sur les décisions du projet.

**Règle** : tout contenu de fichier — documentation, code, markdown accentué — s'écrit avec
l'**outil d'édition** (écriture / remplacement exact), qui transmet le contenu tel quel.
Aucune couche shell entre le texte et le fichier.

Un shell ajoute au moins une passe d'interprétation : guillemets, backtick, `$`, `%`,
antislash. Chaque couche est une occasion de corrompre silencieusement. Ici il y en avait
deux (PowerShell, puis Python), et c'est exactement ce qui est arrivé.

**Ce à quoi servent les shells** : exécuter, mesurer, valider, inspecter. Pas à produire du
contenu.

Reste acceptable pour du texte **strictement ASCII et sans métacaractère** : un `sed`
ponctuel, un ajout de ligne. Au moindre accent ou backtick, on passe par l'outil d'édition.

**Vérification après écriture de doc** : chercher `''` (apostrophes doublées) et les
backticks manquants autour des chemins. Voir **D31** — une doc fausse est pire qu'une doc
absente, et celle-ci l'était.

## D37 — Chaque taille d'icône est dessinée à sa résolution

*Origine non tracée — relire avant de s'en prévaloir.*

**Défaut** : le générateur dessinait **une seule fois à 256 px** et laissait Pillow réduire
vers chaque taille. À 16 px, l'anneau fin et l'arc épais fusionnaient en une pastille
illisible. Un détail conçu pour 256 px ne survit pas à une réduction en 16 — c'est déjà ce
qui avait fait supprimer les graduations le 21/08, en traitant le symptôme.

Désormais chaque taille est **dessinée à sa propre résolution** (supersampling ×8 puis
réduction), et le `.ico` embarque ces dessins-là via `append_images`, pas des réductions.

### Niveaux de détail

| Élément | Dessiné à partir de | Pourquoi |
|---|---|---|
| Anneau extérieur | 48 px | trait très fin, devient un halo flou en dessous |
| Graduations | 64 px | déjà sous l'arc plein (**D27**), pur parasite en petit |
| Liseré de l'aiguille | 32 px | ferait moins d'un pixel en dessous |

Les traits s'épaississent à mesure que l'icône rétrécit : `arc` de 0,110 à 0,150, `needle`
de 0,082 à 0,115. On retire chaque élément **avant** qu'il ne devienne du bruit, plutôt que
de le laisser se transformer en tache.

### Piège Pillow, corrigé

`ImageDraw.arc(..., width=w)` épaissit le trait **vers l'intérieur** du rectangle
englobant : un rectangle de rayon `r` donne un trait sur `[r-w, r]`, d'axe `r-w/2`. SVG,
lui, centre le trait **sur** le tracé, soit `[r-w/2, r+w/2]`.

Conséquences observées : l'arc du `.ico` était décalé vers l'intérieur d'une demi-épaisseur
— donc plus petit que la simulation à géométrie pourtant identique — et les disques simulant
les extrémités arrondies, centrés sur `r`, dépassaient en formant des bosses visibles.

**Correction** : le rectangle est élargi à `r + w/2`. Le trait retombe centré sur `r`, et le
`.ico` coïncide enfin avec la simulation de l'Atelier.

### Miroir obligatoire

Les seuils et épaisseurs existent **à deux endroits** : `apps/client/assets/generate-icons.ps1`
et la simulation de `apps/atelier/index.html`. Ils doivent changer ensemble — sinon
l'Atelier montre autre chose que ce que Windows affiche, et il ne sert plus à rien (**D24**).

## D38 — Le mode dégradé de l'icône est un disque, pas une imitation

*Origine non tracée — relire avant de s'en prévaloir.*

`setIcon` charge le `.ico` livré. En cas d'échec, l'ancien repli **redessinait la jauge en
GDI+** : un second dessin de la même marque, qui avait fini par **diverger** — aiguille
partant du centre au lieu du talon, aucune graduation, épaisseurs et couleur de piste
différentes. C'était le design d'avant que **D01** ne rétablisse graduations et talon.

Pire : l'échec de lecture était avalé par un `catch` vide. Le tray pouvait donc afficher une
**autre marque** sans que personne ne le remarque.

Le repli est désormais un **simple disque de la couleur du statut**. Il ne cherche pas à
ressembler à la marque : il signale que les assets manquent, tout en conservant
l'information utile (la couleur). Personne ne le prendra pour l'icône réelle.

Tout échec — fichier absent ou illisible — est **journalisé**. Une icône qui change sans
raison est indiagnosticable si la cause n'est pas tracée.

Corollaire **D15** : il n'existe plus qu'**une seule** représentation de la marque, le
`.ico` généré. Deux dessins de la même chose finissent toujours par diverger ; celui-ci
avait déjà divergé.

## D39 — Les détails techniques se tranchent, ils ne se demandent pas

*Demandée par l'utilisateur.*

**Le silence de l'utilisateur vaut accord.** Sur un détail technique, s'il ne dit rien,
c'est qu'il n'a rien à dire : on décide et on avance. S'il a une décision technique à
préciser, il en fait part de lui-même.

Ne demander d'arbitrage que lorsque le choix est **produit** — comportement visible, parti
pris d'interface, priorité — et qu'aucune règle déjà consignée ne permet de le déduire.
Un choix d'implémentation, un nom interne, une structure de code se tranchent.

En cas de doute, la bonne posture est : **décider, annoncer la décision et sa raison, et
indiquer qu'elle est réversible**. Pas attendre.

### Quand on pose une question, elle doit être identifiable

Format obligatoire, sinon elle n'est pas vue :

- numérotée `Q1`, `Q2`… — numéros uniques tant que les questions sont ouvertes,
  réutilisables une fois répondues ;
- réponses fermées en **A**, **B**, **C**, une ligne chacune, la recommandation en premier ;
- dans un **bloc identifiable**, jamais diluée dans un paragraphe de fin de message.

**Manquement à ne pas reproduire** : le sort du repli GDI+ de l'icône a été « posé » deux
fois sous forme de suggestions en prose, en clôture de longs messages. L'utilisateur n'a vu
**aucune question** — et il avait raison, ce n'en étaient pas. C'était de surcroît un détail
technique, qui relevait de la décision et non de l'arbitrage.

### Un rapport, c'est une phrase par sujet

**Règle** : un compte rendu se lit d'un coup d'œil. Une ligne par sujet traité, verdict en
premier. Pas de récit de l'enquête, pas de justification de la méthode, pas de rappel de ce
qui a déjà été dit.

Le détail — cause, mesure, raisonnement — va dans le **dépôt** : décision, commentaire de
code, ou entrée de `doc/en/agent-working/briefing.md`. C'est là qu'il survit et qu'on le retrouve ; dans un
message, il se lit une fois puis se perd.

Une phrase de plus n'est justifiée que si elle change une décision de l'utilisateur : un
défaut encore ouvert, une vérification qui n'a pas pu être faite, une action attendue de lui.

## D40 — Les droits de l'agent sont un fichier du dépôt, pas un réglage de session

*Origine non tracée — relire avant de s'en prévaloir.*

Les demandes de permission incessantes venaient de règles **par motif de commande**
(`Bash(git *)`) : elles ne couvrent que les commandes **analysables statiquement**. Dès
qu'une commande contient une boucle, une substitution `$(...)` ou un test `[ ]`, l'analyse
échoue et la permission est redemandée — alors que la même commande écrite simplement
passerait. Allonger la liste de motifs ne corrige rien : le défaut est dans le grain de la
règle, pas dans la liste.

La règle retenue est **au niveau de l'outil** — `"Bash"`, `"PowerShell"`, sans parenthèses —
dans [`.claude/settings.json`](../../.claude/settings.json), **versionné**. Elle couvre toutes
les commandes, analysables ou non. Rien à maintenir.

### Tentative abandonnée : un hook qui juge le texte de la commande

Une première version branchait un script PowerShell sur l'évènement `PreToolUse` : il
autorisait par défaut et redemandait sur une liste de motifs destructeurs (`rm -rf`,
`push --force`, `format`, `shutdown`…). **Retirée après deux faux positifs immédiats** :

- `Get-ScheduledTask … | Format-List` bloqué sur le motif `format` ;
- `grep -n "format|diskpart"` bloqué en **cherchant** le motif dans le script lui-même.

La cause n'est pas une frontière de mot mal écrite. Un hook ne voit que le **texte** d'une
commande, jamais son effet : toute liste de mots-clés bloque aussi les commandes qui se
contentent de **mentionner** le mot. Corriger un motif déplace le problème au suivant, et
chaque faux positif est exactement la nuisance qu'on voulait supprimer.

S'ajoutait un coût permanent : un démarrage de `pwsh` (~1 s) **avant chaque commande**.

Ce dépôt est local, mono-utilisateur et entièrement poussé sur GitHub : le filet de sécurité
réel est l'**historique git**, pas une liste de mots.

Corollaire pratique : une modification de `.claude/settings.json` ne prend effet qu'au
**redémarrage de la session** — l'agent ne relit pas un réglage apparu en cours de route.

Ce qui reste hors du dépôt est local par nature : `.claude/settings.local.json` (réglages de
poste) et `.claude/worktrees/` (arbres de travail), tous deux ignorés.

## D41 — Le code est en anglais ; le français est la langue de l'écrit

*Demandée par l'utilisateur.*

**Deux registres, une frontière nette :**

| En anglais | En français |
|---|---|
| noms de fichiers de code, identifiants, fonctions, paramètres | documentation (`doc/`, `README.md`, `CHANGELOG.md`, `SUIVI.md`) |
| valeurs techniques, clés de configuration | échanges avec l'utilisateur |
| | libellés affichés à l'utilisateur (interface, messages) |

**Langages** : PowerShell pour les outils **Windows** — c'est sa raison d'être ici. Pour tout
le reste, **PHP** (l'Atelier l'utilise déjà). Pas de troisième langage sans argument.

**Précisé le 03/09** : PHP est **l'outil par défaut**. Python n'est pas interdit, mais son usage
doit être **argumenté et délimité** — un fichier `.py` de plus est une décision, jamais une
habitude. `check-naming.ps1` tient le compte et refuse toute augmentation.

**Fait le 07/10** : `apps/client/assets/generate-icons.py` devient `generate-icons.ps1`. GDI+ est livré avec Windows,
là où Pillow devait être installé sur toute machine susceptible de redessiner la marque — et un outil **Windows**
s'écrit en PowerShell, ce que cette décision dit depuis le début. Le dessin a été comparé taille par taille à ce que
Pillow rendait : 2 à 5 d'écart sur 255, la marque identique à l'œil sur les trois états.

**Il en reste UN, et il est argumenté plutôt que caché** : `apps/frontend-web/assets/generate-icon-font.py` écrit une
fonte **TrueType**. Ni .NET ni PHP ne savent en écrire une ; le convertir voudrait dire écrire à la main les tables
`glyf`, `loca`, `cmap`, `head`, `hhea`, `hmtx`, `maxp`, `name`, `post`, `OS/2` et leurs sommes de contrôle, pour un
script relancé le jour où une icône change. Le coût est sans rapport avec le gain. **Le cliquet est donc à 1**, et le
fichier porte cet argument dans son propre en-tête.

Renommages appliqués :

| Avant | Après |
|---|---|
| `scripts/installer-hooks.ps1` | `scripts/install-hooks.ps1` |
| `scripts/demarrer-vigie.vbs` | `scripts/start-vigie.vbs` |
| `apps/client/assets/generer-icones.py` | `apps/client/assets/generate-icons.py` |

**Exceptions** : `vigie` et `atelier` sont des **noms propres** — un nom de produit ne se
traduit pas. `doc/maquettes-validees/` reste intact (**D05** : on ne réécrit pas l'archive
des supports de décision), de même que les entrées historiques de `CHANGELOG.md` et
`SUIVI.md`, qui consignent des faits datés.

**Reste à faire** : les commentaires internes des scripts sont encore en français. Ils
portent le raisonnement derrière chaque choix — les traduire est une passe à part entière,
à mener fichier par fichier, pas un `sed`.

## D42 — Fraction de la jauge à l'état erreur : `0.17` (remplace **D23** sur ce point)

*Origine non tracée — relire avant de s'en prévaloir.*

- conforme : `1.00` — inchangé (**D23**) ; démarrage : `0.50` — inchangé ;
- **erreur : `0.17`** (au lieu de `0.14`).

La fraction n'est écrite qu'à **un seul** endroit,
[`apps/client/assets/generate-icons.ps1`](../../apps/client/assets/generate-icons.ps1) — le repli GDI+
qui la dupliquait a été supprimé (**D38**). Les `.ico` ont été régénérés : `ok.ico` et
`warn.ico` sont ressortis **identiques à l'octet près**, ce qui confirme au passage que le
générateur est déterministe et que seul l'état erreur a bougé.

## D43 — On constate le résultat, on ne fait pas confiance au code de retour

*Demandée par l'utilisateur.*

**L'application ne s'ouvrait pas depuis le tray** — signalé **quatre fois** avant d'être
diagnostiqué. Pendant tout ce temps le journal affichait `openApp ok (fenetre dediee)`.

Deux défauts distincts, tous deux masqués par un succès apparent :

1. `Add-PodeRoute -Path '/'` chargeait `common.ps1` **après** avoir appelé `Get-AppPath`.
   Une route Pode s'exécute dans son **propre espace d'exécution** : rien de ce qui est
   chargé au démarrage du serveur n'y existe. La route levait donc
   *« Get-AppPath is not recognized »* et rendait **500** — le serveur répondait, mais la
   page n'existait pas. Toutes les autres routes chargeaient bien `common.ps1` en première
   ligne ; celle-là était la seule exception.
2. Le tray prenait le **premier** navigateur trouvé sur disque, Edge avant Chrome. Sur cette
   machine Edge est installé mais **ne démarre pas** : le processus sort en moins d'une
   seconde, sans fenêtre et sans erreur. `Start-Process` rendait la main sans exception, et
   le code écrivait « ok » sur cette seule base. « Ouvrir dans le navigateur » marchait,
   lui, parce qu'il passe par le navigateur **par défaut** — Chrome.

**Règle qui en découle** : un lancement, une écriture, un rendu ne sont pas « réussis »
parce que l'appel n'a pas levé d'exception. Le code doit **observer l'effet** avant de le
déclarer, et le journal doit rapporter ce qui a été observé, pas ce qui a été tenté.

Appliqué ici : le tray essaie d'abord le navigateur **par défaut** (celui dont on sait qu'il
fonctionne), vérifie **1,5 s plus tard** que le processus tient — ou que le navigateur a
gagné des processus, cas de la délégation à une instance déjà lancée — et passe au candidat
suivant sinon. En dernier recours il ouvre un onglet normal : mieux vaut une fenêtre
imparfaite que rien.

C'est le même défaut que le repli GDI+ de **D38** (échec avalé par un `catch` vide) et que
la vérification PowerShell qui ne validait aucun fichier tout en affichant « OK ».

**Reste ouvert** : `$stopServer` ne tue que le serveur lancé par l'instance **courante** du
tray. Après un redémarrage du tray, l'ancien serveur devient orphelin et `$startServer` sort
immédiatement puisque le port répond — le tray sert alors indéfiniment du code périmé. C'est
ce qui a fait croire, ce jour-là, que le correctif du 500 n'avait rien changé.

## D44 — Le cache d'état comparait des heures de fuseaux différents

*Origine non tracée — relire avant de s'en prévaloir.*

Les dates du cache sont écrites en **UTC** (`ToUniversalTime().ToString('o')`) mais étaient
comparées à `Get-Date`, qui rend l'heure **locale**. Sur un poste à UTC+2, toute entrée
paraissait donc vieille de deux heures : **aucune n'a jamais été jugée fraîche**.

Conséquence mesurée : chaque appel à `/state` recalculait les **douze** sondes — environ
21 s, dont 10 s pour la seule sonde `lock`. Le cache, son TTL par sonde, son invalidation
par empreinte de code et son verrou anti-troupeau étaient tous corrects — et tous inutiles.
Après correction : **0,3 s** au lieu de 21 s.

La normalisation est faite en un seul endroit, `ConvertTo-UtcDate` : `ConvertFrom-Json`
rend tantôt une chaîne, tantôt un `[datetime]`, avec un `Kind` qui peut valoir `Utc`,
`Local` ou `Unspecified`. Comparer sans normaliser est un piège qui se represente à chaque
nouvelle lecture de date.

**Règle** : une date qui traverse un fichier se compare en UTC des deux côtés. Le seul
moyen de le vérifier est de **mesurer** l'âge obtenu, pas de relire le code — les deux
lignes fautives étaient chacune correcte prise isolément.

### Rafraîchir n'est pas recharger

Deux besoins distincts, désormais distingués dans le contrat :

- **chargement de la page** — `GET /state` : peut servir le cache, doit s'afficher vite ;
- **bouton « Rafraîchir »** — `GET /state?fresh=1` : **recalcule** les sondes (≈ 24 s,
  bouton désactivé et animé pendant l'opération).

Le bouton appelait la même route que le chargement : il rendait la main aussitôt en
réaffichant les mêmes valeurs, donc il ne rafraîchissait rien. `Get-State` acceptait déjà
`-Force` ; la route ne le passait simplement jamais.

## D45 — Installer les mises à jour Windows depuis Vigie, au choix

*Demandée par l'utilisateur.*

L'application ne savait qu'**ouvrir** Windows Update. Elle peut désormais **installer**, mais
jamais en bloc : l'utilisateur coche ce qu'il veut dans une fenêtre de choix.

Le parcours en deux temps, volontaire :

1. `wu-list-pending` — lecture seule, recherche **locale** (`Online = $false`, comme la
   sonde) : renvoie titre, KB, taille et un identifiant stable par mise à jour ;
2. `wu-install` — reçoit les identifiants **retenus** et lance un worker détaché.

Une liste vide est **refusée** plutôt qu'interprétée comme « tout ». Le verrou du Mode MAJ
est détecté **avant** de lancer quoi que ce soit : le dire coûte une seconde, le découvrir
après dix minutes d'installation ratée coûte la confiance.

**Détaché, donc increvable** : une installation dure des minutes. Portée par la requête
HTTP, une fermeture d'onglet l'interromprait en plein téléchargement. Ici le navigateur peut
disparaître, l'installation continue, et la carte reprend son état à la reconnexion.

Le résultat rapporté est celui **constaté** — code de retour de `Install()`, réussite
partielle (code 3) distinguée de la réussite, redémarrage requis signalé (**D43**).

### Quatrième type d'action : `dialog`

Trois types ne suffisaient plus, et deux se ressemblaient trop à l'écran :

| Type | Icône | Sens |
|---|---|---|
| `immediate` | triangle « lecture » gris | part tout de suite |
| `confirm` | **triangle d'avertissement orange** | demande un oui/non |
| `dialog` | liste cochée bleue | ouvre une fenêtre de **choix** dans l'application |
| `manual` | flèche sortante bleue | ouvre un **logiciel externe** |

L'icône de `confirm` était un rectangle de fenêtre depuis l'import initial : il se lisait
comme une case vide, pas comme une mise en garde.

**Manquement à ne pas reproduire** : cette fonction a été demandée **cinq fois** avant
d'être faite. Une demande répétée qui reste sans réponse n'est pas une demande de moindre
priorité — c'est la plus urgente.

## D46 — Les deux liserés ne disent pas la même chose

*Demandée par l'utilisateur.*

Ils ont été confondus, puis intervertis. Ils sont distincts et le restent :

| Élément | Emplacement | Ce qu'il porte |
|---|---|---|
| `.modebar` | bande horizontale **sous l'en-tête** | statut de l'**application** (en ligne / maquette / erreur) |
| `.card` | liseré **à gauche** de chaque carte | statut de **ce module** |

Le liseré de carte reste **à gauche** — il avait été déplacé en haut par erreur, sur une
confusion avec la barre de l'application.

**L'état « en cours » vit dans le même liseré**, en clignotant vers la couleur d'accent.
Il était auparavant rendu par un **halo** autour de la carte : deux signaux séparés pour une
même chose, et un halo se lit comme une alerte. Une carte a un seul endroit où dire son
état. *(Validé à l'œil par l'utilisateur.)*

## D47 — Ne jamais ouvrir le front en `file://`

*Origine non tracée — relire avant de s'en prévaloir.*

Éditer `apps/frontend-web/index.html` avec l'outil d'édition de l'agent déclenche l'aperçu
automatique du panneau navigateur : il charge le fichier en `file://`, **vole le focus** et
affiche une copie qui n'est pas celle que sert le back — sans jeton d'API, donc sans données.

Deux règles en découlent :

1. **Toute vérification passe par un serveur** : `http://127.0.0.1:47600` pour l'application,
   `http://127.0.0.1:47610` pour l'Atelier. Jamais un chemin de fichier.
2. **Les fichiers du front se modifient par script** (remplacement exact en Python), pas avec
   l'outil d'édition — c'est ce qui déclenche l'aperçu. Vérifié : une modification par
   script ne l'a jamais déclenché.

Pistes essayées pour désactiver l'aperçu, **sans succès à ce jour** :

- fermer le panneau navigateur : l'aperçu le **rouvre** ;
- `disableAllHooks: true` dans `.claude/settings.json` : sans effet dans la session en
  cours. Le réglage est conservé — il n'y a aucun autre hook dans ce projet — et reste à
  vérifier après un redémarrage de session ;
- aucun fichier de hook n'existe sur disque : l'aperçu est intégré au panneau, pas
  configurable par le dépôt.

Contrepartie assumée : une couche de script a déjà cassé des chaînes JavaScript
(apostrophes, `\n`). Elle impose donc son garde-fou — recherche des chaînes monoquotes
non terminées — **et** un rechargement de la page servie avant d'annoncer quoi que ce soit.
`doc/progress/decisions.md` garde la règle inverse (**D36**) : lui s'écrit avec l'outil
d'édition, car une couche shell l'avait corrompu.

## D48 — Gestion des modules : un panneau latéral, deux portes d'entrée

*Demandée par l'utilisateur.*

**Forme retenue** : un **panneau latéral large** (~520 px), même mécanique que le tiroir des
notifications. Il présente la **liste des modules** ; en choisir un ouvre sa **configuration
dans le même panneau** (liste → détail). Écartés : la vue plein écran (routage à inventer
pour un besoin de réglage) et la modale par carte (trop étroite pour de la configuration).

**Deux portes d'entrée, et il en faut bien deux :**

1. **Un menu de gestion dédié**, indépendant des cartes. Indispensable : un module désactivé
   n'a **pas de carte**, donc aucune carte ne peut y mener. Sans cette entrée, un module
   désactivé serait irrécupérable depuis l'interface.
2. **Un menu par carte** (bouton ⋮ / ☰) qui ouvre directement la configuration **de ce
   module**. Raccourci, jamais l'unique chemin.

### Ce qui reste à étudier avant d'écrire une ligne

Le découpage est le vrai sujet. Le contrat ne connaît que deux niveaux — `theme` (le groupe
affiché) et `module` (une carte) — alors qu'un module au sens de l'utilisateur produit
**plusieurs cartes** : « Windows Update » en donne trois (historique, verrouillage, mises à
jour en attente). Il recouvre à peu près un thème, mais pas exactement. Le niveau qui
manque est l'**unité fonctionnelle** : ce qu'on active, désactive et configure, distinct de
la carte qui l'affiche.

Questions ouvertes, à trancher avant l'implémentation :

- troisième niveau dans le contrat (`unit` / `feature`) possédant ses cartes, ou `theme`
  enrichi devenant cette unité ?
- une sonde = une carte aujourd'hui ; si l'unité regroupe des sondes, qui porte
  l'activation : le fichier de sonde, ou une déclaration séparée ?
- où vit la configuration d'un module : le `config.psd1` du backend, ou un fichier par
  module sous `apps/backend-pode/config/modules/` ?
- un module désactivé disparaît-il de `/state`, ou y figure-t-il avec un drapeau ? Le
  premier est plus simple ; le second permet de le réactiver depuis le panneau sans
  connaître la liste des modules possibles.

### Découpage retenu (**tranché**, détails techniques — **D39**)

**Un module est un DOSSIER de sondes.** L'arborescence porte déjà ce découpage sans qu'on
l'ait nommé :

| Dossier | Sondes | Cartes produites |
|---|---|---|
| `windows-update/` | 4 | historique, verrouillage, mises à jour en attente |
| `security/` | 4 | antivirus, pare-feu, virtualisation |
| `system/` | 4 | disque, Windows, ressources |
| `network/` | 1 | réseau |
| `wsl/` | 2 | WSL |
| `tools/` | 1 | une carte **par gestionnaire** de paquets |

C'est exactement ce que décrit l'utilisateur : « à peu près les groupes, mais pas
exactement » — `tools/` est un module qui produit N cartes découvertes à l'exécution.
Aucun troisième niveau à inventer : il existait déjà, il n'était pas déclaré.

**Quatre choix qui en découlent :**

1. **Manifeste par module** — `apps/backend-pode/probes/<module>/module.psd1` : identifiant,
   libellé, thème d'affichage, activation par défaut, et le schéma de sa configuration.
   Versionné : c'est la définition du module, pas un réglage de poste.
2. **Les choix de l'utilisateur ne vivent pas dans le dépôt** — `config/modules.local.psd1`,
   ignoré par git, se superpose au manifeste. Une mise à jour du dépôt ne doit jamais
   réactiver un module que l'utilisateur avait coupé (**D18**, même raisonnement).
3. **Un module désactivé reste VISIBLE dans le contrat**, sous une nouvelle clé de premier
   niveau `units[]` : `{ id, label, theme, enabled, configurable }`. Ses sondes ne sont pas
   exécutées et il ne produit aucune carte. Le faire disparaître obligerait le panneau à
   connaître une liste de modules possibles qu'il n'a aucun moyen d'obtenir — on ne
   réactive pas ce qu'on ne voit pas.
4. **Chaque carte porte son module** (`unit` sur le module du contrat), ce qui permet au
   menu ⋮ d'une carte d'ouvrir la configuration du bon module. `theme` reste ce qu'il est :
   un regroupement d'AFFICHAGE, sans autre rôle.

**Gain immédiat, indépendant du panneau** : ne plus exécuter les sondes d'un module coupé
retire son coût du calcul de l'état. Sur cette machine, `windows-update/` pèse à lui seul
une quinzaine de secondes de recalcul (`lock` ≈ 11 s).

**Reste à valider par l'utilisateur avant d'implémenter** : quelles clés de configuration
exposer par module. C'est le seul point qui ne se déduit pas du code.


## D49 — Ce qu'une carte doit dire, et comment elle le dit

*Demandée par l'utilisateur.*

Cinq règles nées des retours de l'utilisateur au fil de la session. Elles valent pour
**toute** sonde, présente ou future — elles ne sont pas des correctifs ponctuels.

### 1. Une information absente est un avertissement, pas un état neutre

Une valeur manquante (« non mesurée », « non récupérée », « non vérifiée ») passe en
**`warn`** et désigne l'action qui la remplira (`FixAction`). En `neutral`, elle se
confondait avec une valeur sans enjeu : personne ne la voyait, et rien ne disait comment
l'obtenir.

### 2. Un guide ne dit jamais « Si X… » quand la sonde sait déjà si on est dans le cas X

Le champ « Connexion Internet » affichait « Oui » et son détail disait *« Si "Non" :
vérifiez wifi/câble »*. L'application connaît la réponse : elle n'a pas à faire trier
l'utilisateur. Le guide décrit l'état **réel** et ne propose des vérifications que
lorsqu'elles servent.

### 3. Un champ dit ce que c'est, quel est le problème, et les issues

Trois temps, dans cet ordre. « Intégrité mémoire (HVCI) : Non » ne veut rien dire pour
qui ne connaît pas HVCI. Il faut : ce que la protection fait, ce qu'on risque sans elle,
et ce qu'on peut faire — y compris « la laisser désactivée en connaissance de cause »,
qui est une issue légitime quand le compromis est réel.

### 4. Le statut d'une carte ne dépasse jamais celui de son pire champ

Posé **une seule fois** dans `New-ModuleObject` : aucune sonde ne peut plus l'oublier. Une
carte affichait « Problème » sans aucune ligne rouge. Les champs `neutral` ne bornent rien,
sinon une carte verte faite de lignes neutres serait dégradée sans raison.

### 5. Un redémarrage en attente n'est pas une erreur

C'est l'issue **normale** d'une mise à jour installée. `warn`, jamais `error`, et le
bouton qui le résout doit être là (**D48** : un problème signalé a toujours sa résolution).

## D50bis — Le parseur ne suffit pas : les sondes s'exécutent

*Demandée par l'utilisateur.*

Le PowerShell est validé par `[Parser]::ParseFile` avant toute livraison (**D06**). Ce
contrôle vérifie la **syntaxe**, pas l'exécution.

**Ce qui est passé au travers** : un paramètre passé deux fois sur la même ligne
(`-FixAction` conditionnel ajouté sans retirer l'ancien) franchit le parseur sans un mot,
puis fait échouer la sonde à l'exécution. La **carte Réseau a disparu du tableau de bord**,
et le travail a été annoncé comme fait — la validation avait été respectée à la lettre et
ne prouvait rien.

[`scripts/check-probes.ps1`](../../scripts/check-probes.ps1) exécute donc **toutes** les sondes
et vérifie les invariants de **D49** et **D50** : chaque sonde rend un module, aucun statut
ne dépasse celui de son pire champ, tout champ en défaut propose une résolution ou un guide,
tout champ porte une aide, toute action citée existe, aucun libellé au repos ne porte de
points de suspension.

**À lancer avant toute livraison touchant une sonde.** Le garde-fou a été éprouvé en
reproduisant le défaut d'origine dans une sonde jetable : il le signale et sort en code 1.

## D50 — Le vocabulaire des actions

*Demandée par l'utilisateur.*

Trois dimensions indépendantes, longtemps confondues :

| Dimension | Ce qu'elle décide | Valeurs |
|---|---|---|
| `kind` | l'**icône** : comment ça se passe | `immediate`, `confirm`, `dialog`, `manual` |
| `severity` | la **couleur** : ce que ça vaut | `neutral` (gris), `info` (bleu), `fix` (vert) |
| `busyLabel` | le **libellé pendant l'exécution** | « Mise à jour… », jamais « En cours… » |

La couleur suivait la forme de l'action, ce qui n'apprenait rien. Défaut de `severity` :
**`info`** — un bouton *est* une action, il mérite une couleur ; le gris se déclare, il ne
s'attrape plus par omission.

**Application :** une action principale est **neutre au repos et prend sa couleur au
survol** ; un bouton de résolution est coloré en permanence. L'icône, elle, porte toujours
la couleur de la sévérité.

**Les points de suspension sont réservés à une action en cours.** Un libellé au repos n'en
porte jamais.

**Une seule action s'anime** — celle que le module désigne par `busyAction`. Animer tous
les boutons de la carte faisait perdre lequel travaillait ; les autres sont désactivés,
avec l'infobulle qui dit pourquoi.

### Actions critiques : deux confirmations, à deux endroits

Standard du projet pour tout geste qui ferme le travail en cours ou touche la machine
entière (`confirmTwice` au contrat) :

- **première** fenêtre au centre, alerte en **gras orange** ;
- **seconde** fenêtre **en haut**, alerte en **gras rouge**, libellés différents.

Les deux ne se superposent jamais : un double clic rapide validerait les deux sans qu'aucune
soit lue. Et la seconde ne repose pas la même question — elle nomme la conséquence.

Le geste lui-même reste réversible quand c'est possible : le redémarrage est **différé de
60 secondes** et **annulable**, la fenêtre d'annulation se fermant d'elle-même à
l'expiration du délai.

## D51 — Valider ciblé pendant le dev, valider tout avant de livrer (2026-08-24)

*Demandée par l'utilisateur.*

**Décision.** Pendant un développement, on valide **la fonctionnalité touchée et ses
régressions proches** — jamais toute l'application. `check-probes.ps1 -Only <sonde|module>`
exécute exactement cela. La passe par défaut n'exécute que les sondes rapides ou modifiées :
une sonde **coûteuse ET inchangée** est vérifiée sur sa **dernière sortie réelle**
(enregistrée avec l'empreinte du fichier — dès que le code bouge, elle est réexécutée,
D50bis reste entier). `-All` reste la passe d'avant-livraison.

**Pourquoi.** La passe complète coûte ~19 s dont 8 s pour la seule sonde du verrou ; un
garde-fou trop cher finit par ne plus être appelé. Le seuil de « coûteuse » n'est pas une
liste tenue à la main : c'est la durée **mesurée** au dernier passage réel.

## D52 — Chaque exécution réelle d'une sonde est journalisée (2026-08-24)

*Demandée par l'utilisateur.*

**Décision.** Toute exécution réelle d'une sonde est **systématiquement conservée** avec sa
durée : `var/cache/probe-runs.jsonl`, une ligne JSON par passage (`at`, `probe`, `ms`,
`origin` = forced/background/check, `outcome`, `modules`). Écrit par `Write-ProbeRun` sous
mutex nommé, purgé par taille (~5000 lignes). Lu par `Get-ProbeRuns`.

**Pourquoi.** Sans trace, « Vigie met parfois du temps à charger » reste une impression :
on ne sait ni quelle sonde a coûté ni si c'est habituel. Ce journal est aussi le premier
échantillonnage sur lequel l'**historique** (P2) s'appuiera. Le journal **n'arbitre pas** :
une erreur d'écriture ne fait jamais échouer une sonde.

## D53 — Historique des mesures : oui, par un sous-agent, conception d'abord (2026-08-24)

*Demandée par l'utilisateur.*

**Décision.** L'historique (proposition P2) est retenu, avec une **durée de rétention
configurable au global et par mesure**. Il sera ajouté **petit à petit par un sous-agent**,
qui doit produire **d'abord** deux documents : la **conception finale** (cible) et la
**conception de migration** (comment on y va par étapes sans rien casser). Pas de code
avant validation de ces deux conceptions.

## D54 — Notifications du tray : sur résultat de sonde, réglables finement (2026-08-24)

*Demandée par l'utilisateur.*

**Décision.** La proposition P3 est retenue avec une distinction ferme : **la couleur de
l'icône du tray reflète le statut de l'application** (chargement, joignabilité) — elle ne
change pas de rôle. Les **notifications**, elles, remontent des **résultats de sonde**
(bascule d'un module). Dans les paramètres de l'application : chaque notification peut être
**désactivée finement**, et un interrupteur **global** coupe tout **sans perdre les réglages
fins** (le global masque, il n'écrase pas).

## D55 — L'Atelier s'organise par sujets, le validé s'archive (2026-08-24)

*Demandée par l'utilisateur.*

**Décision.** L'Atelier sépare **chaque sujet** ; ce qui est **déjà validé est archivé**
(consultable, hors de la vue courante). Un sujet permanent porte les **propositions en
cours** ; une proposition qui grossit (demande de développement, ou nécessité) devient un
**sujet entier** — rien n'est bridé, mais tout a une place.

## D56 — Un menu Paramètres unique (2026-08-24)

*Demandée par l'utilisateur.*

**Décision.** Tous les réglages de l'application vivent dans **un seul menu Paramètres**
(tiroir, bouton ⚙ de l'en-tête), en quatre onglets : **Notifications** (D54),
**Modules** (D48, y compris leurs futurs paramètres), **Apparence** (thème), **À propos**
(version, build, machine, licence, lien GitHub). Le menu ⋮ d'une carte ouvre directement
l'onglet Modules, positionné sur son module.

**Corollaires.** Le bouton rapide de thème reste, mais **au footer**, à côté du logo
GitHub ; le logo GitHub **disparaît de l'en-tête** (il vit au footer et dans À propos).
Un réglage nouveau rejoint ce menu — on n'ajoute plus de bouton épars dans l'en-tête.

**Icônes : à partir d'une police** (rappelé deux fois par l'utilisateur) : glyphe de
police, éventuellement habillé en CSS (cercle, pastille). Pas de tracé SVG ad hoc pour
une icône d'interface — seule la marque (jauge, logo GitHub) reste en SVG.

## D57 — Config et paramètres : le défaut vient de la config (2026-08-24)

*Demandée par l'utilisateur.*

**Décision (formulée par l'utilisateur).** L'app a une **config** ; les modules peuvent
avoir des **paramètres** et des configs. Un **paramètre** est ce qui est réglable dans
l'app via le menu Paramètres. Chaque paramètre a pour **défaut une valeur de config**
(possiblement tous — c'est la bonne pratique), et l'utilisateur peut changer cette valeur
dans les Paramètres.

**Application.** La config d'un module vit dans son `module.psd1` (`Config`, versionnée) ;
les paramètres réglables y sont déclarés (`Parameters` : clé, libellé, type, aide) ; les
surcharges de l'utilisateur vont dans `config/parameters.local.json` (jamais versionné),
posées par `POST /parameters/{unit}` — `null` = retour au défaut. Les sondes lisent la
valeur effective par `Get-ModuleSetting`, jamais le fichier local. Premier cas réel : le
seuil d'alerte du disque. **Q2 (même arbitrage)** : l'historique enregistre les
événements, **aucun affichage pour l'instant**.

## D58 — Fonte d'icônes maison (2026-08-24)

*Demandée par l'utilisateur.*

**Décision.** Les icônes de l'interface viennent d'une **fonte fabriquée par le projet** :
`apps/frontend-web/assets/vigie-icons.ttf`, générée par
`apps/frontend-web/assets/generate-icon-font.py` (fontTools) — de vrais caractères en zone
d'usage privée (U+E001…), embarqués dans le front en data-URI. Le générateur est la
source de vérité (même principe que la jauge du tray, D01) : **un glyphe manquant se
dessine** (une fonction Python par icône), on ne revient pas aux bibliothèques externes —
arbitré par l'utilisateur : « les libs d'icônes ne sont jamais totalement complètes ;
si tu sais les faire, on aura tout ce qu'il nous faut ».

**Corollaires.** Usage front : `<span class="vi">&#xE001;</span>` ; la table des noms vit
dans le générateur et s'expose sur la page « Design système » de l'Atelier. Le SVG reste
réservé à la marque (jauge du tray, logo GitHub). Pièges de fabrication consignés dans le
générateur : remplissage non-zéro (un « trou » qui déborde du contour SE REMPLIT — le
croissant de lune se trace en un seul chemin à deux arcs), contours horaires = pleins,
anti-horaires = trous.

## D59 — Aucun état ne masque une carte (2026-08-25)

*Demandée par l'utilisateur.*

**Décision (utilisateur).** Seuls deux mécanismes peuvent retirer une carte de l'écran :
les **filtres de groupe** (choix d'affichage, persisté) et la **désactivation du module**
(D48). Aucun état — erreur de sonde, erreur de rendu, opération en cours, données
manquantes — ne doit faire disparaître une carte.

**Application.** Côté serveur, une sonde qui échoue rend une carte d'erreur (déjà le
cas). Côté front, le rendu passe par `cardHtmlSafe` : une exception donne une carte
« Affichage en erreur » à sa place dans la grille, jamais une absence (deux cartes
avaient disparu à l'écran le 25/08 au matin). Les filtres de groupe sont persistés
(`localStorage`) pour survivre aux rechargements.


## D60 — Analyse de la consommation du disque : mesurer tout, ne garder que l'utile (2026-08-25)

*Demandée par l'utilisateur.*

**Demande (utilisateur).** « Un outil d'analyse optimisé pour afficher la consommation du
disque. L'arborescence, le nom des dossiers et des fichiers peut être énorme, donc il faut
vraiment que ce soit bien optimisé et intelligent. »

**Décision.** Le parcours est **complet** (tout le disque est mesuré) mais **rien n'est
conservé en entier** : le détail est borné, jamais les mesures.
- Tâche de fond (`workers/disk-scan.worker.ps1`), lancée par l'action `disk-analyze` ; la
  sonde `probes/system/disk.probe.ps1` ne fait que **lire** le résultat
  (`var/cache/diskscan.json`) — elle reste instantanée.
- Un seul passage en .NET (`DirectoryInfo.EnumerateFiles/Directories` +
  `EnumerationOptions`) : les `FileInfo` portent déjà leur taille, aucun appel système par
  fichier. Parcours **itératif** (pile explicite, post-ordre) : pas de récursion.
- Chaque dossier ne remonte à son parent qu'une **somme** ; le parent ne garde que les N
  plus gros enfants, le reste est replié dans une ligne « autres » (dite à l'écran, jamais
  silencieuse). Mémoire bornée par `topN^profondeur`, pas par le nombre de fichiers.
- `AttributesToSkip = ReparsePoint` : les jonctions ne sont pas suivies (sinon boucles
  infinies et doubles comptes) ; les dossiers **cachés et système sont comptés** — c'est
  souvent là qu'est la place, et le défaut de .NET les écarterait.
- **Intelligence du classement** : le palmarès des gros dossiers ne retient que ceux **où
  la place se partage** (un dossier dont un unique enfant explique plus de 85 % du poids
  n'apprend rien : c'est l'enfant qu'il faut montrer). Sans ce filtre, le classement était
  une chaîne d'ancêtres pesant tous la même chose.
- Arrêt propre par **drapeau** (`var/cache/diskscan.stop`) relu à chaque point de
  progression : on ne tue pas le worker, et un arrêt **conserve le dernier résultat
  complet** (`result`) — un résultat partiel serait trompeur.
- `scan` (état de la dernière tâche) et `result` (dernière analyse complète) sont **deux
  blocs distincts** : les confondre faisait dater l'arbre du jour d'une interruption.

**Mesuré en conditions réelles (25/08)** : C:\ complet — 342 849 dossiers, 1 615 077
fichiers, 836 Go — parcouru en **58 à 110 s**, JSON de sortie **92 Ko**. Arrêt constaté
effectif en moins de 3 s.

## D61 — Une seule carte pour le stockage, l'analyse est une ACTION (2026-08-25)

*Demandée par l'utilisateur.*

**Correction (utilisateur).** « Je n'ai pas demandé une carte, j'avais demandé une action.
L'analyse peut mener à des mises à jour des données connues mais globalement tout se fait
dans la carte existante. Tu l'as appelée par erreur “ Disque C: ”, cette carte DOIT
représenter le stockage sur le PC. »

**Décision.**
- La carte du module Système s'appelle **« Stockage »** (id `storage`, plus `disk-c`) et
  représente **le stockage de la machine** : espace libre et occupation du disque
  système (`$env:SystemDrive`, jamais « C: » en dur), plus une ligne par autre disque
  fixe s'il y en a.
- L'**analyse de la consommation** (D60) n'est PAS une carte : c'est une **action** de
  cette carte (« Analyser l'espace » / « Relancer l'analyse » / « Arrêter l'analyse »),
  dont le résultat **enrichit les lignes de la même carte**.
- Règle générale qui en découle : **une question = une carte**. Un nouveau résultat sur un
  sujet déjà porté par une carte vient l'enrichir ; il ne crée pas une carte voisine.

## D62 — Aucune charge sur la machine sans autorisation, à chaque fois (2026-08-25)

*Demandée par l'utilisateur.*

**Consigne (utilisateur, 25/08).** « Tu n'as pas à faire de test GPU sans me demander, tu
n'as pas à consommer des ressources. Aucun test ne doit le permettre sans ma permission !
Je t'ai accordé une permission, elle aurait dû rester exceptionnelle. »

**Règle.** Tout ce qui **consomme volontairement** les ressources de la machine — charge
GPU (`scripts/dev/gpu-load.html`), charge CPU, parcours de disque à des fins de test,
téléchargement lourd, benchmark — exige une **autorisation explicite de l'utilisateur,
demandée à chaque fois**. Une autorisation donnée une fois ne vaut **jamais** pour la
suite : elle était exceptionnelle.

**Ce qui reste permis sans demander** : la lecture (sondes, compteurs, registre), et les
opérations que l'utilisateur vient lui-même de demander.

**Conséquence sur la validation.** Une branche de sonde qui ne s'observe que sous charge se
valide par la **simulation** (`VIGIE_FAKE_<QUOI>`, D48/MODULES.md) ou en attendant une
charge **naturelle** (une vraie partie). La charge fabriquée n'est pas un outil de
validation ordinaire : c'est une exception à demander.

## D63 — Tests courants = tests de CONTRAT uniquement (2026-08-25)

*Demandée par l'utilisateur.*

**Consigne (utilisateur, 25/08).** « Tes tests courants ne doivent être que des tests de
contrat, aucune automatisation des tests d'intégration ; c'est seulement quand tu remontes
un souci ou un besoin, et tu dois le demander. »

**Ce qui est courant, sans rien demander** (ça ne coûte que du calcul, ça ne touche pas la
machine) :
- `[Parser]::ParseFile` sur chaque `.ps1`/`.psd1` touché ;
- `scripts/check-probes.ps1 -Only <x>` puis `-All` : exécution des sondes (LECTURE SEULE)
  et vérification des **invariants de contrat** D49/D50 ;
- relecture du contrat REST (`openapi.yaml`) et du rendu de la page servie.

**Ce qui n'est PAS courant et se DEMANDE à chaque fois** :
- exécuter une **action** ou un **worker** pour de vrai (analyse de disque, mise à jour de
  paquets, purge DNS, bascule VBS…) ;
- piloter l'application de bout en bout (cliquer les boutons, enchaîner action + attente
  de résultat) ;
- toute **charge fabriquée** (**D62**).

**La frontière, arbitrée le 25/08.** Fusionner dans `main`, pousser et **redéployer** le
serveur restent à l'initiative de l'agent dès que les tests de contrat passent (statu quo
voulu par l'utilisateur). Ce qui se demande, c'est d'**agir sur la machine** : exécuter
une action ou un worker pour de vrai, piloter l'app de bout en bout, fabriquer une
charge (**D62**).

**Pourquoi.** Un test d'intégration lancé de sa propre initiative agit sur LA machine de
l'utilisateur pendant qu'il s'en sert. La bonne conduite : livrer avec les tests de
contrat, **dire** ce qui reste à éprouver en conditions réelles, et **demander** avant de
le faire — ou laisser l'utilisateur le faire lui-même.

## D64 — De vrais noms, et une infobulle qui dit d'où vient le processus (2026-08-25)

*Demandée par l'utilisateur.*

**Demande (utilisateur, 25/08).** « csrss, ça ne me parle pas, y'a pas moyen d'avoir de
vrais noms ? » puis « quand tu affiches un nom de processus, tu dois afficher une tooltip
au survol qui donne plus d'infos (genre au moins son chemin absolu, si possible plus).
Attention aux conflits. »

**Décision.**
- Un nom de processus s'affiche **« Description Windows (nom technique) »** : la
  description vient des informations de version de l'exécutable (`FileDescription`), lue
  sur le **fichier** et non sur le processus — les processus protégés (csrss, lsass)
  refusent l'accès à leur module mais leur fichier se lit. Le nom technique est conservé :
  c'est lui qu'on retrouve dans le Gestionnaire des tâches.
- Quand la description n'apprend rien (absente, ou identique au nom), on affiche le **nom
  technique seul** — pas de parenthèse vide.
- Toute ligne portant un nom de processus porte une **infobulle** : **chemin absolu**
  d'abord, puis éditeur · version, puis le nombre de processus et leurs PID.
- **Conflits d'homonymes** : deux processus du même nom peuvent venir de **binaires
  différents** (constaté : `claude` = l'application WindowsApps *et* l'outil en ligne de
  commande). L'infobulle annonce alors « N emplacements différents pour ce nom » et les
  liste. Pour un processus protégé, elle distingue « chemin non communiqué » du
  « binaire système attendu » — la nuance compte pour qui traque un imposteur.
- **Contrat** : `table.tips` (facultatif, parallèle à `table.rows`) ; le front pose le
  `title` sur la **ligne**, jamais sur chaque cellule.
- Helpers partagés : `Get-AppDisplayName` et `Get-AppInfoTip` dans `lib/common.ps1` —
  point unique, toute sonde qui montre un processus les utilise.

## D65 — Multi-utilisateurs : chacun ses réglages, aucun pouvoir en plus (2026-08-25)

*Demandée par l'utilisateur.*

**Demande (utilisateur, 25/08).** « J'aimerais que l'app soit disponible pour tous les
utilisateurs de mon ordi mais avec chacun ses paramètres. » Précisions données : « il ne
peut y avoir qu'un utilisateur connecté à la fois » ; « il doit être possible d'interdire
certaines actions agissant sur le système pour un utilisateur standard » ; « de base, on
ne permet rien de plus que ce que Windows permet déjà » ; « pour récupérer l'IP publique,
par exemple, il n'y a pas de problème de sécurité, donc n'importe qui peut le faire ».

### Réglages : trois couches, la plus personnelle gagne

1. **Défauts versionnés** — `probes/<module>/module.psd1`, clé `Config` (D57).
2. **Couche machine** — `config/*.local.*` dans l'installation. C'est là que vivaient tous
   les réglages avant le multi-utilisateur : ils deviennent la base commune, personne ne
   perd rien.
3. **Couche utilisateur** — `%LOCALAPPDATA%\Vigie\` : `parameters.local.json`,
   `modules.local.psd1`, `notifications.local.json`.

On **lit** les trois, on **écrit** toujours dans la couche utilisateur : un compte ne
modifie jamais les réglages d'un autre. Le bouton « défaut » rend la valeur dont le compte
**hérite** réellement (machine si elle est réglée, sinon le défaut du module) — promettre
le défaut du module alors qu'on retombe sur celui de la machine serait un mensonge.
Un processus élevé du même compte partage son `LOCALAPPDATA` : serveur élevé et tray
écrivent bien au même endroit que l'utilisateur connecté.

### Droits : la règle de BASE, pas une règle gravée

**Par défaut, Vigie ne permet rien de plus que ce que Windows permet déjà à ce compte.**
Un compte standard ne doit pas obtenir, via Vigie, ce que Windows lui refuse — sinon
l'application devient un moyen d'élévation de privilèges.

**Mais c'est une valeur par défaut, pas un dogme** (précision de l'utilisateur) : il doit
pouvoir changer d'avis **sur une action précise**, sans refonte. La suite se construit donc
ainsi : chaque action **déclare** si elle agit sur le système, et une **politique par
action** (couche machine, modifiable seulement par un administrateur) dit qui peut la
lancer — `administrateurs` par défaut, `tous` si l'utilisateur en décide ainsi pour cette
action-là. Ce qui ne touche pas la machine (IP publique, mesures, lectures) reste ouvert
à tous sans réglage.

Une action refusée se **voit et s'explique** (« nécessite un compte administrateur ») :
elle ne disparaît pas de la carte (**D59**).

### D65 — mise en oeuvre de la politique par action (livrée le 25/08)

- **Déclaration** : chaque `actions/<id>.action.ps1` porte en première ligne
  `# @droits: admin` ou `# @droits: tous`. La règle vit à côté du code qu'elle protège et
  se lit **sans exécuter** le script. Absence de déclaration → `admin` : le silence
  n'ouvre rien.
- **Classement retenu** (ce que Windows permet déjà fait foi — interdire plus que Windows
  serait aussi faux qu'autoriser plus) : `tous` pour les lectures et mesures (analyse du
  disque, IP publique, débit, listes de mises à jour, audit, ouverture d'un dossier ou
  d'un logiciel, WSL, redémarrage — un compte standard peut redémarrer Windows) ;
  `admin` pour ce qui exige vraiment l'élévation : verrou Windows Update, VBS/HVCI,
  installation de mises à jour et de paquets, purge DNS (redémarrage de service).
- **Changer d'avis** : `config/actions.policy.json` (couche machine) nomme une action et
  tranche — `{ "toggle-vbs": "tous" }`. Elle l'emporte sur la déclaration.
- **Deux gardes, pas une** : le bouton de la carte est grisé **et** `Invoke-ActionById`
  refuse — une requête peut arriver sans passer par l'interface.
- **À l'écran** : le bouton refusé reste **visible**, en pointillés et atténué, et dit au
  survol pourquoi (**D59** : rien ne disparaît d'une carte).
- Le contrat porte `allowed` (et `deniedReason` quand c'est non) sur chaque action de
  `/state` ; un état ancien sans ce champ se lit comme autorisé.

## D66 — Une résolution est TOUJOURS un bouton (2026-08-25)

*Demandée par l'utilisateur.*

**Consigne (utilisateur, 25/08).** « Y'a pas de piste dans les détails de l'item. Une
résolution, c'est toujours un bouton de résolution, TOUJOURS. Après, ce qu'il fait, ça
varie selon le cas. » (Constaté sur « Compteurs GPU : indisponibles », dont le détail
disait « Piste : redémarrer, ou reconstruire les compteurs : lodctr /R » — c'est-à-dire
le travail laissé à l'utilisateur, à la main, en invite administrateur.)

**Décision — amende D49.** Tout champ `warn` ou `error` porte un **`FixAction`**. Le
`Guide` explique, il ne remplace **jamais** le bouton. La formule « résolution **ou**
guide » de D49 est abandonnée : c'est résolution **et** explication.

**Ce que fait le bouton varie selon le cas** — les deux familles :
- il **répare** (`perf-counters-rebuild` reconstruit les compteurs de Windows puis
  **constate** qu'ils répondent, `net-dns-flush`, `disk-cleanup`…) ;
- ou il **mène au bon endroit** quand la décision revient à l'utilisateur ou que Windows
  seul peut agir : Gestionnaire des tâches (fermer une appli gourmande), Gestionnaire de
  périphériques (pilote manquant), options d'alimentation (sur batterie), paramètres
  Wi-Fi (décrochages). Vigie n'y agit pas à la place de l'utilisateur.

**Corollaire, aussi important** : **ce qui ne se résout pas ne s'alerte pas.** Une mesure
« pas encore établie » est une **attente**, pas un défaut : elle reste **neutre** (la
stabilité Wi-Fi est passée en neutre tant que la fenêtre de mesure est trop courte).

**Garde-fou.** `scripts/check-probes.ps1` **refuse** désormais tout champ `warn`/`error`
sans `FixAction` — la règle n'est plus à retenir, elle est vérifiée à chaque livraison.
Le contrôleur vérifie aussi que l'action pointée existe.

### D66 — pourquoi aucun bouton n'apparaissait (correctif du 25/08)

Le champ citait bien son action, et l'action existait : le bouton n'apparaissait pas
quand même. **Deux défauts empilés**, trouvés en lisant le rendu plutôt qu'en le
regardant :

1. **Le front le neutralisait en dur** : `const solve='';` dans la fabrication d'une
   ligne de carte. Aucune carte n'affichait de bouton de résolution, quelle que soit la
   sonde — la règle D49 était donc inapplicable depuis cette ligne. Rétabli : un champ
   `warn`/`error` qui cite une action porte son bouton, sous la ligne, câblé sur le même
   chemin d'exécution que les boutons de la barre (mêmes confirmations, même état
   « en cours », même refus visible si le compte n'y a pas droit — D65).
2. **L'action citée devait aussi figurer dans les actions de la carte**, sinon
   l'interface n'avait ni libellé ni genre à dessiner. C'est désormais un **invariant
   tenu par le serveur** : à l'assemblage de l'état, toute action citée par un champ et
   absente de la carte y est ajoutée. La sonde n'a plus à la redéclarer dans sa barre.

Le libellé du bouton vient de l'action elle-même : `# @libelle: Texte | kind | severity`
en tête du fichier, à côté de `# @droits:`. Sans déclaration : « Résoudre ».

**Le piège à connaître** : un état lu dans `var/cache/state-cache.json` peut dater de
plusieurs jours. Vérifier un invariant sur ce cache donne des résultats faux (deux champs
sont apparus « en alerte sans bouton » alors qu'à l'exécution ils étaient neutre et vert).
On contrôle sur l'exécution réelle des sondes — c'est ce que fait `check-probes.ps1`.

### D65 — mise en oeuvre du multi-comptes (livrée le 25/08)

- **Données d'exécution** : `Get-VarRoot` **teste l'écriture** dans `<installation>/var`
  au lieu de deviner d'après le chemin. Installation inscriptible (dépôt de dev) → rien ne
  change ; installation partagée où le compte n'écrit pas → `%LOCALAPPDATA%\Vigie\var`
  (cache, journaux, historique, jeton). Chaque compte est chez lui.
- **Comptes autorisés** : `Get-VigieAccounts` liste les comptes Windows actifs avec, pour
  chacun, s'il est administrateur et si Vigie démarre avec lui ;
  `Set-VigieAccountEnabled` pose ou retire **sa** tâche planifiée (`Vigie - <compte>`).
  Le niveau d'exécution suit le compte : `Highest` pour un administrateur, `Limited`
  pour un compte standard — Vigie ne donne rien de plus que Windows. La tâche historique
  `Vigie` compte comme active pour le compte qu'elle vise.
- **Trois portes d'entrée, une seule logique** : `GET/POST /users` (contrat),
  `scripts/vigie-accounts.ps1` (ligne de commande, utilisable pendant l'installation), et
  **Paramètres > Utilisateurs** dans l'application. « Un outil doit toujours permettre de
  changer quel compte a accès » : c'est modifiable à tout moment, pas seulement à
  l'installation. Sans élévation, les interrupteurs restent **visibles mais inertes** et
  disent pourquoi (D59).
- **Déploiement** : `scripts/deploy-prod.ps1` installe une **version choisie**, prise dans
  l'archive fabriquée par `build-release.ps1` (liste de fichiers issue de git, garde-fous
  déjà en place), vers `C:\Program Files\Vigie` par défaut. Les **réglages machine**
  présents à destination sont conservés : une mise à jour ne remet jamais les choix à
  zéro. Chez l'utilisateur final il n'y a qu'un seul dépôt : celui de prod.

**Piège d'écriture rencontré (à connaître)** : les antislashs doublés de mes scripts
d'édition arrivent parfois **simples** dans le fichier — une regex `(^|\)` est devenue
`(^|\)` et a fait échouer **silencieusement** tout l'inventaire des comptes (chaque compte
apparaissait « sans Vigie »). Remède retenu : **ne pas écrire d'antislash dans le source**
quand on peut l'éviter — `Split([char]92)` plutôt qu'une expression régulière.

### D60 — explorer l'arborescence (S13b, livrée le 25/08)

L'analyse gardait déjà l'arbre (top-N par niveau, profondeur réglée) : seul l'affichage
manquait. La carte Stockage porte désormais une ligne **« Explorer l'arborescence »** qui
ouvre un arbre **repliable** — chaque nœud dit sa taille, sa **part du total**, et propose
d'**ouvrir le dossier** dans l'explorateur Windows.

- **Contrat** : nouveau champ facultatif `tree` sur un champ de carte (à côté de `table`).
  Une hiérarchie mise à plat dans un tableau ne répond pas à la question posée (« où part
  la place ? ») : elle se parcourt de branche en branche.
- **Rendu** : les branches ne se dessinent qu'à l'ouverture ; les lignes « N autres
  dossiers » et « N autres fichiers » disent ce que le top-N a replié — rien ne disparaît
  en silence.
- **Ouvrir un dossier** : action `open-scan-folder`, `@droits: tous` (Windows l'accorde à
  tous). Le chemin venant du client est vérifié deux fois : il doit être un **dossier
  existant** ET se trouver **sous la racine analysée** — sans quoi l'application
  deviendrait un moyen d'ouvrir n'importe quoi. Vigie n'efface rien : elle ouvre.

## D67 — Diagnostiquer un autre compte : par Vigie, jamais par un contournement (2026-08-25)

*Demandée par l'utilisateur.*

**Question posée.** En tant qu'agent sur le compte administrateur, comment relire les
données d'exécution d'un autre compte, maintenant qu'elles vivent dans son profil ?

**Constat mesuré** : depuis une session **non élevée**, `C:\Users\<autre>\AppData\Local`
est refusé — l'ACL elle-même est illisible. C'est la protection normale des profils
Windows, pas un défaut de Vigie.

**Deux voies comparées**, et la mise en commun des journaux (`ProgramData\Vigie\log`) a été
**écartée** : pour que chaque compte y écrive, il faudrait l'ouvrir en écriture à tous — un
compte standard lirait alors les journaux des autres (chemins analysés, applications,
réseau) et pourrait les altérer. Cela déferait précisément l'isolation établie par D65.

**Décision (utilisateur).**
1. Le diagnostic est un **script**, pas une fonction du produit :
   `scripts/vigie-diag-account.ps1`. Sans argument il liste les comptes ; avec `-Account`,
   il rapatrie les journaux du compte visé.
2. Le script **ne lit rien lui-même** : il **passe par Vigie**, qui détient déjà
   l'élévation. Aucune invite UAC de plus, et surtout **le même filtre que les actions
   sensibles** — l'action `diag-account-logs` est déclarée `@droits: admin`, un compte
   standard se voit refuser comme pour le verrou Windows Update.
3. **Lecture seule** chez le compte visé, et le **jeton d'API n'est jamais copié** : un
   secret ne se recopie pas « pour voir ». Les journaux et un résumé d'état (ce qui
   existe, quel poids, quelle fraîcheur) suffisent au dépannage.

**Et une carte dédiée** (module `accounts`, « Comptes ») : votre compte, le nombre de
comptes, ceux qui ont Vigie, et — **seulement si Vigie tourne en administrateur** — le
tableau des autres comptes : type, Vigie ou non, dernière session, poids et fraîcheur de
leurs données. Sans élévation, la ligne dit « détail masqué » et pourquoi : Vigie ne montre
rien de plus que ce que Windows laisse voir. Le bouton « Gérer les comptes » ouvre
Paramètres > Utilisateurs, traité par l'interface sans aller-retour serveur.

## D68 — Une notification est un ÉVÉNEMENT NOMMÉ, pas une carte (2026-08-26)

*Demandée par l'utilisateur.*

**Reproche (utilisateur).** « J'ai demandé à mettre de vrais noms de notification et tu ne
l'as pas fait. » L'écran listait **« Session de jeu »** — le nom d'une *carte* — parce que
le tray notifiait la bascule d'état d'une carte. Un nom de carte ne dit pas ce qui s'est
passé.

**Décision.** Chaque module **déclare ses notifications** dans son `module.psd1` :

```powershell
Notifications = @(
    @{ Key = 'gpu-temp'; Label = 'Température GPU élevée'
       Card = 'gaming'; Field = 'gpu-temp'
       Help = 'La carte graphique chauffe au-delà du seuil, ou se bride.' }
)
```

- `Key` : identifiant stable du réglage (jamais affiché) ; `Label` : ce que l'utilisateur
  lit ; `Card`/`Field` : le champ dont la **bascule** déclenche la notification.
- Le **tray** compare désormais l'état des **champs**, pas des cartes, et ne dérange que
  sur une **dégradation** ou un **rétablissement**.
- Le **réglage est par notification** (`notifs`, clé `<module>.<notification>`) et
  l'emporte sur celui du module : couper « Partie sur batterie » ne coupe pas
  « Température GPU élevée ».
- L'écran **Paramètres > Modules** liste ces événements avec leur vrai nom ; un module qui
  ne signale rien le dit (« il décrit un état »), il n'affiche pas une liste vide.

**Vingt et une notifications déclarées** : Système (espace disque faible, redémarrage en
attente, mémoire vive saturée), Sécurité (antivirus inactif ou non à jour, trois profils de
pare-feu, VBS coupée), Réseau (perte de connexion, lien dégradé, coupures répétées, DNS en
échec), Windows Update (mises à jour à installer, automatiques réactivées), Jeux
(température GPU, VRAM saturée, applications gourmandes, partie sur batterie), WSL (arrêté),
Outils & paquets (mises à jour disponibles).

## D69 — Une liste se gère dans sa propre section, et s'alimente là où le besoin naît (2026-08-26)

*Demandée par l'utilisateur.*

**Demande (utilisateur).** « Y'a une bonne idée mais faut une section dédiée je pense, avec
ajout, suppression. Ça suppose aussi que dans le menu de mise à jour, on peut exclure un
paquet quand il est listé. »

**Décision.**
- Un paramètre de type `list` **sort de la ligne de réglage** : il devient une **section**
  à part entière (titre = son libellé, aide en dessous), où chaque élément a sa ligne et sa
  croix, avec un champ d'ajout permanent et un bouton « Ajouter ». Une ligne de paramètre
  est trop étroite pour lire, ajouter et retirer. Les autres types (interrupteurs,
  curseurs, nombres) restent où ils sont.
- **Exclure là où l'on décide** : la fenêtre qui liste les mises à jour porte, sur chaque
  ligne, un bouton **« Ignorer »**. Le paquet part dans « Paquets ignorés » du module
  Outils & paquets et ne sera plus proposé. Auparavant il fallait retenir son identifiant
  et aller le saisir dans les paramètres.
- L'enregistrement est **confirmé avant** de retirer la ligne : sinon l'utilisateur croirait
  avoir exclu un paquet qui reviendrait au passage suivant.

## D70 — On ne dérange pas quelqu'un avec un problème qu'il ne peut pas résoudre (2026-08-26)

*Demandée par l'utilisateur.*

**Demande (utilisateur).** « Les notifications d'erreur ne doivent s'afficher que si
l'utilisateur a les droits. Quand c'est critique ou dans certains cas (MAJ Windows Update),
ça doit quand même remonter à l'utilisateur connecté pour qu'il pense à faire remonter à
l'admin. »

**Décision.** Chaque notification déclare `Droits` (`admin` ou `tous`) et `Critique`.
- `Droits = 'admin'` et compte standard : **pas de bulle**, sauf si `Critique`.
- `Critique = $true` : la bulle **remonte quand même**, et le tray ajoute
  « → signalez-le à un administrateur ». Sont critiques : antivirus inactif ou non à jour,
  les trois profils de pare-feu, résolution DNS en échec, mises à jour à installer.
- L'écran marque ces notifications d'une étiquette **admin** et **critique** : l'utilisateur
  voit à quoi il a affaire avant même qu'un événement survienne.

## D71 — Les modules se déplient, ils ne s'empilent pas (2026-08-26)

*Demandée par l'utilisateur.*

**Demande (utilisateur).** « Le tiroir peut avoir plus de largeur s'il faut. Les paramètres
des modules n'ont pas besoin d'être tous visibles ; il faut juste que chaque module soit
clairement défini, et ils peuvent apparaître séparément (accordéon ? tab ? section
repliable ?) — propose en cohérence avec l'app. »

**Décision : accordéon.** C'est le geste déjà présent dans l'application (l'arborescence du
disque, les détails de champ) ; des onglets seraient entrés en concurrence avec la
navigation latérale des Paramètres, qui en utilise déjà. Chaque module est un bloc replié :
son en-tête montre en permanence le nom, la description et l'interrupteur Actif/Coupé — le
clic sur l'interrupteur ne replie pas le bloc. Le module que l'on vient régler depuis une
carte s'ouvre tout seul. Tiroir des Paramètres élargi (920 px).

## D60 (revu) — L'arborescence se demande UN NIVEAU À LA FOIS (2026-08-26)

*Demandée par l'utilisateur.*

**Reproche (utilisateur).** « Je t'ai dit de faire une version optimisée pour le stockage,
si tu calcules tous les fichiers. Faut que tu puisses faire des calculs partiels et ne
renvoyer qu'un niveau au front ; le front demande ensuite quand y'a besoin au serveur. »

**Décision.** L'interface ne reçoit **jamais** l'arbre entier.
- Route `GET /disk/tree?path=…` : rend **les enfants directs** du dossier demandé.
- Deux sources, dans cet ordre : le **cache de l'analyse** (gratuit, déjà calculé), sinon
  un **calcul partiel** borné à ce dossier — et mémorisé (`diskscan-levels.json`) pour ne
  pas le refaire. Mesuré : 103 ms depuis l'analyse, 475 ms pour un calcul partiel profond,
  15 ms la seconde fois.
- Chaque mesure à la demande est **bornée dans le temps** ; au-delà elle rend ce qu'elle a
  en le disant, plutôt que de faire attendre l'interface.
- **« Explorer l'arborescence » est une ACTION**, pas une ligne de carte (choix
  utilisateur) : elle ouvre une fenêtre qui charge les niveaux au fur et à mesure.
- Piège corrigé au passage : le cache d'état et les routes sérialisaient en JSON à
  profondeur 8 — l'arbre était **tronqué en silence** et les branches profondes arrivaient
  vides. Profondeur portée à 24.

## D59 (renforcé) — Une carte déjà affichée ne disparaît jamais (2026-08-26)

*Demandée par l'utilisateur.*

**Constat (utilisateur).** « J'ai cliqué sur Vérifier les mises à jour et la carte a
disparu. » Une sonde en cours de recalcul n'a rien dans le cache du serveur : son module
manque alors dans `/state`, et la carte s'évanouissait le temps du calcul — presque une
minute.

**Décision.** Le rendu **conserve la dernière version connue** de toute carte absente de
l'état reçu, marquée « opération en cours ». Et une action de fond met la carte dans cet
état **dès le clic**, sans attendre la réponse du serveur : on réutilise l'état `busy` du
contrat, aucun statut nouveau n'est inventé.

## D72 — Éditeur : Sowapps ; auteur : Florent HAZARD (2026-08-26)

*Demandée par l'utilisateur.*

**Information donnée par l'utilisateur.** « Vigie est une application de Sowapps (mais
l'auteur c'est moi). Quand je mets un vendor, je mets sowapps. »

**Conséquences appliquées** — partout où un logiciel nomme son éditeur :
- installation : `C:\Program Files\Sowapps\Vigie` (schéma *Éditeur\Produit*) ;
- données par compte : `%LOCALAPPDATA%\Sowapps\Vigie`, **avec reprise automatique** de
  l'ancien emplacement `%LOCALAPPDATA%\Vigie` — personne ne perd ses réglages parce que le
  rangement a changé ;
- métadonnées de la fonte d'icônes : copyright « Sowapps — Vigie, MIT » ;
- écran **À propos** : Éditeur *Sowapps*, Auteur *Florent HAZARD*, licence MIT.

## D73 — Le multi-comptes, éprouvé sur la machine (2026-08-26)

*Demandée par l'utilisateur.*

**Déploiement fait et vérifié.** `C:\Program Files\Sowapps\Vigie` : 133 fichiers, 1 Mo,
`VERSION 0.1`, **aucun secret** (jeton, `config.local`, sauvegardes), `BUILTIN\Utilisateurs`
en **lecture/exécution**. Tâche `Vigie - Famille` créée pour `HYPERION\Famille` en niveau
*Limited*.

**Trois défauts trouvés en le faisant** — chacun invisible sans essai réel :
1. Le déploiement lancé depuis l'interface ne produisait **rien** : la sortie du processus
   partait dans un tuyau que personne ne lisait, et le processus se bloquait. Elle va
   désormais **dans un fichier journal**.
2. Deuxième tentative : « Archive introuvable : `Files\Sowapps\Vigie` » — l'espace de
   *Program Files* cassait les arguments. Ils sont maintenant **entre guillemets**.
3. La tâche d'un compte pointait vers le **dépôt de développement**, illisible par lui :
   elle aurait échoué en silence à chaque ouverture de session. `Get-SharedInstallPath`
   désigne l'installation partagée, et c'est elle que la tâche lance.

**Et une leçon de méthode** : une tâche planifiée appartenant à **un autre compte** n'est
**pas visible** depuis une session non élevée. J'ai conclu « la tâche n'existe pas » alors
qu'elle existait — le serveur, lui, la voyait. Vérifier ce genre d'état **par le serveur
élevé**, jamais depuis la session de l'agent.

**Corollaire livré** : `Set-VigieAccountEnabled` **constate** désormais la création
(relecture immédiate) au lieu de la supposer, et journalise ; une création refusée par
Windows remonte comme une vraie erreur.

## D74 — Ce qui n'a pas été demandé ne s'invente pas (2026-08-26)

*Demandée par l'utilisateur.*

Rappels de l'utilisateur, appliqués : la carte Comptes montre **tous les comptes
utilisateurs et uniquement eux**, sans réglage inventé (« comptes techniques », « comptes à
ne pas afficher », « compte dormant » : retirés) ; le déploiement installe **pour tout le
monde à un endroit connu d'avance**, il ne prend pas de liste de comptes ; les listes de
paramètres ont leur **section dédiée**, les interrupteurs restent où ils étaient.

**Un compte utilisateur** se reconnaît à ce que **Windows** en dit : les comptes inscrits
dans `Winlogon\SpecialAccounts\UserList` (valeur 0) sont masqués de l'écran de connexion,
donc ce ne sont pas des comptes de personne. Tous les autres critères essayés étaient
faux : présence d'un profil, date d'usage (invisible hors élévation — deux verdicts
contradictoires entre l'agent et le serveur), contenu du profil, appartenance au groupe
Utilisateurs.

**Inventaire mémorisé 24 h** (2 091 ms → 13 ms), invalidé dès qu'un compte change, avec un
bouton **« Actualiser la liste »** — proposition de l'utilisateur : « y'aura pas des
nouveaux comptes tous les jours ».

## D75 — VRAM par application : « Local Usage », pas « Dedicated Usage » (2026-08-26)

*Demandée par l'utilisateur.*

**Constat (utilisateur).** Le détail annonçait `dwm` à 5,65 Go alors que la carte affichait
**1,8 Go occupés sur 8** : une seule ligne dépassait le total.

**Mesure faite sur la machine.** Somme de `GPU Process Memory\Dedicated Usage` : **6,94 Go**
pour un adaptateur à **1,70 Go**. `Local Usage` : **1,69 Go**, soit exactement l'occupation
réelle. Ce compteur-là dit vrai ; l'autre additionne des vues qui **se recouvrent** — le
compositeur (`dwm`) référence les surfaces de toutes les fenêtres des autres applications.

**Décision.** La VRAM par application vient de `Local Usage` (repli sur `Dedicated Usage`
si le compteur manque : une valeur imparfaite vaut mieux que pas de valeur). Le total de la
carte reste `GPU Adapter Memory\Dedicated Usage`. Résultat : 1,6 Go affichés, 1,50 Go de
somme dans le tableau — cohérent, l'écart étant les processus sous le seuil d'affichage.

**Règle générale** : deux chiffres montrés ensemble doivent être **comparables**. Si un
détail ne peut pas s'additionner pour retrouver le total, soit on change de mesure, soit on
le dit — on ne laisse pas l'utilisateur faire une addition fausse.

## D76 — Une fonctionnalité finie se fusionne, sans demander (2026-08-26)

*Demandée par l'utilisateur.*

« Quand une feature est terminée, tu peux merger et je la reçois sur le serveur qui
tourne. » Le serveur de sa session sert le dépôt : fusionner dans `main` **suffit** à lui
livrer le travail (une carte nouvelle apparaît au rechargement ; une route nouvelle attend
un redémarrage du serveur).

**Les autres comptes, non** : eux lancent la copie de `C:\Program Files\Sowapps\Vigie`,
qui ne change que par un **déploiement explicite** (bouton « Déployer » de la carte
Comptes, ou `scripts/deploy-prod.ps1`). Fusionner ne les touche pas ; déployer reste
demandé.

## D77 — Une mise à jour déjà faite ne se propose pas, et n'échoue pas (2026-08-26)

*Demandée par l'utilisateur.*

Constaté sur Microsoft Edge. Vigie proposait `151.0.4129.101 → 151.0.4129.107` alors que
la machine portait **déjà** le `.107` : Edge s'était mis à jour par son propre canal
(`MicrosoftEdgeUpdate`) depuis la dernière vérification, vieille d'un jour. winget refusait
donc, et Vigie affichait « **ÉCHEC précédent** » avec une explication qui n'était pas la
bonne (« installée par un autre canal »). Deux erreurs à la suite sur un travail qui
n'avait rien à faire.

Trois corrections : le motif « aucune version plus récente n'est disponible » est
**reconnu** et traduit (« c'est déjà fait ») ; un paquet qui l'a renvoyé est **retiré** de
la liste de choix au lieu d'y figurer en échec ; et il ne compte plus comme un échec dans
le résultat de la mise à jour. La fenêtre dit désormais l'âge de la liste **en français**
(« vérifiée le 25/08/2026 à 10:12, il y a 1 j ») et invite à la rafraîchir au-delà de
douze heures — l'horodatage américain brut ne disait à personne que la liste datait.

**Leçon de méthode** : l'utilisateur avait signalé « Edge ne se met pas à jour ». J'ai
diagnostiqué pourquoi Edge ne **s'ouvrait** pas — un problème réel (MSEdgeRedirect branché
en debugger IFEO), mais qui n'était pas le sien. Reformuler le symptôme AVANT de chercher.

## D78 - Relancer l'application, c'est relancer le serveur aussi (2026-08-26)

*Demandée par l'utilisateur.*

Le tray annoncait un redemarrage reussi en 9 s... **sans avoir relance le serveur**. Un
tray relance **adopte** le serveur deja en place : il n'en est pas le parent,
`$state.Proc` est vide, et l'ancien `$stopServer` ne tuait donc rien. Apres un
deploiement, le nouveau tray constatait « serveur ok » et repartait sur **le code
d'avant** - ce qui explique pourquoi un deploiement semblait sans effet tant qu'on ne
tuait pas le serveur a la main.

Repli ajoute : le processus qui **ecoute le port**, et seulement s'il s'agit d'un
interpreteur PowerShell - on ne tue que ce qu'on aurait pu lancer.

**Et le faux diagnostic qu'on trainait** : « le tray ne prend plus l'ordre `-Restart` en
15 s ». Mesure : l'ordre est lu **dans la seconde** ; c'est le RETOUR d'un nouveau tray
qui prend 9 a 11 s (pwsh + compilations C# ~5 s, premier battement 2 s apres). Sur une
machine occupee - un deploiement en cours, justement - les 15 s ne laissaient aucune
marge. Deux corrections : le tray pose un **accuse de reception** des qu'il consomme
l'ordre (on distingue « tray fige » de « relance lente » : deux depannages differents),
et le delai passe a **45 s**.

## D79 - PowerShell 7 est une DEPENDANCE, installee pour la machine (2026-08-26)

*Demandée par l'utilisateur.*

Regle de la machine, rappelee par l'utilisateur : « on n'est pas cense installer d'outil
Windows pour un compte sur ce PC, c'est cense installer pour tous les comptes ». Vigie en
depend directement : elle demarre par une tache planifiee **par compte**, et cette tache
lance `pwsh`.

Ce qui s'est passe : `install.ps1` appelait `winget install --id Microsoft.PowerShell`
**sans `--scope machine`**. winget a donc pose le paquet MSIX dans le profil de `fhaza`,
et l'activation du compte `Famille` a cree une tache pointant vers `C:\Users\fhaza\AppData\Local\Microsoft\WindowsApps\pwsh.exe` -
illisible pour lui. La tache s'est creee **sans erreur** et n'a jamais rien lance : Vigie
ne demarrait pas, sans message.

Traite **a chaque chemin d'installation**, pas seulement la ou ca a fait mal :
- `install.ps1` installe avec `--scope machine`, et **verifie** ensuite la presence d'un
  pwsh machine ; en administrateur il l'installe, sinon il le dit clairement ;
- `install-autostart.ps1` prefere l'interpreteur de la machine pour la tache ;
- `deploy-prod.ps1` avertit avant de proposer les comptes ;
- la carte **Comptes** porte la ligne « PowerShell 7 : installe pour vous seul » avec son
  bouton de resolution, et `Set-VigieAccountEnabled` **refuse** d'activer un autre compte
  tant que la dependance manque ;
- les arguments d'installation ont **une seule definition** (`Get-SharedPwshInstallArgs`,
  D15) : le script et le bouton lancent exactement la meme chose.

**Le principe general** : une dependance ne se constate pas au moment ou elle manque, elle
se traite dans le chemin d'installation - et pour TOUS les comptes, jamais pour le seul
compte qui installe.

## D80 - Une tache de fond se voit tant qu'elle dure (2026-08-26)

*Demandée par l'utilisateur.*

L'interface marquait bien la carte « operation en cours » des le clic, mais ce marquage
ne survivait pas au premier rafraichissement : le serveur, lui, ne savait rien du travail
lance. La carte redevenait calme pendant que l'installation continuait -- signale par
l'utilisateur : « une operation en cours n'est pas visible dans la carte alors qu'elle
devrait ».

**Le serveur porte desormais la verite.** Une action qui lance un processus detache pose
un marqueur (`var/run/busy-<carte>.json`) contenant le PID. La sonde le lit et rend la
carte occupee ; des que le processus meurt, le marqueur s'efface de lui-meme a la
lecture suivante. Rien a nettoyer, et un arret brutal ne laisse pas une carte occupee
pour l'eternite. Pose par le deploiement et par l'installation de PowerShell 7.

## D81 - Un installateur aboutit, ou dit pourquoi (2026-08-26)

*Demandée par l'utilisateur.*

Soiree entiere passee dessus, quatre echecs de suite, chacun instructif :

1. `winget install --scope machine` **sans** `--installer-type msi` : winget prend le
   MSIXBUNDLE, tente de le provisionner pour tous les comptes, echoue en `0x80070005` --
   et il avait DEJA desinstalle la version du compte. La machine s'est retrouvee **sans
   aucun PowerShell 7**, alors qu'elle en avait un qui marchait.
2. Avec `--installer-type msi` : la source winget n'a **aucun** paquet MSI pour
   `Microsoft.PowerShell` (verifie : le manifeste ne publie que le msixbundle, en 7.6.5
   comme en 7.5.10). Elle balaie toutes les versions puis renonce (`0x8a150010`).
3. Repli sur le MSI officiel : le telechargement de 108 Mo **paraissait fige** alors que
   le fichier etait complet -- la barre de progression de Windows PowerShell 5.1 coute
   plus cher que le telechargement lui-meme. `$ProgressPreference = 'SilentlyContinue'`.
4. Et pendant tout ce temps, le lanceur affichait **« Termine »** apres chaque echec :
   personne ne lisait les codes de retour.

**Ce qui en sort :**
- **Un seul point d'entree**, `setup.cmd`, a la RACINE. Il verifie que le compte est
  administrateur **avant** d'elever (sinon Windows demanderait les identifiants d'un
  autre compte, et Vigie s'installerait pour celui-la), puis lance l'installation.
- **L'installation fait tout** : PowerShell 7 pour la machine (winget, puis le MSI
  officiel en repli), Pode, le jeton, la tache de demarrage de ce compte, le lancement.
  Plus de « relancez install.ps1 ».
- **Les processus s'enchainent seuls et chaque code de retour est lu.** Trois fuites
  bouchees dans `install.ps1` : la bascule vers PowerShell 7, la reprise apres
  installation, et le bloc `catch` qui affichait l'erreur puis sortait en succes.
  `msiexec` passe en `/qb` (le travail se voit) et son code est interprete : `0`, `3010`
  (redemarrage demande), `1618` (installateur occupe), le reste est nomme.
- Un MSI deja telecharge et **complet** est reutilise plutot que retelecharge.

**La regle** : un installateur ne renvoie pas l'utilisateur vers une page de
telechargement, et n'annonce jamais un succes qu'il n'a pas constate. Le chemin de
reference reste `C:\Program Files\PowerShell\7` : c'est lui que lancent les taches de demarrage.

## D82 — Aucune tâche de fond ne peut échouer en silence (2026-08-26)

*Demandée par l'utilisateur.*

Une action longue était lancée « détachée », puis oubliée : le processus partait, personne n'attendait sa fin, et son
code de sortie tombait dans le vide. Une mise à jour ratée ressemblait exactement à une mise à jour réussie.

Un **veilleur** (`workers/watched-action.worker.ps1`) accompagne désormais chaque action longue : il attend la fin,
lit le code de sortie, et l'écrit dans un fichier de résultat que la carte relit. Un échec devient une **ligne rouge**
sur la carte qui a lancé l'action, plus une notification — jamais un silence.

Le résultat est déposé sur une carte **qui existe toujours**, pas sur celle du module concerné : la carte de débogage
peut être éteinte (**D85**), et le suivi y serait invisible.

**Constat du 12/09/2026.** La règle vaut pour chaque action longue, mais elle n'a été appliquée qu'aux deux actions du
jour et n'a jamais été reportée dans le plan cible. Quatre opérations longues sont restées hors du protocole, et une
installation de mises à jour Windows s'est annoncée terminée dès son départ. Le protocole généralisé vit dans
`targeting/operations.md`. Preuve : `notes/evidence/2026-09-12-operations-outside-the-protocol.md`.

## D83 — Vigie répare ses propres tâches planifiées (2026-08-26)

*Demandée par l'utilisateur.*

« J'ai testé Famille mais Vigie ne s'est pas lancé. » La tâche planifiée du compte pointait vers le `pwsh` du paquet
Store, supprimé entre-temps par une réinstallation en portée machine (**D79**). La tâche existait, elle était activée,
elle ne démarrait rien — et rien ne le disait.

Vigie **diagnostique et répare ses propres tâches** : au démarrage (`start.ps1`), et à la demande par l'action
*Réparer le démarrage de Vigie*. Une tâche qui pointe vers un interpréteur disparu, ou vers un chemin de profil, est
une **anomalie nommée**, réécrite avec l'interpréteur de la machine. Réparer sa propre plomberie fait partie du travail
d'un outil de surveillance : constater sans corriger n'aurait servi à personne.

## D84 — Une archive porte sa propre identité (2026-08-26)

*Prise par l'agent.*

Un dossier installé ne dit pas d'où il vient. Le dépôt, lui, sait répondre : `git describe` donne le dernier tag et ce
qui a été commité depuis. L'archive n'a ni tags, ni `.git`.

`build-release.ps1` grave donc une **marque de fabrication** dans l'archive au moment de la produire : le numéro **et**
le commit. Le numéro seul ne suffit pas — deux archives peuvent porter `v0.1.7` et ne pas contenir le même code si
l'une a été fabriquée avant un correctif. Le commit tranche.

`Get-BuildStamp` lit cette marque ; à défaut, il interroge git. Une installation répond donc toujours, et toujours la
même chose que ce qu'elle contient.

## D85 — Un module peut naître éteint (2026-08-26)

*Demandée par l'utilisateur.*

« Faut le mettre dans les détails quelque part, là, c'est trop gros pour si peu utile au premier abord. » La carte de
débogage — version, serveur, journaux, données locales — est précieuse le jour où quelque chose cloche, et encombrante
tous les autres jours.

Un module peut donc déclarer `DefautActif = $false` : il existe, il est listé dans les paramètres, il s'allume d'un
clic — mais il n'occupe pas l'écran de quelqu'un qui n'en a pas besoin. C'est un défaut, pas une interdiction : le
choix reste à l'utilisateur, et il est conservé.

## D86 - Deux exports, imprimables, sobres (2026-08-26)

*Demandée par l'utilisateur.*

Demande : « les specs de l'ordi, le materiel, les choses qui ne bougent pas » d'un cote,
« un etat de l'ordi actuel » de l'autre. Forme : « des PDF bien presentes avec un theme
qui rappelle celui de l'app mais moins charge, ca doit faire plus document, avec un peu
notre patte ».

**Une seule page**, `report.html`, servie par le serveur comme le tableau de bord
(jamais en `file://` : sans meme origine, elle ne pourrait rien lire -- D47), et deux
contenus selon `?type=materiel|etat`. Le PDF sort de l'impression du navigateur : aucune
dependance a installer, et le rendu suit la feuille `@media print` (A4, marges, pas de
coupure au milieu d'une ligne).

**La patte, sans le decor** : la palette et la typographie de l'application, mais fond
blanc, pas de cartes, pas d'aplats. La couleur ne sert plus qu'a signaler un ecart. Les
titres passent en serif -- c'est ce qui fait « document » plutot qu'« ecran ».

L'etat actuel s'ouvre sur **« Ce qui demande attention »** : c'est la premiere question
qu'on se pose en ouvrant un rapport, elle ne doit pas se chercher.

La fiche materielle s'appuie sur `Get-HardwareSpecs` (releve memorise sept jours). Deux
pieges evites en l'ecrivant :
- **la VRAM ne se lit pas dans `AdapterRAM`** : entier 32 bits, il plafonne a 4 Go et
  affichait 4 Go pour une RTX 4070 de 8 Go. La vraie valeur est dans le registre du
  pilote (`qwMemorySize`) -- et l'enumeration de cette cle doit tolerer un refus d'acces,
  sinon elle s'arrete avant la carte ;
- **`PhysicalAdapter` ne suffit pas** pour lister les cartes reseau : Bluetooth PAN,
  VirtualBox et les miniports WAN repondent « oui ». `Get-NetAdapter -Physical` sert de
  liste blanche.

## D87 - Vigie se met a jour elle-meme (2026-08-26)

*Demandée par l'utilisateur.*

Un script enchaine **deploiement puis relance**, en LISANT le code de chaque etape : un
deploiement rate n'entraine pas de relance (l'ancienne version continue de tourner), et
une relance ratee le dit au lieu de laisser croire que tout va bien. Le tout sous le
veilleur (D82), donc le resultat devient une ligne verte ou rouge sur la carte de
debogage, avec le chemin de son journal.

Ce n'est **pas** une mise a jour depuis Internet : Vigie se met a jour depuis le depot
qu'elle connait. Aller chercher une version publiee est un autre sujet -- que
telecharger, de qui, et comment le verifier -- qui demandera sa propre decision.

## D88 - Un seul cadre arrondi, et des composants plutot que des copies (2026-08-26)

*Demandée par l'utilisateur.*

Deux remarques de l'utilisateur, la seconde etant un rappel :

**« Un radius dans un radius, ca ne rend pas bien. »** Une sous-section encadree et
arrondie DANS une section encadree et arrondie donnait une boite flottante, avec un
surlignement qui s'arretait avant les bords et une marge batarde en dessous -- visible
des qu'on survolait une ligne.

**La regle** : le cadre (bordure + coins) appartient au bloc PARENT, un seul niveau. Ce
qui vit dedans ne redessine ni bordure ni coin : une **bande de titre** pleine largeur,
puis des **lignes pleine largeur** separees d'un simple filet. Le surlignement va donc
d'un bord a l'autre, et la derniere ligne touche le bas du cadre. Mesure apres
correction : lignes a 1 px des deux bords (l'epaisseur de la bordure du parent), espace
sous la derniere ligne : 1 px.

**« Tu dois utiliser des composants reutilisables au maximum, rester DRY et SOLID. »**
Chaque onglet des Parametres reconstruisait a la main le meme balisage : le seul
interrupteur s'ecrivait en cinq exemplaires, la meme ligne en trois formes. Corriger un
alignement obligeait a retrouver toutes les copies -- c'est exactement ce qui a laisse
passer le defaut ci-dessus.

Il existe desormais un objet `UI` dans le front, et **une seule ecriture** de chaque
morceau : `UI.bande` (titre de sous-section), `UI.liste`, `UI.ligne` / `UI.ligneHtml`,
`UI.interrupteur`, `UI.etiquette`, `UI.note`, `UI.carte` (le seul cas ou un cadre
arrondi est legitime : une carte de reglage isolee, qui n'est dans rien). Les trois
onglets concernes -- Notifications, Modules, Utilisateurs -- passent par eux.

**A tenir** : tout nouveau morceau d'interface qui se repete devient un composant AVANT
d'etre copie une seconde fois.

## D89 - Une ligne de carte se lit d'un coup d'oeil (2026-08-27)

*Demandée par l'utilisateur.*

Quatre remarques du meme matin, qui disent toutes la meme chose : **la valeur repond, la
couleur alerte, le detail explique.**

- **Reussite : la DATE suffit.** « Deploiement — reussi le 27/08/2026 06:11 (13 s) »
  devient « Deploiement — 27/08/2026 06:11 ». La duree et le journal vivent dans le
  detail de la ligne. Un travail qui a abouti n'a rien a raconter.
- **Probleme : la VALEUR reste courte, c'est la COULEUR qui alerte.**
  « v0.1.4 · en retard de 2 commit(s) » devient « v0.1.4 » en orange ; la phrase entiere
  (« elle est en retard de 2 commits sur le depot : les autres comptes n'ont pas vos
  dernieres corrections ») passe dans l'infobulle.
- **Un CHEMIN n'est pas une valeur.** Il tenait sur trois lignes et n'apprenait rien au
  premier coup d'oeil : la carte annonce desormais un POIDS, le chemin est dans le
  detail.
- **Majuscule initiale, toujours.** « À jour », pas « à jour ». Passe faite sur toutes
  les sondes.

**Deux invariants nouveaux** dans `scripts/check-probes.ps1` : les libelles visibles
portent leurs accents, et une valeur affichee commence par une majuscule -- sauf si c'est
une DONNEE (numero de version, nom de fichier, chemin).

**Ce que l'ecriture de ces garde-fous a appris** (les trois valent d'etre retenues) :
1. `check-probes` ne conservait ni la valeur ni le genre des champs dans sa forme
   normalisee : le controle regardait du vide. **Un piege pose expres n'a pas ete
   attrape** -- c'est en le posant qu'on l'a su. Eprouver un garde-fou fait partie de
   l'ecrire.
2. L'exemption « ce qui n'a ni espace ni majuscule est un identifiant » avalait le mot
   « aucun ». Un identifiant porte un chiffre ou un separateur ; un mot francais, non.
3. Le garde-fou des caracteres de controle a attrape **mon propre** antislash mange
   (`\b` devenu 0x08) dans la regle que j'ecrivais a l'instant.

## D90 - Vigie dit ce qu'elle occupe (2026-08-27)

*Demandée par l'utilisateur.*

« Ce serait bien de mettre le stockage Vigie (pour tous les utilisateurs) et ainsi faire
le suivi de la conso de notre app. » Une application qui surveille l'espace disque des
autres se doit d'annoncer le sien.

`Get-VigieFootprint` compte **trois postes distincts**, parce qu'ils ne se ressemblent
pas : le **programme** partage (Program Files, le meme pour tous), les **donnees de
chaque compte** (`%LOCALAPPDATA%\Sowapps\Vigie`, un jeu par compte), et le **depot**
quand on developpe. La ligne « Stockage occupe » vit sur la carte Deploiement, le detail
par compte dans l'item.

Deux pieges evites : le compte courant sait ou sont SES donnees (`Get-VarRoot`) -- sur un
poste de developpement elles vivent dans le depot, pas dans `%LOCALAPPDATA%` --, et ce
`var/` est retire du depot pour ne pas etre compte deux fois. Sans elevation, les donnees
des autres comptes ne sont pas lisibles : le total s'annonce alors « (au moins) » et le
releve se dit partiel, plutot que de mentir.

## D91 — Les lignes vont jusqu'à 200 caractères, et se corrigent au fil de l'eau (2026-08-27)

*Demandée par l'utilisateur.*

« Dans les docs et le code, la longueur des lignes standards doit être 200. À corriger au fur et à mesure mais pas d'un
coup. »

Le projet coupait ses lignes vers 80-100, un héritage de terminaux qui n'existent plus. Sur ce dépôt en particulier, ça
coûte cher : les chemins Windows sont longs, les tableaux de `status.md` ont cinq colonnes, et un paramètre PowerShell
nommé tient rarement dans 80 signes. Une ligne se coupe désormais parce qu'elle change d'idée, pas parce qu'un compteur
a sonné.

La seconde moitié compte autant que la première : **pas de passe globale de reformatage.** Un `git blame` a de la
valeur ; le noyer sous des milliers de lignes rewrappées le détruirait pour un gain nul. On remet aux 200 les fichiers
qu'on ouvre déjà pour une autre raison.

## D92 — Un seul point de reprise, pas trois (2026-08-27)

*Demandée par l'utilisateur.*

`SUIVI.md` et `PRISE-EN-MAIN.md` vivaient à la racine. Le premier ne contenait plus qu'une phrase disant qu'il n'était
plus tenu à jour et renvoyant ailleurs. Le second dupliquait le rôle de `doc/en/agent-working/briefing.md` avec un
contenu périmé : `backend/start.ps1` qui n'existe plus, l'ouverture du front en `file://` que **D47** interdit, un
`Install-Module Pode -Scope CurrentUser` que **D79** contredit, et une dépendance à `LocalAgentAdmin`. Une doc fausse
est pire qu'une doc absente : elle est suivie.

Les deux sont supprimés, leurs six renvois nettoyés, et l'exclusion devenue vide retirée de `build-release.ps1`.
`briefing.md` reste le point de reprise unique. `CHANGELOG.md` et les décisions antérieures gardent leurs mentions :
c'est de l'histoire, elle ne se réécrit pas.

## D93 — Le français est la langue maîtresse de la documentation (2026-08-27)

*Demandée par l'utilisateur.*

« Il faut que tu détermines une langue maîtresse que tu modifies toujours en premier dans la doc et qui fait foi. »

Deux jeux de pages disent la même chose dans deux langues. Sans ordre établi, ils divergent : une correction atterrit
d'un côté, une reformulation de l'autre, et plus rien ne dit laquelle des deux versions est la bonne.

**C'est le français.** Non par préférence, mais parce que la validation se fait en français : c'est dans cette langue
que le besoin est énoncé, que le texte est relu et que les nuances sont tranchées. Faire mener l'anglais reviendrait à
valider une traduction — on n'approuve pas un texte dont l'original est ailleurs. **D41** disait déjà que le code est
en anglais et que le français est la langue de l'écrit ; ceci n'en est que la conséquence.

L'énoncé opératoire, et ses exceptions, vivent à un seul endroit : `doc/en/developing/conventions.md`, section « Language ».
Les pages anglaises portent en plus la mention de leur statut de traduction — c'est une information de lecteur, pas la
règle de travail.

Un seul fichier porte un suffixe de langue à la racine, `README.fr.md` : c'est une convention GitHub, pas une entorse
à la règle des noms techniques.

**Portée précisée le 10/09.** La raison énoncée ci-dessus est **conditionnelle** : le français mène *parce que* c'est
en français que l'utilisateur relit et tranche. Elle ne porte donc que sur ce qu'il **valide** — la documentation
d'usage, `using/` et `operating/`. Interrogé sur `agent-working/`, il a répondu : « Je ne valide pas directement ce
qu'il y a dans agent-working et je ne veux pas valider tout contenu de doc. » Ce dossier est donc passé à l'anglais
(**D120**). D93 n'est pas annulée : elle dit désormais où elle s'applique.

## D94 — Une opération en cours ne s'efface pas (2026-08-27)

*Demandée par l'utilisateur.*

« Il devrait être impossible d'effacer une opération en cours. » Le tiroir de notifications laissait fermer n'importe
quelle ligne, y compris celle d'un déploiement en train de tourner. Effacer la notification n'arrêtait rien : elle
faisait juste disparaître la seule trace visible d'un processus toujours vivant.

Une notification d'opération en cours est **verrouillée** : pas de croix, pas de fermeture. Elle ne s'efface pas, elle
est **remplacée** par la notification de résultat quand l'opération se termine. La règle est plus générale qu'un détail
d'interface : on ne laisse pas quelqu'un supprimer l'affichage d'une chose qu'il ne peut pas arrêter.

## D95 — Ce qui tourne se voit depuis toutes les pages (2026-08-26)

*Demandée par l'utilisateur.*

« Idéalement, quand y'a plusieurs pages ouvertes, toutes devraient voir dans le drawer notifications qu'une opération
est en cours et tous recevoir le toast. »

Une opération longue appartenait à l'onglet qui l'avait lancée. Un second onglet ne la voyait pas, proposait le même
bouton, et deux exécutions concurrentes pouvaient se marcher dessus.

L'état des opérations vit désormais côté serveur — marqueurs d'occupation par module, résultats du dernier lancement —
et les pages l'interrogent. Toutes affichent la même opération en cours, toutes reçoivent le résultat, et le verrou de
ressources vaut pour toutes. Le serveur est la seule source : une page n'est qu'une vue.

## D96 — Un seul numéro de version, et il ne se tient pas à la main (2026-08-26)

*Demandée par l'utilisateur.*

« Y'a pas la version précise ici. On ne devrait pas maintenir 2 numéros de version. »

Un fichier `VERSION` à la racine portait `0.1` pendant que les tags git avançaient. Deux réponses possibles à « quelle
version tourne ici ? », dont une fausse dès le premier commit suivant.

Le numéro vient du **dernier tag**, posé au moment d'un déploiement (voir `deploy-prod.ps1`), et lui seul. Le fichier
`VERSION` est supprimé, sa fonction de lecture avec. Un tag posé à chaque commit ne voudrait rien dire ; posé au
déploiement, il répond exactement à la question. Le commit s'affiche à côté du numéro, parce qu'un numéro sans commit
ne distingue pas deux fabrications du même tag (**D84**).

Numéros jamais attribués, à ne pas réutiliser : D82, D83, D85, D94.

## D97 — Vigie s'installe dans Program Files (2026-08-27)

*Demandée par l'utilisateur.*

« Il est pas censé s'installer dans Program Files ? »

`setup.cmd` installait sur place : Vigie vivait dans le dossier où l'archive avait été décompressée, et la tâche de
démarrage retenait ce chemin. La documentation devait donc prévenir « décompressez à un endroit durable, ne le
déplacez pas » — une contrainte qu'un utilisateur Windows n'a nulle part ailleurs, et qu'il suffisait d'oublier une
fois, en vidant `Téléchargements`, pour casser Vigie sans savoir pourquoi.

`install.ps1` **commence désormais par se copier dans `C:\Program Files\Sowapps\Vigie`**, puis reprend depuis cette
copie : c'est elle que la tâche de démarrage lance, et le dossier téléchargé redevient jetable. Deux cas ne bougent
pas — un **clone git**, où Vigie tourne depuis les sources d'un poste de développement, et une installation **déjà**
à cet emplacement, qui bouclerait sinon indéfiniment. Sans élévation, la copie est impossible : on le **dit** et on
continue sur place, plutôt que d'échouer.

Ce déplacement ouvrait un piège qu'il fallait fermer en même temps. `Get-VarRoot` choisissait le `var/` posé à côté du
programme dès qu'il pouvait y écrire — et le serveur tourne élevé, donc il *pouvait*. Tous les comptes auraient
partagé un seul jeton, un seul cache et un seul jeu de réglages, exactement ce que **D65** interdit. Un programme situé
sous Program Files renvoie maintenant **toujours** vers `%LOCALAPPDATA%\Sowapps\Vigie`, sans test d'écriture : le test
aurait réussi, et c'est bien pour ça qu'il ne fallait pas s'y fier.

Les réglages de la machine déjà présents à destination sont conservés, comme dans `deploy-prod.ps1` : mettre à jour ne
remet pas les choix à zéro. `var/` n'est jamais copié — jeton, journaux et caches appartiennent à l'endroit où Vigie
tourne, pas à la version qu'on installe.

## D98 — Une décision dit d'où elle vient (2026-08-27)

*Demandée par l'utilisateur.*

« Dans les décisions, j'ai l'impression que tu mixes les décisions que tu prends et les décisions que je valide, il
faudrait l'indiquer dessus. »

C'était exact, et le titre du fichier — « Décisions validées » — entretenait la confusion : tout y était présenté comme
validé, y compris des choix techniques que l'agent avait faits seul. Un agent qui relit peut alors se prévaloir d'un
accord qui n'a jamais été donné.

Chaque entrée porte désormais sa provenance sous son titre : *Demandée par l'utilisateur* quand elle vient d'une
demande ou d'un arbitrage explicite, *Prise par l'agent* pour un choix technique assumé seul. La différence est
pratique, pas décorative : la première ne se rediscute pas sans lui, la seconde tombe sur une simple remarque.

Le classement rétroactif s'est fait **sur pièces**, jamais de mémoire : une citation de l'utilisateur, une proposition
retenue, une question qu'il a tranchée. Seize anciennes entrées ne portent aucune de ces traces ; elles sont marquées
*Origine non tracée* plutôt que rangées au jugé — se tromper de camp serait pire que de l'admettre.

## D99 — Vigie va chercher son code dehors, mais jamais d'elle-même (2026-08-27)

*Demandée par l'utilisateur.*

« Elle pourrait télécharger la dernière release ? Ou cloner le repos quelque part (et n'utiliser que les tags ou une
branche/commit si paramètre qui force) ? »

Jusqu'ici « Mettre à jour Vigie » redéployait le dépôt local : sur le poste de développement c'était exactement ce
qu'il fallait, sur une machine installée ça ne pouvait pas fonctionner du tout — pas de dépôt, pas de git, échec en
code 1. Le bouton existait sans pouvoir tenir sa promesse.

**Trois voies, choisies toutes seules** (`vigie-fetch.ps1`) : le dépôt est là → on fabrique depuis lui et
`deploy-prod` pose le tag ; pas de dépôt → on télécharge la dernière version **publiée** ; une référence est forcée
(`-Ref`) → on passe par un clone à nous. Les deux premières couvrent l'usage réel, la troisième existe pour tester une
branche ou un commit qui n'a pas de release.

**Sans référence, on ne prend que des tags.** Une branche bouge à chaque commit ; un tag désigne une version qu'on a
décidé de publier. Suivre `main` reviendrait à installer du travail en cours sur la machine de quelqu'un.

**L'ordre est le garde-fou principal.** On rapporte, on ouvre l'archive, on vérifie qu'elle contient bien `setup.cmd`
et le serveur, et **seulement ensuite** on touche à l'installation. Une récupération qui échoue laisse la version en
place intacte et en marche : au pire, rien n'a bougé. Le téléchargement passe par un fichier `.partiel` renommé à la
fin, pour qu'une coupure ne laisse jamais une archive à moitié écrite sous le bon nom.

Les cas particuliers sont nommés un par un, chacun avec son propre code de retour : pas de réseau, quota GitHub
atteint, aucune version publiée, release sans archive, référence inconnue, archive tronquée, déjà à jour. Ce dernier
n'est **pas** une erreur (**D77**) : il ne redémarre rien et le dit en vert. GitHub exclut les pré-versions de
« latest » — c'est le comportement voulu, et `-PreVersions` sert à passer outre en connaissance de cause.

**Ce que ça change au disclaimer.** Vigie fait maintenant *entrer* du code, et pas seulement sortir des requêtes. Ça
reste déclenché par un geste, jamais automatique, et ça vient du dépôt officiel en HTTPS. Il n'y a **pas** de
signature à vérifier, et la documentation ne prétend pas le contraire : ce qui est vérifié, c'est la forme de
l'archive et le fait qu'elle ne soit pas plus ancienne que ce qui tourne.

## D100 — Un outil dont on a besoin est une dépendance, et une dépendance s'installe par un script (2026-08-27)

*Demandée par l'utilisateur.*

« Faut que j'évite d'installer des trucs directement, c'est une mauvaise pratique. Si tu as besoin de quelque chose,
c'est que c'est une dépendance. Ici une dépendance dev. Donc il faut un process propre pour l'installer. »

J'avais demandé une commande `winget` à taper à la main pour obtenir `gh`. Ça marche une fois, sur une machine, et ça
ne laisse rien derrière : le poste suivant retombe sur la même absence, sans savoir quoi installer ni pourquoi. Le
savoir vivait dans une conversation au lieu de vivre dans le dépôt.

`scripts/dev/install-dev.ps1` déclare les dépendances de développement — Git, GitHub CLI, PHP — **chacune avec la
raison écrite de sa présence** : sans cette raison, une liste de dépendances finit par contenir des outils installés
« au cas où » que personne n'ose retirer. `-Lister` fait l'état des lieux sans rien toucher.

Trois règles reprises de l'installateur de l'application, parce que les mêmes pièges attendaient : portée **machine**
et jamais compte (**D79**) ; l'élévation est annoncée **avant** d'essayer, faute de quoi winget échoue sur un
`0x80070005` illisible après avoir parfois désinstallé l'existant ; et le résultat se **constate** — winget rend
parfois `0` sans avoir rien posé, seule la présence de la commande fait foi (**D43**).

Ce que le script ne fait pas : `gh auth login`. Ouvrir une session GitHub engage les identifiants de quelqu'un ; c'est
son geste, pas celui d'un script, et le script se contente de le rappeler quand la session manque.

Ces dépendances sont **de développement** : rien n'est nécessaire pour se servir de Vigie, rien ne part dans l'archive.
Ce dont l'application a besoin reste l'affaire de `scripts/install.ps1`.

## D101 — Program Files est en lecture seule ; chaque compte écrit chez lui (2026-08-28)

*Demandée par l'utilisateur.*

« Rien ne doit être écrit dans Program Files, on doit considérer ce dossier comme read only, on a défini que chaque
compte écrivait dans son dossier. »

**D97** avait posé la règle pour le serveur — `Get-VarRoot` renvoie toujours `%LOCALAPPDATA%\Sowapps\Vigie` quand le
programme vit sous Program Files. Le tray, lui, ne passait pas par là : il calculait `$PSScriptRoot/var/log` à la main.

Sur le compte administrateur, la tâche tourne élevée, le dossier se crée dans Program Files, tout marche. Sur un compte
**standard**, Windows refuse l'écriture, `New-Item` lève, `$ErrorActionPreference` vaut `Stop` — et le script meurt à sa
deuxième ligne utile, **avant que la fonction de journal n'existe**. Code de retour 1, aucune trace nulle part. C'est
la panne exacte de « Famille » : tâche présente et bien formée, session ouverte, et rien.

Trois chemins étaient dans ce cas (journal, cache d'état, dossier d'ordres du tray), plus un quatrième, plus sournois :
`scripts/tray.ps1`, qui **émet** les ordres, cherchait le battement de cœur à côté du programme pendant que le tray
l'écrivait dans le profil. Sur une installation partagée, les deux ne se seraient jamais rencontrés.

Tous passent désormais par `Get-VarPath`, et **un garde-fou de `check-probes.ps1` refuse tout chemin de données
assemblé à la main** hors de `common.ps1` — vérifié en lui tendant un piège, qu'il attrape. Une règle qui ne se
contrôle pas se re-brise : celle-ci avait déjà été posée une fois.

## D102 — Une opération en cours fige l'écran qui la montre (2026-08-28)

*Demandée par l'utilisateur.*

Pendant une mise à jour de l'installation : le bouton qui l'avait lancée restait intact et cliquable, « Réparer le
démarrage » restait accessible, et la carte changeait de colonne. Trois symptômes, une cause commune et deux défauts
propres.

**La cause commune : la page se rechargeait au milieu de l'opération.** Une mise à jour sert forcément une nouvelle
version, et le front recharge quand il en détecte une. Au retour, il ne savait plus qu'une opération tournait — boutons
réactivés, sablier disparu, colonnes recalculées. Le rechargement **attend désormais la fin de l'opération**.

**Le bouton de résolution ne tournait pas.** La rangée d'actions savait le faire depuis `busyAction` ; le bouton posé
sur une ligne de champ, non. Même règle, même rendu : sablier et bouton grisé tant que son opération dure.

**Une carte ne change plus de colonne.** L'équilibrage se faisait sur des hauteurs estimées : un champ de plus, et tout
se redistribuait sous les yeux du lecteur. Le placement d'un groupe est retenu tant que la fenêtre garde le même nombre
de colonnes ; un groupe nouveau prend la colonne la moins remplie, et y reste.

Sur le fond, la règle de l'utilisateur : **pendant qu'on remplace l'installation, aucune opération n'est disponible,
pas même une lecture** — « sinon on ne sait pas ce qui sera fait ». Le serveur l'appliquait déjà (`machine` croise
tout) ; c'est l'écran qui ne suivait pas.

## D103 — La règle de langue du code est délimitée, et tenue par un cliquet (2026-08-28)

*Demandée par l'utilisateur.*

« `marquerCarteEnCours` me montre que tu as fait du code en français alors que le code doit être en anglais. […] Pas de
refacto lourde, tu peux prévoir des remplacements progressifs et surtout ne jamais ajouter de nouveau code qui ne
respecterait pas cette règle. » Puis : « D41 fige la décision mais la règle doit être écrite dans tes conventions de
code et délimitée. »

**D41** disait « le code est en anglais » — trop court pour trancher les cas réels : et les commentaires ? les libellés
affichés ? les clés de configuration ? Faute de frontière écrite, la règle s'est érodée, moi compris : **310
identifiants français** au moment du constat.

La frontière est désormais écrite dans `conventions.md`, et elle passe entre ce que la **machine** lit et ce qu'un
**humain** lit. En anglais : noms de fonctions, variables, paramètres, fichiers, identifiants du contrat, clés de
configuration. En français, tout aussi volontairement : commentaires, libellés affichés, messages de journal,
documentation. L'exception — un terme métier sans équivalent anglais — doit se justifier à chaque fois ; sur un projet
technique comme celui-ci, il n'y en a quasiment aucun.

**Le rattrapage se fait par cliquet, pas par grand nettoyage.** `scripts/dev/check-naming.ps1` compte, compare à un
plafond, et échoue si le compte monte. Tout code nouveau respecte donc la règle, sans discussion ; les anciens noms se
corrigent quand on ouvre le fichier pour une autre raison, et on descend le plafond d'autant. Une renommade massive
noierait `git blame` pour un gain nul.

Le premier essai a échoué à 311 : le garde-fou lui-même portait `$parFichier` et `$motif`. Il est écrit en anglais.

## D104 — Windows se diagnostique par Vigie, jamais depuis une session ordinaire (2026-08-28)

*Demandée par l'utilisateur.*

« Tu dois éviter de diagnostiquer Windows avec ton contexte car tu ne vois pas tout, tu dois passer par un diag de
Vigie. » Puis : « Le diag de Vigie doit te donner tout ce dont tu as besoin et si tu as besoin de plus, tu l'ajoutes
mais ça doit rester. »

**Ce que ça a coûté, le jour même.** Depuis une session non élevée, `Get-ScheduledTask` ne montrait qu'une tâche sur
deux : j'ai conclu que le compte « Famille » n'était pas activé, alors que sa tâche existait. Vingt minutes plus tard,
Vigie — élevée — voyait les deux tâches **désactivées dans Windows**, information que ma session ne pouvait pas voir du
tout. Une machine à demi visible ne donne pas un demi-diagnostic : elle en donne un faux.

**La règle.** Tout constat sur l'état de la machine passe par Vigie : c'est elle qui tourne élevée, elle qui a le droit
de regarder, et elle qui appliquera la même lecture demain. Une observation faite depuis une session ordinaire ne vaut
que pour cette session.

**Le corollaire, qui fait vivre la règle.** Si le diagnostic ne dit pas ce dont on a besoin, on **l'enrichit** — et
l'ajout reste. Il ne se retire que remplacé par mieux. Sinon la règle se contourne au premier manque, et chacun
retourne bricoler dans son coin. Ajoutés ce jour-là, dans « Détails des comptes » : la ligne de commande de la tâche,
sa dernière exécution avec son code de retour, et son **état** — c'est ce dernier qui manquait, et c'est celui qui
expliquait tout.

**Ce n'est pas seulement une discipline de travail** : ce que l'agent ne peut pas voir depuis sa session, l'utilisateur
ne le voit pas non plus depuis la sienne. Chaque fois que le diagnostic s'enrichit pour l'un, il s'enrichit pour
l'autre.

## D105 — Un défaut se dit selon ce qu'on peut y faire (2026-08-28)

*Demandée par l'utilisateur.*

« Je ne comprends pas pourquoi y'a une tâche à confirmer alors que l'install se fait tout seul. Le libellé "Réparer"
quand rien ne semble cassé est étrange. Tu n'es pas allé jusqu'au bout ? »

Il n'était pas allé au bout, en effet. Le diagnostic distinguait bien la **structure** (réparable tout de suite) de
l'**histoire** (qui ne se confirme qu'au prochain démarrage), mais il s'arrêtait là — et demandait à l'utilisateur de
confirmer l'échec d'un programme **qui n'existe plus**, remplacé par un déploiement fait entre-temps.

**Un échec plus vieux que le code installé ne se signale plus.** On compare la date de l'échec à celle du fichier que
la tâche lance : si l'application a changé depuis, le déploiement a déjà répondu, et il n'y a rien à confirmer. La
carte affiche « Opérationnel » — ce qui est vrai.

**Le libellé dit ce que le bouton fait à coup sûr, pas ce qu'il fait parfois.** « Réparer » sur une carte saine sonne
faux, et c'est pourtant l'état normal : le bouton reste là même quand tout va bien (**D59**, **D66**). Il s'appelle
« Vérifier le démarrage de Vigie » : il vérifie, puis répare ce qui doit l'être.

**Trois états, trois traitements**, et c'est la vraie règle derrière tout ça : *hors service* (rouge, avec le bouton),
*à confirmer* (ambre, **sans** bouton, parce qu'il n'y a rien à faire), *opérationnel* (vert). Proposer une action pour
un problème qu'aucune action ne résout est une promesse qu'on ne tient pas.

**Constat du 13/09/2026.** L'histoire d'une tâche se lisait dans son seul dernier résultat. Une mise à jour a demandé
le démarrage d'une app cliente qui tournait déjà ; Windows a refusé, et ce refus est devenu le dernier résultat. La
carte a affiché « Jamais démarrée » pour une app cliente en marche. Une tâche qui tourne, avec son processus vivant,
n'a plus rien à confirmer. Preuve : [2026-09-13-deployment-card-never-started.md](../../notes/evidence/2026-09-13-deployment-card-never-started.md).

## D106 — Une action privilégiée laisse une trace que Vigie ne peut pas effacer (2026-08-28)

*Demandée par l'utilisateur.*

« Il ne peut pas faire une action admin sans qu'elle ne soit loguée de notre côté et si possible dans le journal
système. On doit toujours pouvoir retrouver et justifier une action de Vigie. »

Vigie écrivait déjà dans ses propres journaux — des fichiers, que Vigie peut supprimer. Ça suffit pour dépanner, pas
pour rendre des comptes.

Chaque action écrit désormais **deux fois** : dans le journal de Vigie pour le détail, et dans le **journal des
événements Windows** (source `Vigie`, log `Application`) pour la trace opposable — là où un administrateur va déjà
chercher, et d'où Vigie ne peut rien retirer. Chaque entrée porte le **compte demandeur**, l'action, ses droits, la
durée et le résultat.

**Trois issues sont tracées, pas une** : réussie (1000), refusée (1001), échec (1002). Le refus compte autant que la
réussite — c'est même lui qu'on relit après un incident. Et un échec **poli** (`ok = false` sans exception) est tracé
comme un échec : se fier au seul `try/catch` les laisserait tous passer.

Deux garde-fous : le journal ne peut **jamais** faire échouer une action — un journal indisponible est un problème de
journal, et il se dit dans celui de Vigie ; et `Get-ActionRequester` est isolée dès maintenant, pour que le jour où le
serveur servira plusieurs comptes, **cette seule fonction** change.

## D107 — La machine déclare son environnement, Vigie signale les écarts (2026-08-28)

*Demandée par l'utilisateur.*

« Pour moi, y'a un environnement de dev et une prod en local. Par défaut, c'est la prod mais moi comme toi, on peut
changer ça. Attention aux tâches prod qui seraient encore lancées alors que le serveur est en env dev. »

Le dépôt et l'installation partagée coexistent sur un poste de développement. Ne pas savoir laquelle répond fait perdre
une heure sur un correctif déployé au mauvais endroit — et le cas existait déjà ici : `fhaza` lançait le dépôt pendant
que `Famille` lançait l'installation partagée. Personne ne le voyait.

Deux notions, jamais confondues : l'environnement **déclaré** (réglage `Environment`, `prod` par défaut — une machine
est en production tant qu'on n'a pas dit l'inverse) et l'environnement **observé** (d'où vient le code qui tourne, lu
sur le chemin). La carte Déploiement affiche le second et signale tout écart.

**L'écart se mesure contre la déclaration**, pas contre ce qui tourne : sinon un serveur lancé au mauvais endroit
rendrait toutes les tâches fautives, et déclarer une intention ne servirait à rien.

Et il se **répare** : c'est un défaut structurel au sens de **D105**, donc `Set-VigieAccountEnabled` écrit le chemin qui
suit l'environnement déclaré. Sans ça, activer un compte en mode `dev` aurait posé une tâche vers la production — et
Vigie aurait signalé l'écart qu'elle venait de créer elle-même.

---

## D108 — Les deux applications s'appellent « app serveur » et « app cliente » (2026-08-29)

Vigie est faite de deux applications, et on les nommait de trois façons : « le serveur », « le tray », « l'icône ».
« Tray » n'est ni un mot français ni un mot de quelqu'un devant son écran, et il ne dit pas de quoi il s'agit.

**Le vocabulaire, désormais :**

| | |
|---|---|
| **app serveur** | ce qui tourne en fond, sous la tâche planifiée, et répond sur le port |
| **app cliente** | l'icône près de l'horloge **et la page web** — pour qui l'utilise, ça vient ensemble, et c'est l'app cliente qui ouvre le navigateur |

**Ce qui a changé tout de suite : le texte affiché.** `check-labels` refuse le mot banni dans `lang/fr.json`, comme il
refuse déjà « machine » (**D107**). Le motif n'attrape que le mot **isolé** : un chemin ou un nom de fichier passait.

**Ce qui devait changer petit à petit : le code.** Les dossiers, les fichiers et les clés gardaient leur ancien nom,
pour ne pas casser d'un coup les chemins écrits dans les tâches planifiées et les raccourcis déjà posés sur les postes.
Par étapes, donc, **en touchant chaque zone quand on y travaille déjà** — et treize mois d'étapes n'ont rien renommé.

**Fait le 30/09/2026, en une fois** (sujet S06) : `apps/client/`, `client.ps1`, `scripts/client.ps1`,
`Get-ClientHeartbeat`, `client.alive`, `client-vanished.jsonl`, `CORE-CLIENT`, les clés de libellés, les commentaires
et la documentation. Le risque des chemins déjà posés s'était éteint le 29/09 : `New-VigieClientAction` est le seul
endroit qui écrit la ligne de lancement d'une app cliente, et l'installation la réécrit pour **tous** les comptes à
chaque passage. `check-naming` compte désormais ce mot partout ailleurs que dans le texte affiché, avec un plafond de
**zéro** : il ne peut pas revenir un fichier à la fois.

---

## D109 — Qui exécute n'est pas qui demande (2026-08-29)

*Prise par l'agent, sur constat.*

`$env:USERNAME` rend le compte qui **exécute**. Tant que l'app serveur tournait sous le compte de quelqu'un, il tombait
juste **par accident** ; depuis qu'elle est un service, tout endroit qui l'employait pour dire « la personne devant
l'écran » désigne le service — la carte Comptes a affiché « VOUS » sur `VigieService`.

Ce qui est tranché :

1. **Trois notions, trois fonctions**, jamais mélangées : qui exécute, qui demande, et qui demande *avec un repli* pour
   signer l'audit — une trace anonyme ne vaut rien.
2. **Ce qui parle de « vous » exige le strict** : sans session identifiée, personne n'est « vous ». Désigner le compte
   du service serait faux, et le désigner par défaut est pire que ne rien dire.
3. **Un rendu qui dépend de qui regarde ne se met pas dans un cache commun** : il a sa propre clé, par compte.

Comment c'est réalisé : [état réel — identité et droits](implemented/identity.md).

---

## D110 — Une installation se compare à ce que le bouton irait chercher (2026-08-29)

*Prise par l'agent, sur constat.*

La carte Déploiement affichait « Conforme » en permanence : elle comparait l'installation partagée à `Get-RepoRoot`,
qui **est** cette installation depuis que l'app serveur tourne dans Program Files. Elle se comparait à elle-même.

Ce qui est tranché : **la référence de comparaison est la source que la mise à jour utiliserait**, jamais autre chose —
sinon la carte ne répond pas à la seule question qui compte, « est-ce que ce bouton changerait quelque chose ? ». Et
quand on ne peut pas lire cette source, **on le dit** : « conforme » par défaut est le pire des verdicts, il rassure
sans rien savoir.

Comment c'est réalisé : [état réel — la chaîne de mise à jour](implemented/update-chain.md).

---

## D107 (revu) — L'environnement dit la SOURCE, pas l'emplacement (2026-08-30)

*Demandée par l'utilisateur.*

> « Sur un poste en développement, on a défini que ça tournait quand même dans l'installation partagée, ta question n'a
> pas de sens. C'est juste la source qui change. En dev, on autorise une branche et pas juste une version. On voit les
> commits en diff dans le numéro de version. »

**D107** faisait signaler un écart quand « la machine se déclare Développement mais Vigie tourne depuis Production ».
Sur un poste de développement, cet écart est **permanent et sans objet** : Vigie tourne toujours depuis l'installation
partagée — c'est ce que pose `install-service.ps1`, et pour de bonnes raisons (lisible par tous les comptes, ne
disparaît pas si un dossier de travail bouge). La carte passait donc à l'orange pour un fonctionnement normal.

`Environment` dit **d'où vient ce qu'on déploie** : une branche du dépôt en développement, une version publiée en
production. L'écart, lui, se lit dans le **numéro de version** (`v0.1.27+3` — trois commits d'avance), pas dans un
emplacement.

**Ce qui reste un écart, et qui se répare** : une tâche de démarrage qui lance le **dépôt de travail**. Ce dossier peut
être illisible pour le compte qui démarre — `VigieService` n'a aucun droit sur `C:\EspaceRestreint`, `Famille` non plus
— et il peut bouger. La tâche ne démarre alors rien, sans un mot. La règle vaut pour **tous** les comptes, et non plus
pour le seul compte courant.

---

## D112 — Le service a SON clone ; il ne travaille jamais dans le dépôt d'une personne (2026-08-30)

*Demandée par l'utilisateur.*

> « C'est fhaza qui possède le dépôt et doit posséder tous les fichiers. » — « En dev, ce n'est pas ce qu'on veut, on
> veut tester les devs en local. » — « Moi je marque rien, le déploiement actuel en dev marque une version et la
> pousse. » — « Le type d'environnement est VRAIMENT connu, jamais déduit. »

Ce qui est tranché :

1. **Un service ne travaille jamais dans le dépôt d'une personne.** Il a son propre clone, qu'il possède.
2. **L'environnement est déclaré, jamais déduit**, et il ne dit pas d'où vient le code : `UpdateSource` et
   `UpdateRemote` sont des réglages à part. Un `dev` peut se synchroniser depuis un dépôt distant, une `prod` depuis un
   clone local — aucune combinaison n'est interdite.
3. **Le tag de version reste automatique** : posé quand il y a des commits d'avance **et** qu'on est en `dev`, par le
   compte propriétaire du dépôt. L'utilisateur reste libre de le poser lui-même.

Comment c'est réalisé : [état réel — la chaîne de mise à jour](implemented/update-chain.md).

**Constat du 13/09/2026.** Le clone a été créé sans réponse aux situations de sa vie. La réécriture d'historique du 11/09
a déplacé les étiquettes de version : le 13/09, le clone a refusé de les récupérer, et le déploiement s'est arrêté en
annonçant un dépôt injoignable. Le comportement exigé : `targeting/install-update.md`, section « Le clone du service ne
se bloque jamais ». La règle pour toute pièce : `targeting/components.md`. Preuve : `notes/evidence/2026-09-13-service-clone-blocked-by-rewritten-tags.md`.

---

## D113 — Un réglage par utilisateur ne se lit jamais dans `HKCU` (2026-09-01)

*Constatée par l'utilisateur : « la session de jeu n'est pas reconnue ».*

> « J'ai joué à AC Odyssey, je le voyais bien consommer des ressources mais pas reconnu en tant que session de jeu.
> Aussi pas de notif pour me dire que je consomme de la batterie en jeu. »

Ce qui a été mesuré : le serveur tourne sous `VigieService`. La sonde des jeux lisait les bibliothèques Steam et les
jeux reconnus par la Game Bar dans **`HKCU`** — c'est-à-dire la ruche du **compte de service**, où il n'y a ni Steam ni
Game Bar. Elle regardait à côté et ne voyait rien, quel que soit le compte qui joue.

Ce qui est tranché :

1. **Une sonde ne lit jamais `HKCU`.** Elle regarde la machine ; un réglage rangé par utilisateur se lit **ruche par
   ruche**, via `Get-UserRegistryRoots` (`HKEY_USERS\<SID>` de chaque utilisateur connecté). La règle vaut pour
   n'importe quel réglage personnel, pas pour les seuls jeux.
2. **Reconnaître un jeu ne dépend pas d'une boutique privilégiée.** Les marqueurs posés à côté de l'exécutable couvrent
   les moteurs, les SDK, **les boutiques** (Ubisoft Connect, GOG, Battle.net) et les middlewares (Bink, FMOD) : Odyssey
   ne portait aucun des marqueurs Steam/Unity/Unreal connus et passait pour une application ordinaire.
3. **L'alimentation est un fait sur la machine, pas sur la partie.** Le champ `power` vivait dans la branche « un jeu
   tourne » : sans jeu détecté, aucune alimentation n'était dite et l'alerte « partie sur batterie » ne pouvait jamais
   partir. Le champ est toujours présent ; seul son statut dépend du rendu 3D en cours.

Deux symptômes, une seule cause : c'est la détection qui manquait, l'alerte batterie n'en était que la conséquence.

---

## D114 — Une carte porte en permanence ses destinations utiles (2026-09-01)

*Demandée par l'utilisateur.*

> « De manière générale, toutes les cartes devraient posséder les boutons utiles toujours visibles, notamment accéder
> aux paramètres. »

**Ce qui n'allait pas.** D66 attache un bouton à une **alerte** : un champ en `warn` porte sa résolution. Conséquence
non voulue : quand tout va bien, la carte n'offre plus rien. Sept cartes sur dix-huit n'avaient aucune destination, dont
quatre aucun bouton du tout — et l'on découvrait où aller **le jour de la panne**, jamais avant.

**Décision — complète D66, ne la remplace pas.** Une carte déclare ses **actions permanentes** : les destinations
utiles de son sujet, visibles quel que soit son état. Le `FixAction` d'un champ garde son rôle — il désigne *la*
destination qui résout *cette* alerte-là.

Ce qui a été posé : Antivirus et Pare-feu → **Sécurité Windows** ; Ressources → **Gestionnaire des tâches** ; Jeux →
**paramètres de jeu** et Gestionnaire des tâches ; Réseau → **paramètres réseau** ; Stockage → **paramètres de
stockage**. Trois actions nouvelles (`open-security-settings`, `open-storage-settings`, `open-gaming-settings`), du
même genre que celles qui existaient : Vigie n'agit pas à la place de l'utilisateur, elle le **mène au bon endroit**.

**Ce que ça n'est pas** : un bouton par carte pour faire nombre. Une destination qui ne sert à rien n'a pas sa place —
c'est la même exigence que pour une alerte.

---

## D115 — Les commentaires s'écrivent en anglais (2026-09-02)

*Demandée par l'utilisateur.*

> « Le code et les commentaires dans le code doivent toujours être en anglais. » — « C'est moi qui définis les
> conventions. Là, elles semblent avoir été écrites en contradiction avec ce que j'ai demandé. »

**Ce qui n'allait pas.** `conventions.md` rangeait les commentaires du côté français, en les justifiant par
« ils s'adressent à qui relit, et cette équipe parle français ». Cette page a été écrite à l'encontre de la règle
voulue, et tout le code s'y est conformé — plusieurs milliers de lignes.

**Décision.** Un commentaire fait partie du code : il s'écrit en **anglais**, comme les identifiants (**D41**).
Restent en français ce que lit un **humain hors du code** : libellés affichés, messages de journal, documentation
de `doc/fr/` et de `progress/`.

**Comment on y va — sans grand nettoyage.** Comme pour les identifiants : un **cliquet**. `check-naming.ps1` compte
les commentaires français, refuse toute augmentation, et le plafond baisse au fil des passages. Le code neuf s'écrit
en anglais dès maintenant ; l'ancien se convertit quand on le touche.

---

## D116 — Une ligne de commande se construit par un outil, jamais à la main (2026-09-03)

*Demandée par l'utilisateur.*

> « Avoir de bons outils qui abstraient un appel bas niveau, ça permet d'éviter des erreurs répétées : tu corriges
> ainsi l'erreur une fois pour toutes. Ça implique que c'est alors un outil obligatoire. Tu dois aussi toujours
> supposer qu'une valeur puisse contenir les pires cas possibles. »

**Ce qui n'allait pas.** `Start-Process` joint sa liste d'arguments avec des espaces et **ne cite rien**. Sous
`C:\Program Files\Sowapps\Vigie`, un chemin passé nu meurt donc sur « `C:\Program` n'est pas un script », sans un
mot : le 02/09, le résident des jeux mourait ainsi à chaque armement, et seul son champ de santé l'a révélé.

**Et la parade évidente n'en était pas une.** Entourer la valeur à la main — `('"' + $chemin + '"')` — tient pour un
espace et **casse sur un antislash final** : `"C:\dossier\"` échappe son propre guillemet fermant et avale
l'argument suivant. Mesuré le 03/09 : deux arguments reçus comme un seul, mutilé. La correction qu'on croyait faite
depuis la veille était fausse.

**Décision.** `Start-ChildProcess` est le **seul** chemin pour lancer un processus avec des arguments. Les valeurs lui
arrivent **brutes** ; la citation se fait là, une fois, selon les règles de `CommandLineToArgvW` — valeur vide,
antislashs devant un guillemet, guillemet interne. `check-probes` refuse tout `Start-Process` porteur d'arguments
ailleurs que dans l'outil, et toute valeur citée à la main.

**Trois mondes, trois échappements — et c'est pour ça que la vigilance ne suffit pas.**

| ce qu'on alimente | qui cite | ce qu'on passe |
|---|---|---|
| `Start-Process` (ligne de commande Windows) | **nous**, par `Start-ChildProcess` | la valeur brute |
| l'opérateur d'appel `& $exe @argv`, `ArgumentList` de .NET | **eux**, tout seuls | la valeur brute |
| une commande PowerShell **construite en texte** | **nous**, par `ConvertTo-PSLiteral` | la valeur brute |

Citer à la main est juste dans un monde et faux dans les deux autres : dans le deuxième, les guillemets arrivent
**pour de vrai** dans la valeur. Trois sites du dépôt étaient dans ce cas.

**Ce que la règle suppose de toute valeur** : des espaces, des antislashs, un antislash **final**, des guillemets, des
accents, une apostrophe, `&`, `|`, `;`, `%`, une tabulation, et la chaîne vide. Douze cas, éprouvés en comparant ce que
l'enfant reçoit réellement à ce qu'on a voulu lui passer.

---

## D117 — Une tâche de démarrage par compte, un seul schéma de nom (2026-09-05)

*Demandée par l'utilisateur : « Pourquoi la tâche de fhaza ne s'appelle pas "Vigie - fhaza" ? Pourquoi n'est-ce pas
uniforme ? »*

**Ce qui n'allait pas.** Le nom se fabriquait à **deux endroits** : `install-autostart.ps1` écrivait `Vigie` en dur —
le compte qui lance le setup — pendant que le serveur nommait tous les autres `Vigie - <compte>`. Le code assumait cet
héritage (« la tâche historique s'appelle "Vigie" tout court ») sans mesurer ce qu'il coûtait : **l'app cliente cherche
sa tâche par son nom**, et cherchait donc celle du premier compte. Sur tout compte secondaire elle ne trouvait jamais
la sienne — et l'écrivait dans son journal à chaque démarrage, sans que personne puisse agir.

**Décision.** Un seul schéma : **`Vigie - <compte>`**, pour tout le monde, le premier compte comme les autres.
`Vigie` reste **reconnu partout** — des postes le portent — et la réparation le **renomme** : elle crée la tâche au
nouveau nom, vérifie qu'elle existe, et seulement ensuite retire l'ancienne. Jamais l'inverse : un échec entre les deux
laisserait le compte sans aucune tâche.

**Ce que cela répare aussi.** L'app cliente répare enfin **sa** tâche : le délai de démarrage et les reprises qu'elle
ajustait pour contourner l'échec MSIX au logon n'étaient posés, jusqu'ici, que sur le compte historique.

**Corrigé le 06/09, après déploiement.** Le renommage voyageait sur le chemin de **réparation** — et ce chemin
**passe son tour sur une tâche saine**. Mesuré une heure après la livraison : `Vigie - Famille` portait le bon nom
parce qu'elle était bloquée, la tâche de `fhaza` s'appelait toujours `Vigie` parce que rien n'allait mal. Une
convention qui ne s'applique qu'aux choses cassées n'est pas une convention. Le renommage se fait donc **avant le
diagnostic**, sur la seule foi du nom (`Rename-VigieLegacyTask`), et la réparation le retente si ce premier passage a
échoué. L'ordre ne bouge pas : la nouvelle naît avant que l'ancienne meure.

## D118 — Une table de correspondance est permise, à condition qu'elle soit le dernier recours (2026-09-10)

*Demandée par l'utilisateur : « je pense qu'il ne faut pas t'empêcher de faire une liste de correspondance, tu dois
faire autant que possible sans mais si des logiciels ont déclarés un nom vraiment différent pour le même constructeur,
on n'a pas le choix que de faire un mapping. Mais pas codé en dur, maintenable sur le repos avec son propre fichier. »*

**Ce qui a amené la question.** Windows Update rend le fournisseur de chaque pilote, et le même constructeur s'y écrit
comme il veut : le 10/09, sur 49 mises à jour, **seize orthographes pour douze constructeurs** — Intel en trois piles,
Realtek en deux, Microsoft en deux. Regrouper sur la chaîne brute laissait vingt-et-une mises à jour Intel éclatées.
Le relevé complet, et ce qui n'a pas été vérifié :
[`notes/evidence/2026-09-10-windows-update-vendor-spellings.md`](../../notes/evidence/2026-09-10-windows-update-vendor-spellings.md).

**Ce que je refusais, et pourquoi j'avais tort.** J'ai opposé **D64** — on juge sur des faits, jamais sur une liste de
noms à maintenir. D64 interdit de **décider** d'après un nom : reconnaître un jeu, fermer une application. Il ne dit
rien du cas où l'on ne décide de rien, où l'on se contente de **ranger côte à côte** deux étiquettes qui désignent la
même chose. Une liste bien tenue est alors la seule réponse possible : aucun traitement de texte ne devinera jamais
que Nahimic et A-Volute sont un seul constructeur.

**Décision.** Deux étages, et l'ordre est la règle :

1. **Le repli mécanique d'abord**, qui ne sait rien et ne peut donc pas se tromper sur une marque : majuscules,
   décorations et ponctuation retirées, puis les suffixes de forme juridique **en fin de nom uniquement**. C'est lui
   qui replie les trois Intel, et rien n'a besoin d'être écrit pour cela.
2. **La table ensuite, pour ce qui reste** : `config/vendor-names.json`, un fichier du dépôt, jamais du code. Chaque
   entrée porte **sa raison et sa source**, et se relit. Elle se range par clé mécanique : celui qui la tient y recopie
   le nom tel qu'il le voit, le code s'occupe du reste.

**Ce qui n'y entre pas.** Une orthographe que l'étage mécanique replie déjà — l'y écrire ferait croire qu'elle est un
cas difficile. Et une correspondance qu'on croit vraie sans pouvoir la montrer : **une entrée sans source est une
invention**, et c'est exactement ce que la table pourrait devenir si on la laissait faire.

**Ce qui est affiché n'est jamais fabriqué.** Le nom montré est celui de la table, ou une orthographe réellement vue —
en préférant une casse mixte au cri, sans quoi le groupe Intel s'annonçait « INTEL ».

## D119 — La documentation se parcourt par ses index, et une décision se prouve (2026-09-10)

*Cinq exigences énoncées par l'utilisateur le 10/09, à la suite de l'arbitrage sur `notes/`.*

**Ce qui a été mesuré avant d'agir** :
[`notes/evidence/2026-09-10-documentation-audit.md`](../../notes/evidence/2026-09-10-documentation-audit.md).
Une décision prouvée sur cent vingt-cinq, sept dossiers de documentation sans index, et deux
documents français logés dans le dossier `en/`.

**Un dossier, un index.** Chaque dossier de documentation porte un `README.md` qui référence
**tout ce qu'il contient**. C'est lui le point d'entrée du dossier, et c'est par lui qu'on
parcourt le chemin. Sept en manquaient ; ils sont posés.

**On ne multiplie pas les renvois entre fichiers.** Un renvoi se justifie, il ne se sème pas.
Un dossier sans index pousse mécaniquement chaque document à citer ses voisins pour combler
le manque — l'index enlève ce besoin, et les renvois restants doivent être **dosés**.

**Une section se désigne par son nom, jamais par un numéro.** On cite un chemin de noms de
sections, pas « voir le chapitre 5 » : la numérotation se décale dès qu'on insère quelque
chose, et le renvoi devient faux sans que rien ne le signale.

**Ce qui ne se traduit pas vit en dehors des dossiers de langue.** `doc/progress/` et
`doc/en/agent-working/` sont **en français**, la langue du projet, et ne s'adressent ni à
l'utilisateur ni au public. `agent-working/` était logé sous `en/` et y écrivait du
français ; il remonte d'un cran. Chaque `README.md` de ces deux dossiers dit sa langue.

**Un nom de fichier est technique, donc TOUJOURS en anglais** — les documents compris, et
les preuves datées comprises. La discipline disait « un nom de fichier est du code », puis
« les documents restent en français » en parlant du contenu ; la seconde phrase se lisait
comme parlant du nom, et je l'ai lue ainsi le matin même en créant trois preuves aux noms
français. Elles ont été renommées.

**Tout doit être prouvé — pour une décision, c'est obligatoire.** Un arbitrage tranché sur
des chiffres dépose ces chiffres dans `notes/evidence/` et y renvoie. `decisions.md` garde le
**quoi** et le **pourquoi** ; il n'a pas à porter les tableaux de mesures.

`scripts/dev/check-decisions.ps1` le tient, en cliquet : les 124 entrées non prouvées ne
peuvent que diminuer, ce qui rend toute décision **nouvelle** obligatoirement prouvée — le
plafond n'a plus de marge. Il refuse aussi une preuve **citée mais absente**, qui donnerait
l'apparence du sérieux à une affirmation que rien ne soutient. Les anciennes entrées gagnent
leur preuve quand on passe à côté, jamais en campagne dédiée.

## D120 — `agent-working/` s'écrit en anglais (2026-09-10)

*Demandée par l'utilisateur : « cette doc n'a pas trop d'intérêt à être en FR selon moi », puis « Je ne valide pas
directement ce qu'il y a dans agent-working et je ne veux pas valider tout contenu de doc ».*

**Ce qui a été mesuré** :
[`notes/evidence/2026-09-10-agent-working-language.md`](../../notes/evidence/2026-09-10-agent-working-language.md).
845 lignes de français logées sous `doc/en/` depuis des mois, et deux déplacements avant de trouver le bon endroit.

**Décision.** `agent-working/` s'écrit en **anglais** et vit sous `doc/en/`, à côté de `developing/`. Trois raisons :
son lecteur est un **agent** et non l'utilisateur ; le **code est déjà en anglais** (**D41**, **D115**) et ces
documents ne parlent que de code ; un agent d'un autre client le lit sans détour.

**Ce que cela ne dit pas.** Ce n'est pas un revirement sur **D93** : le français reste la langue maîtresse de ce que
l'utilisateur valide. La règle de D93 était conditionnelle depuis le début — « on n'approuve pas un texte dont
l'original est ailleurs » ne veut rien dire pour un texte qu'il n'approuve pas. D93 gagne le paragraphe qui le dit.

**Ce qui reste faux et qu'aucun outil n'attrape.** Rien ne compare la langue d'un fichier à celle de son dossier. Le
défaut d'origine — du français sous `en/` — passerait exactement pareil demain, et il a fallu qu'un humain le
remarque. C'est écrit comme tel dans la preuve ; ce n'est pas une règle tenue, c'est une règle espérée.

**Constat du 13/09/2026.** `scripts/dev/check-language.ps1` tient désormais la règle, en cliquet. Sept documents de
`doc/en/developing/` étaient encore écrits en français ; ils y sont listés, et la liste ne peut que baisser. Traduits le 14/09 : la liste est vide.

## D121 — Une opération importante attend un OUI explicite (2026-09-11)

*Demandée par l'utilisateur : « Tu dois impérativement corriger ce comportement. Pour des manip importante, tu dois
attendre validation explicite. ça s'applique en cas de doute sur le fait que c'est "important". »*

**Ce qui a été mesuré** :
[`notes/evidence/2026-09-11-acting-without-validation.md`](../../notes/evidence/2026-09-11-acting-without-validation.md).
Deux départs sans validation à vingt minutes d'écart, le second après une correction explicite.

**Décision.** Une opération importante ne commence qu'après une phrase de l'utilisateur qui autorise **ce geste-là**,
une fois que je l'ai décrit. Une question sur la méthode n'est pas un feu vert ; la latitude sur le process non plus.

**Et le doute tranche dans le même sens** : si je ne sais pas si c'est important, ça l'est. Demander coûte une phrase ;
se tromper coûte un dépôt public réécrit, une machine laissée dans un autre état, ou un artefact publié supprimé.

**Ce que cela ne change pas.** Le travail ordinaire ne se demande pas à chaque geste — écrire du code, mesurer,
documenter, commiter, fusionner ce qui a été demandé. La règle vise ce qui est **difficile à défaire** ou **sort du
dépôt**.

**Ce qui n'est tenu par aucun outil.** Celle-ci porte sur ma lecture d'une phrase, pas sur un état vérifiable. C'est la
seule discipline du dépôt sans vérificateur derrière elle, et **D119** impose de le dire plutôt que de faire semblant.

## D123 — Une étiquette de version ne se pose que pour une version stable validée (2026-09-14)

*Demandée par l'utilisateur : « ta solution A me plaît, on peut revenir à ça », après « tu as déployé bien plus souvent
que demandé ».*

**D96 posait une étiquette à chaque déploiement en stage `dev`.** Le 14/09, le dépôt en comptait 93, dont 70 en `v0.1`
posées en trois semaines ; l'utilisateur en attend 10 à 20. La règle ne tenait qu'autant que les déploiements restaient
rares, et ils ne l'étaient pas.

**Décision.** Un déploiement ne pose plus aucune étiquette. Il affiche le dernier numéro suivi du nombre de commits,
`v1.1.5+3`, et le commit à côté (**D84**). Une étiquette se pose pour une **version stable validée**, celle qu'on
publie, par l'action `tag-version`. D96 garde son principe : un seul numéro, jamais tenu à la main.

**Ce que cela ferme.** **S12** : un déploiement sans session ne pouvait pas publier son numéro ; il n'en a plus à
publier. Les 93 étiquettes déjà posées restent : les retirer est un geste public.

## D124 — C'est le serveur qui relève, et le client vient chercher (2026-09-29)

*Rappelé par l'utilisateur : « J'ai toujours demandé à ce que le serveur surveille régulièrement ce qu'il se passe et
qu'il alerte le client. Ensuite j'ai dit le client peut demander un rafraîchissement, toi, tu as déformé mon propos en
notant que c'était le client qui demandait un rafraîchissement régulièrement. Je n'ai pas imposé de solution mais pour
moi, c'était le serveur qui se mettait à jour et alertait le client qui venait alors récupérer les nouvelles données en
cache. »*

**Ce qui était écrit, et ce qui a été construit.** `targeting/surveillance.md` dit exactement cela depuis son premier
paragraphe — « Un recalcul n'a lieu que si quelqu'un demande quelque chose » y est présenté comme **le manque**. La
boucle de veille a pourtant été construite pour ne réagir qu'au **changement** d'un relevé : elle ne joue aucune
cadence. Tant qu'une valeur ne bouge pas, rien n'est recalculé, donc rien n'est échantillonné. Le rafraîchissement
régulier reposait donc sur le client — la déformation, mesurée le 29/09 : pendant une partie de plus de deux heures, la
session de jeu n'a gardé que **4 passages, 430 secondes**, tous pendant que l'app cliente vivait, et s'est fermée neuf
heures trop tard, au retour de cette app cliente.

**Décision.** Le relevé régulier est le travail de l'**app serveur**, et de lui seul :

1. La boucle de veille **joue les cadences déclarées** : un module peut demander qu'une de ses cartes soit recalculée à
   une cadence **tant qu'une condition dure** — pendant une partie, par exemple —, sans attendre le changement d'un
   relevé ni la demande de personne.
2. Le client **ne porte plus le relevé régulier**. Il lit le cache, et il peut demander un rafraîchissement
   **ponctuel** — le bouton « Rafraîchir », une action qui invalide une carte. Sa lecture continue de rafraîchir ce
   qu'il affiche, et c'est très bien pour qui regarde : ce qui change, c'est que **plus rien d'essentiel ne dépend de
   sa présence**. Ce qui doit être relevé l'est par le serveur, session ouverte ou non.
3. Une cadence se **mesure avant d'être posée** : elle est annoncée avec son coût, et ce coût ne doit pas faire ramer
   l'ordinateur — c'est la contrainte du 28/09, et elle ne se négocie pas contre du confort de mesure.

Preuve : [2026-09-29-server-paced-sampling.md](../../notes/evidence/2026-09-29-server-paced-sampling.md) — les quatre
passages, les trous d'historique, et le coût mesuré d'un passage de chaque sonde.

**Ce que cela ferme.** Le trou du 28/09 : plus d'app cliente, plus une seule mesure. Et la carte n'est plus une
récompense pour celui qui regarde : ce qui est relevé l'est parce que le serveur surveille.

## D125 — L'ordonnanceur : des calculs, du temps écoulé, et une limite réglable (2026-09-29)

*Demandé par l'utilisateur, en corrigeant le plan que je lui présentais : « elle doit pouvoir lancer un calcul toutes
les 30 secondes. Le lancement est asynchrone mais ne se relance pas si y'en a un déjà en cours. Sauf si configuration
spéciale pour ce besoin. » Puis : « elle doit pouvoir être capable d'identifier si une tâche async est trop longue.
Plusieurs lancements doivent être possibles [...] mais selon les délais de chacun, peu doivent être toutes les 30
secondes. Une configuration doit pouvoir permettre de mettre une limite ou sans limite. Les calculs sont toujours en
temps écoulé et jamais en nombre de "ticks" écoulés. Actuellement, y'a un mode jeu et un mode pas jeu mais à terme, il
pourrait y avoir d'autres modes, on doit pouvoir le gérer. Le même code doit être factorisé, on doit être full DRY. »
Puis, sur deux limitations que je m'étais données seul : « Si un recalcul est en erreur, ça va devenir le plus vieux et
possiblement il est encore et encore redemandé quitte à bloquer les autres » et « les calculs ne sont pas forcément
liés à UNE carte [...] Il peut y avoir plusieurs calculs sur une carte et plusieurs cartes peuvent exploiter un calcul.
Tu te crées toi-même des limitations que personne ne t'a imposé. »*

**Décision.** La boucle de veille passe toutes les **30 secondes** et porte un ordonnanceur :

1. Ce qui est planifié est un **calcul**, pas une carte ; un calcul déclare les cartes qu'il alimente, et rien
   n'impose une carte par calcul.
2. **Tout se décide en temps écoulé**, jamais en nombre de passages : un passage sauté ne décale rien.
3. Les lancements sont **asynchrones**, **parallèles jusqu'à `RefreshMaxParallel`** (3 par défaut, `0` = sans limite),
   et un calcul déjà en cours n'est jamais relancé — sauf s'il déclare `Parallel`.
4. Un calcul **en échec** voit sa prochaine tentative repoussée, le délai doublant jusqu'à un plafond : il cesse d'être
   le plus vieux et de prendre la place des autres.
5. Un calcul **trop long** (`MaxSeconds`) est journalisé, historisé, montré sur la carte de surveillance interne, et il
   cesse de tenir une place. **Il n'est jamais arrêté** (D121, et la règle du 18/09).
6. Les **modes** sont déclarés par les modules, plusieurs peuvent être actifs, et un intervalle se déclare par mode.
   Le produit n'en connaît aucun d'avance : « mode jeu » n'est qu'une déclaration comme une autre.
7. **Une seule écriture pour tout** : une découverte de déclarations pour les sentinelles, les modes et les calculs ;
   un calcul de « c'est dû » ; une porte de lancement ; un registre.

Conception : [surveillance.md](targeting/surveillance.md). Preuve :
[2026-09-29-server-paced-sampling.md](../../notes/evidence/2026-09-29-server-paced-sampling.md).

**Ce que cela ferme.** Les limitations que je m'étais données sans qu'on me les demande : une carte par calcul, un seul
calcul à la fois, un seul mode possible, et un calcul en échec qui repassait devant tout le monde à chaque passage.

## D126 — Vigie ne peut pas s'emballer : un plafond dur sur ce qu'elle lance (2026-09-29)

*Demandé par l'utilisateur, après que ma livraison a rempli sa machine de processus : « ça ne doit pas pouvoir
arriver, l'app ne doit pas pouvoir s'emballer, elle doit avoir des contrôles et bloquer le déploiement de sous
processus au-delà d'une limite. » Et, sur le moyen de réparer : « tu dois TOUJOURS pouvoir kill l'app et la relancer. »*

**Ce qui s'est passé.** Le verrou de recalcul est devenu par sonde ; le garde-fou qui empêchait une tâche de fond d'en
lancer une autre testait encore le verrou global, qui n'existait plus. En deux minutes : **161 processus élevés,
0,3 Go de mémoire libre, une app serveur qui n'arrive plus à écouter son port**. Arrêter le serveur n'a rien changé —
la chaîne se nourrissait d'elle-même. Relevé :
[2026-09-29-background-tasks-runaway.md](../../notes/evidence/2026-09-29-background-tasks-runaway.md).

**Décision.** Trois verrous, dont un qui refuse :

1. **Une tâche de fond ne lance jamais une tâche de fond.** Tout processus lancé par Vigie porte une marque, et le
   code qui délègue ne délègue pas quand elle est là.
2. **Un plafond dur sur le nombre de processus vivants lancés par Vigie** (`Refresh.MaxChildren`, 8 par défaut) : au-delà,
   le lancement est **refusé** et journalisé en erreur. C'est un refus de démarrer, jamais un arrêt : rien n'est tué par
   ce mécanisme.
3. **Un garde-fou ne teste que ce qui le renseigne** : le verrou de la sonde concernée, pas un verrou global qui
   n'existe plus.

**Ce que cela ferme.** Un produit qui surveille un ordinateur ne peut pas être ce qui le met à genoux. Et la règle de
réparation qui va avec : les processus de Vigie peuvent être arrêtés et relancés pour la réparer, sans demander à
chaque fois — l'élévation nécessaire, elle, s'annonce toujours.

**Et ce qui est arrêté doit être PROUVÉ à nous** (29/09, même lot). L'arrêt de l'app serveur visait « celui qui tient le
port 47600 », sans rien vérifier d'autre : un programme quelconque ayant pris ce port avant Vigie aurait été tué par une
mise à jour, en silence. `Test-VigieProcess` exige désormais deux choses à la fois — un PowerShell **et** une ligne de
commande qui cite un de nos scripts sous notre installation. Une ligne de commande illisible ne prouve rien : elle
répond non, et rien n'est arrêté.

---

## D127 — Un fait du journal n'est pas un état de la machine (2026-09-30)

*Demandé par l'utilisateur, devant une carte rouge depuis la veille : « Quand ça vient du journal, si ça vient de
survenir, c'est une erreur, si c'est vieux, ça devient "déclassé", ça peut être retrouvé mais ce n'est pas mis en avant
comme là. Surtout si ce n'est plus le cas. On doit pouvoir identifier si une erreur est en cours ou est arrivée
récemment mais ce n'est plus le cas ou on ne sait pas si c'est encore le cas. »*

Le journal dit ce qui **est arrivé**. Une carte dit ce qui **est**. Les confondre a tenu la carte « Journal Windows »
en rouge une journée entière pour une allocation de port qui avait échoué **une fois**, des heures plus tôt, sur une
machine dont la réserve était revenue à 1 %. Et comme cet événement est consigné environ une fois par jour depuis le
25/07, la carte était rouge presque tous les jours. Une alarme toujours allumée n'alerte plus personne.

**Trois états, et c'est la mesure du moment qui tranche, jamais le journal :**

| État | Ce qui le décide | Ce qu'il pèse |
|---|---|---|
| **en cours** | la mesure d'aujourd'hui le confirme | le niveau propre à la sorte, **quel que soit son âge** |
| **ce n'est plus le cas** | la mesure le dément | **rien** — la ligne reste, citée, dans le tableau |
| **on ne sait pas si c'est encore le cas** | rien ne peut le vérifier | son niveau, tant qu'il est récent |
| **arrivé** | un fait passé par nature — écran bleu, arrêt inattendu | son niveau, tant qu'il est récent |

**Et l'âge déclasse, sans distinction de sorte.** Au-delà de `EventHighlightMinutes` — **une heure** par défaut, le
chiffre est de l'utilisateur — le fait reste dans le tableau, retrouvable, et ne porte plus le statut de la carte.
**Un écran bleu compris** : il a été demandé explicitement.

**Comment une sorte se vérifie.** Elle déclare un `Verify` qui rend `en cours`, `termine` ou `inconnu`. « Ports
réseau épuisés » se vérifie par l'occupation réelle des deux espaces éphémères, gardée une heure, donc 3 ms. Une sorte
sans `Verify` est un fait passé : seul son âge est jugé. Un `Verify` qui lève ne décide rien — il répond
« on ne sait pas », ce qui est exactement ce que cela veut dire.

**Déclasser n'est pas faire disparaître** (précisé le même jour) : la ligne reste où elle était, avec son état et ses
chiffres ; elle cesse seulement de porter le statut de la carte. Le compte mis en avant est celui de ce qui **pèse**,
et le tableau, lui, porte tout.

**Et ce qui revient donne sa statistique de récurrence.** « 3 fois en 7 jours, la dernière il y a 26 h » est un fait
d'aujourd'hui ; le cacher reviendrait à présenter une répétition comme un accident. La récurrence se dit dès qu'il y a
plus d'une occurrence, déclassée ou non.

Le verdict est rendu **une seule fois pour tout le dépôt**, par `Get-JournalFactVerdict` : la carte « Journal
Windows » et les problèmes de « Mise à jour du système » le partagent.

Relevé : [« Ports réseau épuisés » : ce que dit vraiment l'événement](../../notes/evidence/2026-09-30-ephemeral-port-exhaustion.md).

Où c'est réalisé : `apps/backend-pode/probes/system/events.probe.ps1`.
## D128 — Une information portée par un compte se lit dans la session de ce compte, et la carte le déclare (2026-10-06)

*Demandé par l'utilisateur, après avoir vu la carte winget montrer le winget d'un autre compte : « C'est la règle et
elle est définie, les informations portées par un compte utilisateur vont se chercher auprès du compte utilisateur, pas
du compte du service. Pour chaque carte (ou chaque information s'il y a besoin de détailler), ta documentation et le
code doivent être en accord pour indiquer clairement que ça va chercher les informations système ou les informations de
l'utilisateur actuel. Tu dois ancrer ça dans tes process, dans ta doc, ce qu'il faut et tu dois arrêter de faire ce
genre d'erreur et pouvoir les identifier immédiatement. »*

L'app serveur tourne sous un compte de service. Elle n'a **ni winget, ni WSL, ni Game Bar, ni les réglages de
personne** — et son `PATH` ne nomme aucun profil. Ce qui appartient à un compte se lit donc **dans la session de ce
compte**, par l'app cliente qui y tourne, jamais depuis le compte de service et jamais emprunté à un autre compte.

**Ce qui a fait écrire cette décision, le même jour, deux fois :**

| | Ce qui s'est passé |
|---|---|
| **Avant** | La carte winget **n'existait pas**. L'exécutable vit dans un profil ; le compte de service ne le voyait pas. Le gestionnaire de paquets principal de Windows était absent du panneau, sans erreur à lire. |
| **Premier correctif** | La carte repliait sur **l'union des comptes** : elle montrait le chemin et la version du winget de « Famille » à une session ouverte sous « fhaza ». À l'étape suivante, elle aurait montré **ses mises à jour**. |

**Une mesure par compte empruntée à un autre compte est fausse, même quand elle est exacte.** Non lu est non lu, et la
carte le dit plutôt que d'emprunter une réponse.

**La portée se déclare, parce que l'oubli ne se voit pas.** Une carte qui se trompe de compte s'affiche normalement,
avec une valeur plausible — celle de quelqu'un d'autre. Elle est donc déclarée dans le code, obligatoirement :

| Portée | Ce que ça veut dire |
|---|---|
| **`machine`** | des faits de l'ordinateur, vrais sans personne de connecté |
| **`user`** | des faits du compte qui regarde, lus **dans sa session** |
| **`mixed`** | les deux sur la même carte ; **chaque champ** déclare alors la sienne |

`New-ModuleObject -Scope` est **obligatoire** et `New-Field -Scope` dit l'exception — un champ ne parle que lorsqu'il
s'écarte de sa carte. Une portée **calculée** est légitime : la carte d'un gestionnaire de paquets est un fait de
l'ordinateur quand il est installé pour tous, un fait du compte quand il vit dans un profil.

**Et c'est tenu mécaniquement, pas par vigilance.** `scripts/dev/check-scope.ps1` refuse une carte sans portée, une
carte `mixed` dont un champ n'en déclare pas, et une portée de champ qui ne fait que répéter celle de sa carte. Ce
qu'il ne sait pas faire : dire si la réponse est **vraie**. Il garantit que quelqu'un a tranché, dans le code, et l'a
écrit.

Relevé : [winget était invisible pour Vigie](../../notes/evidence/2026-10-06-winget-invisible-to-the-service-account.md).

Où c'est réalisé : `apps/backend-pode/lib/common.ps1` (`New-ModuleObject`, `New-Field`), les 19 sondes de
`apps/backend-pode/probes/`, et `scripts/dev/check-scope.ps1`.

## D129 — Un terme de conception n'entre dans le code qu'après validation (2026-10-06)

*Constaté par l'utilisateur, après avoir lu « ordre de bureau » dans une de mes réponses : « Tu as inventé le terme
en ton bureau, et après tu le réutilises, mais tu ne me l'as jamais présenté. Et pour moi, il n'est pas dans le
glossaire, puisque je ne l'ai jamais validé. Puis, ordre de bureau, ça ne veut rien dire. Moi, j'ai défini qu'il y
avait des tâches synchrones et asynchrones, qu'il y avait des tâches longues et des tâches immédiates. »*

J'avais nommé **« ordre de bureau »** le fait que l'app serveur fait exécuter une tâche dans la session d'un compte,
puis je l'avais écrit dans le code, dans les journaux, dans la conception et dans l'inventaire des opérations. Le
glossaire portait 32 termes ; celui-là n'y était pas, et pour cause : il n'avait jamais été présenté.

**Le mot ne dit rien non plus.** Le mécanisme n'a rien d'un bureau : il porte une tâche là où il y a une session.
Le vocabulaire validé est **« tâche serveur »** et **« tâche cliente »** — une tâche porte le nom de l'application
qui l'exécute, comme « app serveur » et « app cliente ». C'est d'ailleurs ce que chaque action déclarait déjà, avec
`@execution: serveur` et `@execution: session`.

**La règle.** Un terme de conception — celui qui nommera un mécanisme, une famille, un état — se **présente** avant
d'entrer nulle part. Le glossaire, `doc/en/developing/glossary.md`, en est la seule source : un mot qui n'y est pas
n'est pas un mot du projet, c'est le mien, et il n'a rien à faire dans le code.

**Ce qui n'est pas demandé** : un vérificateur qui refuserait tout mot absent du glossaire. Arbitré le 06/10 :
« Q2 non ». Le cliquet ne tient que ce terme-là, à zéro, comme D108 tient le sien.

Relevé : [Un mot que j'ai inventé, écrit partout, jamais validé](../../notes/evidence/2026-10-06-a-word-i-invented-and-never-had-validated.md).

Où c'est réalisé : `doc/en/developing/glossary.md`, `scripts/dev/check-naming.ps1`, et le renommage de la fonction
qui porte une tâche cliente (sujet **S17**).

## D130 — Le déplacement d'une carte n'est bloqué par rien, et une carte occupée dit par quoi (2026-10-06)

*Demandé par l'utilisateur, capture à l'appui, pendant une analyse de disque : « Je ne peux pas la déplacer. » Puis :
« Pour le déplacement de carte, aucune opération ne doit bloquer le déplacement, tu as inventé ce comportement non
demandé et tu dois le corriger. » Et : « Pendant le mode de ré-agencement, aucune action ne doit être possible sur
aucune carte, elles peuvent avoir une teinte spécifique mais par contre, le déplacement ne peut pas être bloqué. »*

**Le déplacement est inconditionnel.** Ni une opération en cours, ni une mesure en attente, ni un mode ne l'empêchent.
Réorganiser son tableau de bord ne touche à rien de ce que Vigie fait : l'interdire pendant une analyse de disque
revient à prendre en otage un geste sans conséquence.

**Ce qui s'éteint, et quand :**

| Situation | Ce qui est éteint | Ce qui reste |
|---|---|---|
| **Opération en cours sur la carte** | ses actions, et seulement celles que l'opération **croise** (D93) | déplacement, menu, rafraîchissement |
| **Mode de ré-agencement** | **toute** action sur **toutes** les cartes : boutons, résolutions, aides, dépliants, menu, rafraîchissement | le déplacement, et lui seul |

**Une carte occupée dit par quoi.** Une ligne sous l'en-tête, de la couleur de l'occupation : le libellé de
l'opération et depuis combien de temps. Elle se grisait sans rien dire — on voyait qu'elle était prise, pas par quoi
ni depuis quand.

**Et ce qu'elle bloque se lit sur la marque du serveur**, pas sur la carte. La page décidait à partir de
`busyResources`, que presque aucune sonde ne déclare : les ressources arrivaient vides et le repli « on ne sait pas
ce qu'elle tient, on bloque tout » s'appliquait toujours. Une analyse de disque éteignait le bouton de Chocolatey.
`/operations` porte le libellé, l'action, les ressources et l'heure de départ : c'est elle qui fait foi.

**Et une occupation ne survit pas dans un rendu gardé.** Une carte calculée PENDANT une opération porte `busy` dans
son rendu ; ce rendu est conservé à la fin pour que la carte ne disparaisse pas, et il était resservi tel quel —
grisé — jusqu'au recalcul suivant, soit un jour pour la carte des paquets. Il a fallu recharger la page. Un rendu
gardé garde ce qui a été **mesuré**, jamais ce qui était **en train de se passer** ; et la page lit l'occupation sur
`/operations`, qui dit le présent.

**La réservation nomme ce qu'elle retient.** « Un gestionnaire de paquets » n'est pas une ressource : une mise à
jour de Chocolatey éteignait le bouton de pip. La ressource porte le gestionnaire — `paquets-choco`, `paquets-pip` —
donc vérifier et mettre à jour **le même** gestionnaire s'excluent, et deux gestionnaires différents jamais.

Relevé : [Une carte occupée ne disait pas par quoi, et ne se déplaçait plus](../../notes/evidence/2026-10-06-a-busy-card-said-nothing-and-could-not-be-moved.md).

Où c'est réalisé : `apps/frontend-web/index.html`.

## D131 — « Tout » se demande, il ne se déduit jamais d'une absence (2026-10-06)

*Constaté par l'utilisateur, après que seize logiciels ont été installés sur sa machine au lieu d'un : « Chez nous,
"Tout" doit être un paramètre explicite, pour toutes les situations pour tous les scripts, c'est dans nos
conventions, pour éviter ce genre d'erreur justement. »*

**La convention existait dans l'usage et nulle part dans l'écrit.** `scripts/check-probes.ps1 -All` fonctionne ainsi
depuis le début ; aucun document ne le disait. C'est précisément pour ça qu'elle a été enfreinte.

**Ce qui s'est passé.** L'action `pkg-upgrade` lit `Params.ids` ; l'appel a passé la liste sous `Params.pkgs`. Elle
est arrivée vide, une liste vide valait « tout le gestionnaire », et winget a reçu `upgrade --all` : **seize
logiciels installés**, dont le terminal du propriétaire — fermé avec le travail qui tournait dedans — et WSL, qu'il
s'était réservé. **Rien n'a levé.** Chaque maillon a fait ce qu'on lui demandait ; c'est le défaut de conception qui
a transformé une faute d'appel en seize installations.

**La règle.** Une commande, une action ou une fonction qui agit sur un **ensemble** prend un `-All` explicite pour
agir sur sa totalité. Une liste vide, un paramètre absent, un nom qui n'est pas arrivé : tout cela veut dire
**« rien n'a été désigné »**, et la réponse est un refus qui nomme ce qui manque — jamais la lecture la plus large.

**Et un nom de paramètre n'est pas une sécurité.** Celui qui appelle peut se tromper de nom : on accepte les noms
réellement employés, et c'est **en aval**, là où le geste a lieu, que le refus protège.

Relevé : [Seize logiciels installés au lieu d'un](../../notes/evidence/2026-10-06-sixteen-programs-installed-instead-of-one.md).

Où c'est réalisé : `doc/en/developing/conventions.md` (« "All" is asked for, never assumed »), `Start-PkgJob`,
`actions/pkg-upgrade.action.ps1`, `scripts/dev/check-sets.ps1`.

## D132 — Le panneau est rendu par le serveur, et découpé par sujet (2026-10-17)

*Demandé par l'utilisateur, en lisant la page : « je ne sais même pas pourquoi tu as un index.html alors que tu as
un serveur web », puis « pour moi, tu montais un serveur avec PS comme tu l'aurais fait avec php donc ça se
construit dynamiquement ».*

**Ce qui n'allait pas.** Une seule page de **3 736 lignes** — 784 de style, 2 810 de script, 83 de balisage — parce
que la page existait avant le serveur et que personne ne s'est demandé une seule fois comment une page se rend
quand on a un serveur. Aucune décision ne portait la question, donc rien n'a jamais été enfreint : la page a
grossi à chaque ajout, et moi avec.

**Décision.** Le panneau est **rendu par l'app serveur**, qui a un moteur de vues : une vue porte la coquille et le
jeton, les styles et les scripts sont de **vrais fichiers servis**, le script est découpé en **modules par sujet**
sans variable globale. Rien n'est engendré — ni dans le dépôt, ni dans `var/`, ni à l'installation — donc rien ne
peut dériver ni manquer. Le tout **sans build ni Node** (**D06**).

**Et un cliquet sur la taille**, qui ne monte jamais : c'est le seul mécanisme qui empêche la récidive. L'habitude
d'ajouter dans le fichier qui existe déjà a produit les deux monolithes du projet, `index.html` et `common.ps1`.

**Ce que ça ne change pas** : ce que voit celui qui regarde le panneau. Un découpage qui change l'écran n'est pas
un découpage.

Preuve : [2026-10-17-the-panel-is-one-file-of-3736-lines.md](../../notes/evidence/2026-10-17-the-panel-is-one-file-of-3736-lines.md) — la page mesurée, ce que Pode sait faire et qui n'est pas utilisé.

Cible : [targeting/panel.md](targeting/panel.md). Sujet : **S25**.

## D133 — Le front se valide par le serveur, plus en `file://` (2026-10-17)

*Arbitrage posé à l'utilisateur en découpant le panneau, et tranché par lui : « Ok, avance ».*

**Ce qui change.** **D06** retenait, faute de Node sous Windows, un chemin de validation du JavaScript : charger
`apps/frontend-web/index.html` en `file://` dans un navigateur et lire la console. Ce chemin n'existe plus. Un
navigateur **refuse les modules ES en `file://`**, et la page n'est plus un fichier à ouvrir mais une vue rendue
par le serveur (**D132**).

**Décision.** Le front se valide **par le serveur** — `http://127.0.0.1:47600`, la page servie, la console lue —
et par `scripts/dev/check-front.ps1`, qui utilise le Node de WSL. Le reste de D06 ne bouge pas : **aucune
dépendance JS, aucun build, aucun Node installé sous Windows**.

**Ce que ça ne retire pas.** Le repli sur `mock/state.json` reste : il se déclenche quand le serveur ne répond
pas, et le liseré ambre le dit. C'était une fonctionnalité de l'écran, pas un mode de développement.

**Et le filet est plus serré qu'avant**, ce qui est la raison d'accepter : `check-front` parcourt le graphe des
modules, exige que chacun se parse en tant que module, que chaque `import` trouve son `export`, et que nul ne se
serve d'un nom sans l'importer. Cette dernière règle a trouvé sept ruptures réelles le jour du découpage.

Preuve : [2026-10-17-the-file-mode-can-no-longer-validate-the-panel.md](../../notes/evidence/2026-10-17-the-file-mode-can-no-longer-validate-the-panel.md) — pourquoi le chemin disparaît, et ce qui le remplace.

Sujet : **S25**.

## D134 — On écrit la route avant de relancer l'interface, et un bouton qui ne peut pas agir n'est pas proposé (2026-12-02)

*Arbitrage posé en concevant la détection de la panne réseau de WSL, et tranché par le propriétaire : les deux
correctifs doivent exister, le meilleur est proposé d'abord, le second en secours — et le redémarrage de
l'adaptateur doit rester accessible depuis la carte dont c'est le sujet.*

**Le fait.** WSL en réseau *mirrored* recopie les routes de Windows et **ne met jamais une route à jour sur
place** : il supprime, puis ré-ajoute. Quand la box change de sous-réseau, la suppression a lieu et l'ajout non.
Linux répond « Network is unreachable » pendant que Windows fonctionne, et rien ne se répare tout seul — WSL ne
relit le réseau de l'hôte qu'à son démarrage. Vécu le 02/12 : la box est passée de `192.168.0.x` à
`192.168.1.x`, et il a fallu une heure pour le trouver. Défaut connu en amont (microsoft/WSL, pull request
41391, tickets 42232 et 42113), pas un réglage de cette machine.

**Décision, trois points.**

**1. Un seul point d'accès à WSL.** `lib/wsl.ps1` : tout appel à `wsl.exe` y passe et revient comme un **état** —
`ok`, `absent`, `stopped`, `timeout`, `root-refused`, `distro-missing`, `failed` — le code `WSL_E_*` étant lu
avant la phrase, qui est traduite et change de version en version. Quatre fichiers appelaient `wsl.exe` chacun à
sa façon et **aucun ne distinguait un refus d'un silence** : dans une chaîne capturée les deux sont identiques, et
une carte qui ne les distingue pas dit « Rien à signaler » dans les deux cas.

**2. La route est écrite AVANT que l'interface soit relancée**, et c'est l'ordre inverse de l'évidence.
`ip route replace` est immédiat, idempotent et ne touche à rien d'autre : lancé sur une route déjà juste, il ne
change rien — mesuré, 818 ms sans effet sur un WSL sain. Descendre l'interface, en réseau *mirrored*, c'est
demander à la recopie de WSL de remettre ce qu'elle ne recopie peut-être plus ; si elle ne le fait pas, Linux
reste sans réseau jusqu'à un redémarrage de WSL — exactement ce que la réparation existe pour éviter. Le geste
sûr passe donc devant, le geste brutal reste en réserve, et la route est réécrite après lui quoi qu'il arrive.

**3. Un bouton qui ne peut pas agir n'est pas proposé.** La réparation par l'intérieur demande root dans la
distribution ; `/etc/wsl.conf`, la distribution elle-même ou une stratégie peuvent le refuser. L'accès root est
donc **vérifié avec le relevé**, et quand il est refusé la carte n'affiche aucun bouton : elle renvoie au
redémarrage de l'adaptateur, sur la carte Réseau. Un bouton qui échoue en silence est pire que pas de bouton — il
fait croire que la panne a été traitée.

**Et le redémarrage de l'adaptateur appartient au réseau**, pas à WSL : c'est le geste qui force Windows à refaire
ses adresses et ses routes, et à les faire recopier par ce qui les recopie. Il est donc une action de la carte
Réseau, disponible à tout moment et pas seulement en cas de panne, qui annonce sa coupure de quelques secondes,
attend que la sortie soit revenue avant de répondre, et ne laisse jamais l'adaptateur éteint.

**Ce qui n'est pas retenu.** Redémarrer WSL comme correctif : c'est le seul geste que WSL respecte vraiment, mais
il tue ce qui tourne sous Linux. Il reste une action de la carte, demandée par l'utilisateur, jamais proposée
comme réparation d'un problème de route.

Preuve : [2026-12-02-wsl-ne-sort-plus-et-ne-se-repare-pas.md](../../notes/evidence/2026-12-02-wsl-ne-sort-plus-et-ne-se-repare-pas.md) — la panne telle qu'elle est arrivée, les états du point d'accès, les cinq états du champ, et le correctif prouvé en provoquant la panne.

Sujet : **WSL-NET**, **WSL-ACCESS**, **NET-ADAPTER**.
