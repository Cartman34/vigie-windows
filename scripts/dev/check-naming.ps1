# @author Florent HAZARD <f.hazard@sowapps.com>
<#
    check-naming.ps1 -- the code is in English. A RATCHET, not a great clean-up. READ ONLY.

    Intent: stop the drift without demanding that everything be repaired at once. The rule is an old one (D41):
    we speak French, the code is written in English. It was broken little by little, by me included, up to 310
    French identifiers. A mass rename would drown `git blame` in noise for no gain, and would break code that
    works. So this script prevents it from GETTING WORSE: the count can no longer rise; every time it drops, the
    ceiling drops as much. It is a ratchet: it does not come back up.

    Usage:
      pwsh -File .\scripts\dev\check-naming.ps1            # the verdict
      pwsh -File .\scripts\dev\check-naming.ps1 -Detail    # where they are
    Exit codes: 0 = the ceiling holds; 2 = it is exceeded.

    What is counted: the NAMES -- functions, variables, parameters -- AND THE FILE NAMES. Deliberately left in
    French: the comments, the displayed labels, the log messages.

    THE FILE NAMES HAVE THEIR OWN RATCHET. On 31/08 I created a file with a French name -- in the very quarter
    hour in which I was writing the discipline that forbids it. The rule was written, reread, copied: it was
    checked nowhere, and this script counted the identifiers INSIDE the files without ever looking at their
    names.

    The lexicon keeps only words WITHOUT ambiguity. Several words exist in both languages: counting them would
    punish correct English code.
#>




param(
    # List the files and the names that were found.
    [switch] $Detail
)
$ErrorActionPreference = 'Stop'

# THE CEILING. We lower it every time we rename, and never raise it.
<#
    THE FRENCH COMMENT CEILING, measured on 02/09.

    It is the legacy of a conventions page written against the intended rule (D115). We do
    not rewrite it at once -- thousands of touched lines for no gain, and a drowned git
    blame. The ratchet forbids adding any; every conversion lowers the ceiling as much.
#>
<#
    13/10, THE MEASURE GETS SHARPER, AND THE NUMBER RISES FROM 0 TO 713. The French did not grow: this count read
    `.ps1` and `.psd1` only, so the page's own comments were never counted. index.html alone holds 639 French
    comment lines, and the Atelier's pages 60 more. The ceiling is the measured number, and it goes down from here
    exactly as the previous one did -- a ratchet measures what is there, not what is comfortable.
#>
<#
    17/10, THE LENS WIDENS AGAIN, AND THE NUMBER RISES FROM 713 TO 720. Same reason as 13/10 and the same
    arithmetic: the panel's code left the page for real files (S25), so `.js` and `.css` are read here now -- and
    reading `.css` showed a file nobody had ever counted, `apps/atelier/atelier.css`, with 7 French comment lines.
    Those 7 are the whole rise. The repository holds 720: 541 in panel.js, 74 in panel.css, 24 in index.html, 7 in
    atelier.css, and 74 in the PowerShell that is left.

    A CEILING THAT RISES IS ALLOWED ONLY HERE: when the measure starts seeing something it never saw, the old
    number was never the truth. It is not allowed when French is added -- that is what this ratchet refuses.
#>
<#
    17/10, AND THE COMMENT CAMPAIGN REACHES ZERO (S26). 719 -> 0 in one day, which was only possible because the
    panel had just been cut up the day before: 24 modules read one at a time instead of one file of 2 824 lines.

    EVERY SLICE WAS PROVEN THE SAME WAY: the code STRIPPED OF ITS COMMENTS, identical byte for byte before and
    after. The stripper lives in local/ and it was wrong three times before it was right -- a comment inside a
    ${} interpolation, an apostrophe inside such a comment, and a whole HTML page read as JavaScript. Each time
    the proof refused, which is the only reason those three never reached a commit.

    AND ZERO IS NOT THE END OF FRENCH IN THIS REPOSITORY. It is the end of what THIS measure sees: comment lines
    carrying a word of its lexicon, in .ps1, .psd1, .html, .js, .css and .pode. What stays, and is meant to:
    everything the user READS -- labels, messages, the pages of doc/fr -- and the French of notes/ and of the
    decisions, which are written for him.
#>
$COMMENT_CEILING = 0

