# CORE-OPERATIONS — l'inventaire des opérations, tel qu'il est

Cible : [../targeting/operations.md](../targeting/operations.md). Arbitrages : **D82**, **D95**. Sujet ouvert :
**S14**.

Relevé du 13/09/2026, fait dans le code. Ce que l'inventaire doit porter et comment il sert : `../targeting/operations.md`,
section « L'inventaire ».

**Tenu par `scripts/dev/check-operations.ps1`**, qui dit lui-même ce qu'il compare et ce qu'il ne voit pas.

## Les fonctions de lancement

Toutes dans `apps/backend-pode/lib/common.ps1`.

| Fonction | Ce qu'elle lance | Protocole |
|---|---|---|
| `Start-Operation` | le veilleur `workers/watched-action.worker.ps1`, qui lance un worker PowerShell ou un programme externe, attend sa fin et écrit le résultat ; la marque d'occupation est posée avant la réponse de l'action | **le protocole commun** |
| `Start-DetachedAction` | un worker PowerShell détaché, sans attente ni compte rendu ; réservé au recalcul d'une sonde périmée | **hors protocole, et c'est raisonné** : ses deux appelants recalculent une sonde — l'ordonnanceur et le rattrapage en requête. Les faire passer par `Start-Operation` poserait une marque à chaque recalcul de carte, donc en permanence. L'échec, lui, n'est pas muet : il est compté par l'ordonnanceur et remonte sur la fraîcheur de la carte (**S16**). Exemption déclarée dans `check-operations.ps1` |
| `Start-PkgJob` | `workers/pkg-job.worker.ps1`, par `Start-Operation` | **le protocole commun** |
| `Start-ServerRelauncher` | un relanceur détaché qui arrête le serveur et le redémarre par sa tâche | **hors protocole** |
| `Start-ChildProcess` | un processus avec ses arguments cités par l'outil (**D116**) | sans objet : lancement synchrone |
| `Invoke-Native` | un exécutable attendu, sortie et code relevés | sans objet : lancement synchrone |

## Les actions

Déclenchées par `POST /actions`, exécutées par `Invoke-ActionById`, qui applique les droits et le verrou de ressources
puis trace l'audit. Fichiers : `apps/backend-pode/actions/<action>.action.ps1`. Les ressources réservées sont déclarées
dans `lib/common.ps1`, table `RessourcesParAction`.

Colonnes : **S'exécute** dit où tourne le code, `serveur` ou `session` du demandeur (`# @execution`). **Mode** suit la
définition de `../targeting/operations.md`, section « Ce qu'est une opération ».

