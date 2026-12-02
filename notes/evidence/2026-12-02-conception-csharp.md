# 02/12/2026 — La conception C# de Vigie : les types, et d'où chacun vient

Demandée par l'utilisateur, après l'étude du 01/12 : « tu dois être aussi complet que possible et mettre ce qu'il faut
en place pour que tu puisses penser à tout. Tu dois aussi te challenger avec pertinence à chaque étape. »

**Rien ici n'est de mémoire.** Le périmètre est extrait du dépôt par `local/inventaire-perimetre.ps1`, qui se relance
et qui a déjà corrigé trois de mes erreurs (voir §12). Chaque type ci-dessous nomme la pièce, l'action ou le schéma
dont il vient. Ce qui n'a pas de source est marqué **\[neuf\]** et dit pourquoi il existe.

---

## 1. L'outil qui remplace ma vigilance

`local/inventaire-perimetre.ps1` → `local/perimetre.txt` (485 lignes). Il énumère :

- les **64 pièces** de `lib/` : couche, `@uses:` déclarés, et les **377 fonctions** qu'elles exportent, nommées ;
- les **59 actions** : droits, portée d'exécution, paramètres lus, libellé ;
- les **10 modules** : les sept sections déclaratives, entrée par entrée, valeurs comprises ;
- les **22 routes** (18 d'API, 4 de page) et le middleware ;
- les **15 schémas** du contrat OpenAPI ;
- les **8 ouvriers**, les 6 fichiers de l'app cliente ;
- les **10 surfaces Windows**, avec les pièces qui les touchent ;
- les **26 fichiers d'état** nommés sur disque.

Il est la liste de contrôle de la migration : une classe de la conception doit couvrir une ligne de cet inventaire, et
une ligne non couverte est un oubli, pas un oubli *possible*.

---

## 2. La forme de la solution

Sept projets. Le découpage suit les deux couches que le dépôt déclare déjà — `@layer: floor` (18 pièces) et
`@layer: subject` (45 pièces) — et `check-layers` devient le compilateur.

| Projet | Vient de | Rôle |
|---|---|---|
| `Vigie.Foundation` | les 18 pièces `floor` | chemins, journal, état sur disque, formats, verrous, registre, ACL, tâches, P/Invoke |
| `Vigie.Domain` | les 15 schémas OpenAPI + `contract.ps1` | les types du contrat, sans aucune dépendance Windows |
| `Vigie.Subjects` | les 45 pièces `subject` | le métier : comptes, disque, réseau, jeux, mises à jour, sécurité, paquets… |
| `Vigie.Probes` | les 19 sondes + 10 `module.psd1` | une classe par sonde, le déclaratif en attributs |
| `Vigie.Actions` | les 59 actions | une classe par action |
| `Vigie.Server` | `server.ps1` + les 8 ouvriers | Kestrel, les 22 routes, l'ordonnanceur, les tâches de fond |
| `Vigie.Client` | `apps/client/` (2 205 lignes) | l'app cliente WinForms, un exécutable par session |

`Vigie.Domain` ne référence rien. C'est ce qui rend les sondes testables sans Windows.

---

## 3. Le contrat : les types que le panneau reçoit

Dérivé de `lib/contract.ps1` (`New-Field`, `New-Action`, `New-ModuleObject`) et des 15 schémas d'`openapi.yaml`. **Ces
types sont la frontière** : le panneau les lit tels quels, donc la sérialisation doit produire exactement les mêmes
noms de propriétés qu'aujourd'hui.

```csharp
public enum FieldKind { Bool, Number, Text, Date }                  // ValidateSet de New-Field
public enum Status { Neutral, Ok, Warn, Error }                     // et leur RANG compte : voir l'invariant plus bas
public enum Scope { Machine, User, Mixed }
public enum ActionKind { Immediate, Confirm, Manual, Dialog }
public enum ActionSeverity { Neutral, Info, Fix }
public enum ActionRights { All, Admin }                             // @rights: des 59 actions
public enum ActionExecution { Server, Session }                     // @execution: -- voir le defaut nomme en §12

public sealed record Field(string Key, string Label, object? Value, FieldKind Kind) {
    public string? Unit { get; init; }
    public Status Status { get; init; } = Status.Neutral;
    public string? Help { get; init; }
    public string? FixAction { get; init; }                         // l'id d'une action qui repare CE champ
    public string? Guide { get; init; }
    public FieldTable? Table { get; init; }                         // @{ columns; rows }
    public FieldTree? Tree { get; init; }                           // @{ n; path; size; pct; k } -- D60
    public OperationProgress? Progress { get; init; }               // seulement pendant qu'une operation tourne
    public string? Reason { get; init; }                            // une ligne, reprise telle quelle dans la notification
    public Scope? Scope { get; init; }
    public string? Identity { get; init; }                          // l'identite du FAIT, jamais affichee -- voir §12
}

public sealed record FieldTable(string[] Columns, string[][] Rows);
public sealed record FieldTree(string N, string? Path, string? Size, string? Pct, FieldTree[] K);
public sealed record OperationProgress(string? Phase, double? Percent, int? Index, int? Total, string? Title,
                                       double? ItemPercent, long? BytesDone, long? BytesTotal, DateTimeOffset? Since);

public sealed record CardAction(string Id, string Label) {
    public string? Module { get; init; }
    public bool Confirm { get; init; }
    public bool ConfirmTwice { get; init; }
    public string? Help { get; init; }
    public ActionKind Kind { get; init; } = ActionKind.Immediate;
    public ActionSeverity Severity { get; init; } = ActionSeverity.Neutral;
    public string? BusyLabel { get; init; }
}

public sealed record Card(string Id, string Theme, string Label, Status Status, Scope Scope) {
    public IReadOnlyList<Field> Fields { get; init; } = [];
    public IReadOnlyList<CardAction> Actions { get; init; } = [];
    public string? Mode { get; init; }                               // un CONTEXTE durable, ni alerte ni occupation
    public bool Busy { get; init; }
    public string? BusyAction { get; init; }                         // laquelle travaille, sinon le panneau anime tout
    public IReadOnlyList<string> BusyResources { get; init; } = [];
}
```

**L'invariant à porter dans le constructeur, pas dans une convention** : `lib/contract.ps1` borne le statut d'une carte
au pire de ses champs, les champs `neutral` ne bornant rien. Une carte rouge sans ligne rouge est une contradiction que
l'utilisateur voit. En C#, `Card` calcule son statut, et personne ne peut l'oublier.

---

## 4. Le socle : `Vigie.Foundation`

Les 18 pièces `floor` et les 5 fichiers de `scripts/lib/`. Un service par sujet, injecté.

| Type | Vient de | Ce qu'il porte |
|---|---|---|
| `IVigiePaths` | `paths` | l'arbre : racine du produit, `var/`, cache, journal, secrets, données machine |
| `IVigieLog` | `log` | le journal d'état, le format de ligne, les niveaux ; **une ligne par fait, jamais muette** |
| `IStateStore` | `store`, `var` | lire/écrire un état JSON, atomiquement — les 26 fichiers nommés passent par là |
| `IFormatter` | `format`, `naming` | tailles, durées, noms d'application lisibles — avec le **mémo** gagné le 01/12 |
| `IProcessRunner` | `native` (`Invoke-Native`) | erreur **et** sortie **et** code de retour : la règle du projet, imposée par le type de retour |
| `ILockKeeper` | `lock` | les verrous par sonde et le single-flight |
| `IRegistry` | `property` | lecture/écriture registre, typée |
| `IWinAcl` | `win-acl` | les ACL, dont le verrou de Windows Update |
| `IWinTasks` | `win-tasks` | les tâches planifiées — l'inventaire en compte **9 pièces** qui y touchent |
| `IWinAccounts` | `win-accounts` | comptes, sessions Windows (P/Invoke `wtsapi32`), SID |
| `IElevation` | `elevation`, `privileges` | suis-je élevé, demander une élévation, la fenêtre qui l'explique |
| `IClock` | **\[neuf\]** | `UtcNow` **et** `ActiveMilliseconds` : le temps éveillé, parce qu'un `Stopwatch` compte le sommeil (**S22**) |
| `IMachineConfig` | `config` | les réglages de machine, `machine.psd1` et ses équivalents |
| `ISystemMetrics` | `scripts/lib/system-metrics.ps1` | charge processeur et mémoire |
| `ITcpPorts` | `scripts/lib/tcp-ports.ps1` | qui écoute sur un port |
| `IFileLocks` | `scripts/lib/file-locks.ps1` | qui tient un fichier (Restart Manager) |
| `IAccountSecret` | `scripts/lib/account-secret.ps1` | le secret d'un compte, ses droits, sa relecture méfiante |
| `IConsoleUi` | `scripts/lib/console-ui.ps1` | **reste en PowerShell** : c'est l'outillage, pas le produit |

**`IClock` est neuf et obligatoire.** Il n'existe pas comme pièce aujourd'hui (`Get-ActiveMilliseconds` vit dans
`timing`), mais en faire un service dès le départ est ce qui empêche de redécouvrir S22 dans six mois : `Stopwatch` a
exactement le même défaut en C#.

---

## 5. Les sujets : `Vigie.Subjects`

Les 45 pièces `subject`, regroupées par domaine. Chacune devient un service avec ses méthodes nommées — les 377
fonctions de l'inventaire donnent la liste exacte, pièce par pièce.

| Service | Pièces d'origine | Fonctions |
|---|---|---|
| `IAccountService` | `accounts`, `win-accounts`, `sessions`, `requester` | 17 + les sessions Windows |
| `IDiskService` | `disk-tree`, `retention` | le parcours par niveau, la rétention |
| `IHardwareService` | `hardware`, `power`, `measures`, `measure-catalog`, `series` | la fiche matériel, les mesures, l'historique |
| `IGamingService` | `games` | détection de jeu, palmarès, sessions |
| `IUpdateService` | `updates`, `update-audit`, `win-tasks` | Windows Update, le verrou, l'audit |
| `ISecurityService` | `device-guard`, `rights`, `privileges` | VBS/HVCI, les droits d'une action |
| `IPackageService` | `packages` | winget, choco, pip |
| `INetworkService` | `ports` | ports, DNS, IP publique |
| `IDeploymentService` | `deployment`, `service-clone`, `install-copy`, `version`, `git` | la chaîne de mise à jour |
| `IOperationService` | `operations`, `action-resources`, `audit` | les opérations, les ressources tenues, le journal d'audit |
| `IProbeService` | `probes`, `probe-cache`, `probe-file`, `probe-run`, `state` | le calcul d'une sonde et son cache |
| `IScheduler` | `scheduler`, `modes`, `watches`, `watch-engine`, `residents` | l'ordonnanceur, les modes, les sentinelles |
| `IClientAppService` | `client-app`, `server-process`, `tasks`, `task-ailment` | les apps clientes, les processus, les tâches malades |
| `INotificationService` | `notifications` | les notifications de bureau |
| `ISettingsService` | `settings`, `panel`, `stage`, `footprint`, `card-shape`, `contract` | réglages, panneau, forme des cartes |

---

## 6. Le déclaratif : les sept sections, en types

Aujourd'hui `module.psd1`, lu à l'exécution. En C#, deux voies — et **c'est une décision ouverte** (§13) :

```csharp
[VigieModule("system", Theme = "system", Label = "Système")]
public sealed class SystemModule : IVigieModule {
    public ModuleConfig Config => new() {                            // section Config
        ["DiskWarnGb"] = 60, ["DiskScanDepth"] = 3, ["DiskScanTop"] = 10,
        ["DiskTreeMemoryMinutes"] = 60, ["PanelAbsentMinutes"] = 10, /* … */
    };
    public IReadOnlyList<ParameterDeclaration> Parameters => [ /* section Parameters, 7 entrées */ ];
    public IReadOnlyList<RefreshDeclaration>   Refresh    => [ /* section Refresh, intervalles PAR MODE */ ];
    public IReadOnlyList<ModeDeclaration>      Modes      => [ /* calm, absent */ ];
    public IReadOnlyList<WatchDeclaration>     Sentinels  => [ /* section Sentinels */ ];
    public IReadOnlyList<NotificationDeclaration> Notifications => [ /* section Notifications */ ];
    public IReadOnlyList<ResidentDeclaration>  Residents  => [ /* section Residents */ ];
}

public sealed record RefreshDeclaration(string Key, string Probe) {
    public IReadOnlyList<string> Cards { get; init; } = [];
    // L'INTERVALLE PAR MODE, et l'ORDRE DES MODES COMPTE : le premier mode actif qui declare un intervalle
    // l'emporte, dans l'ordre de declaration. `game` avant `absent` -- une partie n'est jamais le moment
    // de relacher une cadence.
    public IReadOnlyDictionary<string, int> Seconds { get; init; } = new Dictionary<string, int>();
    public int MaxSeconds { get; init; }
}

public sealed record ModeDeclaration(string Key, string Label) {
    public string? Sentinel { get; init; }                           // lu dans la memoire de veille
    public Type? Evaluator { get; init; }                            // remplace `Script = '....mode.ps1'`
    public IReadOnlyList<string> Off { get; init; } = [];            // les valeurs qui signifient "inactif"
}
```

**Ce que ce passage en types règle, et qui est un vrai défaut aujourd'hui** : une section mal orthographiée dans un
`module.psd1` est ignorée en silence. Le compilateur, lui, refuse.

---

## 7. Les 59 actions

Une interface, une classe par action, les métadonnées en attribut — là où elles sont aujourd'hui dans un commentaire
lu par une expression régulière.

```csharp
public interface IVigieAction {
    Task<ActionResult> RunAsync(ActionRequest request, CancellationToken token);
}

public sealed record ActionResult(string Message) {
    public bool Ok { get; init; } = true;
    public IReadOnlyList<string> Invalidate { get; init; } = [];     // result.invalidate = @('x.probe.ps1')
    public string? Ui { get; init; }                                 // result.ui = 'disk-tree' : le panneau intercepte
    public IReadOnlyDictionary<string, object?> Data { get; init; } = new Dictionary<string, object?>();
}

[VigieAction("disk-tree", Rights = ActionRights.All, Execution = ActionExecution.Server,
             Label = "Explorer l'arborescence", Kind = ActionKind.Dialog, Severity = ActionSeverity.Info)]
public sealed class DiskTreeAction(IDiskService disk) : IVigieAction { /* … */ }
```

**Le contrat devient un type.** Le dépôt note qu'une action qui rend autre chose que `@{ message; result }` est
silencieusement ignorée : avec `Task<ActionResult>`, ce défaut n'existe plus.

Répartition réelle, comptée sur les 59 fichiers : **22 actions `admin`** et **37 `all`** ; côté portée, **20 déclarent
`session`**, **4 déclarent `serveur`**, et **35 ne déclarent rien** et prennent le défaut du produit, qui est
`serveur`. Les 20 `session` restent un sujet à part : elles ouvrent des fenêtres, des réglages Windows, des interfaces
de gestionnaires de paquets. Elles vont dans `Vigie.Client`, pas dans `Vigie.Server`.

**En C#, les 35 silencieuses deviennent explicites** : `ActionExecution.Server` est la valeur par défaut d'une
propriété, écrite une fois dans le type, et chaque action porte sa portée dans son attribut — lisible sans connaître
le défaut du lecteur.

---

## 8. Les 19 sondes

```csharp
public interface IVigieProbe {
    Task<IReadOnlyList<Card>> ComputeAsync(ProbeContext context, CancellationToken token);
}
```

Une sonde rend **une ou plusieurs** cartes — c'est déjà la règle (« retourne 1 module OU un tableau de modules »), et
`IReadOnlyList<Card>` l'impose sans cas particulier. `ProbeContext` porte le compte demandeur, le journal, l'horloge et
les réglages du module : ce que les sondes vont chercher aujourd'hui par des fonctions globales.

---

## 9. L'ordonnanceur, les modes, les sentinelles, les résidents

```csharp
public sealed class RefreshScheduler(IClock clock, IProbeService probes, IModeService modes, ILockKeeper locks)
    : BackgroundService {
    // Minuteur de 30 s (PeriodicTimer), intervalle par mode, jamais deux fois le meme calcul, parallelisme borne
    // par RefreshMaxParallel (3 par defaut, 0 = sans limite), echec reporte avec un delai qui DOUBLE (60 s -> 3 600 s),
    // calcul trop long journalise et montre SANS JAMAIS etre arrete, plafond dur de taches de fond (D126) qui REFUSE
    // au-dela de 8.
}
```

Ce qui change vraiment : les 8 ouvriers **disparaissent en tant que processus**. Ils existent aujourd'hui parce qu'un
calcul long bloquerait le serveur PowerShell ; une `Task` ne bloque rien. Gain mesuré le 01/12 : chaque ouvrier payait
0,9 à 1,8 s de chargement de bibliothèque avant de commencer.

**Sauf un.** Le résident et les actions `session` tournent **dans la session d'une personne**, pas dans le service :
ils restent des processus séparés, donc un deuxième exécutable. Ce n'est pas un défaut à corriger, c'est la nature de
la chose — une icône de notification vit dans la session de son propriétaire.

---

## 10. L'état sur disque : 26 fichiers, un magasin typé

L'inventaire les nomme tous. Aujourd'hui chacun est lu avec `ConvertFrom-Json` et des propriétés dynamiques ; en C#,
un enregistrement par fichier et une seule porte :

```csharp
public interface IStateStore {
    Task<T?> ReadAsync<T>(StateFile file, CancellationToken token) where T : class;
    Task WriteAsync<T>(StateFile file, T value, CancellationToken token) where T : class;
    Task UpdateAsync<T>(StateFile file, Func<T, T> change, CancellationToken token) where T : class;
}
```

**Deux leçons de cette semaine à porter dans le type, pas dans la discipline** :

1. **Un état daté porte des ticks UTC, jamais une date formatée.** `ToString('s')` ne porte pas de fuseau, et la
   relecture le prend pour une heure locale. Trouvé le 01/12 dans `diskscan-levels.json`, où la date n'était de toute
   façon jamais relue. `DateTimeOffset` réglerait les deux.
2. **Un cache qui porte une date doit la LIRE.** Trois caches sur les 26 portaient `at` sans jamais s'en servir.

---

## 11. Le serveur et le déploiement côte à côte

Les 18 routes d'API deviennent des endpoints Minimal API, les 4 routes de page servent des fichiers statiques — le
panneau (25 modules ES, 3 045 lignes) ne change pas d'une ligne. Le middleware `security` devient un vrai middleware :
cookie de session **ou** jeton Bearer, anti-CSRF par l'origine, liste blanche d'actions, confinement des chemins.

**Le déploiement, qui n'est pas un risque mais un procédé.** Installation côte à côte :

```
C:\Program Files\Sowapps\Vigie\
    versions\1.1.7+318\          <- la version qui tourne
    versions\1.1.8+319\          <- posee, verifiee, pas encore active
    current  ->  versions\...    <- jonction NTFS, c'est ELLE que la tache planifiee lance
    data\                        <- en dehors des versions : reglages, etat, journal
```

1. La nouvelle version est posée **complète** dans son propre dossier, et **vérifiée** avant qu'on touche à quoi que ce
   soit : empreinte des fichiers, et le binaire répond à un `--selftest` qui ne sert rien sur le port.
2. Arrêt du service.
3. Bascule de la jonction `current` — opération atomique, et c'est le seul instant où le produit n'est pas disponible.
4. Démarrage, puis attente de `/api/v1/health`. **Pas de réponse dans le délai : la jonction est retournée sur la
   version précédente**, qui n'a jamais été touchée, et on redémarre.
5. Les N dernières versions restent sur le disque ; au-delà, élaguées.

C'est plus sûr que ce que fait Vigie aujourd'hui : `install.ps1` arrête, **copie par-dessus**, puis redémarre — une
copie qui échoue après l'arrêt laisse la machine sans serveur, et il n'y a rien à retourner.

---

## 12. Ce que cette conception a trouvé dans l'existant

**Un seul défaut dans l'existant, et il est mineur** — et quatre erreurs de ma part, dont une que j'ai failli livrer
comme un défaut du produit. C'est l'argument pour l'outil, et la raison de ce paragraphe.

### Dans l'existant

1. **Un identifiant français dans un en-tête : `@execution: serveur`.** `lib/rights.ps1:44` ne reconnaît que `session`
   ou `serveur`, et le projet impose l'anglais pour tout identifiant — `check-naming` tient un plafond zéro, mais ne
   regarde pas les **valeurs** écrites dans un commentaire, donc il ne l'a jamais vu. Quatre actions l'écrivent, 35
   prennent le défaut. Aucun effet aujourd'hui ; c'est une incohérence, pas un bogue.

### Mes erreurs, trouvées par l'outil

2. **J'ai failli annoncer un défaut qui n'existe pas.** Mon extracteur affichait `execution=server` pour les actions
   sans en-tête, parce que *j'avais écrit ce défaut dans l'extracteur*. J'en ai conclu que « 55 actions écrivent
   `server`, que le lecteur ne reconnaît pas » — un défaut grave, et entièrement imaginaire : aucune action n'écrit
   `server`. Vérifié en comptant les orthographes une par une. **Un inventaire rapporte ce qui est écrit ; le défaut
   appartient au lecteur, pas à l'inventaire** — l'extracteur dit maintenant `(absent)`.
3. **22 admin / 37 all, 20 session / 4 serveur / 35 absents** : j'avais d'abord écrit 13/46 et 23/36 dans ce document,
   de tête, sans compter. Corrigé après comptage.
4. **377 fonctions, pas 387.** Le chiffre de 387 circule dans les commentaires du dépôt (`lib/pieces.ps1`) et je l'ai
   repris dans l'étude du 01/12 sans le vérifier.
5. **4 routes manquées, puis retrouvées** : les routes de page (`/`, `/rapport`, `/report`, `/favicon.ico`) sont écrites
   avec des guillemets simples, les 18 routes d'API avec des doubles, et mon motif ne lisait que les doubles. Une
   conception fondée sur cette première extraction aurait livré un serveur sans page d'accueil.
6. **`@uses:` vide se lisait comme `<#`** : `\s*` avale le retour à la ligne et la capture prend la ligne suivante.
   `lib/pieces.ps1` écrit `[^\S\r\n]*` précisément pour ça — le dépôt connaissait le piège, mon outil non.

---

## 13. Ce qui reste à décider

Dans l'ordre où ça bloque :

1. **La stratégie** (étude du 01/12, §8) — question posée, pas encore tranchée.
2. **Le déclaratif** : les sept sections restent-elles des fichiers lus à l'exécution, ou deviennent-elles du code
   compilé ? Les fichiers gardent l'ajout d'un module sans recompilation ; le code gagne la vérification. Les deux
   sont écrits en §6.
3. **La forme du runtime** : `self-contained` (~70 Mo, aucune dépendance) ou `framework-dependent` (~1 Mo, un runtime
   à installer). L'AOT est à écarter tant que le déclaratif passe par la réflexion.
4. **La signature du binaire** : un certificat de signature de code, ou assumer SmartScreen sur un exécutable non signé
   lancé par une tâche `RunLevel Highest`.

**Et une chose à ne pas décider : rien ne commence avant que la 1 soit tranchée.** Chacune des trois autres change
l'ordre de marche.