# 08/10, the second half of common.ps1: 1044 -> 310 French comment lines in the library, and the repository from
# 4539 to 3805. Then its tail -- the environment, the traceability, the requester, the Atelier, the elevation and
# the window dressing -- brought the library to 22 and the repository to 3517.
#
# WHAT IS LEFT IN common.ps1 IS NOT FRENCH PROSE: those 22 lines QUOTE French displayed text -- a label, a log
# message, a page title, a `@rights:` header keyword -- inside an English sentence. The lexicon cannot tell the
# difference, and rewriting the quotation would make the comment lie about what the screen says. They stay.
#
# 08/10, apps/client/client.ps1: 390 -> 11 French comment lines, and the repository from 3517 to 3138. The eleven
# left quote a label of the client app's own menu, for the same reason as above.
#
# STILL FRENCH THERE, AND NOT COUNTED: the C# of the menu renderer, carried in a here-string, comments itself with
# `//`. Those lines are inside a STRING, so the lexicon does not see them -- and translating them changes the code,
# not a comment, so it cannot be proven by stripping comments. They are a job of their own.
#
# 08/10, scripts/install.ps1 (301 -> 1) and scripts/check-probes.ps1 (163 -> 0), and the repository from 3138 to
# 2675. install.ps1 and check-probes.ps1 now say their INTENT and their USAGE in their own header, as the convention
# asks of a file one touches.
#
# 08/10, five more files to zero: apps/backend-pode/server.ps1 (151), scripts/lib/install-service.ps1 (133),
# probes/deployment/deployment.probe.ps1 (114), scripts/lib/show-confirm.ps1 (100) and the repository from 2675 to
# 2177. install-service.ps1 and show-confirm.ps1 gained an INTENT and a USAGE.
#
# TWICE IN ONE DAY, A TRANSLATED COMMENT LEFT A CONTROL CHARACTER in the file: a comment that QUOTED an escape
# sequence, or a Windows path, and the backslash was eaten on the way through the tooling. check-encoding caught
# both -- which is the very trap its own comment documents. A comment never spells out an escape sequence now.
#
# 08/10, three more to zero: probes/network/net.probe.ps1 (98), scripts/lib/console-ui.ps1 (87),
# probes/gaming/gaming.probe.ps1 (83), and the repository from 2177 to 1909. All three gained an INTENT and a
# USAGE. Measured by running them: check-probes judges the network and gaming probes, contract included.
#
# 08/10, three more: scripts/dev/check-encoding.ps1 (83), scripts/build-release.ps1 (81),
# scripts/lib/account-secret.ps1 (70), and the repository from 1909 to 1675. All three gained an INTENT and a
# USAGE, and all three were RUN: check-encoding judges the repository, build-release lists what would leave.
#
# 08/10, five more: scripts/dev/check-repo-coherence.ps1 (61), apps/backend-pode/config/config.psd1 (55),
# scripts/dev/ask-vigie.ps1 (55), scripts/dev/check-labels.ps1 (55), scripts/dev/install-dev.ps1 (55), and the
# repository from 1675 to 1395. Each was RUN: the two checkers judge the repository, config.psd1 loads,
# install-dev surveys the tooling.
#
# 08/10, GROUP 1 of the four the owner asked the remainder to be split into -- the management scripts and the two
# other apps: vigie-fetch (54), install-autostart (50), scripts/client (45), atelier (42), uninstall-legacy (26),
# install-hooks (13), run (12), start.ps1 (12), vigie-diag-account (10), atelier's config (10),
# uninstall-autostart (7), vigie-accounts (6). The repository drops from 1395 to 1108.
#
# WHAT IS LEFT IN apps/client/client.ps1 AND scripts/install.ps1 is not French prose: those lines quote a label of
# the client app's own menu, or a title the installation displays, inside an English sentence.
#
# 08/10, GROUP 2 -- the development tooling: extract-labels (51), debug (43), lib/i18n (36), restore-context (35),
# check-naming (33, this very file), check-reachable (33), sign-in-url (32), deploy-status (24), check-doc (18),
# decisions (17), check-author (11). The repository drops from 1108 to 776.
#
# A TRANSLATED COMMENT WROTE THE WORD BANNED BY D108, inside an ordinary English word that happens to contain it.
# This ratchet caught it. The pattern catches the isolated word, which is what it is for; the comment was reworded.
#
# 08/10, GROUP 3 -- the probes, the watchers and the workers: pending.probe (40), disk-scan.worker (41),
# disk.probe (29), power.probe (25), packages.probe (25), vigie.probe (22), vbs.probe (22), pkg-job.worker (21),
# wu-install.worker (16), state-refresh.worker (11), lock.probe (10), internet.watch (8), defender.probe (7),
# os.probe (6), firewall.probe (4), history.probe (4), perf.probe (2), and the eight module.psd1 files. The
# repository drops from 776 to 414. Proven by RUNNING: check-probes -All runs the nineteen probes and judges their
# contract, and every module.psd1 loads through Import-PowerShellDataFile.
#
# 08/10, GROUP 4 -- the actions and the shared configuration: the 45 actions, wu-scan.worker, pkg-job.worker's
# tail, config.local.sample.psd1 and config/common.psd1. The repository drops from 414 to 44, AND THE CAMPAIGN
# ENDS THERE.
#
# AND THEN THE LAST 44 WENT TOO, ON THE OWNER'S ORDER. I had argued they should stay: each one QUOTED French
# displayed text inside an English sentence -- a card's label, a menu entry, a log message read back after an
# incident, a header keyword the code parses -- and rewriting the quotation would make the comment lie about what
# the screen says. The owner decided otherwise, and he was right: a comment does not need to quote the wording to
# say which thing it means. They now DESCRIBE what the screen shows instead of copying it, and the code they talk
# about is named by its identifier, which is the one thing that never gets translated.
#
# SO THE CEILING IS ZERO. Not a single French comment line is left in this repository. From here the ratchet no
# longer counts a legacy: anything above zero is a comment somebody ADDED, which is exactly what it is for.
#
# 10/10, THE IDENTIFIERS: 69 -> 4, and the four that stay are not names, they are a PROTOCOL -- the keys `groupe`,
# `libelle` and `echec` of the hardware sheet, which index.html reads. Changing one side alone blanks a card, so
# that one is a decision and not a cleanup.
#
# THREE OF THE 69 WERE NEVER FRENCH. "detached" carries "tache" inside it, so Start-DetachedAction, detachedHead
# and detachedAllowedIn had been counted for three weeks, and renaming them would have made the code worse. The
# lexicon now takes those English words out of the name before testing it ($ENGLISH_CARRYING_FRENCH), and the
# comment above that list says why it must stay short.
#
# dejaFaite was listed here as a contract key. It is not, and it had stopped being one: the front end holds no
# reference to it. It was checked against the whole of apps/frontend-web before being renamed to alreadyDone.
#
# A TRANSLATION BROKE THREE FILES, and my own verification let it through: my loop ran the comment-stripper with
# its failure swallowed, so a file that no longer PARSED compared as identical. check-powershell caught all three
# -- an unterminated block comment -- and the loop now fails loudly on a parse error. A proof that cannot fail
# proves nothing.
#
# THE METHOD, so the next campaign does not reinvent it. The tools live in the session's scratchpad and are rebuilt
# in a few lines if lost: blocs.py lists the contiguous French comment blocks of a file with their ranges;
# extrait.py prints only the comment lines of a window, with their numbers; remplace.py replaces whole line ranges
# from a JSON file, applied bottom-up; code-nu.ps1 strips every comment through the token stream so the bare code
# can be compared. Work window by window from the top, re-extract after each batch because the numbers shift, and
# compare the bare code every time.