| Action | Proposée par | Droits | S'exécute | Mode | Lancement | Protocole |
|---|---|---|---|---|---|---|
| `accounts-details` | `accounts.probe.ps1`, `scripts/dev/ask-vigie.ps1` | admin | serveur | synchrone | lecture directe | sans objet |
| `accounts-refresh` | `accounts.probe.ps1` | tous | serveur | synchrone | lecture directe | sans objet |
| `diag-account-logs` | `scripts/vigie-diag-account.ps1` | admin | serveur | synchrone | copie de journaux | sans objet |
| `diag-measure` | `scripts/dev/ask-vigie.ps1` | admin | serveur | synchrone | lecture directe | sans objet |
| `diag-stage-timing` | `scripts/dev/ask-vigie.ps1`, Paramètres > Débogage | admin | serveur | synchrone | écriture d'un réglage | sans objet |
| `disk-analyze` | `disk.probe.ps1` | tous | serveur | asynchrone | `Start-Operation`, `workers/disk-scan.worker.ps1` | commun |
| `disk-analyze-stop` | `disk.probe.ps1` | tous | serveur | synchrone | drapeau relu par le worker | sans objet |
| `disk-cleanup` | `disk.probe.ps1` | tous | session | synchrone | `Start-Process` | sans objet |
| `wsl-usage` | `disk.probe.ps1` (par le cache) | tous | session | synchrone | `wsl.exe df` sur les distributions DEJA en marche | sans objet |
| `probe-refresh` | aucune carte (outil de maintenance) | admin | serveur | synchrone | marque le cache d'une sonde à recalculer (`Remove-ProbeCache`), entrées par compte comprises, et prévient l'ordonnanceur ; ne calcule rien | sans objet |
| `pkg-updates` | `pkg-<gestionnaire>` (par le worker) | tous | session | synchrone côté session, portée par une opération asynchrone côté serveur | interroge ou met à jour UN gestionnaire dans la session du compte ; l'app serveur ne peut pas exécuter winget (paquet MSIX, accès refusé) | sans objet |
| `pkg-inventory` | `packages.probe.ps1` (par le cache) | tous | session | synchrone | résout chaque gestionnaire du catalogue dans la session du compte et lit sa version ; un gestionnaire installé dans un profil est invisible depuis le compte de service | sans objet |
| `disk-tree` | `disk.probe.ps1`, `index.html` | tous | serveur | synchrone | lecture de cache | sans objet |
| `net-adapter-restart` | `net.probe.ps1` | admin | serveur | synchrone | `Disable-NetAdapter` puis `Enable-NetAdapter` sur l'adaptateur qui porte la route par défaut, et attend que la sortie soit revenue ; la réactivation est dans un `finally`, l'adaptateur ne reste jamais éteint | sans objet |
| `net-dns-flush` | `net.probe.ps1` | admin | serveur | synchrone | `Invoke-Native` | sans objet |
| `net-publicip` | `net.probe.ps1` | tous | serveur | synchrone | appel HTTP | sans objet |
| `net-speedtest` | `net.probe.ps1` | tous | serveur | synchrone | appels HTTP, la réponse attend la mesure | sans objet |
| `open-device-manager` | `gaming.probe.ps1` | tous | session | synchrone | `Start-ChildProcess` | sans objet |
| `open-event-viewer` | `events.probe.ps1` | tous | session | synchrone | `Start-Process` | sans objet |
| `game-recap` | `gaming.probe.ps1`, `index.html` | tous | serveur | synchrone | lecture de `var/history/game-sessions.jsonl` | sans objet |
| `game-sessions` | `gaming.probe.ps1`, `index.html` | tous | serveur | synchrone | lecture de `var/history/game-sessions.jsonl` | sans objet |
| `notify-test` | `vigie.probe.ps1` | tous | session | synchrone | `Show-VigieNotification` | sans objet |
| `open-folder` | `history.probe.ps1` | tous | session | synchrone | `Start-ChildProcess` | sans objet |
| `open-gaming-settings` | `gaming.probe.ps1` | tous | session | synchrone | `Start-Process` | sans objet |
| `open-logs` | `vigie.probe.ps1` | tous | session | synchrone | `Start-ChildProcess` | sans objet |
| `open-network-settings` | `net.probe.ps1` | tous | session | synchrone | `Start-Process` | sans objet |
| `open-power-options` | `gaming.probe.ps1`, `power.probe.ps1` | tous | session | synchrone | `Start-Process` | sans objet |
| `open-scan-folder` | `index.html` | tous | session | synchrone | `Start-ChildProcess` | sans objet |
| `open-security-settings` | `defender.probe.ps1`, `firewall.probe.ps1` | tous | session | synchrone | `Start-Process` | sans objet |
| `open-storage-settings` | `disk.probe.ps1` | tous | session | synchrone | `Start-Process` | sans objet |
| `open-task-manager` | `gaming.probe.ps1`, `perf.probe.ps1` | tous | session | synchrone | `Start-Process` | sans objet |
| `open-users-settings` | `accounts.probe.ps1` | tous | serveur | synchrone | aucun : l'interface ouvre elle-même le panneau | sans objet |
| `open-windows-update` | `pending.probe.ps1` | tous | session | synchrone | `Start-Process` | sans objet |
| `perf-counters-rebuild` | `gaming.probe.ps1` | admin | serveur | synchrone | `Invoke-Native` | sans objet |
| `pkg-check-updates` | `packages.probe.ps1` | tous | serveur | asynchrone | `Start-PkgJob`, `workers/pkg-job.worker.ps1` | commun |
| `pkg-list-updates` | `packages.probe.ps1` | tous | serveur | synchrone | lecture de cache | sans objet |
| `pkg-open-gui` | `packages.probe.ps1` | tous | session | synchrone | `Start-Process` | sans objet |
| `pkg-upgrade` | dialogue ouvert par `pkg-list-updates` | admin | serveur | asynchrone | `Start-PkgJob`, `workers/pkg-job.worker.ps1` | commun |
| `pwsh-install-machine` | `deployment.probe.ps1` | admin | serveur | asynchrone | `Start-Operation` | commun |
| `repair-tasks` | `deployment.probe.ps1` | admin | serveur | synchrone | `Repair-VigieTasks` | sans objet |
| `run-audit` | `lock.probe.ps1` | tous | serveur | synchrone | `Invoke-UpdateAudit` | sans objet |
| `server-restart` | `vigie.probe.ps1`, `apps/client/client.ps1`, `scripts/client.ps1` | tous | serveur | asynchrone | `Start-ServerRelauncher` | **hors protocole**, exception arbitrée le 13/09 |
| `service-account-repair` | appel direct par l'API, `scripts/dev/ask-vigie.ps1` | admin | serveur | asynchrone | `Start-Operation` | commun |
| `service-clone-repair` | appel direct par l'API, `scripts/dev/ask-vigie.ps1` | admin | serveur | asynchrone | `Start-Operation`, `workers/service-clone.worker.ps1` | commun |
| `service-clone-reset` | appel direct par l'API, `scripts/dev/ask-vigie.ps1` | admin | serveur | asynchrone | `Start-Operation`, `workers/service-clone.worker.ps1` | commun |
| `service-data-reset` | appel direct par l'API, `scripts/dev/ask-vigie.ps1` | admin | serveur | synchrone | suppression du contenu de `var/cache` ou `var/history` | sans objet |
| `system-restart` | `os.probe.ps1`, `vbs.probe.ps1`, `pending.probe.ps1` | tous | serveur | synchrone | `Invoke-Native` sur `shutdown.exe`, redémarrage différé et annulable | sans objet |
| `system-restart-cancel` | `os.probe.ps1`, `vbs.probe.ps1`, `pending.probe.ps1` | tous | serveur | synchrone | `Invoke-Native` sur `shutdown.exe` | sans objet |
| `tag-version` | appel direct par l'API, `scripts/dev/ask-vigie.ps1`, à la publication d'une version stable validée (**D123**) | admin | session | synchrone | `Invoke-Git` | sans objet |
| `toggle-hvci` | `vbs.probe.ps1` | admin | serveur | synchrone | `Invoke-DeviceGuardToggle` | sans objet |
| `toggle-vbs` | `vbs.probe.ps1` | admin | serveur | synchrone | `Invoke-DeviceGuardToggle` | sans objet |
| `update-mode-off` | `lock.probe.ps1` | admin | serveur | synchrone | `Set-UpdateLock`, puis relecture | sans objet |
| `update-mode-on` | `lock.probe.ps1` | admin | serveur | synchrone | `Set-UpdateLock`, puis relecture | sans objet |
| `vigie-update` | `deployment.probe.ps1`, `scripts/dev/ask-vigie.ps1` | admin | serveur | asynchrone | `Start-Operation` | commun |
| `wsl-network-fix` | `wsl.probe.ps1` | tous | session | synchrone | `Repair-WslNetwork` (lib/wsl.ps1) : relance `eth0` en root dans la distribution, puis réécrit la route depuis la passerelle de Windows ; n'est proposée que si WSL accorde root | sans objet |
| `wsl-restart` | `wsl.probe.ps1` | tous | serveur | synchrone | `Start-Job` borné par un délai | sans objet |
| `wsl-shutdown` | `wsl.probe.ps1` | tous | serveur | synchrone | `Start-Job` borné par un délai | sans objet |
| `wsl-start` | `wsl.probe.ps1` | tous | serveur | synchrone | `Start-Job` borné par un délai | sans objet |
| `wu-install` | dialogue ouvert par `wu-list-pending` | admin | serveur | asynchrone | `Start-Operation`, `workers/wu-install.worker.ps1` | commun |
| `wu-list-pending` | `pending.probe.ps1` | tous | serveur | synchrone | `Get-PendingUpdateList` | sans objet |
| `wu-scan` | `pending.probe.ps1` | admin | serveur | asynchrone | `Start-Operation`, `workers/wu-scan.worker.ps1` | commun |

