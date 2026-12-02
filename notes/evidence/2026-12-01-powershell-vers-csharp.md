# 01/12/2026 — Passer Vigie de PowerShell à C# : ce qu'il faut penser, remplacer, modifier

Étude demandée par l'utilisateur : « analyse, et conçois un plan pour passer de powershell à C#, vois tout ce qu'il faut
penser, remplacer, modifier, etc. Sois exhaustif. » Aucune décision n'est prise ici : ce document mesure l'existant,
nomme ce qui change de nature, et propose des stratégies avec leur coût. Les arbitrages restent à `decisions.md`.

**Mesuré sur la machine le 01/12.** Tous les chiffres de ce document viennent de commandes lancées ce jour-là sur le
dépôt et sur la machine ; aucun n'est estimé sauf là où c'est dit explicitement.

---

## 1. Ce qu'il y a à remplacer, compté

| Zone | Fichiers | Lignes | Nature |
|---|---|---|---|
| `apps/backend-pode/lib/` | 64 `.ps1` | 14 366 | la bibliothèque : 377 fonctions, le cœur métier |
| `apps/backend-pode/probes/` | 29 `.ps1` + 10 `module.psd1` | 4 836 | 19 sondes, 4 sentinelles, 1 résident, 2 modes |
| `apps/backend-pode/actions/` | 59 `.ps1` | 2 366 | 59 actions, une par fichier, à contrat |
| `apps/backend-pode/workers/` | 8 `.ps1` | 1 041 | les ouvriers de fond |
| `apps/backend-pode/server.ps1` | 1 | 676 | 22 routes Pode, le middleware de sécurité |
| `apps/client/` | 6 `.ps1` | 2 205 | l'app cliente WinForms (icône de notification, menu, fenêtre) |
| `scripts/` + `scripts/lib/` | 61 `.ps1` | 14 805 | installation, désinstallation, 19 vérificateurs, outillage |
| **Total PowerShell** | **234** | **38 903** | |
| `apps/frontend-web/assets/js/` | 25 `.js` | 3 045 | le panneau, 24 modules ES — **ne bouge pas** |
| `apps/backend-pode/api/openapi.yaml` | 1 | 796 | le contrat, source de vérité — **ne bouge pas** |

**38 903 lignes de PowerShell**, dont environ **26 000 dans le produit** et **14 800 dans l'outillage**. L'outillage
n'a aucune raison de migrer : il tourne dans ma session et dans la sienne, jamais sous le compte de service.

---

## 2. L'état de la chaîne de compilation sur cette machine

Vérifié le 01/12 :

- **Aucun SDK .NET** : `dotnet` absent du `PATH`, aucun `dotnet.exe` sous `Program Files` ni `Program Files (x86)`.
- **Visual Studio 2022 BuildTools présent**, MSBuild **17.14.60.43110** — mais son dossier `MSBuild\Sdks` est vide : il
  ne peut pas compiler un projet `Microsoft.NET.Sdk` en l'état.
- **PowerShell 7.6.6 tourne sur .NET 10.0.12** : le runtime .NET 10 est donc déjà sur la machine, embarqué par pwsh,
  mais il n'est pas une installation partagée utilisable par un autre exécutable.

**Conséquence directe** : la migration commence par une dépendance nouvelle à installer, le SDK .NET. C'est le premier
point à arbitrer, parce que **D06** a refusé Node précisément pour ne pas avoir d'étape de construction.

---

## 3. Ce qui change de NATURE, et c'est le vrai sujet

Ces cinq points ne sont pas des traductions de code. Ils changent la façon dont le produit vit sur la machine.

### 3.1 Il y a un build, et le dépôt n'en avait pas

Aujourd'hui le déploiement **copie des fichiers texte**. `install.ps1` arrête le service, copie, vérifie, redémarre.
Demain il faut **compiler**, et la question est *où* :

- **sur la machine, sous le compte de service** — il faut le SDK .NET installé pour `VigieService`, et un `dotnet
  restore` qui atteint nuget.org depuis un compte de service sans profil interactif ;