# 08/10, HALF OF common.ps1: its 2037 French comment lines come down to 1044 -- 993 translated in twenty batches,
# taken window by window from the top. The library carried 36 % of the repository's debt on its own.
#
# WHAT MADE IT CHEAP AND SAFE. The proof needs no run: the file is stripped of every comment, block and
# end-of-line alike, through the TOKEN STREAM rather than a regular expression, and the bare code must come back
# byte for byte identical. It was checked after each of the twenty batches, and it held every time. A blind spot
# worth naming: this says nothing is lost, it does not say the translation is good -- that is read, not measured.
#
# AND THE LINES ARE REPLACED BY NUMBER, never by matching their old text: a block is extracted with its range,
# rewritten, and put back exactly where it was. Ranges are applied bottom-up so the earlier numbers stay valid.

# 08/10: the first slice, and above all the PROOF that makes the rest cheap. Translating a comment changes no
# behaviour -- PROVIDED only comments were translated. So the file is stripped of every comment, block and
# end-of-line alike, through the token stream rather than a regular expression, and the bare code must come back
# byte for byte identical. Nothing has to be executed: if not one line of code differs, there is nothing to prove.
# That also reaches the files an identifier rename cannot touch -- the two that open a window -- because this
# proof never runs them. The wsl module went first, 23 lines, as the sample.
<#
    THE IDENTIFIER CEILING -- RECOUNTED ON 29/09, BECAUSE THE COUNTER WAS HALF-BLIND.

    The owner read "$state.RecapVu" in code I had just delivered and asked the only question that mattered: "you allow
    yourself a lot of drift, don't you?" He was right, and the ratchet had said nothing. Three blind spots:

      - it only looked at an assignment to a bare variable, at "function Name" and at the JavaScript declarations, so
        PARAMETERS -- a param block declaring Ouvre -- and TYPED variables were never read;
      - it never looked at an assigned PROPERTY, so a state object receiving RecapVu was invisible;
      - its lexicon held sixty words, and none of mine: partie, jeu, valeur, jours, ordre, nom, duree, seuil...

    Widening it moved the count from 277 to 481 without a single name being added: the same debt, finally measured. The
    thirty-one names of the 28/09 batch were then renamed, which brings it to 450. THAT is the ceiling. It is a
    RECOUNT, not a permission: it has never been allowed to rise, and it still is not.

    07/10: three files cleared -- vigie-fetch.ps1, check-probes.ps1 and disk-scan.worker.ps1 -- and the count fell to
    404. Each one was PROVEN by running it before and after on the same input and comparing the output, because a
    rename that parses can still be wrong: the day before, renaming New-Noeud's $Chemin parameter without its -Chemin
    call site left a file that parsed and scanned one folder instead of four. No checker here catches that -- they
    read code, they do not run workers -- so a rename is now paired with an execution comparison, and the slice is
    sized by what can be run, not by what can be edited.

    07/10, same day: common.ps1 cleared of its internal names and the count falls to 296. It held 127 of the 404 --
    the library every probe and every action reads, and the one whose style every new file copies, so it is what
    REPRODUCED the debt. 108 names went; what stays is what crosses the repository: four parameters (-Chemin,
    -Comptes, -Etat) and four contract keys (echec, groupe, libelle, dejaFaite) that index.html and sentinelles.html
    read. Those change a protocol between two apps, and that is a separate decision.

    Two mechanical guards were built for it, because 10 000 lines cannot be judged by eye: one refuses to merge a
    name onto an existing one unless NO scope uses both (55 merges checked, 2 refused and renamed otherwise), and
    the renamer now fails closed -- a guard that could throw had silently emptied every variable name in the file.

    07/10, the panel's page: 296 -> 249. index.html holds no AST tool and 4 000 lines where "card" appears 140 times
    as a CSS class, an attribute and a label -- one of those forms only is code. So the page is CUT UP instead of
    searched: comments, strings, template literals with their ${}, regular-expression literals, and the rest, which
    is code. Only an identifier is renamed, never a member (x.titre, a key the back end writes) nor an object key.
    Without scope analysis the safety is elsewhere: a target name must be ABSENT from the code, so no two things can
    merge in any scope -- which forced cardEl, uiState, fieldCount rather than card, state, rows, all three taken.
    One trap found by the cutting: "u.enabled ? lignes : ..." puts a colon after a name that is a VARIABLE, and
    skipping it would have renamed the declaration and left the use hanging.

    07/10, the rest of what can be RUN: 249 -> 174. The three French parameters of the library went across the whole
    repository at once -- -Chemin, -Comptes and -Etat became -Path, -Accounts and -State in common.ps1 and in the ten
    files that called them, because a parameter is only renamed on both faces at the same time. Then the two probes,
    check-doc, install-dev and build-release, each proven by running it: the same 19 probes and 21 modules, the same
    verifier output to the character, the same 232-file archive.

    WHAT STAYS, AND WHY, SO NOBODY LOOKS FOR IT AGAIN: show-confirm.ps1 (17) and apps/client/client.ps1 (16) open a
    window. Neither can be run before and after without putting something on the owner's screen, and a rename here is
    proven by running the file -- not by the fact that it parses. They will go the day their proof does not cost him
    a window, and not before: 33 of the 121 are there.

    Same day again -- the probes, the actions, the workers and the command-line tool: 174 -> 121, each one run before
    and after on the same input, with the same 19 probes, the same 21 modules and the same Get-State. server.ps1
    keeps its five: it only ever runs as the installed server app, so its proof would be a deployment, and a
    deployment delivers, it does not check.

    07/10, the tail: 121 -> 70. Thirty files carrying one to three names each, swept with a single map applied file
    by file -- each file only ever sees the names it uses. Every one passed the scope checker first, and the two it
    refused (client.ps1, install-autostart.ps1) were left alone rather than renamed on a hunch. Proof: check-all
    identical to the character once the durations are removed, the same 19 probes, the same Get-State, and
    vigie-comptes, debug and decisions giving the same output with the same exit codes.

    WHAT IS LEFT, ALL OF IT, SO NOBODY COUNTS IT AGAIN: 33 in show-confirm.ps1 and client.ps1, which open a window;
    5 in server.ps1 and 2 in install.ps1, which only run installed; 15 contract KEYS that cross between the back end
    and the page (index.html, common.ps1, report.html), which are a protocol change, not a rename; and 15 scattered
    over a dozen files, each a key or a parameter of the same kind. None of them is reachable by running a file
    here, which is the rule this count now obeys.

    12/10, THE UPDATE SHEET: the ceiling reaches zero. The owner's instruction was "everything is to be renamed
    with NOTHING LOST -- we have a protocol for that", and the three keys that were left (`groupe`, `libelle`,
    `echec`) moved on BOTH sides in one commit, with the eight others of the same line (`titre`, `octets`,
    `pilote`, `modele`, `classe`, `dateP`, `telecharge`, `remplacee`) and the two keys of the choice window
    (`verrou`, `vide`).

    NOTHING LOST MEANT WRITING THE READER, not accepting a loss. A renamed key that lives in a FILE on disk --
    wu-install.json keeps what the last Windows Update installation did -- is read under both spellings for one
    version, and rewritten in English by the next installation. Three runs proved it: no record, a record written
    with the French keys, a record written with the English ones. The same sheet all three times.

    AND THE NUMBER THIS SCRIPT PRINTS IS NOT THE FRENCH THAT IS LEFT. It is what the pattern below can see: a
    variable, a function, a declaration, a property WRITTEN TO. A hashtable key -- `titres = @(...)` -- is seen by
    none of them, and a contract key is exactly that. The sweep that found this one listed around seventy more by
    reading the syntax tree. Sharpening the measure is the commit that follows -- done on 13/10.

    13/10, THE SAME SHARPENING ON THE NAMES: 0 -> 52. The pattern saw a variable, a function, a declaration and a
    property written to; it did not see a HASHTABLE KEY, which is where a contract key lives, nor a parameter whose
    name is written once. The tree sees both. What it turns up: `nom`, `tache`, `Chemin`, `Compte`, `Titre`, `etat`,
    `duree`, `redemarrage`, `Taille`, `Valeur`, `Ordre`, `Texte`, `carteMere`, `barrettes`, `economies`... the
    hardware sheet, the virtual disks, a dozen parameters.

    AND ONE FILE IS EXEMPT, for the same reason the banned word has its exemptions: check-encoding carries the
    accent dictionary, whose keys ARE French words (19 of them). Counting them asked for the dictionary to be
    translated away.

    13/10, THE HARDWARE SHEET: 52 -> 42. Its forty-five keys moved on BOTH sides in one commit -- Get-HardwareSpecs
    and report.html, the page that reads it and that no verifier parsed until that same day. A cached sheet of the
    old shape is NOT migrated: every value in it comes from the hardware, so it is read again, which is the
    difference between a derived reading and the record of something that happened.

    13/10, THE VIRTUAL DISKS: 42 -> 32. The four keys of a virtual disk in disk.probe -- its name, the account, the
    path, the moment it was written -- and the per-day table of the trend. Their cache gets the same treatment as
    the sheet, with one difference that had to be WRITTEN: the
    reader skipped an entry that had no path, so a list of the old shape, still inside its half hour, gave not one
    usable line and the card would have lost its virtual disks silently. The shape is now tested, not the field.

    17/10, THE LAST THIRTY-TWO: 32 -> 0 (S27). All of them were hashtable KEYS, which the pattern could not see
    before 13/10 and which the tree sees. Each family moved on BOTH sides in one pass -- the repair report and the
    action that reads it, the flag an action hands to its background task and the task that reads it, the
    installation's footprint and the card that shows it -- because a key nobody reads any more is worse than a
    French one.

    AND THE NUMBER IS NOT THE END OF THE CAMPAIGN. What stays French in this repository is counted elsewhere: 713
    comment lines, 639 of them in a page this ratchet now reads, and the French that no lexicon can see -- a word
    nobody listed. Zero means this measure finds nothing, not that there is nothing.