L'inventaire ne dit pas combien de temps prend une opération synchrone : aucune n'a été mesurée.

## Les écritures par l'API

Routes de `apps/backend-pode/server.ps1` qui modifient quelque chose. Toutes synchrones.

| Route | Ce qu'elle modifie |
|---|---|
| `POST /session/ticket` | échange le secret d'un compte contre un ticket de session à usage unique |
| `POST /units/:id` | active ou désactive un module |
| `POST /anonymous-access` | le mode d'affichage sans compte, pour tout l'ordinateur ; administrateur élevé |
| `POST /users/:name` | active ou désactive Vigie pour un compte, par `Set-VigieAccountEnabled`, qui écrit sa tâche de démarrage |
| `POST /parameters/:unit` | les réglages d'une unité |
| `POST /notifications` | ce que chaque module notifie |
| `POST /actions` | toutes les actions ci-dessus |

## Une commande du système peut porter une échéance

Depuis le **26/10**, lancer une commande du système accepte un délai : ce qui le dépasse est **tué, avec ses
enfants**, et l'expiration est dite (`TimedOut`, code `-1`) au lieu de laisser un blanc. Sans délai, la route est
inchangée — une trentaine d'appelants s'y appuient et aucun n'a bougé.

C'est ce qui manquait pour interroger WSL : la sonde refusait de l'appeler, avec raison, parce qu'un appel figé
aurait gardé la tâche de fond qui la calcule, sa place parmi les huit, et la fraîcheur de la carte. Avec une
échéance, être patient devient un choix.

