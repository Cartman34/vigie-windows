# Fonctionnalités cibles (spécifications)

Format : `ID` — Titre, puis le besoin et ses critères. On n'écrit **pas** ici l'état d'avancement : il vit dans
`../implemented/status.md`, qui référence ces mêmes ID.

## Socle (CORE)

- **CORE-CONTRACT** — Contrat REST source de vérité. API versionnée et standard (verbes et codes HTTP, JSON), décrite en
  OpenAPI. Le front ne dépend que du contrat ; le back reste interchangeable.
- **CORE-BACKEND** — Back implémentant le contrat et capable de piloter Windows. Sert l'état et les actions.
- **CORE-FRONTEND** — Dashboard web statique et générique, rendu à partir du seul JSON d'état. Clair et sombre.
- **CORE-PROBES** — Modèle générique de sondes et d'actions, auto-découvert, regroupé par module. Ajouter une sonde =
  déposer un fichier, sans toucher ni au contrat ni au front.
- **CORE-CLIENT** — Icône de barre système reflétant l'état global, menu d'accès rapide. Elle ne ferme **jamais** l'app
  serveur : une relance se **demande** au serveur, qui se relance lui-même avec ses propres droits — sans UAC, depuis
  n'importe quel compte. Si le serveur ne répond plus, alors seulement elle propose de le relancer, en demandant
  l'élévation. **Elle dit pourquoi il ne répond pas**, par sa notification, autant qu'elle peut le mesurer seule :
  mémoire saturée, ports réseau épuisés, serveur arrêté ou bloqué.
- **CORE-ERRORS** — **Toute erreur possible est détectée, surtout au niveau du système**, et remonte à l'utilisateur
  par le bon canal — carte, notification, app cliente — **avec ses raisons**, autant qu'elles se mesurent. Demandé par
  l'utilisateur le 18/09.
- **CORE-SELFWATCH** — Vigie se surveille elle-même, dans le module Débogage : le nombre et la mémoire de ses
  processus — app serveur, workers, résidents —, un résident lent ou doublé, avec leurs raisons ; une notification
  quand ils s'emballent. La visibilité suit le réglage du module.
  **Et ses app clientes** : une app cliente qui cesse de battre alors que la session de son compte est ouverte est
  signalée, et chaque disparition est consignée avec le contexte du moment — le jeu en cours d'abord. Le 28/09 l'une
  d'elles est partie en pleine partie sans une ligne : Vigie n'a plus mesuré jusqu'au lendemain et ne l'a jamais dit.
  **Et elle la ramène** : muette deux passages de suite alors que le processus de son dernier battement a réellement
  disparu, sa tâche est redémarrée, au plus deux fois. Un processus n'est jamais arrêté pour autant : une app cliente
  dont le processus vit encore est « vivante mais muette », et là Vigie ne touche à rien.
- **CORE-NOTIFY** — Prévenir sur le bureau quand un état bascule. Le besoin nomme un **sujet, un état, une mesure et
  une urgence** ; il ne nomme aucun outil d'affichage. Windows en offre plusieurs, aucun n'est disponible partout, et
  celui qu'on recommande change avec les versions : le choix se fait à l'exécution, derrière une seule porte, et une
  notification n'est jamais perdue faute d'outil. Conception : [notifications.md](notifications.md).
- **CORE-AUTOSTART** — Deux démarrages, par tâches planifiées idempotentes et sans UAC à chaque action. L'**app
  serveur** démarre avec l'ordinateur, sous un compte dédié, **avant** et **sans** qu'aucune session soit ouverte.
  L'**app cliente** démarre à l'ouverture de session de chaque compte autorisé. Les tâches se réparent seules quand
  elles sont cassées, et lancent toujours l'installation partagée — jamais un dépôt de travail, qu'un autre compte ne
  pourrait pas lire.