#>
$CEILING = 0

# THE FILE-NAME CEILING, AT ZERO SINCE 08/10.
#
# The three that were left -- comptes.probe.ps1, vigie-comptes.ps1, vigie-diag-compte.ps1 -- were to be renamed one
# at a time because they were believed to be named in scheduled tasks already registered. Checked rather than
# assumed: every reference lives in the repository, and one of them was not in the code but in the LABELS, whose
# key carries the file name as a prefix (check-labels requires it) -- "vigie-comptes.echec" had to become
# "vigie-accounts.echec" in the same move, or the panel would lose its sentences.
#
# A consequence that is not a defect: renaming a PER-ACCOUNT probe empties its cache entries, whose key is
# "<probe>@<account>" (D109). The Accounts card therefore renders empty until the first request from an account
# rebuilds it -- seen, then verified by asking for the state as "fhaza": two fields, four actions, as before.
$FILE_CEILING = 0

<#
    THE THIRD LANGUAGE (D41), AND IT IS A RULE NOW, NOT A COUNTDOWN.

    PowerShell answers for the Windows tools -- that is what it is here for; everything else is PHP. Python is
    allowed, and a .py file is not debt to be repaid: what is required is that it SAYS WHY it is Python, in its
    own header, where whoever opens it reads it. His words, on 08/10, are in notes/answers.md.

    So this check no longer counts down to zero. It reads every .py and asks for the same two things a .php file
    carries, adapted to the language:
      - the author line, which check-author already holds for .py;
      - a module docstring opening on what the file is, then a section saying WHY THIS FILE IS IN PYTHON.

    A .py without that section is refused -- not because Python is unwelcome, but because an unargued choice of
    language is exactly what D41 forbids. The one file here, generate-icon-font.py, writes a TrueType font, and
    neither .NET nor PHP can write one.

    History: the icon generators were two. The client app's left Python on 07/10 for GDI+, which ships with
    Windows, where Pillow had to be installed on any machine that might redraw the mark.
