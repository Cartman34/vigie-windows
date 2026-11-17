# @author Florent HAZARD <f.hazard@sowapps.com>
@{
    # The MODULE's declaration (D48): one module = this folder of probes. Intent: say what it computes, when, and what it may notify.
    Label       = 'Gaming'
    Description = 'Le jeu en cours, sa part de ressources, et les applis qui pompent pendant.'

    # CONFIG: the default values, versioned (D57).
    Config = @{
        GameGpuMinPct   = 15   # the minimum GPU % for considering that a game is running
        # 8 %, and no longer 1 %: the share is normalised over ALL cores, so 1 % was a sixth of one core on this
        # computer -- the window compositor crossed it just by drawing the game, and the alert fired fourteen times
        # on 16/09 for nothing. 8 % is more than one core busy, which deserves the word (owner, 28/09).
        OtherCpuWarnPct = 8    # CPU % (normalised over ALL cores)
        OtherGpuWarnPct = 15   # the GPU % of ANOTHER application that raises the warning
        VramWarnPct     = 90   # the % of VRAM in use beyond which we warn
        GpuTempWarnC    = 87   # the GPU temperature beyond which we warn
        BatteryDropWarnPct = 10 # battery points lost during the game before alerting
        # THE RECAP OPENS BY ITSELF at the end of a session, unless the owner says otherwise (on by default, 28/09).
        OpenRecapAtEnd  = $true
        # HOW LONG A JAM MUST LAST before Vigie says so on the desktop. A jam of a few seconds is the game loading;
        # one that lasts is what makes a session unpleasant (owner, 29/09).
        JamNotifyMinutes = 5
    }

    # PARAMETERS: the Config keys that can be set from the app's Settings menu.
    Parameters = @(
        @{ Key = 'OpenRecapAtEnd'; Label = 'Ouvrir le récapitulatif à la fin d''une partie'; Type = 'bool'
           Help = 'À la fin d''une partie, Vigie ouvre son récapitulatif. La fenêtre se ferme d''elle-même si une nouvelle partie commence, ou après dix minutes sans être regardée. Éteint, Vigie se contente d''une notification.' }
        @{ Key = 'JamNotifyMinutes'; Label = 'Alerte de bouchon en jeu'; Type = 'int'; Unit = 'min'; Min = 1; Max = 60; Step = 1
           Help = 'Durée d''un bouchon — machine au plafond et une autre application qui y prend sa part — avant que Vigie ne prévienne.' }
        @{ Key = 'GameGpuMinPct'; Label = 'Seuil de détection du jeu'; Type = 'int'; Unit = '% GPU'; Min = 5; Max = 80; Step = 5
           Help = 'En dessous de cette utilisation GPU, aucun processus n''est considéré comme un jeu.' }
        @{ Key = 'OtherCpuWarnPct'; Label = 'Alerte CPU des autres applis'; Type = 'int'; Unit = '%'; Min = 1; Max = 50; Step = 1
           Help = 'Pendant un jeu, une autre application au-delà de ce CPU déclenche un avertissement.' }
        @{ Key = 'OtherGpuWarnPct'; Label = 'Alerte GPU des autres applis'; Type = 'int'; Unit = '%'; Min = 1; Max = 80; Step = 1
           Help = 'Pendant un jeu, une autre application au-delà de ce GPU déclenche un avertissement.' }
        @{ Key = 'VramWarnPct'; Label = 'Alerte de VRAM occupée'; Type = 'int'; Unit = '%'; Min = 50; Max = 100; Step = 5
           Help = 'Au-delà de ce remplissage de la mémoire vidéo, la carte avertit : saccades probables.' }
        @{ Key = 'GpuTempWarnC'; Label = 'Alerte de température GPU'; Type = 'int'; Unit = '°C'; Min = 60; Max = 95; Step = 1
           Help = 'Au-delà de cette température, la carte graphique va brider ses fréquences.' }
        @{ Key = 'BatteryDropWarnPct'; Label = 'Alerte de décharge en jeu'; Type = 'int'; Unit = '%'; Min = 3; Max = 50; Step = 1
           Help = 'Pendant une partie sur batterie, alerte dès que la charge a baissé de tant de points depuis le début.' }
    )

    # A RESIDENT: what lives with the server app in order to know, to the second, that a game has started. It
    # subscribes to process starts instead of measuring the GPU.
    Residents = @(
        @{ Key = 'game'; Label = 'Détection des jeux' }
    )

    # SENTINELS: this module's permanent readings. See doc/progress/targeting/surveillance.md.

    Sentinels = @(
        # What the resident found: the game that is running, or its absence.
        @{ Key = 'game'; Label = 'Jeu en cours'; Seconds = 60; Cards = @('gaming') }
        # Playing on battery is the only thing on this card that cannot wait to be looked at: when the charge
        # melts away, one wants to know DURING the game.
        @{ Key = 'game-battery'; Label = 'Décharge pendant une partie'; Seconds = 60; Cards = @('gaming') }
    )

    # MODES (D124): the state of the machine the intervals depend on. This one costs nothing:
    # it reads back the value the "game" sentinel has just recorded.
    Modes = @(
        @{ Key = 'game'; Label = 'En jeu'; Sentinel = 'game'; Off = @('aucun', 'inconnu', 'erreur') }
    )

    # SCHEDULED COMPUTATIONS (D124): what the server app computes on its own, and how often.
    # Measured 29/09: one pass of this probe costs 3 262 ms, that is 10,9 % of one core at 30 s.
    # Outside a game ten minutes are plenty -- nobody is playing.
    Refresh = @(
        # 7 933 ms the pass, the second heaviest of the scheduler. Its three measurements are sampled every
        # minute and only matter during a game, where the pace is thirty seconds; outside one they are starved by
        # design. So the relaxed pace costs nothing, and the `game` mode is read before `absent` -- a game is
        # never the moment to relax a pace.
        @{ Key = 'gaming'; Probe = 'gaming.probe.ps1'; Cards = @('gaming')
           Seconds = @{ default = 600; game = 30; absent = 1800 }; MaxSeconds = 60 }
    )

    # NOTIFICATIONS emitted by this module (D54): a named event, not a card's name. It is the flip of the field
    # that is cited which triggers the balloon.
    Notifications = @(
        @{ Key = 'game-recap'; Label = 'Récapitulatif de partie'
           Card = 'gaming'; Field = 'last-session'
           Rights = 'all'; Critical = $false
           Help = 'À la fin d''une partie, propose d''ouvrir son récapitulatif. Sans effet si l''ouverture automatique est activée.' }
        @{ Key = 'game-jam'; Label = 'Quelque chose gêne la partie'
           Card = 'gaming'; Field = 'jam'
           Rights = 'all'; Critical = $false
           Help = 'La machine est à son plafond depuis plusieurs minutes et une application étrangère au jeu y prend une part à elle seule.' }
        @{ Key = 'gpu-temp'; Label = 'Température GPU élevée'
           Card = 'gaming'; Field = 'gpu-temp'
           Rights = 'all'; Critical = $false
           Help = 'La carte graphique chauffe au-delà du seuil, ou se bride.' }
        @{ Key = 'vram-full'; Label = 'Mémoire graphique saturée'
           Card = 'gaming'; Field = 'vram'
           Rights = 'all'; Critical = $false
           Help = 'La VRAM est pleine : saccades à prévoir en jeu.' }
        @{ Key = 'hogs'; Label = 'Applications gourmandes pendant une partie'
           Card = 'gaming'; Field = 'hogs'
           Rights = 'all'; Critical = $false
           Help = 'Une application consomme beaucoup pendant que le jeu tourne.' }
        @{ Key = 'battery'; Label = 'Partie sur batterie'
           Card = 'gaming'; Field = 'power'
           Rights = 'all'; Critical = $false
           Help = 'Sur batterie, processeur et carte graphique sont bridés.' }
    )
}