- **CORE-SECURITY** — Écoute sur 127.0.0.1 uniquement, jeton porteur local. **Aucune donnée n'est envoyée sur Internet.**
- **CORE-VERSION** — Un seul numéro de version, dérivé des étiquettes git, visible dans l'application avec son commit.
- **CORE-UPDATE** — Vigie se met à jour elle-même, sans réinstallation manuelle. Séquence détaillée : [install-update.md](install-update.md). **La source est déclarée**, pas
  devinée : une branche du dépôt de l'ordinateur en développement, une version publiée en production. La carte se
  compare à cette même source — elle répond donc à « ce bouton changerait-il quelque chose ? » — et l'écart se lit dans
  le numéro de version (`v0.1.27+3`). À la fin d'une mise à jour, **les deux applications** repartent sur le nouveau
  code : les app clientes sur ordre, l'app serveur en se relançant elle-même.
- **CORE-WATCH** — Vigie surveille **en permanence**, y compris quand aucune session n'est ouverte : l'app serveur
  tourne déjà sous son compte de service, c'est de là qu'on observe. Une sonde à la fois, la plus urgente d'abord,
  l'urgence étant **déclarée par le module** et non devinée. Sans cela, une notification ne peut pas exister — rien
  n'est mesuré tant que personne ne regarde. Détail : [surveillance.md](surveillance.md).
- **CORE-RESIDENT** — Certaines choses doivent **rester en vie** aux côtés de l'app serveur : un abonnement, un
  écouteur, un consommateur. Un module en déclare une, le serveur l'arme à son démarrage, l'arrête avec lui, la réarme
  si elle meurt, et son état se voit. Ce qu'elle fait ne regarde qu'elle. Détail : [residents.md](residents.md).
- **CORE-DEPLOY** — Installation partagée pour tous les comptes de la machine, jamais par compte. Les dépendances
  (PowerShell 7) en font partie. Un installateur aboutit, ou dit pourquoi il a échoué.
- **CORE-INSTALL-PATH** — **Le dossier d'installation se choisit.** Aujourd'hui il est imposé :
  `%ProgramFiles%\Sowapps\Vigie`, écrit en dur. L'installateur doit le **proposer** et accepter qu'on en désigne un
  autre — un autre disque, un dossier d'outils déjà en place. `setup.cmd` doit aussi l'accepter **en paramètre**, pour
  une installation sans question. Le choix ne se fait qu'à la **première installation** : ensuite le chemin en place
  s'impose, en silence. Une contrainte tient, quel que soit l'emplacement : **tous les comptes de la
  machine doivent pouvoir lire** ce dossier, sinon l'installation n'est plus partagée (**CORE-DEPLOY**) — hors
  `Program Files`, cela ne va pas de soi et se vérifie.
- **CORE-UNINSTALL** — **Vigie doit savoir s'en aller.** Rien ne la désinstalle aujourd'hui : on peut l'installer, pas
  la retirer. Le point d'entrée est **`uninstall.cmd`**, livré à côté de `setup.cmd` — un script, pas un bouton : il
  doit marcher quand l'app serveur est morte. La fenêtre qui précède l'élévation annonce ce qui sera supprimé, **y
  compris les données de Vigie de TOUS les comptes**, et laisse confirmer ou quitter. Les prérequis (PowerShell 7,
  Pode) ne sont **jamais** retirés : on ignore qui d'autre s'en sert. Détail de ce qui doit disparaître, et dans quel
  ordre : **[Désinstallation](uninstall.md)**.

- **CORE-UPDATE-TRUST** — La chaîne de mise à jour ne doit pas pouvoir être détournée. Ce qui s'installe doit être
  **vérifiable** — empreinte publiée, et à terme signature — et pas seulement « téléchargé en HTTPS depuis la bonne
  URL ». Une intrusion dans le dépôt, un jeton de publication volé ou une release remplacée ne doivent pas suffire à
  faire installer du code sur les machines : c'est par là que des projets bien plus gros se sont fait avoir. Vont avec :
  protection de la branche et des tags, second facteur sur le compte qui publie, et de quoi **revenir en arrière** quand
  une version se révèle mauvaise.

  **Pas maintenant — mais rien ne doit fermer la porte** (décidé le 05/09, sujet **S01**). La vérification viendra dans
  une version future ; d'ici là, la seule obligation qui pèse sur le code d'aujourd'hui est de **rester installable par
  elle**. Concrètement : une archive ou un dépôt qui porterait en plus une signature ou une empreinte doit s'installer
  sans que rien ne s'en étrangle — l'installation exige des fichiers **présents**, elle ne refuse jamais un fichier
  qu'elle ne connaît pas (`Test-InstallCopy`, `Expand-InstallArchive`), et cette tolérance est la contrainte à ne pas
  perdre. En sens inverse, il est **acquis** que les versions actuelles, non signées, ne seront pas des cibles de mise
  à jour valides le jour où la vérification existera : elles ne sont pas censées l'être.