#>
$PYTHON_REASON_HEADING = 'WHY THIS FILE IS IN PYTHON'

<#
    AND A FOURTH COUNT: THE WORD « tray », WHICH IS AT ZERO AND STAYS THERE (D108, S06).

    Both applications are named « l'app serveur » and « l'app cliente ». « tray » was banned from displayed text on
    29/08 and kept living in the folders, the files, the keys and the identifiers -- 37 files still carried it on
    30/09, so nobody reading the code learned the vocabulary the product uses. Everything was renamed that day:
    apps/client/, client.ps1, Get-ClientHeartbeat, client.alive, the label keys.

    check-labels refuses the ISOLATED word in what is displayed; this count refuses it EVERYWHERE ELSE -- inside a
    path, a name, an identifier -- which is exactly what check-labels lets through by design. A ceiling of zero, so
    the word cannot come back one file at a time.
#>
$TRAY_CEILING = 0

<#
    THE TERM I INVENTED AND NEVER HAD VALIDATED (D129, subject S17).

    I named the mechanism that has a task run in an account's session, then wrote that name into the code, the logs,
    the design and the operations inventory. The glossary held thirty-two words and not that one, for the plain
    reason that it had never been presented: the owner could neither read it nor refuse it.

    The validated words say which app runs the task, the way the two apps are already named. The function and the
    exchange files were renamed with them.

    A ceiling of zero, on the French term and on the identifier alike, so neither comes back one file at a time.
#>
$DESKTOP_CEILING = 0

$FRENCH_WORDS = @(
    'marquer','appliquer','repartir','verrou','carte','compte','tache','chemin',
    'fichier','dossier','ligne','colonne','hauteur','largeur','bouton','fenetre',
    'sonde','lisere','groupe','manquant','manquement','echec','reussi','occupe',
    'racine','cible','etat','donnee','reglage','recuperation','depot','voie',
    'piege','porteur','minuteur','puce','titre','resume','mesurer','ecrire',
    'creer','rendre','suivre','aucun','deja','avant','apres','faits','morceaux',
    'partie','parties','jeu','ferme','permis','ouvre','valeur','valeurs','toutes','noms',
    'jours','duree','attente','sortie','entree','ordre','ordres','libelle','retrait',
    'demande','demarrage','arret','vus','recue','fermeture','ouverture','plafond',
    'geneur','moyenne','nombre','taille','seuil','texte','icone','nom','lourde','utile',
    'cadence','bouchon','silencieux','fenetres','gourmand'
)

<#
    THE ENGLISH WORDS THAT CARRY A FRENCH ONE INSIDE THEM.

    The test above is a plain Contains, which is what makes the lexicon cheap and predictable. But "detached"
    contains "tache": `Start-DetachedAction`, `detachedHead` and `detachedAllowedIn` were counted as French for
    three weeks, and renaming them would have made the code WORSE -- they are correct English.

    So these words are taken out of the name before it is tested. The list stays short and each entry is an English
    word that really appears in this repository: a long list would end up hiding a real French name.
#>
$ENGLISH_CARRYING_FRENCH = @('detached', 'detach')

<#
    THE LEXICON OF FILE NAMES is wider than the one for identifiers: a file name often carries the GESTURE and
    not the technical vocabulary of the code. That is exactly what got through on 31/08: not one of the words in
    the list above appeared in the name that slipped by.

    The Atelier is NOT in it: that is the proper name of the development tool (D28), not a French word left
    lying around.
#>

$FRENCH_FILE_WORDS = $FRENCH_WORDS + @(
    'reprise','essai','sauvegarde','deploiement','journal','outil','aide','demarrage',
    'arret','jour','nettoyage','verification','securite','utilisateur','parametre',
    'liste','recherche','lancement','preparation','correction','controle',
    'comptes','installation','mise','relance','affichage','langue','erreur'
)

# The COMMENT lexicon: function words, the ones no French sentence can avoid. Looking for
# technical vocabulary instead would flag English too.
# WORDS THAT ARE ALSO ENGLISH ARE NOT IN THE LEXICON. "on", "car" and "plus" were, and an
# English comment saying "on 03/09" counted as French: the ratchet then refuses the very
# conversion it exists to obtain. A word only belongs here if reading it settles the
# question.
$FRENCH_COMMENT_WORDS = @(
    'le','la','les','un','une','des','du','de','et','ou','qui','que','quoi','dont','pas',
    'pour','dans','avec','sans','sous','est','sont','etre','ete','fait','faire',
    'il','elle','nous','vous','ils','elles','ce','cette','ces','celui','celle',
    'mais','donc','quand','alors','ainsi','moins','tout','toute','tous',
    'chaque','meme','autre','deja','encore','jamais','toujours','ici','la-bas','par'
)

$repoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
. (Join-Path $repoRoot 'scripts/lib/console-ui.ps1')   # le meme affichage que partout
$skipped   = @('.claude', '.git', 'dist', 'node_modules', 'local', 'var')   # .claude : les worktrees y vivent ; var : le clone du service aussi (D112)
$pattern    = 'function\s+([A-Za-z][\w-]*)|\$([a-zA-Z][\w]*)\s*=|(?:let|const|var|function)\s+([a-zA-Z][\w]*)|\]\s*\$([a-zA-Z][\w]*)|\.([A-Za-z][\w]*)\s*='

$total = 0
$perFile = @{}
$names = @{}

