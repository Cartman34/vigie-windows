# WSL ne sort plus du réseau, et rien ne le répare tout seul — 02/12/2026

Relevé pris sur la machine du propriétaire, le jour de la panne, puis en provoquant la panne pour prouver le
correctif. Il fonde **D134**.

## La panne, telle qu'elle est arrivée

La box a redémarré. Windows est revenu en ligne sans rien faire. WSL, lui, répondait :

```
sowapps@Hyperion:~/projects$ ping google.fr
ping: connect: Network is unreachable
```

Le `claude doctor` lancé dans WSL donnait, en conséquence : `api.anthropic.com: failed after 6 ms — ECONNREFUSED`.

État relevé dans WSL, avant toute intervention :

| Ce qui a été lu | Valeur |
| --- | --- |
| `ip route show default` dans WSL | **vide** — aucune route par défaut |
| `eth0` dans WSL | `192.168.0.105/24` |
| `lo` dans WSL | `127.0.0.1/8` **et** `10.255.255.254/32` |
| `/etc/resolv.conf` | `nameserver 127.0.0.1` puis `1.1.1.1` |
| `/etc/wsl.conf` | `[network] generateResolvConf = false` |
| Wi-Fi de Windows | `192.168.0.105` — **la même adresse que `eth0`** |
| Route par défaut de Windows | `192.168.0.2`, interface `Wi-Fi`, métrique 0 |
| Version de WSL | 2.7.12.0 |

L'adresse identique des deux côtés et le `10.255.255.254/32` sur la boucle locale disent le mode : **réseau
*mirrored***, où WSL recopie les interfaces et les routes de l'hôte au lieu d'être derrière une traduction
d'adresses.

## La cause

En *mirrored*, la synchronisation des routes de WSL **ne met jamais une route à jour sur place** : elle supprime,
puis ré-ajoute. Quand le routeur distribue un autre sous-réseau, la suppression a lieu et l'ajout non.