- **CORE-ACCOUNTS** — Plusieurs comptes Windows utilisent Vigie : chacun ses réglages, aucun pouvoir supplémentaire ;
  diagnostiquer un autre compte passe par Vigie, jamais par un contournement. Un compte **standard** doit pouvoir
  lancer les opérations qu'on lui ouvre, même lorsqu'elles exigent techniquement l'élévation — sans jamais voir
  d'identifiants d'administrateur. Conception : **[Un serveur élevé par machine](multi-account-server.md)**.
- **CORE-OPERATIONS** — Toute opération de Vigie, synchrone ou asynchrone, est **inventoriée** et se retrouve dans le
  code sans chercher. Une opération asynchrone suit **un seul protocole** : elle se voit tant qu'elle dure, depuis toutes les
  pages ouvertes, verrouille les ressources qu'elle occupe, et **ne se termine jamais en silence** — un échec, une mort
  au démarrage ou un processus disparu sans résultat s'affichent comme des échecs. Conception : [operations.md](operations.md).
- **CORE-LIFECYCLE** — Toute pièce que Vigie crée ou modifie sur la machine répond à **chaque situation de sa vie** :
  création, mise à jour, dépendance qui change, état cassé, croissance, maintenance, suppression, désinstallation. Aucune
  ne reste **jamais bloquée**. Un administrateur, et l'agent sur le poste de développement, peuvent la maintenir par le
  serveur, de façon sécurisée. Conception : [components.md](components.md).
- **CORE-EXPORT** — Deux exports imprimables et sobres : les caractéristiques matérielles, et l'état courant.

## Windows Update (WU)

- **WU-LOCK** — Surveiller et garantir le verrouillage des mises à jour automatiques : `NoAutoUpdate`, verrou ACL des
  dossiers de tâches, tâches désactivées, WaaSMedic neutralisé, redémarrage en attente. Aucune installation ni
  redémarrage sans consentement.
- **WU-UPDATEMODE** — Basculer entre « verrouillé » et « mode mise à jour » : déverrouiller pour installer à la demande,
  puis re-verrouiller. L'utilisateur choisit toujours le moment du redémarrage.
- **WU-PENDING** — Lister les mises à jour en attente, les rechercher et les installer au choix. **Vigie ne se
  substitue jamais à Windows Update** : la sélection est remise à son installateur, qui séquence et résout ce qu'il a
  à résoudre. Rien n'est réordonné, rien n'est installé à sa place. Ce qui suit ne concerne que la **liste montrée**.
  Elle se **groupe par constructeur** (**D118**), chaque ligne de pilote porte le **nom du modèle** plutôt que le titre
  de Windows, et quand deux mises à jour sont deux **versions du même pilote**, seule la **plus récente** est
  proposée — **sauf si elle a échoué à s'installer**, auquel cas l'ancienne revient, parce qu'elle est alors le seul
  chemin qui reste. Un échec d'installation se **note sur la ligne** : une mise à jour qui vient de rater ne se
  represente pas comme si elle était neuve. **Chaque mise à jour demandée reçoit un verdict nommé**, avec son code :
  installée, en échec, annulée, ou introuvable au moment d'installer. Aucune ne disparaît du compte rendu, et aucune ne
  reste « inconnue » quand l'historique de Windows Update connaît son sort. **Pendant une installation, la carte suit
  son avancement** dans un bloc qui a sa propre place et n'existe que tant qu'elle dure. En tête, **la mise à jour en
  cours** : son titre, ce qu'elle fait (préparation, téléchargement, vérification, installation), son avancement et ses
  octets, et **si elle ne progresse plus ou échoue**, dit en clair. Dessous, **chaque mise à jour de la sélection** avec
  son état — en attente, en cours, terminée, en échec avec son code —, pour tout voir quand plusieurs avancent en même
  temps : celle en cours d'abord, puis les échecs, puis l'attente, dans une hauteur bornée qui défile ; **les réussies se
  replient** derrière un bouton qui les affiche au besoin. **L'avancement total vient en bas**, avec le rang sur le total et depuis quand l'installation tourne.