foreach ($f in (Get-ChildItem -LiteralPath $repoRoot -Recurse -File -Include '*.ps1','*.html','*.psd1','*.js','*.pode' -ErrorAction SilentlyContinue)) {
    $rel = $f.FullName.Substring($repoRoot.Length).TrimStart([char]92, [char]47).Replace([char]92, [char]47)
    if ($skipped | Where-Object { $rel -like ($_ + '/*') -or $rel -like ('*/' + $_ + '/*') }) { continue }
    # ONE FILE'S KEYS ARE FRENCH WORDS ON PURPOSE: check-encoding carries the accent dictionary, `'etat' =
    # 'etat accentue'`. Those keys are DATA -- the very list that lets it find a missing accent -- and counting
    # them would ask for the dictionary to be translated out of existence. Same exception as the files that state
    # the banned word below.
    if ($rel -eq 'scripts/dev/check-encoding.ps1') { continue }
    # AND ONE FILE ANSWERS TO SOMEONE ELSE'S CONTRACT. scripts/hooks/no-kill.ps1 replies to Claude Code's hook
    # protocol, whose answer keys are `permissionDecision` and `permissionDecisionReason`. They read as French to
    # the measure and are not ours to rename: renaming them would simply stop the hook from being obeyed, and
    # composing them from fragments to slip past the count would be worse -- it would hide a name rather than
    # answer for it. Added 05/12, with the hook that refuses to kill the owner's processes.
    if ($rel -eq 'scripts/hooks/no-kill.ps1') { continue }
    $text = Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
    if (-not $text) { continue }
    $n = 0
    <#
        THE NAMES ARE READ FROM THE SYNTAX TREE, not from a pattern.

        The pattern below sees a variable, a function, a declaration and a property WRITTEN TO. It does NOT see a
        HASHTABLE KEY -- `titres = @(...)` -- and a contract key is exactly that: eleven French keys of the update
        sheet crossed to the page for weeks while this script printed 4, then 0. The tree sees them, and it sees a
        parameter whose name is only ever written once. The pattern stays for `.html`, which has no tree here.

        AND FOR `.js` AND `.css` SINCE 17/10, because the panel's own code left the page (S25, UI-ASSETS). A
        measure that reads a file BY ITS EXTENSION falls when the code moves, and the fall is pure
        bookkeeping: the style took 74 French comment lines to `panel.css` and the count went 713 -> 639, then
        the script took 541 more to `panel.js` and it went to 98. Not one French word had been translated.

        WHAT IS COUNTED IS A NAME WE GIVE: a function, a parameter, a variable being assigned, a key, a property
        being written. Never a name we READ -- `.Name` of a Windows object is not ours to translate.
    #>
    $found = @()
    if ($rel -like '*.ps1' -or $rel -like '*.psd1') {
        $errors = $null; $tokens = $null
        $tree = [System.Management.Automation.Language.Parser]::ParseInput($text, [ref]$tokens, [ref]$errors)
        if ($errors.Count) {
            # A file that does not parse is check-powershell's business. Here we fall back on the pattern rather
            # than counting nothing, which would be a hole in the ratchet exactly when the code is broken.
            foreach ($m in [regex]::Matches($text, $pattern)) {
                foreach ($g in 1..5) { if ($m.Groups[$g].Success -and $m.Groups[$g].Value) { $found += $m.Groups[$g].Value; break } }
            }
        } else {
            foreach ($node in $tree.FindAll({ param($x) $x -is [System.Management.Automation.Language.FunctionDefinitionAst] }, $true)) { $found += $node.Name }
            foreach ($node in $tree.FindAll({ param($x) $x -is [System.Management.Automation.Language.ParameterAst] }, $true)) { $found += $node.Name.VariablePath.UserPath }
            foreach ($node in $tree.FindAll({ param($x) $x -is [System.Management.Automation.Language.AssignmentStatementAst] }, $true)) {
                $left = $node.Left
                if ($left -is [System.Management.Automation.Language.ConvertExpressionAst]) { $left = $left.Child }
                if ($left -is [System.Management.Automation.Language.VariableExpressionAst]) { $found += $left.VariablePath.UserPath }
                elseif ($left -is [System.Management.Automation.Language.MemberExpressionAst] -and
                        $left.Member -is [System.Management.Automation.Language.StringConstantExpressionAst]) { $found += $left.Member.Value }
            }
            foreach ($node in $tree.FindAll({ param($x) $x -is [System.Management.Automation.Language.HashtableAst] }, $true)) {
                foreach ($pair in $node.KeyValuePairs) {
                    if ($pair.Item1 -is [System.Management.Automation.Language.StringConstantExpressionAst]) { $found += $pair.Item1.Value }
                }
            }
        }
    } else {
        foreach ($m in [regex]::Matches($text, $pattern)) {
            foreach ($g in 1..5) { if ($m.Groups[$g].Success -and $m.Groups[$g].Value) { $found += $m.Groups[$g].Value; break } }
        }
    }
    foreach ($name in $found) {
        if (-not $name) { continue }
        $lower = $name.ToLowerInvariant()
        foreach ($english in $ENGLISH_CARRYING_FRENCH) { $lower = $lower.Replace($english, '') }
        foreach ($word in $FRENCH_WORDS) {
            if ($lower.Contains($word)) {
                $n++; $total++
                if (-not $names.ContainsKey($name)) { $names[$name] = 0 }
                $names[$name]++
                break
            }
        }
    }
    if ($n) { $perFile[$rel] = $n }
}

# THE WORD « tray », wherever it is written: content and file name alike, over the same files as above.
$trayTotal = 0
$trayFiles = @()
foreach ($f in (Get-ChildItem -LiteralPath $repoRoot -Recurse -File -Include '*.ps1','*.html','*.psd1','*.php','*.py','*.json','*.yaml','*.cmd' -ErrorAction SilentlyContinue)) {
    $rel = $f.FullName.Substring($repoRoot.Length).TrimStart([char]92, [char]47).Replace([char]92, [char]47)
    if ($skipped | Where-Object { $rel -like ($_ + '/*') -or $rel -like ('*/' + $_ + '/*') }) { continue }
    $n = 0
    if ($rel -match '(?i)tray') { $n++ }
    $text = Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
    # THREE FILES STATE THE RULE, and stating it means writing the word. check-labels owns what is DISPLAYED and
    # already refuses the isolated word in lang/fr.json; this count owns everything else.
    $statesTheRule = @('scripts/dev/check-labels.ps1', 'scripts/dev/check-naming.ps1', 'lang/fr.json')
    if ($text -and $statesTheRule -notcontains $rel) {
        $n += ([regex]::Matches($text, '(?i)tray')).Count
    }
    if ($n) { $trayTotal += $n; $trayFiles += $rel }
}