- [microsoft/WSL, pull request 41391](https://github.com/microsoft/WSL/pull/41391) — « la logique de
  synchronisation ne tente jamais une mise à jour en place d'une route ».
- [microsoft/WSL, ticket 42232](https://github.com/microsoft/WSL/issues/42232) — un changement de métrique côté
  Windows supprime et ré-ajoute toutes les adresses et toutes les routes de l'interface recopiée : 764
  suppressions/ré-ajouts de la route par défaut en une journée sur trois réseaux Wi-Fi.
- [microsoft/WSL, ticket 42113](https://github.com/microsoft/WSL/issues/42113) — mêmes symptômes sur les règles
  de routage après un changement de réseau.

Et WSL **ne relit le réseau de l'hôte qu'à son démarrage** : une fois la route perdue, rien ne la ramène.

## Ce qui a effectivement réparé, ce jour-là

Désactivation puis réactivation de l'adaptateur Wi-Fi de Windows, par un script détaché et élevé
(`local/fix-wsl-route.ps1`), parce que la coupure emporte aussi la session qui le lance. Journal :

```
[15:07:59] route WSL avant : ''
[15:08:03] adaptateur desactive
[15:08:07] adaptateur reactive
[15:09:40] route WSL revenue : 'default via 192.168.1.1 dev eth0 proto kernel'
[15:09:42] WSL sort : OUI
[15:09:42] etat final : Up
```

La passerelle revenue, `192.168.**1**.1`, est la preuve de la cause : **la box avait changé de sous-réseau**. Le
`Windows sort : False` du même journal n'est pas un échec, c'est le script qui testait l'ancienne passerelle
`192.168.0.2`, laquelle n'existait plus.

## Le point d'accès, et ses états

`lib/wsl.ps1`. Mesures prises après coup, machine saine, distribution `Ubuntu-24.04` déjà en marche :

| Appel | Durée | Résultat |
| --- | --- | --- |
| `Get-WslRunningDistributions` | 139 ms | `Ubuntu-24.04` |
| `Test-WslRootAccess` | 181 ms | `ok` — **root sans mot de passe** |
| `Get-WslDefaultGateway` | 188 ms | `192.168.1.1`, `eth0` |
| `Get-NetRoute` côté Windows, premier appel | 726 ms | `192.168.1.1` |
| `Get-NetRoute` côté Windows, ensuite | 37 ms | `192.168.1.1` |
| `wsl-usage.action.ps1` en entier | 1 149 ms | 1 distribution, passerelle et accès root rapportés |
| `wsl.probe.ps1` en entier | 2 785 ms | carte complète |

Les états d'erreur, provoqués :

| Ce qui est demandé | État rendu |
| --- | --- |
| Une distribution qui n'existe pas | `distro-missing`, sur le code `WSL_E_DISTRO_NOT_FOUND` |
| Une commande qui échoue (`false`) | `failed`, code de sortie 1 |

Le code `WSL_E_*` est lu **avant** la phrase : la phrase est traduite, re-formulée d'une version à l'autre, et
décodée selon la page de codes de la console. Le code ne l'est pas.

## Le champ de la carte, dans ses neuf états

Chaque branche forcée en écrivant le relevé gardé, puis le fichier remis comme il était :

| Situation | Carte | Champ | Bouton proposé |
| --- | --- | --- | --- |
| **Relevé écrit avant ce champ** | `ok` | `neutral` — « Pas encore demandé » | aucun |
| Passerelles identiques | `ok` | `ok` — « Même sortie que Windows (192.168.1.1) » | aucun |
| Aucune route dans WSL | `error` | `error` — « Aucune route : WSL ne sort pas, Windows sort par 192.168.1.1 » | `wsl-network-fix` |
| Passerelles divergentes | `error` | `error` — « Sortie divergente : WSL par 10.9.9.1, Windows par 192.168.1.1 » | `wsl-network-fix` |
| Divergentes, **root refusé** | `error` | `error` — même phrase | **aucun** |
| Divergentes, **root pas encore vérifié** | `error` | `error` — même phrase | **aucun** |
| Distribution arrêtée | `ok` | `neutral` — « Sans objet : aucune distribution en marche » | aucun |
| WSL muet | `ok` | `neutral` — « Illisible : WSL n'a pas répondu dans le délai » | aucun |
| Distribution disparue | `ok` | `neutral` — « Illisible : la distribution n'est plus enregistrée » | aucun |

Les lignes « root refusé » et « root pas encore vérifié » sont la raison du troisième point de **D134** : la panne
est dite, et aucun bouton n'est montré, parce qu'aucun ne pourrait agir.

### Le défaut attrapé au déploiement, et ce qu'il enseigne

La toute première carte servie par le serveur, en v1.1.6+321, affichait :

> Sortie réseau — **Aucune route : WSL ne sort pas, Windows sort par 192.168.1.1**

…alors que WSL sortait parfaitement. Le relevé gardé sur le serveur avait été écrit **avant que ce champ existe**
et ne portait donc aucune passerelle — et « aucune passerelle rapportée » était lu comme « aucune passerelle
n'existe ». C'est la première ligne du tableau ci-dessus, qui n'existait pas, et le correctif tient en une règle :
**l'état du relevé se lit avant sa valeur**, et seul l'état `failed` — WSL interrogé, qui n'a rien répondu — dit
que la route manque. Une carte ne transforme jamais sa propre ignorance en panne de quelqu'un d'autre.

C'est la même faute que celle corrigée le 01/12 sur l'explorateur de disque, où une mémoire portait une date que
personne ne lisait : un relevé gardé doit être interrogé sur sa validité avant d'être cru.

## Le correctif, prouvé en provoquant la panne

```
distribution : Ubuntu-24.04, passerelle Windows : 192.168.1.1
route avant  : 192.168.1.1

--- 1) WSL sain : la reparation ne doit rien casser ---
Ok=True State=ok gw=192.168.1.1 dev=eth0  [818 ms]
  Route écrite sur eth0 depuis la passerelle de Windows.

--- 2) panne provoquee : la route par defaut est supprimee ---
route apres suppression : '' etat=failed
WSL sort : NON

--- 3) le correctif ---
Ok=True State=ok gw=192.168.1.1 dev=eth0  [678 ms]
  Route écrite sur eth0 depuis la passerelle de Windows.

--- 4) verification finale, et rien ne doit rester casse ---
route : '192.168.1.1' dev=eth0
WSL sort : OUI
```

**678 ms**, rien d'arrêté sous Linux, Windows intact. C'est ce chiffre, face aux trois minutes et à la coupure de
la machine qu'a coûté le redémarrage de l'adaptateur, qui décide de l'ordre des deux correctifs.

Et le premier essai, sur un WSL sain, est la seconde moitié de l'argument : `ip route replace` lancé contre une
route déjà juste **ne change rien** — 818 ms sans effet. C'est ce qui permet de le passer devant sans précaution,
là où descendre l'interface aurait à chaque fois le risque de laisser Linux sans route.

## La détection, et son rythme

Le relevé de WSL est vanné à une heure : juste pour un disque virtuel, beaucoup trop lent pour une route. La
vanne s'ouvre donc en avance dans deux cas, décidés sans rien demander à WSL — une lecture de la table de routage
de Windows seule, 37 ms, dans une boucle qui tourne déjà toutes les trente secondes :

1. **La passerelle de Windows ne correspond plus à celle que WSL a rapportée.**
2. **Le dernier relevé n'a pas pu conclure** (`failed`, `timeout`, `distro-missing`) et date de plus de deux
   minutes.

Le second cas vient d'un **deuxième défaut attrapé au déploiement**, celui-là plus grave que le premier. Un relevé
était revenu sans passerelle ; la carte a annoncé que WSL n'avait pas de route, et la vanne horaire a **tenu cette
réponse pendant une heure** — alors que WSL sortait, et que l'action interrogée à la main répondait correctement
sur-le-champ :

```
$ ask-vigie.ps1 -Type wsl-usage -Module wsl
"gateway": "192.168.1.1", "gatewayState": "ok", "rootAccess": "ok"
```

Le premier test de la vanne ne pouvait rien pour ce cas : il compare la passerelle gardée à celle de Windows, et
il n'y avait **aucune passerelle gardée à comparer** — ce qui est précisément l'état qui demande à être
réinterrogé. Deux minutes, et non tout de suite : un WSL qui ne répond pas peut être la vérité, et le tour passe
toutes les trente secondes.

### La vanne, prouvée contre la vraie fonction

`Update-WslUsage` est appelée pour de bon, sur un relevé forcé portant une marque. La marque survit : la vanne a
tenu. La marque a disparu et une passerelle réelle est écrite : la vanne s'est ouverte et la session a répondu.

| Relevé gardé | Attendu | Observé | Après |
| --- | --- | --- | --- |
| frais, passerelle juste | tient | tient | — |
| frais, passerelle fausse (`10.9.9.1`) | ouvre | ouvre | `192.168.1.1`, `ok` |
| échec il y a 30 s | tient | tient | — |
| échec il y a 5 min | ouvre | ouvre | `192.168.1.1`, `ok` |
| délai dépassé il y a 5 min | ouvre | ouvre | `192.168.1.1`, `ok` |
| distribution arrêtée, 5 min | tient | tient | — |
| relevé d'avant ce champ | tient | tient | — |
| relevé vieux d'une heure | ouvre | ouvre | `192.168.1.1`, `ok` |

**8 sur 8**, et chaque ouverture a produit un relevé réel : la chaîne serveur → tâche cliente → session → WSL est
prouvée de bout en bout par la même mesure.