- **sur la machine, sous le compte de la personne**, qui compile puis donne l'archive au service — c'est le partage
  actuel des rôles (l'app cliente étiquette, le service installe), mais le service ne saurait plus se mettre à jour
  seul depuis son clone, ce qui est **D112** ;
- **ailleurs** (une forge), et le service télécharge un binaire — ce qui introduit une étape de publication qui
  n'existe pas, et une signature à gérer.

**C'est le point le plus structurant de toute la migration.** `doc/progress/implemented/update-chain.md` décrit une
chaîne qui suppose que le code est du texte qu'on copie.

### 3.2 Un binaire en cours d'exécution est verrouillé — et c'est un procédé connu, pas un risque

*Corrigé le 02/12, le propriétaire ayant relevé que ce paragraphe présentait comme délicat une chose documentée : « on
met en place des process structuré et bien réfléchis pour s'assurer que le déploiement se passe bien ».*

Windows verrouille un `.exe` et ses `.dll` tant que le processus tourne, là où `install.ps1` écrit aujourd'hui
par-dessus des `.ps1` déjà lus. La réponse est l'**installation côte à côte** : un dossier par version, un point
d'entrée stable (jonction NTFS `current`), les données en dehors des versions. La nouvelle version est posée complète
et vérifiée **avant** tout arrêt ; on arrête, on retourne la jonction — opération atomique —, on démarre, et si
`/api/v1/health` ne répond pas dans le délai, on retourne la jonction sur la version précédente, qui n'a pas bougé.
Le procédé est décrit en entier dans la conception du 02/12, §11.

**C'est plus sûr que l'existant**, qui arrête, copie par-dessus, puis redémarre : une copie qui échoue après l'arrêt
laisse la machine sans serveur, et il n'y a rien à retourner.

### 3.3 La politique d'exécution devient une question de signature

`doc/en/agent-working/briefing.md` note que **la politique d'exécution machine est `AllSigned`** : `powershell.exe
-File <script non signé>` est refusé, et ce qui doit tourner là passe une commande, jamais un fichier. Pour un `.exe`,
ce n'est plus la politique d'exécution qui parle mais **SmartScreen et Defender** : un binaire non signé, lancé par une
tâche planifiée `RunLevel Highest`, est exactement le profil qu'une protection regarde de près. Un certificat de
signature de code devient une dépendance du projet — ou bien il faut assumer les alertes.

### 3.4 Le runtime : embarqué ou partagé

- **`self-contained`** : ~70 Mo par exécutable, aucune dépendance sur la machine, et chaque mise à jour transporte le
  runtime. C'est le plus simple à installer et le plus lourd à déployer.
- **`framework-dependent`** : ~1 Mo, mais il faut installer le runtime .NET sur la machine, et `install-update.md`
  gagne une étape de prérequis à côté de PowerShell 7 et Pode.
- **AOT (`PublishAot`)** : démarrage instantané, pas de runtime, mais **la réflexion et la sérialisation dynamique
  cassent**, et le projet s'appuie beaucoup sur du déclaratif lu à l'exécution (voir §5).

### 3.5 Le déclaratif lu dans le texte des fichiers

Le projet lit **des métadonnées dans les fichiers eux-mêmes** :

- `# @rights:` sur les 59 actions, `# @label:` sur 30, `# @execution:` sur 24 ;
- `# @uses:` et `# @layer:` sur les 64 pièces, que `check-layers` compare aux appels réels ;
- `module.psd1` par module, avec sept sections déclarées : `Config`, `Parameters`, `Refresh`, `Modes`, `Sentinels`,
  `Notifications`, `Residents`.

En C#, tout cela devient des **attributs** et des **classes**, lus par réflexion au démarrage — ce qui est plus solide
(le compilateur refuse une faute de frappe) mais **ferme la porte à l'AOT** si c'est fait naïvement, et surtout
**change la manière d'ajouter un module** : aujourd'hui on dépose deux fichiers texte, demain on recompile.

---

## 4. Les surfaces Windows, une par une

Comptées sur le dépôt le 01/12. Chacune a un équivalent .NET, et la colonne de droite dit ce que ça coûte vraiment.

| Surface | Fichiers concernés | En C# | Ce que ça change |
|---|---|---|---|
| **P/Invoke** (`Add-Type`) | 15 | natif, `[LibraryImport]` | **Gain net.** Le projet écrit déjà du C# dans des chaînes PowerShell : il devient du vrai code compilé et vérifié. |
| **CIM / WMI** | 18 | `Microsoft.Management.Infrastructure` | Équivalent direct, plus rapide, mais l'API est plus verbeuse que `Get-CimInstance`. |
| **Registre** | 18 | `Microsoft.Win32.Registry` | Équivalent direct. |
| **Tâches planifiées** | 20 | COM `TaskScheduler` ou `TaskService` | Équivalent, plus verbeux. Le module `ScheduledTasks` de PowerShell faisait beaucoup de travail implicite. |
| **ACL** | 7 | `System.Security.AccessControl` | Équivalent direct — c'est la même API, PowerShell ne faisait que l'habiller. |
| **Processus externes** (`Invoke-Native`) | 12 | `Process` + `ProcessStartInfo` | À réécrire soigneusement : `Invoke-Native` traite erreurs, sortie **et** code de retour, et c'est une règle du projet. |
| **WinForms** | 7 dont `client.ps1` | WinForms .NET ou WPF | L'app cliente est le morceau le plus direct à migrer : 1 743 lignes qui pilotent déjà des objets .NET. |
| **WinRT / notifications** | 8 fichiers citent `powershell.exe` ou WinRT | `CsWinRT` | **Attention** : le projet note que **PS 5.1 est le seul hôte qui voit la projection WinRT**. En C#, `CsWinRT` règle le problème proprement — c'est un gain, mais à prouver sur cette machine. |

---

## 5. Les mécanismes propres au projet, et leur traduction

C'est ici que vit la valeur du dépôt, et c'est ce qu'une réécriture naïve détruit.

| Mécanisme actuel | Ce qu'il fait | En C# |
|---|---|---|
| `lib/pieces.ps1` | un processus ne charge que les pièces qu'il utilise, résolues par `@uses:` | **disparaît**, et c'est le plus gros gain : tout est en mémoire une fois pour toutes. Les 0,9 à 1,8 s de `common.ps1` par requête, mesurés le 01/12, tombent à zéro. |
| `module.psd1` × 10 | sept sections déclaratives par module | classes + attributs, découvertes par réflexion ; ou fichiers JSON si on veut garder l'ajout sans recompilation |
| 59 actions à contrat `@{ message; result }` | une action = un fichier, un contrat | une classe par action, une interface commune ; le contrat devient un type, vérifié à la compilation |
| 22 routes Pode + middleware | HTTP, Bearer, anti-CSRF, liste blanche | ASP.NET Core Minimal API ou Kestrel nu ; le middleware devient un vrai middleware |
| `Get-State` : cache mtime+TTL, single-flight, serve-stale | l'agrégation d'état | `IMemoryCache` + `SemaphoreSlim`, ou un service dédié ; le single-flight devient trivial et correct |
| L'ordonnanceur (`Invoke-RefreshPass`, D124/D125) | minuteur 30 s, intervalles par mode, parallélisme borné, échec reporté | `BackgroundService` + `PeriodicTimer` ; **gain réel**, la machine à états devient typée |
| Les ouvriers (`workers/`, 8 fichiers) | processus séparés lancés pour un calcul | **disparaissent** ou deviennent des `Task` : plus de processus à démarrer, plus de bibliothèque à recharger |
| Les résidents (1) et sentinelles (4) | processus par compte, relevés à chaque tour | à repenser : un résident par session Windows reste un processus séparé, donc un deuxième exécutable |
| 19 vérificateurs (`scripts/dev/check-*.ps1`) | le filet du projet, 14 800 lignes avec le reste | **restent en PowerShell** pour ce qui lit des fichiers ; `check-layers`, `check-naming`, `check-reachable` perdent leur objet et sont remplacés par le compilateur et un analyseur Roslyn |
| Le hook `commit-msg` | refuse une ligne de co-auteur | inchangé |
| Le front servi par le serveur (D132) | 24 modules ES, aucun build | **inchangé** : Kestrel sert des fichiers statiques aussi bien que Pode |

---

## 6. Ce qui ne migre pas, et ne doit pas migrer

- **Le panneau** (`apps/frontend-web/`, 25 fichiers, 3 045 lignes) : il parle HTTP, il ne sait pas qui répond.
- **Le contrat** (`openapi.yaml`, 796 lignes) : c'est justement lui qui rend la migration possible sans casser le
  panneau. Il devient le test d'acceptation de chaque route migrée.
- **L'outillage de développement** (`scripts/dev/`, 19 vérificateurs) : il tourne dans une session interactive, il lit
  des fichiers, et PowerShell est bon à ça.
- **Les lanceurs** (`.cmd`, `.vbs`, ASCII pur) : ils lancent autre chose, peu importe quoi.
- **L'installation initiale** : un script PowerShell reste le bon outil pour poser un `.exe`, une tâche planifiée et
  des ACL. L'inverse — un `.exe` qui s'installe lui-même — demande à être déjà installé.

---

## 7. Les pièges nommés, qui coûteront du temps si on les découvre en route

1. **Le compte de service n'a pas de profil interactif.** `briefing.md` le répète : session 0, pas de bureau, aucune
   invite possible. Un `dotnet restore` qui demande une authentification nuget, un certificat à accepter, un prompt
   quelconque : la mise à jour se bloque sans que personne ne puisse répondre.
2. **git n'est que dans le `PATH` utilisateur**, pas machine : un processus élevé ne le trouve pas sans chemin résolu.
   Vrai aujourd'hui, vrai demain pour `dotnet`.
3. **Les mesures de temps doivent compter le temps éveillé.** La décision **S22** : un `Stopwatch` compte le sommeil de
   la machine. Le projet a `Get-ActiveMilliseconds` pour ça. En C#, `Stopwatch` a exactement le même défaut, et il
   faudra reporter cette correction, pas la redécouvrir.
4. **Les propriétés paresseuses.** Mesuré le 26/11 : `.Path` et `.CommandLine` sur un objet processus sont cherchées
   dans le noyau **à la lecture**, un processus à la fois, et sous un compte de service les autres sessions répondent
   par un refus qui n'est pas gratuit non plus — 3 371 à 5 943 ms contre 486 à 631 pour une requête `Win32_Process`
   unique. `System.Diagnostics.Process` a le même piège : `MainModule.FileName` est un appel noyau par processus.
5. **Les antivirus regardent un `.exe` autrement qu'un `.ps1`.** Un binaire non signé qui énumère les processus, lit le
   registre, pose des ACL sur les tâches de Windows Update et ouvre un port : c'est le portrait d'un logiciel qu'on
   bloque.
6. **Le verrou de Windows Update** (ACL deny sur SYSTEM) est la capacité la plus intrusive du produit. Elle doit être
   migrée en dernier, et prouvée en remettant la machine dans l'état où on l'a trouvée.
7. **Le parallélisme change de main.** `ForEach-Object -Parallel` et les ouvriers bornaient la charge par le nombre de
   processus. En C#, `Task` est bon marché : il devient facile d'écraser la machine, ce que **D62** interdit.
8. **Les 38 903 lignes ne sont pas 38 903 lignes de C#.** PowerShell est dense : un `Get-CimInstance ... | Where ... |
   Select` tient sur une ligne et en vaut dix. Compter **deux à trois fois plus de lignes** à l'arrivée pour le même
   comportement.

---

## 8. Trois stratégies

### A — Cohabitation par le contrat, migration route par route *(recommandée)*

Un nouveau serveur C# monte à côté, sur un autre port, et **le panneau ne voit rien** : chaque route migrée est
vérifiée contre `openapi.yaml` et contre la réponse de l'ancien serveur, champ par champ. Quand toutes les routes
répondent, on bascule le port. L'ancien serveur reste lançable pendant tout ce temps.

- *Avantage* : à aucun moment la machine n'est sans Vigie, et chaque étape est prouvable contre l'existant.
- *Coût* : il faut faire tourner les deux, donc deux fois le cache et deux fois les mesures pendant la transition.
- *Durée* : la plus longue en calendrier, la plus courte en temps où quelque chose est cassé.

### B — Par couche, de bas en haut

Les pièces du socle d'abord (`paths`, `var`, `log`, `store`, `format`, `native`, `property`, `lock`), exposées à
PowerShell comme une assembly chargée par `Add-Type`, puis on remonte.

- *Avantage* : chaque couche est utilisée en vrai dès qu'elle est écrite, par le code PowerShell qui reste.
- *Coût* : l'interopérabilité PowerShell↔C# dans les deux sens pendant des mois, et deux façons de faire la même chose
  dans le dépôt.

### C — Réécriture complète, bascule unique

- *Avantage* : aucune dette d'interopérabilité, un dépôt propre à l'arrivée.
- *Coût* : **le produit ne tourne pas pendant la réécriture**, et c'est l'outil qui surveille sa machine. Les 105
  opérations déclarées doivent toutes marcher le jour de la bascule. C'est le scénario où l'on découvre les pièges du
  §7 tous en même temps.

---

## 9. Un ordre de marche, si c'est la stratégie A

Chaque étape est livrable et prouvable seule. Les durées sont des **estimations**, et elles le resteront jusqu'à ce que
la première étape soit faite pour de vrai.

| # | Étape | Prouvée par | Estimation |
|---|---|---|---|
| 1 | Le SDK installé, un projet vide qui compile, un `.exe` qui écrit une ligne dans le journal du projet | la ligne apparaît dans `state_*.log` sous `VigieService` | 1 séance |
| 2 | La chaîne de build et de remplacement d'un binaire verrouillé, sans jamais laisser la machine sans serveur | une bascule aller-retour, serveur en ligne aux deux bouts | 2 séances — procédé connu (conception §11), à poser avant toute sonde |
| 3 | Le socle : chemins, journal, état, formats, verrous | les vérificateurs du dépôt, plus des tests unitaires | 2 séances |
| 4 | Kestrel, `/health`, le middleware de sécurité, les fichiers statiques du panneau | le panneau s'affiche depuis le serveur C#, console propre | 2 séances |
| 5 | Les lectures pures : 10 à 12 des 19 sondes, celles qui ne font que lire | réponse comparée champ par champ à l'ancien serveur | 4 à 6 séances |
| 6 | L'ordonnanceur, les modes, les sentinelles | une journée de fonctionnement comparée au journal de l'ancien | 3 séances |
| 7 | Les 59 actions, par ordre de risque croissant | chacune contre son contrat ; les élevées en dernier | 6 à 8 séances |
| 8 | L'app cliente WinForms, et le résident | icône, menu, fenêtre, relance | 3 séances |
| 9 | Le verrou de Windows Update, et la chaîne de mise à jour complète en C# | la machine retrouvée dans l'état où elle était | 3 séances |
| 10 | La bascule du port, l'ancien serveur retiré mais gardé | une semaine sans retour en arrière | 1 séance |

**Total estimé : 26 à 33 séances de travail.** Le périmètre est conçu en entier d'avance (conception du 02/12) : la route par route est un ordre de LIVRAISON et de preuve, jamais un ordre de découverte.

---

## 10. Ce que ça rapporte, et ce que ça perd

**Ce que ça rapporte, chiffré sur des mesures de ce dépôt :**

- **Le chargement disparaît.** Mesuré le 01/12 : 0,9 à 1,8 s de `common.ps1` à chaque requête HTTP, 0,15 à 0,22 s même
  en ne chargeant que les pièces utiles, 56 à 170 ms à chaque tour pour les modes. En C#, zéro : le code est chargé une
  fois. C'est **la moitié du travail d'optimisation de cette semaine qui devient sans objet.**
- **62 Mo de mémoire** pour les 56 pièces de la bibliothèque, mesurés — soixante-dix fois les 808 Ko qu'elles pèsent sur
  disque, parce que PowerShell garde l'arbre syntaxique, la forme compilée et les métadonnées de 377 fonctions.
- **Le compilateur remplace trois vérificateurs** : `check-layers`, `check-naming` et `check-reachable` existent parce
  que rien ne vérifie PowerShell avant l'exécution.
- **`@{ message; result }` devient un type.** Le projet note qu'une action qui rend autre chose est silencieusement
  ignorée : ce défaut n'existe plus.
- **Le parallélisme devient correct** : le single-flight, les verrous par sonde, le plafond de tâches de fond sont des
  primitives, plus des conventions tenues à la main.

**Ce que ça perd :**

- **Le dépôt n'est plus lisible sans outil.** Aujourd'hui une sonde est un fichier texte qu'on ouvre, qu'on modifie et
  qu'on relance. C'est ce qui rend ce projet modifiable un dimanche soir.
- **Ajouter un module demande une compilation**, sauf si le déclaratif reste en fichiers lus à l'exécution.
- **Une étape de construction entre dans un projet qui en refusait une** (D06), avec son SDK, son restore, son réseau.
- **Le `.exe` doit être signé** ou assumer les alertes, ce qui est une dépense et une procédure récurrentes.
- **38 903 lignes éprouvées** — avec, dans leurs commentaires, la trace de chaque piège déjà payé — deviennent 80 000 à
  120 000 lignes neuves, non éprouvées. Les commentaires doivent être **reportés**, pas résumés : ils sont la mémoire du
  projet.

---

## 11. Ce qui doit être décidé avant toute ligne de code

Les questions sont posées au propriétaire dans le message qui accompagne cette étude, au format du dépôt. Elles portent
sur : la stratégie (§8), le lieu de la compilation et la façon de remplacer un binaire verrouillé (§3.1 et §3.2), la
forme du runtime (§3.4), la signature (§3.3), et le sort du déclaratif — fichiers lus à l'exécution ou code compilé
(§3.5).

**Tant qu'elles ne sont pas tranchées, rien ne commence** : chacune change l'ordre de marche du §9.
