# @author Florent HAZARD <f.hazard@sowapps.com>
@{
    # The MODULE's declaration (D48): the health of VIGIE ITSELF. Intent: say what it computes and what it may notify.
    Label       = 'Débogage'
    Description = 'L''état de Vigie elle-même : tâches de démarrage, dépendances, journaux.'

    # IT IS BORN SWITCHED OFF (D85). It is a DEBUGGING module: it speaks only to whoever is developing or
    # troubleshooting, and has no business on the everyday panel. The user switches it on in Settings > Modules
    # when they need it; their choice is kept.
    DefautActif = $false

    # THE SELF-WATCH THRESHOLDS (CORE-SELFWATCH): what Vigie may occupy before its own card alerts. On 17/09, 115 copies
    # of a resident held 19 GB; in normal use the server app and its children are four processes and under 500 MB.
    Config = @{
        SelfMaxProcesses = 20
        SelfMaxMemoryMb  = 2048
        # WHERE A COMPUTATION SPENDS ITS TIME (lib/timing.ps1). Off, a probe says its total and nothing else, which
        # is enough until two accounts disagree: the network probe took 1 232 ms from a person's account and 15 621
        # run by the server, same code, same machine, the same minute, on 17/11. On, each instrumented computation
        # writes one line naming its stages. It is switched without a deployment -- from here, or by the
        # diag-stage-timing action -- and switched back off once the answer is in: a measurement left running is a
        # cost nobody reads any more.
        StageTiming = $false
    }
    Parameters = @(
        @{ Key = 'StageTiming'; Label = 'Détailler où passe le temps des calculs'; Type = 'bool'
           Help = 'Chaque calcul instrumenté écrit dans le journal le temps de chacune de ses lectures. Sert à savoir quelle lecture coûte, au lieu de le deviner. À laisser éteint le reste du temps : la ligne s''ajoute à chaque calcul.' }
        @{ Key = 'SelfMaxProcesses'; Label = 'Processus de Vigie au plus'; Type = 'int'; Unit = 'processus'; Min = 5; Max = 200; Step = 5
           Help = 'Au-delà de ce nombre de processus lancés par Vigie, la carte « Processus de Vigie » alerte.' }
        @{ Key = 'SelfMaxMemoryMb'; Label = 'Mémoire de Vigie au plus'; Type = 'int'; Unit = 'Mo'; Min = 256; Max = 16384; Step = 256
           Help = 'Au-delà de cette mémoire occupée par tous les processus de Vigie réunis, la carte « Processus de Vigie » alerte.' }
    )

    # THE ONLY NOTIFICATIONS OF THIS MODULE watch Vigie running away; the other lines describe, they do not alert.
    Notifications = @(
        @{ Key = 'watch-stalled'; Label = 'Une tâche de veille est bloquée'
           Card = 'vigie-self'; Field = 'watch'
           Rights = 'all'; Critical = $false
           Help = 'Un des travaux que Vigie lance d''elle-même toutes les trente secondes dépasse son plafond : les cartes qu''il alimente ne se mettent plus à jour.' }
        @{ Key = 'vigie-runaway'; Label = 'Vigie s''emballe'
           Card = 'vigie-self'; Field = 'count'
           Rights = 'all'; Critical = $false
           Help = 'Vigie a lancé plus de processus que le seuil, ou un résident tourne hors de l''app serveur. La bulle dit lesquels.' }
        @{ Key = 'vigie-memory'; Label = 'Vigie occupe trop de mémoire'
           Card = 'vigie-self'; Field = 'memory'
           Rights = 'all'; Critical = $false
           Help = 'Les processus de Vigie réunis dépassent le seuil de mémoire. La bulle nomme les plus lourds.' }
    )

    # SCHEDULED COMPUTATIONS (D124/D125): the server computes this card by itself, so that nothing is ever computed
    # while someone waits. The interval follows what one pass costs, measured, not what one would wish.
    Refresh = @(
        @{ Key = 'self'; Probe = 'self.probe.ps1'; Cards = @('vigie-self')
           Seconds = @{ default = 120; game = 120 }; MaxSeconds = 60 }
        @{ Key = 'vigie'; Probe = 'vigie.probe.ps1'; Cards = @('vigie-debug')
           Seconds = @{ default = 300 }; MaxSeconds = 60 }
    )
}