- **WU-AUDIT** — Produire un audit complet de la machinerie Windows Update : stratégies, tâches, services, redémarrage
  en attente. **Il s'affiche dans Vigie** : un audit qu'il faut aller chercher dans un fichier n'informe personne.
  Le rapport garde son alignement à l'écran, et le fichier reste, nommé, pour être gardé ou envoyé.

## Système (SYS)

- **SYS-DISK** — Surveiller l'espace du disque système avec seuil d'alerte. Nettoyage et analyse de l'occupation en
  actions, l'arborescence se demandant un niveau à la fois.
- **SYS-OS** — Identité de la machine : version de Windows, édition, build, durée depuis le démarrage.
- **SYS-PERF** — Charge courante : processeur, mémoire, avec de vrais noms de processus. **La mémoire engagée**
  s'affiche face à sa limite : c'est elle qui déclenche les alertes de saturation de Windows. **Quand une ressource
  alerte, la carte dit pourquoi** : les applications qui la consomment le plus, regroupées par nom, avec leur part.
  La notification de saturation se déclenche sur la mémoire vive **et** sur la mémoire engagée, et son texte nomme
  les applications qui consomment le plus.
- **SYS-EVENTS** — Les erreurs que Windows consigne dans son journal Système, sur les dernières 24 heures. Celles qu'on
  sait lire sont nommées avec leur sens et leur geste : ports réseau épuisés, mémoire du Bureau épuisée, ressources
  épuisées, arrêt inattendu, pilote graphique réinitialisé, erreur de disque, erreur matérielle. Les autres sont
  listées par source, avec leur nombre et leur dernier message. Une notification quand une erreur connue survient.
- **SYS-POWER** — Alimentation : batterie, secteur, et alerte quand un portable est sur secteur mais **sous-alimenté**.

## Réseau (NET)

- **NET-STATE** — Connexion, nom du réseau, qualité et stabilité du lien Wi-Fi, adresses IP, VPN. L'IP publique et le
  test de débit sont des actions explicites, jamais automatiques. **Les ports réseau éphémères** : occupés face à la
  limite de Windows, par protocole, avec les processus qui en tiennent le plus ; une notification à l'approche de la
  limite, qui coupe le réseau de toutes les applications (85 épuisements consignés du 06/07 au 17/09).
- **NET-ADAPTER** — **Redémarrer l'adaptateur réseau**, toujours disponible depuis la carte Réseau. C'est le geste qui
  force Windows à refaire ses adresses et ses routes, et à les faire recopier par ce qui les recopie — WSL compris. Il
  appartient au réseau, donc il reste accessible à tout moment, et pas seulement quand quelque chose est cassé. Il
  coupe la machine quelques secondes, l'annonce, attend que la sortie soit revenue avant de répondre, et ne laisse
  jamais l'adaptateur éteint.

## Sécurité (SEC)

- **SEC-VBS** — Surveiller VBS et l'intégrité mémoire (HVCI), basculer chacun — l'impact sur la virtualisation est
  annoncé.
- **SEC-DEFENDER** — État de Microsoft Defender : protection en temps réel, signatures, dernière analyse.
- **SEC-FIREWALL** — État du pare-feu par profil.

## WSL

- **WSL-STATE** — État de WSL2 : mémoire et swap configurés, santé du démarrage de la distribution. Actions : démarrer,
  redémarrer, arrêter. **La mémoire que prend sa machine virtuelle** ; au-delà d'un seuil, la carte dit comment la
  borner soi-même dans `.wslconfig` : le fichier, la ligne, et qu'un `wsl --shutdown` l'applique.