## Une opération se marque là où elle tourne, et la lecture rassemble

Depuis le **24/10**, le protocole est **un seul geste**, `Invoke-MarkedTask` : marque avant, mesure, retrait,
résultat écrit. Les cinq étapes étaient recopiées à la main partout où le protocole était respecté — et
simplement **absentes** là où personne ne les avait écrites.

Une opération qui tourne dans la session d'un compte écrit sa marque dans **le `var/` de ce compte** (D65), parce
que c'est là qu'elle est chez elle. Les trois lectures du protocole — `Get-RunningOperations`,
`Get-RecentOperationResults`, `Get-HeldResources` — parcourent donc **toutes les racines** : la nôtre, puis celle
de chaque compte activé, par `Get-OperationVarRoots`. Lire le profil d'un autre compte demande l'élévation, que
l'app serveur a ; sans elle on ne trouve rien là-bas et la réponse est ce qui est visible, jamais un refus
présenté comme « rien ne tourne ».

Chaque ligne de `/operations` porte désormais le **compte** dans lequel l'opération tourne, vide quand c'est la
nôtre : deux comptes peuvent relever leurs paquets à la même seconde, et le lecteur ne doit pas les confondre.

**Dans le `var/` d'un autre compte on ne conclut ni n'efface** : une marque dont le processus a disparu n'est plus
rapportée, mais le résultat reste à son propriétaire à écrire.

## Les tâches de veille de l'app serveur

Depuis le **07/10**, chacune est **entourée** par `Invoke-WatchTask` — qui depuis le 24/10 n'est qu'un appel à
`Invoke-MarkedTask` —, et tout le tour par `Invoke-WatchCycle` : une
marque sous le module réservé `veille`, un plafond déclaré, et un résultat écrit quand il est dépassé. La marque
n'est **publiée** par `/operations` qu'au-delà du plafond — un tour revient toutes les trente secondes, l'afficher
à chaque fois ne dirait rien. Le retard est constaté **par la lecture**, pas par la minuterie : une tâche bloquée
bloque la minuterie avec elle.

La carte « Processus de Vigie » porte la ligne « Tâches de veille », et le module déclare la notification
`watch-stalled` : une tâche bloquée remonte donc à l'utilisateur.