# THE INVENTED TERM, wherever it is written (D129): the French words and the identifier that carried the notion.
# `desktop-heap` is Windows' own "Desktop Heap", named by Windows and not by me, so it is not counted.
$desktopTotal = 0
$desktopFiles = @()
foreach ($f in (Get-ChildItem -LiteralPath $repoRoot -Recurse -File -Include '*.ps1','*.html','*.psd1','*.php','*.py','*.json','*.yaml','*.cmd','*.md' -ErrorAction SilentlyContinue)) {
    $rel = $f.FullName.Substring($repoRoot.Length).TrimStart([char]92, [char]47).Replace([char]92, [char]47)
    if ($skipped | Where-Object { $rel -like ($_ + '/*') -or $rel -like ('*/' + $_ + '/*') }) { continue }
    # THE PLACES THAT STATE THE RULE write the term in order to forbid it: this file, the decision that settles it,
    # the glossary entry that replaces it, and the dated records that say what was written that day.
    $statesIt = @('scripts/dev/check-naming.ps1', 'doc/progress/decisions.md',
                  'doc/en/developing/glossary.md', 'notes/subjects.md')
    if ($statesIt -contains $rel -or $rel -like 'notes/evidence/*') { continue }
    $text = Get-Content -LiteralPath $f.FullName -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
    if (-not $text) { continue }
    $n = ([regex]::Matches($text, '(?i)ordres? de bureau')).Count
    $n += ([regex]::Matches($text, 'DesktopAction')).Count
    $n += ([regex]::Matches($text, "desktop-(?!heap)")).Count
    if ($n) { $desktopTotal += $n; $desktopFiles += $rel }
}

<#
    THE FILE NAMES. The same lexicon, the same ratchet.

    We look only at what we WRITE: the scripts and the libraries. The documents stay in French -- it is the
    project's language -- and so do the labels.
#>
$fileTotal = 0
$frenchFiles = @()
foreach ($f in (Get-ChildItem -LiteralPath $repoRoot -Recurse -File -Include '*.ps1','*.psm1','*.cmd','*.vbs' -ErrorAction SilentlyContinue)) {
    $rel = $f.FullName.Substring($repoRoot.Length).TrimStart([char]92, [char]47).Replace([char]92, [char]47)
    if ($skipped | Where-Object { $rel -like ($_ + '/*') -or $rel -like ('*/' + $_ + '/*') }) { continue }
    $base = [IO.Path]::GetFileNameWithoutExtension($f.Name).ToLowerInvariant()
    foreach ($word in $FRENCH_FILE_WORDS) {
        if ($base -match ('(^|[-_.])' + $word)) { $fileTotal++; $frenchFiles += $rel; break }
    }
}

<#
    COMMENTS FOLLOW THE SAME RULE (D115).

    A comment is part of the code and is read with it, so it is written in English. The
    conventions page long said the opposite and the whole codebase complied -- hence the
    same ratchet as for identifiers, rather than a mass rewrite.

    A comment LINE counts as French as soon as it carries one word of the lexicon below.
    Displayed labels and log messages are not comments: they stay in French, and a line of
    code holding one is never counted.
#>
$commentTotal = 0
$commentPerFile = @{}
# AND THE PAGE IS CODE. This count read `.ps1` and `.psd1` only, so the 614 French comment lines of index.html
# were never counted while the script announced zero for the whole repository. A `//` or `/* */` comment of the
# page follows D115 like any other.
foreach ($f in (Get-ChildItem -LiteralPath $repoRoot -Recurse -File -Include '*.ps1','*.psd1','*.html','*.js','*.css','*.pode' -ErrorAction SilentlyContinue)) {
    $rel = $f.FullName.Substring($repoRoot.Length).TrimStart([char]92, [char]47).Replace([char]92, [char]47)
    if ($skipped | Where-Object { $rel -like ($_ + '/*') -or $rel -like ('*/' + $_ + '/*') }) { continue }
    $n = 0
    $inBlock = $false
    $web = ($rel -like '*.html' -or $rel -like '*.js' -or $rel -like '*.css' -or $rel -like '*.pode')
    foreach ($line in (Get-Content -LiteralPath $f.FullName -Encoding UTF8 -ErrorAction SilentlyContinue)) {
        $trimmed = "$line".Trim()
        if ($web) {
            # The page's own comment marks. A line that OPENS a block counts from that line on, and `//` is only
            # taken at the START of a line: in the middle it is as often an address as a comment.
            if ($trimmed -like '/*' + '*' -or $trimmed -like '<!--*') { $inBlock = $true }
            $isComment = $inBlock -or $trimmed.StartsWith('//')
            if ($trimmed -like '*' + '*/*' -or $trimmed -like '*-->*') { $inBlock = $false }
        } else {
        if ($trimmed -like '<#*') { $inBlock = $true }
        $isComment = $inBlock -or $trimmed.StartsWith('#')
        if ($trimmed -like '*#>*') { $inBlock = $false }
        }
        if (-not $isComment) { continue }
        <#
            A HEADER IS A DECLARATION, NOT PROSE. The rights, execution and label keywords of an action's header are
            READ BY THE CODE -- check-operations parses them, the loader obeys them -- and their keywords are French
            by construction. Counting them meant that adding one action, header included, broke the ratchet while not
            one sentence of French had been written (29/09).
        #>
        if ($trimmed -match '^#\s*@[a-zA-Z]+\s*:') { continue }
        $lower = $trimmed.ToLowerInvariant()
        foreach ($word in $FRENCH_COMMENT_WORDS) {
            if ($lower -match ('(^|[^a-z])' + $word + '([^a-z]|$)')) { $n++; $commentTotal++; break }
        }
    }
    if ($n) { $commentPerFile[$rel] = $n }
}

