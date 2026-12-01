# @author Florent HAZARD <f.hazard@sowapps.com>
@{
    # The MODULE's declaration (D48): one module = this folder of probes.
    # Intent: say what this module is, what it computes and when, and what it may notify. The label and the
    # description serve the module management view. Usage: whether it is enabled does NOT live here: that is the
    # user's choice, in config/modules.local.psd1 (never versioned).
    Label       = 'Système'
    Description = 'Windows, ressources et disque.'

    # CONFIG: the default values, versioned (D57). A probe reads them through Get-ModuleSetting, which applies the
    # user's override first if there is one.
    Config = @{
        DiskWarnGb    = 60   # the free space (GB) below which the Disc card goes to warn
        # The analysis of what the space is used by: what bounds the DETAIL that is kept (the walk itself is
        # always complete). The greater the depth, the finer and the larger the result; the memory cost of the
        # analysis is topN^depth.
        DiskScanDepth = 3    # levels of detail kept under the root
        DiskScanTop   = 10   # elements kept per level (the rest is folded into an "others" line)
        # A LEVEL WALKED ON DEMAND IS REMEMBERED FOR THIS LONG, so that unfolding the same folder twice does not
        # walk it twice -- and no longer, because a disk changes and the memory was being answered for ever.
        DiskTreeMemoryMinutes = 60
        # THE DISK ANALYSED WITHOUT BEING ASKED, when the free space falls hard. 10 GB in a day is a fall; a disk
        # that has been low for months is not. Zero switches it off.
        AutoScanDropGb   = 10   # GB lost over the window below before looking of its own accord
        AutoScanMinHours = 24   # the window, and the minimum time between two automatic analyses
        # The power supply of a laptop: what tells a normal charge from a charger that is not keeping up.
        ChargeSlowW   = 10   # the charging power (W) below which the charge is judged too slow
        BatteryLowPct = 20   # the remaining charge (%) below which the battery is reported as low
        # NOBODY LOOKING: after this long with no panel reading a card, the computations that only serve a card
        # take their relaxed pace (system.mode.ps1). It stops nothing -- a computation keeps a pace whatever
        # happens (D124) -- it only stops paying for a freshness nobody reads. 0 switches the mode off and
        # everything goes back to its ordinary pace, which is the way out if a card is ever found too old.
        PanelAbsentMinutes = 10
        # A FACT FROM THE LOG STOPS BEING HIGHLIGHTED (D127). Past this delay it stays in the detail, findable, but
        # carries the card's status no longer -- a blue screen included. What is CONFIRMED to be still happening
        # carries it whatever its age, and what the measure DENIES never carries it. 0 declasses nothing.
        EventHighlightMinutes = 60
    }

    # PARAMETERS: the Config keys that can be set from the app's Settings menu.
    Parameters = @(
        @{ Key = 'EventHighlightMinutes'; Label = 'Mettre en avant une erreur du journal pendant'; Type = 'int'; Unit = 'min'; Min = 0; Max = 1440; Step = 15
           Help = 'Passé ce délai, une erreur du journal Windows reste dans le détail mais ne met plus la carte en défaut. Une erreur dont Vigie vérifie qu''elle dure encore la met en défaut quel que soit son âge ; une erreur démentie par la mesure, jamais.' }
        @{ Key = 'DiskWarnGb'; Label = 'Seuil d''alerte du disque'; Type = 'int'; Unit = 'Go'; Min = 20; Max = 500; Step = 10
           Help = 'En dessous de cet espace libre sur C:, la carte passe en avertissement.' }
        @{ Key = 'DiskScanDepth'; Label = 'Profondeur de l''analyse du disque'; Type = 'int'; Unit = 'niveaux'; Min = 1; Max = 6; Step = 1
           Help = 'Nombre de niveaux de sous-dossiers dont le détail est conservé. Le parcours reste complet : seul le détail affiché est borné.' }
        @{ Key = 'DiskScanTop'; Label = 'Éléments gardés par niveau'; Type = 'int'; Unit = 'éléments'; Min = 3; Max = 30; Step = 1
           Help = 'Nombre de dossiers et de fichiers les plus gros conservés à chaque niveau. Les autres sont regroupés dans une ligne « autres ».' }
        @{ Key = 'AutoScanDropGb'; Label = 'Analyse automatique du disque'; Type = 'int'; Unit = 'Go perdus'; Min = 0; Max = 200; Step = 5
           Help = 'Quand l''espace libre a chuté d''autant en 24 heures, Vigie analyse le disque d''elle-même, au plus une fois par jour et jamais pendant une partie. 0 éteint.' }
        @{ Key = 'ChargeSlowW'; Label = 'Seuil de charge lente'; Type = 'int'; Unit = 'W'; Min = 5; Max = 60; Step = 5
           Help = 'Branché au secteur et batterie loin d''être pleine : en dessous de cette puissance de charge, Vigie signale un chargeur sous-dimensionné.' }
        @{ Key = 'BatteryLowPct'; Label = 'Seuil de batterie basse'; Type = 'int'; Unit = '%'; Min = 5; Max = 50; Step = 5
           Help = 'Sur batterie, en dessous de cette charge restante, la carte Alimentation passe en avertissement.' }
        @{ Key = 'PanelAbsentMinutes'; Label = 'Ralentir quand personne ne regarde, après'; Type = 'int'; Unit = 'min'; Min = 0; Max = 120; Step = 5
           Help = 'Sans panneau ouvert depuis ce délai, les calculs qui ne servent qu''une carte passent à leur rythme ralenti. Vigie continue de relever et d''alerter : seule la fraîcheur des cartes se détend, et un panneau rouvert remet tout à son rythme. 0 éteint.' }
    )

    # NOTIFICATIONS emitted by this module (D54): a named event, not a card's name. It is the flip of the field
    # that is cited which triggers the balloon.
    # SENTINELS: this module's permanent readings.
    # The direction of the current changes when one plugs in, when one unplugs, and when the charger stops
    # keeping up: three facts the card must state WITHOUT waiting to be refreshed. One WMI reading every thirty
    # seconds.
    # MODES (D124): this one has its own reading -- 250 ms of processor load -- because no sentinel measures it.
    # THE ORDER MATTERS: Get-RefreshInterval takes the first ACTIVE mode that declares an interval, and a module's
    # modes are read in the order written here. `calm` comes first, so a computation reserved for a quiet machine
    # keeps its own say; `absent` comes last. The `game` mode of the gaming module is read before both -- a game is
    # never the moment to relax a pace.
    # BOTH NAME THE SAME SCRIPT, which answers with one entry per key: what a mode costs is its loading, and
    # `lib/modes.ps1` runs a script once a round however many modes declare it.
    Modes = @(
        @{ Key = 'calm'; Label = 'Machine au calme'; Script = 'system.mode.ps1'; Off = @('non', 'inconnu') }
        @{ Key = 'absent'; Label = 'Personne ne regarde'; Script = 'system.mode.ps1'; Off = @('non', 'inconnu') }
    )

    # SCHEDULED COMPUTATIONS (D124). Measured 29/09: one pass of this probe costs 1 385 ms.
    # During a game this card says whether the machine is at its ceiling; outside one, five minutes
    # are enough to keep the memory and processor history alive with no session open.
    <#
        THE PACE OF A COMPUTATION FOLLOWS WHAT CONSUMES IT, and nothing else.

        Measured on this computer on 17/11, medians read in the server's own journal: these computations were
        running from five to twelve times faster than anything reading them, day and night, panel open or closed.
        Together they cost 149 minutes of machine a day, of which 92 for the single card that watches Vigie
        itself -- 7 678 ms every two minutes for a measurement sampled every ten.

        TWO RULES SETTLE EVERY FIGURE BELOW:
          - `default` is the pace the slowest consumer needs: the measurement the card feeds, or the eye reading
            it when it feeds none;
          - `absent` is the pace when no panel has read a card for ten minutes (system.mode.ps1), and it NEVER
            starves a declared measurement: where a card feeds one, the relaxed pace stays just under that
            measurement's interval, so no sample is ever skipped.
    #>
    Refresh = @(
        # 402 ms, and the one card anybody watches live: the minute is kept. Its measurements are sampled every
        # five minutes, so the relaxed pace stays under that -- four minutes -- and no sample is skipped.
        @{ Key = 'perf'; Probe = 'perf.probe.ps1'; Cards = @('perf')
           Seconds = @{ default = 60; game = 30; absent = 240 }; MaxSeconds = 60 }
        # 683 ms for a measurement sampled every THIRTY minutes (disk.free): five passes out of six fed nothing
        # but the screen. The watch over a falling disk is a separate task and runs at every pass whatever is set
        # here, so nothing is lost on the alert side.
        @{ Key = 'disk'; Probe = 'disk.probe.ps1'; Cards = @('storage')
           Seconds = @{ default = 900; absent = 1500 }; MaxSeconds = 120 }
        # 639 ms, no measurement: it reads facts out of the Windows journal, and a fact already happened. Ten
        # minutes to see it appear is ten minutes.
        @{ Key = 'events'; Probe = 'events.probe.ps1'; Cards = @('events')
           Seconds = @{ default = 600; absent = 1800 }; MaxSeconds = 60 }
        @{ Key = 'os'; Probe = 'os.probe.ps1'; Cards = @('os')
           Seconds = @{ default = 3600 }; MaxSeconds = 60 }
        # 284 ms, no measurement -- and above all a SENTINEL already watches the direction of the current every
        # thirty seconds and recomputes this card when it changes (D54). What is left here is the slow drift.
        @{ Key = 'power'; Probe = 'power.probe.ps1'; Cards = @('power')
           Seconds = @{ default = 900; absent = 1800 }; MaxSeconds = 60 }
    )

    Sentinels = @(
        @{ Key = 'power'; Label = 'Sens du courant'; Seconds = 30; Cards = @('power') }
    )

    Notifications = @(
        @{ Key = 'disk-low'; Label = 'Espace disque faible'
           Card = 'storage'; Field = 'free'
           Rights = 'all'; Critical = $false
           Help = 'Le disque système passe sous le seuil d''alerte.' }
        @{ Key = 'reboot'; Label = 'Redémarrage en attente'
           Card = 'os'; Field = 'rebootPending'
           Rights = 'all'; Critical = $false
           Help = 'Windows attend un redémarrage pour finir une installation.' }
        @{ Key = 'ram-high'; Label = 'Mémoire vive saturée'
           Card = 'perf'; Field = 'ramUsed'
           Rights = 'all'; Critical = $false
           Help = 'La mémoire utilisée dépasse le seuil : la machine va ralentir.' }
        @{ Key = 'commit-high'; Label = 'Mémoire engagée proche de sa limite'
           Card = 'perf'; Field = 'commit'
           Rights = 'all'; Critical = $false
           Help = 'La mémoire promise aux applications approche de sa limite : Windows va refuser des allocations et alerter de saturation. La bulle nomme les applications qui en occupent le plus.' }
        @{ Key = 'system-errors'; Label = 'Erreur système'
           Card = 'events'; Field = 'known'
           Rights = 'all'; Critical = $false
           Help = 'Windows a consigné une erreur grave : ports réseau ou mémoire épuisés, arrêt inattendu, pilote graphique, disque, matériel. La bulle la nomme.' }
        @{ Key = 'power-under'; Label = 'Machine sous-alimentée'
           Card = 'power'; Field = 'under'
           Rights = 'all'; Critical = $false
           Help = 'Branchée au secteur, la machine se décharge quand même ou charge trop lentement : le chargeur ne couvre pas la consommation.' }
    )
}