| Opération | Où | Déclenchement | Erreurs |
|---|---|---|---|
| minuteur `vigie-watch` | `server.ps1` | toutes les **30 s**, suspendu pendant une installation | journal `state` |
| passe des résidents | `Invoke-ResidentPass`, `Start-Resident` ; résident `probes/gaming/game.resident.ps1` | chaque passe du minuteur | état du résident, relu par `Get-ResidentHealth` |
| passe des sentinelles | `Invoke-WatchPass` ; sentinelles `gaming/game`, `gaming/game-battery`, `network/internet` à 60 s, `system/power` à 30 s | chaque passe du minuteur | journal `state` |
| identité des notifications | `Set-VigieToastIdentity` | chaque passe du minuteur | ignorées |
| passe de l'ordonnanceur | `Invoke-RefreshPass` ; calculs déclarés en `Refresh` dans chaque `module.psd1`, intervalle par mode, lancement asynchrone sur `workers/refresh.worker.ps1`, `RefreshMaxParallel` de front (3 par défaut) | chaque passe du minuteur | journal `state`, `var/run/refresh.json`, `var/history/refresh-long.jsonl` |
| analyse du disque sans qu'on la demande | `Invoke-DiskWatch` ; lance l'opération `disk-analyze` (worker `disk-scan.worker.ps1`) quand l'espace libre a chuté de `AutoScanDropGb` sur `AutoScanMinHours`, au plus une fois par fenêtre, jamais si un mode est actif | chaque passe du minuteur | journal `state`, `var/cache/disk-watch.json` |
| surveillance des app clientes | `Update-ClientWatch` ; relance la tâche d'une app cliente absente, jamais si son processus vit | chaque passe du minuteur | journal `state`, `var/history/client-vanished.jsonl` |
| recalcul d'une sonde périmée | `Get-State`, puis `Start-DetachedAction` sur `workers/state-refresh.worker.ps1` ; une seule à la fois, par mutex | un affichage qui trouve une sonde périmée | ignorées au lancement, **hors protocole** |
| réparation des tâches au démarrage | `start.ps1`, `Repair-VigieTasks` | démarrage du serveur | journal |
| la porte du serveur | `Invoke-ServerDoorWatch`, qui relance par `Start-ServerRelauncher` | chaque passe du minuteur, relance après **deux silences** et au plus une fois par dix minutes | journal `state`, résultat publié sous `vigie-self` |
| tâche cliente | `Invoke-ClientTask` | une action `@execution: session` | compte rendu `.done.json`, écrit même en cas d'échec, **et depuis le 24/10 une marque et un résultat sous protocole**, écrits dans le `var/` du compte qui l'exécute |

## Les passes de l'app cliente

Toutes dans `apps/client/client.ps1`.

| Opération | Déclenchement | Ce qu'elle fait |
|---|---|---|
| sondage de l'état | toutes les 8 s | `/health` puis `/state`, et les notifications de bureau qui en sortent |
| exécution des tâches clientes | toutes les secondes | lance `actions/<type>.action.ps1` dans la session et écrit le compte rendu |
| guetteur d'adresse réseau | toutes les secondes | périme la sonde réseau quand l'adresse change |
| demande de relance du serveur | menu de l'icône | `POST /actions` avec `server-restart` |

## L'installation et les scripts

La séquence d'installation et de mise à jour est décrite dans [update-chain.md](update-chain.md) et
[../targeting/install-update.md](../targeting/install-update.md), la désinstallation dans
[../targeting/uninstall.md](../targeting/uninstall.md). Ce qui suit dit seulement où chaque opération vit.

| Script | Opération |
|---|---|
| `scripts/install.ps1` | installe ou met à jour ; arrête et relance les apps clientes (`Stop-ClientTasks`, `Start-ClientTasks`), active les comptes, fait poser le tag par une tâche cliente |
| `scripts/uninstall.ps1` | désinstalle ; arrête les apps clientes |
| `scripts/install-autostart.ps1`, `install-autostart.cmd`, `install-autostart.vbs` | enregistre la tâche de démarrage de l'app cliente |
| `scripts/uninstall-autostart.ps1` | retire cette tâche |
| `scripts/uninstall-legacy.ps1` | retire les vestiges d'avant le nom Vigie |
| `scripts/vigie-accounts.ps1` | active ou désactive Vigie pour un compte |
| `scripts/vigie-diag-account.ps1` | demande `diag-account-logs` au serveur |
| `scripts/vigie-fetch.ps1` | rapporte une archive vérifiée, sans rien déployer |
| `scripts/build-release.ps1` | fabrique l'archive de distribution |
| `scripts/run.ps1`, `run.cmd` | lance le panneau |
| `scripts/client.ps1`, `start-vigie.vbs` | démarre, arrête ou relance l'app cliente par sa tâche |
| `scripts/install-hooks.ps1` | installe les hooks git du dépôt |