- **WSL-ACCESS** — **Un seul point d'accès à WSL** (`lib/wsl.ps1`) : tout appel à `wsl.exe` passe par lui et revient
  comme un **état**, jamais comme un texte à interpréter — `ok`, `absent`, `stopped`, `timeout`, `root-refused`,
  `distro-missing`, `failed`, le code `WSL_E_*` de WSL étant lu avant sa phrase. Un refus et un silence ne se
  ressemblent plus : une carte qui ne peut pas distinguer les deux affirme que tout va bien dans les deux cas. Rien
  n'y démarre une distribution : seules celles déjà en marche sont interrogées.
- **WSL-NET** — **WSL sort-il comme Windows ?** La passerelle par défaut de WSL est comparée à celle de Windows. WSL
  recopie le réseau de l'hôte et ne met jamais une route à jour sur place : un changement de sous-réseau le laisse
  sans sortie alors que Windows fonctionne, et rien ne se répare tout seul puisqu'il ne relit le réseau qu'à son
  démarrage (défaut connu de WSL : pull request 41391, tickets 42232 et 42113). La carte dit laquelle est laquelle,
  notifie le basculement, et propose la réparation **douce** : réécrire la route depuis la passerelle de Windows, et
  relancer l'interface seulement si cela n'a pas suffi — jamais l'inverse, car relancer l'interface peut laisser Linux
  sans route jusqu'à un redémarrage de WSL. La réparation demande les droits root dans la distribution : s'ils sont
  refusés, aucun bouton n'est proposé et la carte renvoie au redémarrage de l'adaptateur, sur la carte Réseau.

## Outils (TOOLS)

- **TOOLS-PACKAGES** — Paquets installés via le gestionnaire de paquets, mises à jour disponibles, mise à jour à la
  demande. Une mise à jour déjà faite ne se propose pas.

## Gaming (GAMING)

- **GAMING** — Ce qui compte pour jouer, **pendant** qu'on joue : pourquoi ça rame, ce qui va gêner la partie, et ce
  qui mérite une alerte sans qu'on regarde la carte. Le détail — ce qu'elle doit dire, ce qu'elle ne doit pas faire,
  et comment la partie doit être détectée — vit dans [gaming.md](gaming.md).

## Interface (UI)

- **UI-STATUS** — Lisibilité des statuts : accent de couleur par carte et icône. Aucun état ne masque une carte, et une
  carte déjà affichée ne disparaît jamais.
- **UI-ACTION-TRACK** — Suivi des actions : état, message et horodatage. Une résolution est toujours un bouton.
- **UI-NOTIF** — Une notification est un événement nommé, pas une carte. Celle d'une opération en cours est verrouillée :
  impossible à effacer tant que l'opération dure.
- **UI-COMPONENTS** — Composants réutilisables plutôt que des copies : un seul cadre arrondi, DRY et SOLID.
- **UI-LAYOUT** — Colonnes stables, cartes d'un même module placées à la suite ou à proximité.
- **UI-REORG** — Un mode réorganisation explicite où l'utilisateur ordonne ses cartes, y compris vers une colonne vide.
- **UI-SETTINGS** — Un menu Paramètres unique ; le défaut vient de la configuration.
- **UI-RENDER**, **UI-ASSETS**, **UI-MODULES**, **UI-SUBJECT**, **UI-STATE-OWNER**, **UI-SIZE**, **UI-HTML-IN-JS**, **UI-NO-BUILD** — Comment le panneau est fabriqué : [panel.md](panel.md).
- **SIZE-CODE**, **SIZE-DOC**, **SIZE-LINE**, **SPLIT-SUBJECT**, **SPLIT-VERTICAL**, **SPLIT-ALWAYS-POSSIBLE**, **SPLIT-NO-DUPLICATION** — Ce qu'un fichier doit rester, quelle que soit sa nature : [code-shape.md](code-shape.md).

## Abandonné

- **CORE-WINDOW** — Fenêtre applicative WebView2 affichant le dashboard. Abandonné : la page est servie par le serveur
  et s'ouvre dans le navigateur (D47), l'app cliente assure l'accès rapide. Conservé ici pour que l'ID ne soit pas réattribué.