# A RATCHET THAT REPORTS WITHOUT REFUSING IS NOT A RATCHET. This one said the ceiling was
# exceeded and still exited 0: I added twelve French comment lines on 03/09 and the check
# was green. The verdict waits for the end -- all three counts get said first -- but it now
# falls.
$commentExceeded = $false
$pythonExceeded = $false

# THE REPOSITORY'S PYTHON FILES, counted like the rest: on what git actually tracks.
$pythonFiles = @()
foreach ($f in (Get-ChildItem -LiteralPath $repoRoot -Recurse -File -Filter '*.py' -ErrorAction SilentlyContinue)) {
    $rel = $f.FullName.Substring($repoRoot.Length).TrimStart([char]92, [char]47).Replace([char]92, [char]47)
    if ($skipped | Where-Object { $rel -like ($_ + '/*') -or $rel -like ('*/' + $_ + '/*') }) { continue }
    $pythonFiles += $rel
}
Write-Info (Get-Label 'check-naming.commentaires-francais-plafond' $commentTotal $COMMENT_CEILING)
if ($commentTotal -gt $COMMENT_CEILING) {
    $commentExceeded = $true
    Write-Fail (Get-Label 'check-naming.commentaires-au-dessus' ($commentTotal - $COMMENT_CEILING))
    if ($Detail) {
        foreach ($e in ($commentPerFile.GetEnumerator() | Sort-Object Value -Descending | Select-Object -First 12)) {
            Write-Detail ("{0,10}  {1}" -f $e.Value, $e.Key)
        }
    }
} elseif ($commentTotal -lt $COMMENT_CEILING) {
    Write-Ok (Get-Label 'check-naming.commentaires-en-baisse' ($COMMENT_CEILING - $commentTotal))
}

Write-Info (Get-Label 'check-naming.identifiants-francais-plafond' $total $CEILING)
Write-Info (Get-Label 'check-naming.fichiers-francais-plafond' $fileTotal $FILE_CEILING)
Write-Info (Get-Label 'check-naming.fichiers-python' $pythonFiles.Count)
Write-Info (Get-Label 'check-naming.tray-plafond' $trayTotal $TRAY_CEILING)
Write-Info (Get-Label 'check-naming.terme-invente-plafond' $desktopTotal $DESKTOP_CEILING)
# EVERY .py SAYS WHY IT IS PYTHON, in its own header. Nothing is counted any more: it is read.
$pythonWithoutReason = @()
foreach ($rel in $pythonFiles) {
    $head = (Get-Content -LiteralPath (Join-Path $repoRoot $rel) -Encoding UTF8 -TotalCount 40 -ErrorAction SilentlyContinue) -join ' '
    if ($head -notmatch [regex]::Escape($PYTHON_REASON_HEADING)) { $pythonWithoutReason += $rel }
}
if ($pythonWithoutReason.Count) {
    $pythonExceeded = $true
    Write-Fail (Get-Label 'check-naming.python-sans-raison' $pythonWithoutReason.Count $PYTHON_REASON_HEADING)
    foreach ($rel in $pythonWithoutReason) { Write-Detail $rel }
} elseif ($pythonFiles.Count) {
    Write-Ok (Get-Label 'check-naming.python-argumentes' $pythonFiles.Count)
}

if ($Detail) {
    foreach ($e in ($perFile.GetEnumerator() | Sort-Object Value -Descending)) {
        Write-Info ("{0,5}  {1}" -f $e.Value, $e.Key)
    }
    # THE "-join" WAS OUTSIDE THE BRACKET: Get-Label received the array, and displayed "System.Object[]". A
    # checker that counts without being able to say WHAT only serves to return the verdict, not to fix it.
    $liste = (($names.GetEnumerator() | Sort-Object Value -Descending |
               Select-Object -First 30 | ForEach-Object { $_.Key }) -join ', ')
    Write-Host (Get-Label 'check-naming.noms' $liste) -ForegroundColor DarkGray
}

if ($fileTotal -gt $FILE_CEILING) {
    Write-Fail (Get-Label 'check-naming.fichiers-plafond-depasse' ($fileTotal - $FILE_CEILING))
    foreach ($rel in $frenchFiles) { Write-Detail $rel }
    Write-Warn (Get-Label 'check-naming.un-fichier-se-nomme-en-anglais')
    exit 2
}
if ($fileTotal -lt $FILE_CEILING) {
    Write-Ok (Get-Label 'check-naming.fichiers-de-moins' ($FILE_CEILING - $fileTotal) $fileTotal)
}

if ($total -gt $CEILING) {
    Write-Fail (Get-Label 'check-naming.le-plafond-est-depasse' ($total - $CEILING))
    Write-Warn (Get-Label 'check-naming.les-nouveaux-noms-ecrivent')
    exit 2
}
if ($trayTotal -gt $TRAY_CEILING) {
    Write-Fail (Get-Label 'check-naming.tray-au-dessus' $trayTotal)
    foreach ($rel in $trayFiles) { Write-Detail $rel }
    exit 2
}
if ($desktopTotal -gt $DESKTOP_CEILING) {
    Write-Fail (Get-Label 'check-naming.terme-invente-au-dessus' $desktopTotal)
    foreach ($rel in $desktopFiles) { Write-Detail $rel }
    exit 2
}
if ($commentExceeded -or $pythonExceeded) { exit 2 }
if ($total -lt $CEILING) {
    Write-Ok (Get-Label 'check-naming.de-moins-que-le' ($CEILING - $total) $total)
    exit 0
}
Write-Ok (Get-Label 'check-naming.plafond-tenu-aucun-identifiant')
exit 0
