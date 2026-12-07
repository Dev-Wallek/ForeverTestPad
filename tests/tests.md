# Offene Tests im Spiel

Gesammelt aus den Plänen; ist ein Test bestanden, wird er hier gestrichen und im Plan abgehakt. Jedes Mal mit achten: kein `ADDON_ACTION_BLOCKED`, keine Taint-Meldung. Was einen Kampf braucht, steht gesammelt unter „Kampf“.

## Auktionspreise und Schwellen (S-69, S-91)

Der Scan geht höchstens alle 15 Minuten, also zwischen den Punkten warten.

86. Auktionshaus öffnen: „scanning…“ und nach einer Weile „auction scan done: …“ im Chat, kein Fehler. Danach `/dump ImprovedForever.Auction.Price(<itemID>)` für ein Item mit Preis: drei Zahlen (Schnitt der fünf billigsten, üblicher Preis, Tage); für ein unbekanntes: nichts.
87. Einstellungen, Auction-Tab, „Auction window“ aus, Auktionshaus öffnen: das Fenster des Spiels erscheint; nach 15 Minuten läuft der Scan trotzdem, Tooltips zeigen „Auction: usually / lowest“, `Price` gibt dieselben drei Zahlen. Danach „Auction window“ wieder an.
88. Sell-Tab: ein graues Item, das im Auktionshaus deutlich mehr bringt (z. B. Zerbrochener Fangzahn), steht unter „Auction“, nicht unter „Sell to a vendor“. Im Auction-Tab „Gain at least“ über seinen Gewinn: das Item wandert zurück; danach auf 1 silver (der Standard; dein gespeicherter Wert ist vermutlich noch „Any gain“).
95. Kaufen-Tab, linker Stick einmal hoch (vom ersten Eintrag): „Below vendor price“ zeigt nach einem neuen Scan Items mit grünem Abzeichen „+X each · +Y for N“ (Gewinn je Stück und für das billigste Angebot mit N Stück), der größte Gewinn je Stück oben; Auction-Tab „Below vendor: at least“ auf 1 silver: Items mit weniger Gewinn je Stück verschwinden; oder „Nothing under a vendor's pay in the last scan“. Ein Item kaufen: die Zeile rechnet neu oder verschwindet. In „Alle“ eines anderen Bereichs trägt ein Item unter Händlerpreis dasselbe Abzeichen (S-90).
103. Einstellungen, Auction-Tab, „Clear this realm's prices“ (zweimal), Auktionshaus öffnen, Scan abwarten. Kaufen: Silberrute suchen: die Zeilen zeigen „58 × 3 39 each“ wie das Fenster des Spiels, „Hold to Buy“ den Preis eines Stücks; Silberrute steht nicht unter „Below vendor price“; Tooltip „Auction: lowest“ etwa 3 Silber (`fix/auction-unit-price`).
104. Kaufen, Filter (L3) „Usable only“ an, z. B. Rüstung: nur Teile, die du tragen kannst, wie mit „Nur nutzbare“ im Fenster des Spiels; eine Qualität ankreuzen: nur diese (`fix/auction-buy-filters`).
106. Nach drei Tagen mit Scans: Kaufen, linker Stick zweimal hoch von der ersten Kategorie: „Bargains“ zeigt Items mit grünem „-NN%“-Abzeichen, die größte Ersparnis oben (oder „Nothing well under its usual price“); Auction-Tab „Bargains at“ auf 20 %: mehr Einträge (S-97).
99. Tooltip eines Stapels in der Tasche (z. B. 12 Leinenstoff): „Auction: usually ×12“ und „lowest ×12“ zeigen den ganzen Stapel, dahinter in Klammern grau ein einzelnes; ein einzelnes Item: nur der eine Preis, kein „×“.

## Wheel „Cancel buffs“ (S-72)

90. Im Wheels-Tab ein Wheel der Art „Cancel buffs“ anlegen und auf eine R3-Kombination legen: Seite „Class“ zeigt die Abbrech-Buffs deiner Klasse (Druide: Gestalten, Schurke: Verstohlenheit …), nicht aktive grau; Seite „On you“ die übrigen Buffs. Einen Buff wählen bricht ihn ab; das Wheel zeigt ihn danach grau bzw. nicht mehr.
91. Im Kampf: Gestalt bzw. Verstohlenheit (oder einen anderen Buff, der vor dem Kampf da war) über das Wheel abbrechen, je dreimal: kein `ADDON_ACTION_BLOCKED`. Ein im Kampf neu erhaltener Buff erscheint nach dem Kampf im Wheel.

## Eckige Minikarte (S-73)

92. `/console taintLog 1`, Minimap-Tab → „Look“ → „Square minimap“ an: Karte eckig, kein runder Rahmen oder Kompassring mehr, kein schraffierter weißer Kreis (Quest-Gebiet) auf der Karte, beim Ausschalten kommt der Rand eines Quest-Gebiets wieder, Addon-Knöpfe (Titan, BagSync) am Rand; Spiel-Option „Minikarte drehen“ an und aus: bleibt eckig. Wieder aus: rund wie vorher, ohne `/reload`. Nach `/reload` mit „an“: gleich eckig.
93. Mit eckiger Karte: Zoomen, Klick auf die Karte, Tracking-Menü aus dem Radialmenü, Charakter öffnen und mit B schließen, ein Kampf; je dreimal. Dann `/console taintLog 0`, `/reload`: `taint.log` nennt `ImprovedForever_Minimap` nicht, kein `ADDON_ACTION_BLOCKED`. Ich trage das Ergebnis in `docs/taint.md` ein.

## Test-Fenster (S-74)

94. `/reload`, `/tp tests`: das Fenster zeigt Test 86 (oder den ersten offenen aus `next-tests.md`), Esc schließt es; mit dem Pad: Cursor auf den Knöpfen, A drückt, rechter Stick scrollt den Text. Start: die Haken kommen, das Band oben erscheint bei geschlossenem Fenster. Screenshot: Fenster kurz weg, Bild im Ordner `Screenshots`. Überspringen springt zum nächsten. `/reload`; ich lese das Ergebnis mit `tools/test_results.lua`.

## Info-Leiste (S-92 bis S-94)

97. `ImprovedForever_Panel` verlinkt und an, `/reload`: oben eine dunkle Leiste mit „Level … %“ und dem Geld. Die Leiste steht immer oben, im Panel-Tab gibt es keine Ortswahl. Panel-Tab „Experience as numbers“ an: „Level N  aktuell / max  (noch X)“ mit Tausenderpunkten; aus: wieder Prozent. Ausrüstung: Haltbarkeit des am meisten abgenutzten Teils in %, orange unter 50, rot unter 25; nach Tod oder Reparatur ändert sie sich; Tooltip listet die abgenutzten Teile. Maus über einen Eintrag: Tooltip mit den genauen Zahlen.
98. Erfahrung per Kill oder Quest, Geld per Kauf und Verkauf: beide Zeilen ändern sich sofort. „Money this session“ an: grünes Plus nach einem Verkauf, rotes Minus nach einem Kauf. „Money“ auf „Move earlier“: Geld steht vorn; „Hide“: weg. Taint-Log an, Postkasten, Händler, Charakterfenster je dreimal öffnen und schließen: kein Blockiert-Fenster.

## Bags & Bank (S-82 bis S-85, S-96, S-186)

100. `ImprovedForever_Bags` verlinken und an, `/reload`, einmal die Bank öffnen und schließen; mit einem zweiten Charakter einloggen und dort auch; Spiel ganz beenden und neu starten: `/if bags`, Y zeigt beide Charaktere, jeder mit Taschen und Bank.
101. Taint-Log an, Fenster offen, dann ein Spielfenster (Charakter) öffnen, mit L2/R2 hin und her, schließen; einen Kampf beginnen: das Fenster schließt; im Kampf `/if bags`: es öffnet und bleibt, mit der Maus bedienbar, nach dem Kampf mit dem Pad. Kein Blockiert-Fenster.
102. Mit dem Pad: D-Pad über die Plätze (hoch/runter springt über Taschen-Überschriften in die richtige Spalte), der Tooltip des Spiels steht am gewählten Platz, L1/R1 Taschen/Bank, Y Charakter wählen, R3 öffnet das Wiki, B schließt. Mit der Maus: Tooltip, Mausrad, Klick aufs Porträt, mittlere Maustaste aufs Item.

105. Bags & Bank offen, ohne anderes Fenster: Select: Glow und Legende weg, die Figur läuft mit dem Pad; Select noch einmal: das Fenster hat das Pad wieder, ohne dass das Spiel etwas meldet. Mit dem Charakterfenster daneben: Select gibt das Pad dorthin, L2/R2 zurück. Taschen des Spiels öffnen: links daneben ein Taschen-Knopf mit RB+LS darunter; Klick oder R1 halten + L3 öffnet Bags & Bank, L3 allein sortiert weiter. So geöffnet steht es neben den Spieltaschen und bleibt dort, auch beim Suchen darin; Knopf und Modul tragen das neue Rucksack-Symbol. Die Tastenleiste unter dem Fenster steht ganz auf dem Bildschirm (S-96).
211. `/reload`, mit zwei Charakteren je einmal einloggen; `/if bags`, L1/R1 bis „Equipment“: jeder Platz wie im Charakterfenster, Name in Qualitätsfarbe, Platzname und Itemlevel daneben, leere Plätze mit Platzsymbol; kein Name wird vom Cursor der rechten Spalte verdeckt. D-Pad über beide Spalten: der Tooltip passt zum Platz, auf einem leeren Platz steht keiner. Y: der andere Charakter, der Reiter bleibt „Equipment“; ein Charakter, der noch nicht eingeloggt war, zeigt „Equipment not seen yet“. Bei offenem Fenster mit der Maus ein Teil im Charakterfenster ablegen: nach etwa einer Sekunde ist der Platz leer (S-186).
212. Mit einem Charakter, der Munition nutzt, `/console scriptErrors 1`: „Equipment“ zeigt unten rechts die Munition mit ihrer Anzahl. Im Kampf schießen und looten: kein Fehlerfenster; nach dem Kampf zeigt `/if bags` das Gelootete und die neue Munitionszahl (S-186).

## Berufskarte (professions.md)

`ImprovedForever_Professions` an, `/reload`.

107. Berufsfenster öffnen, ein Rezept wählen: daneben (nicht darüber) die Karte „Levelling“ mit Farbleiste und „You: N“, „Chance of a point“, „Until grey: about N crafts“, „You can make“, den Zutaten mit Preis und Quelle (Händler, Auktion oder „?“) samt Summe, dazu Verkauf an Händler und im Auktionshaus, je mit Gewinn. Drei Rezepte prüfen: ein oranges, ein gelbes oder grünes, ein graues („Grey: no more points“). Ein anderes Rezept wählen und eines herstellen: die Karte rechnet neu. Fenster mit B schließen: Karte weg, kein Blockiert-Fenster.
108. In einem Beruf mit gelben oder grünen Rezepten: `/if prof audit`, im Chat „N recipes checked, M differ“; `/reload`, ich lese `profAudit`.

## Karte, Zauberstab, Neuladen, Schalter

109. Map-Tab „Tap to open and close“ an, die Karte auf eine freie Taste legen (z. B. L3): einmal tippen öffnet, noch einmal schließt. Karte öffnen und mit B schließen, dann tippen: öffnet beim ersten Druck. Auch im Kampf.
110. Mit Zauberstab: General-Tab „Square shoots the wand“ an, Ziel wählen, X: der Zauberstab schießt; auch im Kampf; ohne Zauberstab bleibt X wie vorher.
111. General-Tab „Reload the interface“ mit A: das Interface lädt neu.
112. General-Tab „Double tap Menu opens this panel“ und „Other addons' windows in L2 / R2“ je aus, `/reload`, wieder an, `/reload`: beide bleiben an und wirken.
113. Fischsammlung (`/if fishbook`) und Bags & Bank (`/if bags`) mit dem Pad: Glanz und Cursor, die Fenster des Spiels gedimmt, L2/R2 wechselt zu einem offenen Spielfenster und zurück, B und Esc schließen, danach steuert der Pad wieder das Spiel. Kein Blockiert-Fenster.

## Fenster anderer Addons (S-32)

72. Fenster anderer Addons, die Esc schließt (z. B. BagSync `/bgs`, Auctionator): öffnen, es hat den Pad (Cursor, Legende, Glanz falls das Fenster einen hat), D-Pad läuft durch Knöpfe und Häkchen, A drückt, B schließt; neben einem Spielfenster (Charakter) wechselt L2/R2 hin und her; aus dem ImprovedForever-Fenster geöffnet bekommt es den Pad, zu: das ImprovedForever-Fenster hat ihn wieder. Baganator wie vorher (Test 33, 67). General-Tab „Other addons' windows in L2 / R2“ aus: diese Fenster lassen den Pad dem Spiel, ein offenes gibt ihn sofort ab; wieder an: wie vorher, ohne `/reload`. Fenster, die nicht passen oder sich falsch verhalten, bitte nennen.

## Icons

12. Addon-Liste des Spiels: das Addons-Modul zeigt das Puzzleteil.

## Addons-Modul

14. `/if addons dump`: jedes installierte Addon mit Befehl, Einstellungsseite, Fach oder Starter steht in seiner Gruppe (u. a. `/sal`, `/if`, `/bgs`, `/bgr`, `/syn`, `/fcore`, `/spoken`).
23. Tab "Addons" mit Puzzle-Icon im ImprovedForever-Fenster; `/if addons` öffnet das Fenster auf ihm, auch wenn es schon auf einem anderen Tab offen ist.
24. Gruppen alphabetisch nach Addon-Titel, je eine Überschrift; D-Pad hoch/runter und linker Stick gehen durch die Einträge über die Überschriften hinweg, L1/R1 springt zum ersten Eintrag des vorigen/nächsten Addons, Mausrad scrollt, Cursor nur auf dem gewählten Eintrag.
25. Legende: auf einem Befehl "Run", auf Einstellungsseite, Fach oder Starter "Open"; auf einer Seite, die nicht öffnet ("not openable" im Dump), kein A.
26. A auf `/bgs` und `/titanpanel`: läuft wie getippt, ohne Blockade-Meldung im Chat; je dreimal. Dasselbe per Mausklick auf die Zeile.
27. A auf die Einstellungsseite eines Addons (z. B. BagSync) und auf einen Titan-Starter: sie öffnen sich.
28. Öffnet sich dabei oder sonst ein Fenster, das Forever kennt (Einstellungen, Charakter per Taste): es hat Glanz, Cursor und Pad, das ImprovedForever-Fenster bleibt offen ohne Glanz, Cursor und Legende; das neue Fenster liegt nicht verdeckt unter ihm.
29. Dieses Fenster mit B schließen: das ImprovedForever-Fenster hat den Pad sofort wieder (Glanz, Cursor, Legende), auch wenn vorher schon Charakter offen war.
30. Vom neuen Fenster mit L2/R2 Richtung ImprovedForever-Fenster: es bekommt den Pad, das andere bleibt offen; ebenso per Menü-Doppeldruck, Umschalt-Taste und `/if addons`, das Fenster schließt dabei nicht.
31. Esc im neuen Fenster, das alles schließt: kein Fehler, die Tasten gehören danach dem Spiel bzw. dem ImprovedForever-Fenster, falls es offen blieb.
68. Zuletzt geöffnet hat den Pad: aus dem ImprovedForever-Fenster das Wiki (Addons-Tab oder Befehl) öffnen, ebenso aus den Taschen „Zerstören“: das neue Fenster leuchtet, das alte nicht; schließen gibt den Pad zurück. Gegenprobe beim Händler: Händlerfenster und automatisch geöffnete Taschen, der Pad bleibt beim Händler (S-57).
69. Taint-Log für die Ausnahmen (S-58), je Fall dreimal, danach ein gamepad-fokussiertes Spielfenster (Charakter) schließen: `/console taintLog 1`, dann (a) eine Quest mit Belohnungen bei einem NPC öffnen, mit installiertem Spoken_Quests (Compendium-Knopf, automatisches Scrollen zu den Belohnungen); (b) im Addons-Tab mit A eine Einstellungsseite öffnen; (c) bei offenem ImprovedForever-Fenster ein Spielfenster öffnen. Den Kampf danach siehe „Kampf“. Dann `/console taintLog 0`, `/reload`; ich lese `_forever_/Logs/taint.log` selbst.

## Immersion: Begleiter-Pads

15. RB+RT (Jäger/Hexenmeister mit 2+ Begleiter-Zaubern): unser Abbild über der RB+RT-Kachel, Loslassen wirkt den Zauber.
16. Lage und Größe der Icons passen zu den Slots.
17. Mit allen drei Pad-Stilen (`padStyle`) und mit „gleich“ (`padSame`).
18. Bearbeitungsmodus und ausgeschaltete Controller-UI: alles wie ohne unsere Änderung.

## Immersion: Quest-Belohnungen

20. Feste Einzel-Belohnung (frisch nach dem Einloggen, Item noch nicht geladen): nur mit dem D-Pad erreichbar, Tooltip erscheint.
21. Der goldene Ring zeigt mit dem Pad die Wahl, mit der A abschließt.
22. Maus-Wahl und Abschluss per Klick wie vorher.
54. Quest, die einen Zauber lehrt (z. B. „Bergbau: Leitstein“): Zauber als rundes Symbol im Raster, je Zauber eine eigene Zeile links, nach den Wahl-Belohnungen und vor den festen; das D-Pad erreicht ihn, unser Symbol leuchtet, Tooltip des Zaubers an unserem Dialog; ebenso per Maus.
55. Quest mit Währung als Belohnung (falls Forever eine hat): Symbol mit Anzahl nach den festen Gegenständen in denselben Zeilen, D-Pad, Leuchten und Tooltip wie bei Gegenständen; das Gegenstands-Symbol mit gleicher Nummer leuchtet dabei nicht.
56. Titel, Fertigkeitspunkte, Ruf (nur Hauptfraktionen, wie im Spiel-Fenster) und Ehre erscheinen als Zeilen unter „270 EP“; jeweils mit dem Spiel-Fenster (Option „NPC dialog as subtitles“ aus) vergleichen, dass nichts fehlt oder zu viel ist.
57. Noch nicht geladene Belohnung (frisch nach dem Einloggen): Fragezeichen-Symbol an ihrem Platz, das Raster verrutscht nicht, das echte Symbol erscheint von selbst, sobald die Daten da sind; D-Pad-Richtungen passen dabei zum Raster.
58. Schließen und Annehmen/Abschließen mit diesen Belohnungen ohne Taint-Fehler, dreimal.
59. `/dump GetNumQuestLogRewardFactions, GetQuestLogRewardFactionInfo` im Chat: zweimal `function` oder `nil`? Ergebnis nennen (entscheidet, ob normaler Ruf auf der Abgabe-Seite kommt). Dazu: wirken die Belohnungszeilen vollgestopft?

## Immersion: Spokens Stimme beenden

213. Mit dem Pad einen NPC mit mehreren Gesprächsseiten ansprechen (z. B. Hilda die Brecherin) und zügig die Optionen wählen: die Stimme der alten Seite hört beim Umblättern auf; X stoppt die Stimme auf jeder Seite, nicht nur auf der ersten. Das Gespräch mitten in einer Zeile schließen: Stille, keine weitere Zeile dieses NPC und kein Untertitel von Spoken danach.
214. Bindings-Tab: „Spoken: stop“ und „Spoken: skip“ (Liste „Improved Forever“) auf je eine freie Taste legen, oder auf ein Rad. Während Spoken außerhalb eines Gesprächs spricht (Ort, Buch): skip beendet die Zeile und die nächste wartende beginnt, stop beendet alles. Auch im Kampf, kein Blockiert-Fenster.

## Immersion: Gruppen-Ziel und Auren

34. In einer Gruppe ein Mitglied anwählen (Pad und Maus): kein gelber Rahmen mehr links über dem Questtracker; die Karte des Mitglieds hat eine dünne goldene Linie am äußeren Rand, beim Zielwechsel springt sie mit, ohne Ziel ist keine zu sehen.
35. Mit den Raid-Stil-Gruppenfenstern (Spiel-Option an) und ohne: in beiden kein Rahmen, kein Bereitschafts-Symbol (Bereitschaftscheck starten) an der Stelle des unsichtbaren Gruppenfensters.
36. Eigenes Begleiter-Tier anwählen: die Begleiter-Karte bekommt die goldene Linie, nur eine, dünn und scharf am äußeren Rand, kein Leuchten um Porträt, Name oder Balken.
37. Bearbeitungsmodus und Einstellung „Karten“ aus: das Spiel-Gruppenfenster mit seinem eigenen gelben Zielrahmen wie ohne unsere Änderung.
38. `/if cards`: die Healer-Karte hat die dünne goldene Linie am äußeren Rand, nichts doppelt; zusammen mit Tank- und Healer-Fokus (`/if cards tank`, `/if cards healer`) sieht man Alarmrahmen und Ziellinie beide.
39. Restzeiten (beim Ziel außerhalb des Kampfes bestanden): ebenso kurz über den Symbolen der Buff-Leiste und unter den Debuffs auf Namensplaketten.
60. In einer Gruppe sich selbst anwählen: per Pad-Gruppenring (Mitte), per Maus (Klick auf die eigene Spielerkarte) und mit F1; dazwischen ein Mitglied und wieder sich selbst: kein gelber Rahmen links oben über dem Questtracker, auch nicht kurz aufblitzend.

## Immersion: Auren-Vorrang

96. Hauptmenü (Radial) > „Stärkungseffekte“: die Buffs des Spiels erscheinen an ihrem Platz, die Auswahl sitzt auf einem davon, X bricht den gewählten ab; B zurück: wieder unsere Reihe (`fix/immersion-view-buffs`).

42. Wenige Buffs, kein Debuff (z. B. 4 Buffs): alle stehen in der Reihe, keiner fehlt. Erst mehr Buffs, als drei Zeilen fassen (UI-Maßstab sehr klein, Party-Karten weit nach links): keiner fällt weg, die Symbole rücken in allen Zeilen enger zusammen, bis alle in drei Zeilen passen.
43. Reihenfolge: die bald ablaufenden stehen am rechten Ende (zur Mitte), die Debuffs rechts von den Buffs; die unterste Zeile sitzt unten auf derselben Höhe wie vorher, Tooltips über den Symbolen wie vorher.
44. UI-Maßstab ändern oder die Party-Karten mit `partyX` verschieben, ohne `/reload`: die Zeilen werden so breit wie der neue Platz, die Symbole behalten ihre Größe.
45. Auren des Ziels: deine Debuffs zuerst, die bald ablaufenden links; mit mehr als 8 je Gruppe fallen fremde und dauerhafte weg. Namensplaketten: deine Debuffs, die bald ablaufenden zuerst, ab mehr als 5 fallen die längsten weg.
46. Effekt-Beschriftungen („Buff row“ aus, „Buffs along the bottom (experiment)“ an): ein frisch erhaltener Buff bekommt seine Beschriftung („+5 STA“), auch wenn sie im ersten Moment fehlt.
61. Begleiter: ohne Begleiter beginnt die Buff-Reihe kurz nach dem Spielerrahmen; Begleiter rufen: die Reihe rückt hinter seine Karte, ohne `/reload`; Begleiter wegschicken: sie rückt wieder zurück.
62. Gruppe mit 2 Mitgliedern, Party-Karten mit `partyX` weit nach links: die Reihe endet kurz vor der linken Karte, keine Überlappung; ein drittes Mitglied kommt dazu: das Ende rückt mit der Karte nach links. Ohne Gruppe endet die Reihe wie vorher vor dem Platz einer vollen Gruppenreihe.
63. Mehr Buffs und Debuffs, als eine Zeile fasst (viele Gruppen-Buffs, Party-Karten nach links): die weiteren brechen in eine Zeile über der ersten um (nicht nach unten, nicht verschwunden), Zeitangaben und Tooltips lesbar, höchstens drei Zeilen; ist die dritte voll, rücken die Symbole zusammen statt einer vierten Zeile, keine Aura fehlt.
64. Sehr viele Auren (Buff-Essen, alle Gruppen-Buffs, viele Procs, UI-Maßstab sehr klein, Party-Karten weit nach links): alle Auren sichtbar in höchstens drei Zeilen, die Symbole überlappen sich wie ein aufgefächerter Stapel (je mindestens ein Drittel sichtbar); stehen die Symbole zu eng, sind die Zeitangaben ausgeblendet; Tooltip mit der Maus über jedem sichtbaren Teil; nach dem Ablaufen einiger Auren rücken die Symbole wieder auf normalen Abstand, die Zeitangaben kommen zurück.
70. Buff-Reihe unter Fenstern: Bank oder Rucksack über der Reihe verdeckt die Buff-Symbole (sie liegen nicht mehr darüber); ohne Fenster zeigt die Maus über jedem Buff-Symbol seinen Tooltip, auch über der Aktionsleiste.

## Messung (S-40)

48. `/if perf 30`, dann in den 30 s nacheinander je ein Spielfenster (Charakter), den Rucksack und eines von uns (ImprovedForever-Fenster) öffnen und schließen, je zwei Sekunden Pause dazwischen: danach nennt der Chat die 10 teuersten Handler (ms/s, Aufrufe/s, langsamster Aufruf), darunter „focus changed“ und seine Teile („focus: ring bindings“, „focus: wheel keys“, „focus: overrides“, „focus: touchpad“, „touchpad: windows changed“), die 5 langsamsten Einzelaufrufe, „addons with frames over 5 ms: …“ und je Addon von uns „addon …: … ms/frame recent, … ms peak“. Im Log steht zusätzlich eine Zeitleiste: je Fokuswechsel eine Zeile mit Dauer und den `UPDATE_BINDINGS` und `CVAR_UPDATE` (mit Namen) seit der Zeile davor. Bitte auch sagen, welches Fenster beim Schließen ruckelte und ob der Pad-Stil „Shapes“ (PlayStation) ist. Danach `/reload` und Bescheid geben; das `perfLog` lese ich selbst.
49. Einstellungen im Immersion-Tab umschalten, mit dem Zurücksetzen-Symbol und „Reset all“ zurücksetzen: wirkt sofort wie vorher, auch nach `/reload`.

## Immersion: Abklingzeit beim Leistenwechsel

50. Zauber mit langer Abklingzeit (30 s+) auf eine Taste der Hauptleiste, dieselbe Taste auf der LT-Leiste leer, auf der RT-Leiste ein Zauber ohne Abklingzeit. Zaubern, LT halten und loslassen, dann RT halten: die RT-Kachel zeigt keinen Ring, keine Zeit, kein graues Icon.
51. Wie 50, aber eine Taste mit Belegung im Bindings-Tab („pad overrides“ an): auf einer Leiste ohne Abklingzeit kein fremder Ring.

## Immersion: Abklingzeit-Reihe neben der Gruppe

66. Gruppe mit 2 Mitgliedern, Zauber mit Abklingzeit wirken: die Abklingzeit-Reihe rechts beginnt kurz hinter der rechten Gruppenkarte (nicht hinter einer vollen 4er-Reihe); Party-Karten mit `partyX` nach links: die Reihe rückt mit; ein Mitglied kommt dazu oder geht: der Anfang folgt der Karte; ohne Gruppe: Anfang wie bisher.

## Verkauf: Reagenzien und andere Charaktere (S-110, S-112)

114. Ein Charakter mit Ingenieurskunst und einem Leinenumhang in den Taschen: kein Schrott-Symbol auf dem Umhang, `/if junk why` mit dem Cursor darauf sagt „Used by your Engineering“; ein Charakter ohne Ingenieurskunst nennt ihn weiter Schrott.
115. Mit einem Schneider-Twink auf demselben Realm und derselben Fraktion (einmal mit ImprovedForever eingeloggt): ein anderer Charakter ohne Schneiderei hat Leinenstoff in den Taschen; im Sell-Tab steht er unter „Keep“ mit „Used by <Twink>'s Tailoring“; ein Schneiderei-Rezept (nicht seelengebunden) ebenso mit „A recipe for <Twink>'s Tailoring“.
116. Junk-Tab, „Other characters“ aus: Leinenstoff aus 115 steht wieder unter „Sell to a vendor“; wieder an: unter „Keep“.

## Improved-Forever-Rad (S-108)

118. Wheels-Tab, Rad „Improved Forever“: zeigt die fünf Fenster wie bisher; einen Slot mit A auf „Minimap labels“ oder „Reload“ setzen, einen mit Y leeren, Rad im Spiel öffnen: es zeigt genau diese Slots und der gewählte tut, was er soll; Y gehalten setzt auf die fünf Fenster zurück. Die Liste rechts enthält nur Improved-Forever-Funktionen, die Peek map darunter.

## Peek map als Aktion (S-104, S-105)

117. Bindings-Tab: Peek map (Liste „Misc“) auf L3 legen, `/if peek`, L3 drücken und halten, loslassen, `/if peek`, `/reload`; dann `ImprovedForever.lua` aus den SavedVariables bereitstellen (Log `peekLog`). Dazu eine Emote auf L1 + L3 legen, drücken: läuft die Emote, der Autorun oder beides?
119. Eine alte Peek-map-Belegung (vor dem Update gesetzt) steht nach dem Login als Aktion „Peek map“ auf derselben Taste und hält die Karte wie vorher.
120. Peek map in einen Leisten-Slot (Kreuzleiste) legen: Druck öffnet die durchsichtige Karte (nicht die normale), nochmal drücken schließt sie; B, L1/R1 und L2/R2 tun dabei, was sie ohne Karte tun. Dasselbe aus dem Improved-Forever-Rad.
121. Peek map auf L3 (aus 117) und auf eine Tastatur-Taste: ohne „Tap to open and close“ (Map-Tab) offen nur solange gehalten, mit der Einstellung öffnet ein Druck und der nächste schließt.
122. Mit Peek map auf L3: eine Emote auf L3 doppelt legen wird abgelehnt mit „… holds the peek map: pressed twice it can't run anything“; umgekehrt (erst Doppeldruck, dann Peek map auf L3) ebenso mit Grund.

## Autorun und getippte Peek map (S-114, S-116)

123. Bindings-Tab, nichts auf L3: L3 anwählen zeigt „Runs: Autorun (game)“, L1 + L3 zeigt „+ Autorun (game): move it with the Autorun action“. Aktion „Autorun“ (Liste „Misc“) auf L1 + L3 legen: L1 + L3 läuft automatisch, L3 allein läuft nicht mehr. Autorun auf L3 doppelt oder in einen Leisten-Slot legen wird abgelehnt mit „Autorun goes only on a press of its own …“.
124. `/console taintLog 1`. Peek map mit „Tap to open and close“ (Map-Tab) tippen: die Karte hat nie das Pad (kein Leuchtrahmen, kein Cursor, der rechte Stick dreht die Kamera), keine Legende darunter, L1/R1 und L2/R2 tun, was sie ohne Karte tun; nochmal tippen schließt. Ohne die Einstellung halten: unter der Karte stehen Quest wechseln und Zoom, L1/R1 zoomen, L2/R2 wechseln die Quest; Taschen öffnen, während gehalten: Legende weg, L1/R1 gehören den Taschen. Kein Taint-Eintrag.

## Rückmeldungen November (S-117 bis S-126)

125. Wheels-Tab: „Use on release“ an. `/if ringlog`, ein Rad öffnen, mit dem rechten Stick auf einen Slot zeigen, loslassen; dreimal, einmal langsam, einmal schnell; `/if ringlog`, `/reload`; dann `ImprovedForever.lua` bereitstellen (Log `ringLog`). Dazu notieren: wurde etwas benutzt, drehte die Kamera mit?
126. Panel-Tab: „Money this session“ an. Etwas verkaufen, `/reload`: der Gewinn steht weiter da; ausloggen und wieder einloggen: weg; ein zweiter Charakter hat seinen eigenen.
127. Der Balken der Leiste oben geht über die volle Breite, der Text darin beginnt und endet ein Stück vor dem Bildschirmrand.
128. Berufsfenster, Rezept mit einem Reagenz, das ein Händler verkauft und das im Auktionshaus gescannt ist: auf der Karte stehen beide Preise mit „(vendor)“ und „(auction)“; „Reagents per craft“ rechnet mit dem günstigeren.
129. Auktionshaus, Buy-Tab mit dem Pad: X öffnet die Tastatur mit „Search“, ein Wort tippen, Start: die Liste zeigt nur Passendes, danach hat das Auktionshaus wieder das Pad; B schließt die Tastatur ohne Änderung. Mit ausgeschalteter Chat-Tastatur (Chat-Tab): das Suchfeld steht auch mit dem Pad da, X setzt den Cursor hinein (Eingabe über die Steam-Tastatur).
130. Auktionshaus, Kategorie „Below vendor price“ (oder eine andere eigene) mit Suchtext: nur Items, deren Name ihn enthält.
131. Bindings-Tab, Liste „Group“: „Invite target“, „Trade with target“, „Follow target“, „Inspect target“, „Leave group“ auf je eine Taste, einen Leisten-Slot oder ins eigene Rad legen; mit einem Spieler als Ziel tut jede, was ihr Name sagt; ohne Ziel bzw. ohne Gruppe kein Lua-Fehler.
132. Mit dem Pad: eine Gruppeneinladung annehmen und ablehnen, eine Handelsanfrage annehmen, im Handelsfenster ein Item legen, Gold eintragen und den Handel bestätigen; notieren, was nicht geht.
133. Immersion an, mit dem Pad: als Druide die Gestalten (oder als Paladin die Auren, als Krieger die Haltungen) über den Klassen-Knopf öffnen: der Ring erscheint über der Pad-Leiste, nicht unten an der Kachel des Spiels; ein Zauber mit Auswahl in einem Leisten-Slot (Portale des Magiers) öffnet seinen Ring über dessen Kachel; die Begleiter-Ringe wie vorher; Auswahl mit dem rechten Stick und Bestätigen gehen wie beim Spiel. Mit `/console taintLog 1`: kein Eintrag.
134. Nach dem neuen `RecipeData.lua`: im Auktionshaus ein Item öffnen, das ein Händler verkauft (Leinenstoff nicht, aber z. B. Faden oder Phiole): die Zeile über dem Diagramm nennt „a vendor sells it for …“; ein Item, das kein Händler verkauft, nicht.
135. Minimap-Tab: „Square minimap“ an: um die eckige Karte liegt ein bronzefarbener Rahmen mit Rauten an den Ecken, knapp außen am Rand, nichts von der Karte verdeckt, die Knöpfe am Rand weiter klickbar; aus: Rahmen weg, die Karte rund wie vorher. Passt er zum Rest der Oberfläche?
136. Einstellungsfenster mehrmals mit Menü×2 öffnen, auch mit dem Junk-Tab zuletzt offen: geht es nicht richtig auf, schließt es sich und im Chat steht „the panel failed to open, please report: …“; diese Zeile bitte melden. Offen: Menü×2 schließt es. Nach jedem Menü×2 ist das Menü-Rad des Spiels zu (auch nicht verdeckt hinter dem Fenster: nach dem Schließen ist keins zu sehen); mit `/console taintLog 1` kein Eintrag.
137. Junk-Tab „Destroy panel“ an. Ein Rad mit dem Slot „Destroy“: bei geschlossenen Taschen öffnet er das Destroy-Fenster. Taschen zu, R2 + R3: im Chat steht, dass es nur bei offener Tasche geht (öffnet R2 + R3 ein Rad, keine Meldung). Bindings-Tab „Destroy“ entbinden: „Destroy panel“ bleibt an, der Rad-Slot öffnet weiter, R2 + R3 bei offenen Taschen nicht mehr. „Destroy panel“ aus: Rad-Slot und `/if destroy` öffnen nicht, Meldung „the Destroy panel is off“. Bindings-Tab „Destroy“: unter dem Namen steht „R3 with L1, L2, R1 or R2 held“; auf Y oder R3 allein legen wird abgelehnt mit „Destroy: only R3 with L1, L2, R1 or R2 held …“, L1 + R3 geht.
138. Ein NPC als Ziel, außerhalb des Kampfes: Rad-Slot „Wiki: target“ (Liste „Improved Forever“) oder `/if wiki target` öffnet seine Wiki-Seite mit Fundort und Drops; ohne Ziel oder mit einem Spieler als Ziel eine Meldung im Chat; im Kampf „opens after combat“.
139. Auktionshaus, Buy-Tab, ein Item mit mindestens vier gescannten Tagen, das sich zuletzt um 5 % oder mehr bewegt hat: in seiner Zeile steht „rising +N%“ oder „falling −N%“, bei weniger als 5 % grau „steady +N%“, im Tooltip die Zeile „Auction: lately“. Stört es?
140. `/console taintLog 1`, `/tp probe clear`, `/tp probe rares`; durch ein Gebiet mit bekannten Rares laufen (Namensplaketten an), Kreaturen anvisieren und mit der Maus überfahren, danach mit A einen NPC ansprechen; `/tp probe rares`, `/reload`, `ForeverTestPad.lua` bereitstellen. Notieren: kam bei einem Rare die Chatzeile, und schon bevor er Ziel war?
141. `/console taintLog 1`. Karte in einem Gebiet mit Rares öffnen (z. B. Wald von Elwynn): an ihren Spawnpunkten liegen Totenköpfe, gleich groß beim Zoomen; die Maus darüber zeigt Name und Stufe; die Peek map zeigt sie auch. Map-Tab „Rares on the map“ aus: weg. Rad-Slot „Wiki: rares here“ oder `/if wiki rares`: Wiki-Seite mit den Rares der Zone, A öffnet einen, X zeigt ihn auf der Karte. Danach Karte mit dem Pad bedienen und schließen, ein Fenster mit dem Pad schließen: kein Taint-Eintrag, kein Hängen des Cursors auf den Totenköpfen.
142. `/console taintLog 1`, Minimap-Tab „Square minimap“ an. In den Spieloptionen „Minikarte drehen“ an: die Minikarte wird rund wie die des Spiels, ohne eckigen Rahmen, und dreht; aus: wieder eckig mit Rahmen und Nordpfeil. Mit Drehen an „Square minimap“ ein- und ausschalten: sie bleibt rund, beim Einschalten sagt der Chat, warum. Danach ein Fenster mit dem Pad schließen: kein Taint-Eintrag.
143. `/console taintLog 1`, `/reload`, die normale Karte nicht öffnen. Erster Peek (gehalten oder aus dem Rad): die durchsichtige Karte erscheint an ihrem Platz, ohne dass kurz die normale Karte oder ein Leuchtrahmen zu sehen ist, und hat nicht das Pad (das Öffnen-Geräusch kommt doppelt). Dasselbe nach `/reload` mit Rad-Slot und mit einem Leisten-Slot, der vor dem Update belegt war. Im Kampf: die Peek map geht nicht auf, einmal im Chat „Peek map: not in combat …“; vor dem Kampf geöffnet, im Kampf loslassen oder nochmal drücken schließt sie. Danach ein Fenster mit dem Pad schließen: kein Taint-Eintrag.

## Neue Funktionen November (S-137 bis S-146)

Vorher den Ordner `ImprovedForever_Threat` in den AddOns-Ordner verlinken.

144. Addon-Liste: „Improved Forever: Threat“ mit Schild-Symbol; Einstellungen: Tab „Threat“ mit demselben Symbol und den Schaltern „Threat meter“, „When alone“, „Only when close“, „Aggro warnings“. Modul in der Addon-Liste aus, `/reload`: Tab weg, kein Messer im Kampf; wieder an.
145. Threat-Tab, „Threat meter“ an. In einer Gruppe gegen einen normalen Gegner kämpfen: der Messer (Platz siehe 167) mit dir, Begleiter und Gruppe, der Höchste oben, Prozent rechts, Balken in der Farbe des Stands (grau, gelb, orange, rot). Allein nur mit Begleiter: zwei Zeilen; ganz allein kein Messer, mit „When alone“ an eine Zeile. Ziel weg oder freundlich: Messer weg.
146. Als Tank: kommt ein anderer nah an deine Bedrohung, steht oben rot „Losing aggro!“; als DD nahe an der Bedrohung des Tanks orange „Pulling aggro!“. „Aggro warnings“ aus: nur „Threat“.
147. Gegen einen Boss: der Messer zeigt nur Farben, keine Prozente, keine Fehlermeldung.
148. Immersion mit Zielkopf an, Gruppenkarten aus: der Messer steht unter Immersions Zielkopf. Gruppenkarten im Tank-Modus: der Rand nach Bedrohung wie vorher.
149. Minimap-Tab, „Loot and gathering“: „All interact icons“ an: Symbole über Leichen, Truhen, Kräutern und Erz in Reichweite (Screenshot). Einmal von Pad auf Maus und zurück wechseln: die Symbole bleiben. Aus: die Spieloption „Interaktionssymbole“ steht wie vorher.
150. „Track your gathering“ an, mit Kräuterkunde oder Bergbau: die Kräuter- bzw. Erzsuche der Minikarte ist an, auch nach einem Neueinloggen; ein Charakter ohne Sammelberuf: keine Ortung neu an, keine Fehlermeldung.
151. General-Tab, „Mail“: „Bank character“ zeigt nur deine Charaktere auf diesem Realm und dieser Seite; einen wählen. Am Briefkasten, Senden-Reiter: rechts neben dem Empfänger „Bank: <Name>“. Bindings-Tab: „Mail to Bank“ (Liste „Bags“) auf eine Taste legen; sie legt das Taschen-Item unter dem Cursor in den nächsten freien Platz, Strg + Rechtsklick ebenso; mit gehaltener Schulter- oder Triggertaste tut die Taste nichts; nichts wird verschickt. Einen zweiten Charakter auf einem anderen Realm oder der anderen Seite einloggen: dort ist kein Bank-Twink gewählt. Beim 13. Item steht im Chat „The mail is full (12 items).“ „Mail to Bank“ aus: Taste und Klick tun nichts, der Hinweis ist weg.
152. `/console taintLog 1`. Ein Item mit „Mail to Bank“ anhängen, Namen eintippen, mit dem Knopf des Spiels senden, Postfenster mit dem Pad schließen; dann Kampf (unter „Kampf“).
153. Panel-Tab, „Rested“: ein Charakter unter der Höchststufe mit voller Erholung einloggen: eine Zeile im Chat („Your rested experience is full …“), der XP-Baustein endet auf „(full)“; mit „Rested tips“ an steht ein Tipp dahinter. Mit einem Charakter ohne volle Erholung `/logout` außerhalb von Gasthaus und Stadt: eine Zeile im Chat (abbrechen); im Gasthaus: keine. „Rested reminders“ aus: keine Zeilen.
154. Überwachte Tasten, je einmal: Schrott markieren (L2 + L3 auf ein Taschen-Item), Sell All Junk per Taste beim Händler, Minikarten-Namen per Taste, Fischsammlung per Taste, Recent loot per Taste, Chat-Tastatur per Taste, Destroy (R2 + R3 bei offener Tasche): jede tut, was sie soll, genau einmal je Druck; die Taste tut daneben weiter ihr Eigenes. Dabei `/if perf 20`: in der Liste stehen Zeilen „key watch: …“ (Destroy liest seine Taste selbst und hat keine).

## Einstellungsfenster nach dem Kampf (S-149)

155. `/console scriptErrors 1`, das Einstellungsfenster mit Menü×2 öffnen; dann Kampf (unter „Kampf“).

## Rückmeldungen November, Teil 2 (S-151 bis S-162)

156. Sonde Realm-Name: einloggen, Auktionshaus öffnen, Scan abwarten, `/reload`; dann `ImprovedForever.lua` und `ImprovedForever_Auction.lua` aus `WTF/Account/<Konto>/SavedVariables/` bereitstellen (auf dem Deck genauso). Erwartet: unter `realms` kein Eintrag `""` mehr, die Tage vom 22.11. beim echten Realm; steht im Chat „auction: the game gives no realm name …“, das melden.
157. Mit „Tooltip details“ an (Auction-Tab oder R3 im AH-Fenster, bis die Legende „No tooltip“ zeigt). Eine Ware mit mehreren Angeboten öffnen, das günstigste kaufen: Tooltip („lowest …“ in der Zeile des Hauses) und Detail zeigen sofort den neuen niedrigsten Preis, nicht den alten. Eine Ware ganz aufkaufen (oder eine suchen, die keiner anbietet): Tooltip „Auction: lowest — none listed“.
158. Eine Ware kaufen: im Chat „bought N × <Name>.“; verlangt der Server weniger als geplant, steht dahinter „for … (planned …, … less)“. Wenn möglich mit einem zweiten Charakter: Detail offen lassen, der zweite kauft das günstigste Angebot, dann halten: kein Kauf, im Chat „not bought: … now cost …, planned …“, die Angebote laden neu, erneutes Halten kauft zum neuen Preis.
159. Buy, Kategorie „Below vendor price“, eine Ware unter dem Händlerpreis: im Detail steht „Buy“ statt „Hold to Buy“, ein kurzer Druck auf A kauft (ohne Halten), kein Fehlerfenster. Menge so hoch, dass der Preis über dem Händlerpreis liegt: wieder „Hold to Buy“. Eine einzelne Auktion in der Kategorie: ein Tipp kauft. Dieselbe Ware in einer anderen Kategorie: halten wie immer.
160. Mit „Tooltip details“ an. Tooltip einer Ware mit vielen Angeboten: „Auction: usually“ und in der Zeile des Hauses „now …“ (Durchschnitt der günstigsten) und „lowest …“; bei wenigen Angeboten dort nur „lowest … (few)“. Detail: „Lowest … · now … · usually …“. Auction-Tab: die Tipps zu „Tooltips“ und „Bargains at“ erklären usually, now, lowest, few/none listed und die Abzeichen. Diagramm: Legende „Now“, „Usual“, „Lowest“, eine dünne waagerechte Linie für „Usual“. Sell-Tab für ein Item mit einem Angebot weit unter allen anderen: der Vorschlag unterbietet das nächste, darunter „Left out 1 listed far under the rest (from …)“.
161. Nach einem Scan: Kategorie „Bargains“ zeigt auch Items ohne drei Tage Verlauf, wenn ein paar Angebote weit unter den übrigen liegen, mit Abzeichen „-NN% now“; Items mit Verlauf „-NN% usual“. Dieselben Abzeichen in den anderen Kategorien.
162. Detail einer Ware mit mehreren Preisstufen: unter der Menge bis zu sechs Stufen „12 × …“; die, die die Menge kauft, hell, der Rest grau; die Menge ändern: die Hervorhebung folgt.
163. Fern vom Auktionshaus: Berufsfenster, „Add Task“ für ein Rezept mit Auktions-Reagenzien: „Estimate cost“ zeigt „usually … · now …“ (oder nur einen Preis, wenn beide gleich sind).
164. Sonde Texteingabe: Einstellungen, Wheel-Tab, ein eigenes Rad umbenennen (und „+ Add a phrase“) nur mit dem Pad: tippt die Tastatur? Nach gut einer Sekunde steht „wheel focus probe: N lines“ im Chat; `/reload`, `ImprovedForever.lua` bereitstellen.
165. Immersion-Tab, Nameplates: „Nameplate threat“ an. Im Kampf gegen mehrere Gegner: unter der Lebenslinie jedes Gegners eine dünne Linie, gelb kurz vorm Ziehen, orange und rot, wenn er auf dir ist, keine, solange du weit unten auf seiner Liste stehst. „Nameplate threat: who has it“ an: links daneben ein Punkt in der Klassenfarbe dessen, auf dem der Gegner ist. Taint-Log im Kampf (unter „Kampf“).
166. Immersion-Tab, Party: „Party cards threat“ an, in einer Gruppe als Heiler oder DD: eine Karte mit hoher Bedrohung bekommt außen einen dünnen gelben, orangen oder roten Rand, neben den Heiler-Rändern lesbar; als Tank die Ränder wie bisher, kein zusätzlicher.
167. Threat-Tab: dein gespeichertes „Threat meter“ bleibt an. Mit Immersions Gruppenkarten: der Messer steht unten rechts neben den Karten (und der Raute fürs Gruppen-Zaubern), bündig mit ihrer Unterkante, vor den Zauber-Rauten; laufende Cooldowns (rechts der Gruppe) beginnen erst rechts vom Messer; bleibt dort Platz für weniger als vier, steht der Messer über ihrer Reihe; keiner verdeckt den anderen; ohne Gruppe unten in der Mitte; reicht der Platz nicht, keiner. Ohne Hintergrund, dünne Balken, halb durchsichtig, bei „Losing/Pulling aggro!“ voll. „Only when close“ an: nur bei einer Warnung. Immersion aus: unter dem Zielfenster.
168. Mit „Tooltip details“ an (lowest und das Alter stehen in der Zeile des Hauses). Buy, „Below vendor price“ und „Bargains“: die Kopfzeile zeigt „scanned … ago“. In „Below vendor price“ Ausrüstung öffnen, bis eine im Detail mehr kostet als in ihrer Zeile (gibt es nach dem Scan selten; sonst diesen Schritt auslassen): zurück, die Zeile zeigt jetzt den Preis des Details (oder ist weg, wenn nichts mehr unter Händlerpreis steht), der Tooltip der Zeile („lowest …“ in der Zeile des Hauses) ebenso. Dort das letzte Stück unter Händlerpreis eines Ausrüstungsteils kaufen: die Zeile verschwindet. Sell-Tab: ein Ausrüstungsteil wählen, dessen Tooltip im Beutel „(yesterday)“ oder „(N days ago)“ zeigt: danach steht im Tooltip keine Altersangabe mehr, oder „none listed“.

## Auktionshäuser getrennt (S-164 bis S-174)

169. Am Auktionshaus deiner Fraktion: `/dump ImprovedForever.Auction.House()` zeigt „A“ (Allianz) oder „H“ (Horde); Sell-Tab, ein Item wählen: die Gewinnzeile sagt „after 5% cut“. Dasselbe am neutralen Auktionshaus (Beutebucht, Gadgetzan oder Ewige Warte): „N“ und „after 15% cut“. Verkauft dort etwas: die Rechnung in der Post zieht 15 % ab. Falls erreichbar, bei Quickcoin (Handelslager in Rotkammgebirge oder Brachland): was zeigt `/dump`, und findet man dort ein eben am Fraktions-AH eingestelltes Item?
170. Nach dem Update, vor dem ersten AH-Besuch: Tooltips zeigen die Preise wie vorher, Auction-Tab „Price data“ nennt dieselbe Zahl Items mit „(Alliance)“ bzw. „(Horde)“. Am neutralen AH scannen: „Price data“ zeigt „(Neutral)“ mit eigener Zahl; in „Auction: usually“ steht jetzt N vorne (das zuletzt besuchte Haus), A bzw. H dahinter, auch nach `/reload`. Zurück am Fraktions-AH: A bzw. H wieder vorne. „Clear this house's prices“ leert nur das gerade gezeigte Haus.
171. Am selben AH mehrmals scannen, zusammen mindestens 2 Stunden, je zwei aufeinanderfolgende höchstens 8 Stunden auseinander (ein Scan geht alle 15 Minuten; Chat: „auction scan done: N auctions“, N notieren); `/reload`, `ImprovedForever_Auction.lua` bereitstellen, dazu die Dateigröße vor dem ersten und nach dem letzten Scan. Erwartet: unter `houses.<A/H/N>.image` die Listen `owners` und `items`; das letzte Feld jeder Auktion (Restzeit) nur 0 bis 3; selten eine 0 vorne (kein Verkäufer); unter `sold` und `watched` erste Einträge; keine `bargains` und `belowVendor` mehr.
172. Tooltip eines gut gehandelten Items nach Test 171: „Auction: usually“ mit Symbol (oder A/H/N) und Preis je Haus, das offene zuerst; ein Haus mit Preisen von vor 3 oder mehr Tagen grau mit „3d“ oder mehr; 1 bis 2 Tage alt: „1d“/„2d“, nicht grau; „Auction: lately“ mit „sells fast“, „sells steadily“ oder „sells slowly“. Ein Item mit Gold-Preis zeigt kein Kupfer in dieser Zeile.
173. Vom kurzen Tooltip aus zeigt die Legende im AH-Fenster „Details (click)“; jeder R3-Druck schaltet weiter, danach steht dort „No tooltip (click)“, dann „Tooltip (click)“, dann wieder „Details (click)“; in den Details je Haus „<Symbol> Alliance … now … · lowest … · sells …“ und, bei eigenen Auktionen des Items, „Auction: your auctions“. R3 halten öffnet weiter das Wiki. Mit der Maus: unten der Knopf „Tooltip details“ / „Short tooltip“. Auction-Tab: Schalter „Tooltip details“. Taschenfenster (`/if bags`) mit dem Pad: X „Price details“ / „Short prices“ schaltet dasselbe um, sonst tut X dort nichts.
174. Ein Item, das in einem anderen Haus Preise hat, in Kaufen und in Verkaufen öffnen: unter der Preiszeile eine zweite „Elsewhere: <Symbol> … (-12%)“, im Verkaufen-Fenster „Elsewhere after the cut:“; ab 5 % günstiger woanders (Kaufen) bzw. ab 5 % mehr nach Gebühr woanders (Verkaufen) grün, umgekehrt rot, dazwischen grau. Die Kategorien „Bargains“ und „Below vendor price“ öffnen: Liste wie vorher, kein spürbares Stocken (sonst melden, wie lange).
175. Eigene Auktionen: an einem AH zwei Stück eines Items einzeln einstellen, eins gleich abbrechen; nach Verkauf oder Ablauf wieder hin (AH öffnen genügt). Tooltip-Details: „Auction: your auctions 2 posted · N sold · … expired · 1 cancelled“, nie mehr als du eingestellt hast; nach einem Verkauf „Auction: you sold for … each, last …“ mit deinem Preis. Am anderen Haus: zeigt der Auktionen-Tab dort nur dessen Auktionen? (Falls auch die des ersten Hauses: bitte melden.)
176. Nach Test 170 (Preise aus zwei Häusern), bei einem Händler mit Waren, die im AH gehandelt werden (z. B. Grobes Garn beim Schneiderbedarf): mit Pad und Maus über eine Ware, der Tooltip zeigt „Auction: usually“ mit Symbol und Preis je Haus; dasselbe im Rückkauf-Tab. Wiki einer solchen Ware (R3 halten auf dem Item in der Tasche): der Absatz nennt „It usually fetches … at the <Haus> house and … at the <Haus> house; a merchant pays …“, das zuletzt besuchte Haus zuerst; ein Haus ohne Preis aus den letzten 30 Tagen fehlt dort.

## Auktionshaus: Rückmeldungen 28. November (S-175 bis S-185)

177. Sonde: vor dem AH `/if ahprobe`; AH öffnen (Scan läuft), im Kaufen-Tab eine Kategorie und ein Item (Ware und Ausrüstung), im Verkaufen-Tab ein Item je Art, auf einem Item 2 Minuten ruhen; eine eigene Auktion einstellen; `/if ahprobe` (Chat: Zahl der Zeilen), `/reload`, `ImprovedForever.lua` bereitstellen.
178. Kaufen-Tab: View öffnet die Tastatur des Chat-Moduls; das Pad tippt darauf (D-Pad, A), Start sucht, B schließt ohne Suche; danach hat das AH-Fenster das Pad wieder (Leuchtrahmen an). Die Legende zeigt View „Search“, X sucht nicht mehr. Mit der Maus: das Suchfeld wie vorher. Im Verkaufen-Tab sucht View ebenso (Feld über der Liste): die Liste zeigt nur Items, deren Name das Getippte enthält, sonst „Nothing in the bags by that name“; leeren zeigt wieder alle.
179. Verkaufen-Tab nach dem Öffnen: ein Item mit Angeboten zeigt nach höchstens etwa 1–2 Sekunden „Lowest …“ und darunter „N offers, M up: 12 × … · …“, eigene mit „(yours)“; nie mehr „Checking the auction house...“ für 16 Sekunden. Ein im Kaufen-Tab gesuchtes Item zeigt im Verkaufen-Tab sofort dieselben Angebote, sein Tooltip denselben niedrigsten Preis; nie „none listed“ bzw. „0 for sale“, wenn das Spiel-AH Angebote zeigt (nur Gebote: „… with bids only“).
180. Live: im Kaufen-Tab auf einem Item ruhen (Pad, oder Maus über der Zeile): ein neues Angebot eines anderen Spielers (oder ein eigenes) erscheint ohne Zutun binnen etwa einer Sekunde; im Verkaufen-Tab dasselbe für das gewählte Item, auch nach einer Änderung in den Taschen (Item aufheben oder verschieben). In der Item-Ansicht bleibt die Auswahl auf ihrer Auktion, wenn eine günstigere dazukommt; verschwindet sie: „The picked auction is gone“. Die Bildrate bleibt so hoch wie ohne ruhendes Item (sonst `/if perf` und melden).
181. Filter (L3): „Buy with one press“ an: in der Item-Ansicht kauft ein kurzer A-Druck (Ware: zum angefragten Preis, teurer nie); aus: Halten wie bisher. Derselbe Schalter im Auction-Tab der Einstellungen. Bei „aus“ in einer normalen Kategorie ein Item unter dem Händlerpreis (Ware: eine Menge, deren teuerstes Stück darunter liegt; Ausrüstung: auch mehrere gleiche): die Legende sagt „Buy“ statt „Hold to Buy“, unter dem Balken steht der Grund („One press: under a vendor's pay“, bei der Einstellung „One press: "Buy with one press" is on“, bei Mehrfachkauf „One press: the next at that price“), ein kurzer Druck (Maus: ein Klick) kauft; Menge über die günstigen hinaus erhöhen: wieder „Hold to Buy“.
182. „Below vendor price“: A auf einer Zeile kauft die günstigste Auktion (Ware: 1 Stück), ohne in die Ansicht zu gehen; ist sie noch nicht geladen: „Loading... press again“; inzwischen teurer: „No longer under a vendor's pay“; zu wenig Geld: „Not enough money“. Mit der Maus: ein Klick auf die Zeile kauft. Filter „Affordable only“: nur, was dein Geld kauft. Mit der Maus in der Item-Ansicht dieser Liste eine Auktion über dem Händlerpreis anklicken bzw. bei einer Ware die Menge über die günstigen hinaus erhöhen, dann kaufen: „Not under a vendor's pay: not bought here“, nichts gekauft.
183. Graph (Kaufen und Verkaufen) eines Items, das nach zwei Scans verkauft wurde: kräftige blaue Linie „Sold“ mit dem Stückpreis je Tag; eigene Verkäufe als rosa Punkte „You sold“.
184. Ausrüstung oder ein anderes nicht stapelbares Item mit mehreren Auktionen zum selben Preis: in der Item-Ansicht D-Pad rechts erhöht „Amount 2/3“ (links senkt), die Zeilen der Auswahl leuchten gedimmt; A halten kauft die erste („1 of 2: …“), danach „1 more at that price, A buys the next“, ein kurzer Druck kauft die nächste (zu früh: „Loading the next one... press again“). Mit der Maus: Shift + Klick auf eine Zeile gleichen Preises setzt die Menge.
185. „Below vendor price“ zwischen zwei Scans: AH öffnen, wenn der letzte Scan unter 15 Minuten her ist (Statuszeile „scanned … min ago“), die Liste wählen: die Statuszeile zeigt „checking the whole house...“, danach „checked since“; was seit dem Scan gekauft wurde, fehlt, neu Eingestelltes unter dem Händlerpreis steht drin, ohne dass du ein Item öffnest. Mit fälligem Scan: nach „auction scan done“ baut sich die Liste von selbst neu auf (ohne Kategoriewechsel). Wie lange dauert das Prüfen?
186. X aktualisiert die Seite, solange kein Item im Vordergrund ist: in der Kaufen-Liste (nicht in der Item-Ansicht, dort bleibt X „Refresh“ des Items) fragt sie neu, in „Below vendor price“ und „Bargains“ wieder mit „checking the whole house...“; im Verkaufen-Tab liest sie die Taschen neu und sucht das gewählte Item; im Auktionen-Tab fragt ein kurzer X-Druck die Liste neu, X halten bricht die gewählte Auktion ab, Y tut dort nichts mehr. Legende „X Refresh“; mit der Maus ein Knopf „Refresh“ unten.
187. Wiki eines Items, das ein Händler verkauft (z. B. Grobes Garn): der Satz „<Händler> sells it for <Preis> in <Zone>…“ nennt den Kaufpreis je Stück, wie ihn der Händler ohne Ruf-Rabatt verlangt (am Händler vergleichen); ein Item ohne Händler hat keinen Preis.
188. Sonde Kaufen: `/if ahprobe`, dann im Kaufen-Tab auf einem Item über dem Händlerpreis (Ausrüstung und eine Ware) je dreimal Halten zum Kaufen, einmal sofort nach dem Öffnen des Items; in „Below vendor price“ fünf Käufe schnell hintereinander; `/if ahprobe`, `/reload`, `ImprovedForever.lua` bereitstellen. Erwartet: jeder volle Halt kauft; der Balken zeigt „Getting ready...“ nur kurz, nie „busy“ oder „Looked up again“; im Log steht zu jedem `buy: bid` / `buy: confirmed` die Antwort, kein `AUCTION_HOUSE_THROTTLED_MESSAGE_DROPPED` danach.
189. Live-Preise und Kaufen: auf einem Item ruhen (die Preise laufen weiter), dann A halten: während des Haltens und 1,5 s nach jedem Druck im Item-Fenster schickt das Fenster keine Aktualisierung (im Log von 188 keine `send` zwischen `buy: press` und `buy: bid`); in „Below vendor price“ läuft „checking the whole house...“ zwischen den Käufen weiter, nicht währenddessen.
190. Menge unter Händlerpreis: in „Below vendor price“ links / rechts auf einer Zeile ändern die Menge (das Fenster daneben zeigt sie), A kauft so viele (Ware: ein Kauf; Ausrüstung: jede Auktion ein Druck, „n more, A buys the next“, der Balken „Getting ready...“ bis der nächste geht). Legende „A Buy, ←→ Amount, ↑↓ Move“.
191. Einstellungen „Under vendor pay: one press“ (an) und „Under vendor pay: all of it“ (aus), im Einstellungsfenster und in den Filtern (L3): aus bzw. an ändert, ob ein Druck unter Händlerpreis kauft (aus: Halten) und ob die Menge bei allem unter Händlerpreis beginnt, das das Geld bezahlt (Ware: alle Einheiten in einem Kauf; Ausrüstung: alle Auktionen, je ein Druck), überall, nicht nur in „Below vendor price“.
192. Test-Fenster: Select gibt das Pad frei, das Fenster bleibt gedimmt stehen und sagt „Pad frei: Select 1 s halten holt es zurück“; du steuerst normal (Kamera, Laufen, Menüs). Select 1 s halten: das Fenster hat das Pad wieder (A, X, Y, B wirken dort). Melden, falls Select selbst im Spiel etwas öffnet, das stört.
193. IF Wheel mit dem Slot „Reload“: mit R2 auslösen; das Rad bleibt bis zum Loslassen stehen, dann lädt das Interface neu. Danach ist R2 nicht mehr gedrückt (Kamera, R2-Kombis und das Rad gehen wie sonst).
194. Auktionshaus, ein Item, dessen Zeile mehrere zum selben Preis hält (z. B. „Kleiner grüner Beutel“, „41 × 2s 48c each“): links / rechts stellt die Menge bis 41 (und weiter in Zeilen zum selben Preis), der Status zeigt „Amount n/m (left / right)“, die Legende „←→ Amount“; ein Kauf nimmt eins von der Zeile, die Zeile bleibt stehen (kein Verschwinden und Wiederkommen). Buy-Liste: zweite Zeile „31 up · lvl 2 · -66%“ (rot fallend, grün steigend, grau unter 5 %), das Abzeichen passt in die Zeile (Test 139 noch einmal).
195. Serie und „Below vendor price“: ein Item mit 3 billigen gleichen Auktionen, mit rechts Menge 3: der Balken zeigt „Buy · 3 × <Preis>“; jeder Druck kauft eins („Buying 1 of 3...“, dann „Bought …: 2 more, A buys the next“), zwischen den Käufen geht nur die Suche des Items raus, die Buy-Liste aktualisiert sich erst nach dem letzten. Dann „Below vendor price“ öffnen, bis es fertig ist, das AH schließen und wieder öffnen, danach `/reload` und noch einmal: es stehen gleich die Items von eben da, keine längst verkauften aus dem letzten Scan, und die Liste springt kaum.
196. Mit Sonde (`/if ahprobe`): View, „wild“ tippen: die Reiter oben verschwinden, links steht „View "wild"“, die Zeile darunter „Search \"wild\" in all categories“, Treffer aus allen Kategorien (z. B. Wildstahlblume); B beendet die Suche (Legende „End search“), die Kategorie von vorher ist wieder da. Ein Item kaufen: die Zeile in der Liste zeigt sofort eins weniger, ohne „Searching...“. In „Below vendor price“ auf eine Zeile gehen und sofort A halten: „Getting ready...“, loslassen, sobald es weg ist, kauft. Einstellungen: „Bargains at“ bis 95 %, „Bargains: now without“ (Statistical / 20–95 % under the rest) ändert die Liste „Bargains“. Danach `/reload`, `ImprovedForever.lua` bereitstellen (die Sonde misst neue Angebote, Öffnen, Bereitschaft, Kauf und ob das Spiel die Angebote nach dem Kauf selbst schickt).
197. `/reload`, dann `/if ahprobe`: in „Below vendor price“ suchen (View, „Schöne Wildblumen“): die Suche geht über das ganze Haus (auch aus „Below vendor price“), deine eigene Auktion steht in der Liste; B zurück. Dann in „Below vendor price“ warten, bis ein neues Angebot erscheint, sofort hingehen und A drücken: kauft es ohne „Getting ready...“? Verschwindet ein Angebot, das schon weg ist, von selbst aus der Liste? Danach `/reload`, `ImprovedForever.lua` bereitstellen (die Sonde zeigt „listed new“, „check“, „open … fresh“ und den Kauf).
198. Sonde Verkaufen-Tab: `/reload`, `/if ahprobe`, Auktionshaus öffnen, im Verkaufen-Tab eine Rote Leinentasche (oder eine andere Tasche, die im Kaufen-Tab Angebote hat) anwählen und 3 s darauf bleiben; steht dort „None listed now“, obwohl der Kaufen-Tab Angebote zeigt? Zum Vergleich ein Item ohne „Hergestellt von“ anwählen. Danach `/reload`, `ImprovedForever.lua` bereitstellen (die Sonde zeigt die Suche, das Ereignis mit dem Item-Schlüssel und die Antwort).

## Journal: Ledger (`feat/journal-ledger`)

Erst nach einer Spielrunde mit Daten: gelootet (auch graue Items, Kräuter oder Erz, Münzen), eine Quest mit Goldbelohnung abgegeben, etwas beim Händler verkauft und repariert, wenn möglich eine Auktion verkauft und das Gold aus der Post geholt.

199. Journal per Taste oder `/if journal` öffnen: es öffnet auf dem Ledger (ockerfarbenes Band ganz links), immer auf dem Reiter Today, auch wenn zuletzt ein anderer offen war. Links „THIS RUN“ und „HERE“ mit Zeit, Loot (auction), Loot (vendor), Sales, Quests, Spent, ab einer Minute jeweils mit „/h“ (Spent ohne); die Zahlen passen ungefähr zu dem, was du gemacht hast; Münzen stecken in beiden Loot-Zahlen. `/if journal today` öffnet stattdessen das Diary. Offen stehen lassen: nach 15 s ändern sich die Zeiten und /h-Werte ohne Zutun.
200. Today rechts: jede Zone als Balken mit Wert, darunter ihre Unterzonen, „vendor … · Zeit · …/h“ daneben; der dunkle Teil eines Balkens ist der Händlerwert. Hoch/runter wählt (Cursor), A klappt auf: die bis zu 10 wertvollsten Items mit Anzahl und Wert, ein Tooltip mit der Maus; A noch einmal klappt zu. Ein handelbares Item (z. B. ein grünes, beim Anlegen gebundenes), das das AH noch nie gelistet hat: der Wert der Zone und Loot (auction) links tragen „~“ davor (die Item-Zeilen nie); hat ein späterer AH-Scan am selben Tag das Item gelistet, ist das „~“ beim nächsten Öffnen weg. Am Tag danach in History: der Tag trägt kein „~“ mehr, das Item zählt mit dem Wert vom ersten Öffnen danach (ohne AH-Preis der Händlerwert) und ändert sich auch nach weiteren Scans nicht. Graue, beim Aufheben gebundene und Quest-Items bekommen nie „~“.
201. In eine andere Unterzone laufen: „HERE“ beginnt bei 0 mit dem neuen Ort, „THIS RUN“ läuft weiter. Y: „Again for a new run“; 4 s warten: wieder „New run“, nichts passiert. Dann Y zweimal innerhalb von 4 s: „THIS RUN“ und „HERE“ beginnen bei 0. Gleiches mit Klicks auf „New run“. Aus- und nach über 5 min wieder einloggen: neuer Lauf; ein `/reload` behält ihn.
202. X wechselt die Reiter (Today → History → Places), auch per Klick auf die Symbole rechts; die Leuchtlinie des Fensters liegt unter den Symbolen. History: links die Tage, rechts gestapelte Balken (Loot braun, Quests blau, Sales grün) mit Tagesnummer, der gewählte Tag mit roter Raute; links/rechts wechselt den Tag, Klick auf einen Balken auch, Tooltip zeigt die Summen. Darunter „Sold …: vendor, auction, trade, mail“ und die Orte des Tages wie in Today.
203. Places: alle Orte über alle Tage, hoch/runter wählt einen Ort (A tut hier nichts, die Leiste zeigt kein „Open“), Y sortiert durch „by loot (auction)“, „loot (vendor)“, „loot an hour“ (Orte unter 10 Minuten unten mit „-“), „time“; Klick auf „by …“ auch. Rechts der gewählte Ort: Kennzahlen, „BY DAY“-Balken (Klick springt zu dem Tag in History) und „GAVE MOST“ mit bis zu 10 Items.
204. Geld zählt richtig: Verkauf beim Händler und Gold aus einer verkauften Auktion stehen unter Sales, nicht unter Loot; in History zeigt „Sold …“ sie getrennt unter vendor bzw. auction. Quest-Gold steht unter Quests, Reparatur und Kauf unter Spent. Gold, das ein eigener Twink schickt, zählt nicht als Sales; Gold an einen eigenen Twink nicht als Spent (der Twink muss auf diesem Realm schon einmal mit Improved Forever eingeloggt gewesen sein). Ein gekauftes Item oder eines aus der Post erscheint nicht als Loot.
205. Journal-Einstellungen „Loot, gold and crafting“ aus: das Ledger zählt nichts mehr, auch die Zeit steht (Zahlen bleiben stehen); innerhalb von 5 min wieder an: es zählt im selben Lauf weiter (nach über 5 min beginnt ein neuer). Der Tipp des Schalters nennt das Ledger.

## Journal: Damage

Das Spiel einmal ganz neu starten (neue Dateien). Der Schadensmesser des Spiels ist an. Dann mindestens vier Kämpfe über 5 s in zwei Unterzonen, einige mit Begleiter.

218. Journal öffnen, RB: die Seite Damage (violettes Band, zweites von links). „THIS RUN“ und „HERE“ zeigen Kampfzeit, DPS, Best fight, Damage und Fights. Nach einem einzelnen Kampf mit dem Schadensmesser des Spiels vergleichen (dieser Kampf, nur du): Schaden gleich, DPS ungefähr gleich. Weicht etwas ab: beide Zahlen melden.
219. Today rechts: A klappt einen Ort auf: die stärksten Zauber mit Schaden und Anteil, der Schaden des Begleiters mit seinem Namen dahinter. Fehlt der Begleiter: melden. X durch History (ein DPS-Balken je Tag) und Places (Y sortiert nach DPS, best fight, damage, time fought). Y zweimal in Today: nur der Lauf auf Damage beginnt neu, der im Ledger läuft weiter.
220. Zahlen von „THIS RUN“ merken, außerhalb des Kampfs `/reload`, einen weiteren Kampf machen, 2 s warten, Journal öffnen: nur dieser eine Kampf ist dazugekommen, nichts doppelt. Dasselbe nach dem Betreten einer Instanz (der Schadensmesser setzt sich dort zurück) und nach Aus- und Einloggen: jeder neue Kampf zählt genau einmal.
221. In einer Gruppe: sterben oder weglaufen, während die anderen weiterkämpfen, und danach in eine andere Unterzone gehen: dort entsteht kein Ort ohne Schaden, der Kampf steht einmal an seinem Ort.
222. An einem Tag ohne Kampf (oder mit einem Twink): „Fights and deaths“ in den Journal-Einstellungen aus: die Seite nennt diesen Schalter; wieder an und den Schadensmesser des Spiels aus: sie nennt die Spieloption. Beides wieder an: „No fight today yet.“ Ein Kampf, während einer der beiden aus war, kommt nicht nachträglich dazu.
223. Bänder unten links auf allen vier Seiten, mit dem Pad: sie liegen über der Leuchtlinie des Fensters, keine Linie läuft quer darüber. Die Tastenleiste verdeckt kein Band, auch in Ledger und Damage auf History (dort rückt sie nach rechts), und ist ganz auf dem Bildschirm.

## Angeln: Köder und Waffenwechsel (`feat/fishing-weapon-swap`)

206. Angelmodus starten, R2 (Auswurf), gleich danach R2 R2 (Köder; mindestens ein Köder in der Tasche). Danach ist die Crossbar nicht auf die R2-Leiste geblättert, und nach dem nächsten Auswurf plündert A den Bobber. Fünfmal, einmal mit dem zweiten R2 lange gehalten. Bleibt sie geblättert: melden, ob der Köder drauf kam.
207. Waffe in der Hand, Angel in der Tasche, außerhalb des Kampfs, nichts offen: oben links steht die Startzeile. R2 R2: die Angel kommt in die Hand, der Modus startet. B: die Waffen sind wieder angelegt, die Angel liegt in der Tasche. Einmal mit Einhand- und Nebenhandwaffe (beide kommen zurück, jede an ihren Platz), einmal mit Zweihandwaffe. Dasselbe mit doppeltem Rechtsklick und Esc, und einmal mit `/reload` im Modus vor B.
208. `/console taintLog 1`. Wie 207 starten, dann einen Mob angreifen lassen (unter „Kampf“): bei Kampfbeginn endet der Modus, Haupt- und Nebenhand sind wieder angelegt, kein `ADDON_ACTION_BLOCKED`. Fehlt nur die Nebenhand: melden. Dann wie 207 starten, im Kampf `/reload` (Modus an): nach dem Kampf kommen die Waffen zurück.
209. Wie 207 starten, die Angel von Hand gegen eine Waffe tauschen: der Modus endet, sonst wird nichts angelegt; danach die Angel von Hand anlegen, R2 R2, B: die Angel bleibt in der Hand. Dann wie 207 starten und außerhalb des Kampfs sterben (Fallschaden): beim Tod bleibt die Angel in der Hand, die Waffen kommen erst nach dem Wiederbeleben zurück. Einmal zur Leiche laufen, einmal (wenn möglich) von einem Spieler wiederbeleben lassen.
210. Nebenhandwaffe an, Taschen voll (kein Platz für sie), Angel in der Tasche: R2 R2 bringt die Fehlermeldung des Spiels, kein Modus. Über 3 s warten, Platz schaffen, die Angel von Hand anlegen: der Modus startet nicht von selbst; R2 R2, B: die Angel bleibt in der Hand.

## Immersion: Lebenszahlen am Ziel

Immersion-Einstellungen: „Target health numbers“ (Target) und „Nameplate health numbers“ (Nameplates) an.

215. Einen Mob anvisieren: oben über dem rechten Ende der Lebenslinie und mittig auf der Linie seiner Plakette steht „aktuell / maximal“, beide gleich. Im Kampf bleiben beide sichtbar und laufen mit (unter „Kampf“). Ziel wechseln: die Zahl springt zur Plakette des neuen Ziels, auf den anderen steht keine; ohne Ziel keine.
216. Einen Spieler und einen freundlichen NPC anvisieren: oben steht die Zahl bei beiden; auf der Plakette nur, wo eine Lebenslinie ist (beim NPC erst mit „Hide friendly NPC health bar“ aus). Jeden der zwei Schalter einzeln aus und an: nur seine Zahl geht und kommt, ohne `/reload`.
217. Lesbarkeit: mit Debuffs, Zauberleiste und Bedrohungslinie unter der Plakette und mit beiden Linienhöhen auf 2 und 12 verdeckt die Zahl nichts Wichtiges. Ziel außer Reichweite: oben verblasst die Linie, die Zahl bleibt lesbar.

## Kampf

Ein Kampf deckt mehrere Punkte ab: direkt davor einen oder mehrere Aufbauten (A) machen, dann kämpfen und auf `ADDON_ACTION_BLOCKED` achten. Jeder Punkt dreimal, in beliebigen Kämpfen. Zum Kampf vom Fenster weggehen ist erlaubt.

Vor dem Kampf (A), dann ein Kampf ohne Blockade:

- 69: nach den Fällen a–d des Taint-Logs (der Kampf gehört noch in dasselbe Log).
- 152: Mail to Bank benutzt und das Postfenster mit dem Pad geschlossen (im selben Taint-Log).
- 165: `/console taintLog 1`, „Nameplate threat“ und „who has it“ an; nach dem Kampf arbeitet die Interaktionstaste des Pads wie immer.

Im Kampf:

- 19: Begleiter-Menüs (RB+RT) benutzen.
- 34 / 60: in einer Gruppe Mitglieder und sich selbst anwählen; die goldene Linie bleibt, kein gelber Rahmen. Fehlt die Linie nur im Kampf, hält Forever `UnitIsUnit` im Kampf geheim: bitte melden (S-64).
- 39: Restzeiten über der Buff-Leiste und auf Namensplaketten.
- 41: in der Gruppe Ziele wechseln.
- 47 / 65: mit vielen Auren, volle drei Zeilen, Procs kommen und gehen: keine Aura fehlt. Erwartet: der Abstand ändert sich erst nach dem Kampf, kurz darf eine vierte Zeile entstehen; ausgeblendete Zeitangaben bleiben aus, solange die Symbole eng stehen.
- 215: beide Lebenszahlen bleiben sichtbar und laufen mit, auch nach einem Zielwechsel. Fehlt eine nur im Kampf: melden, welche.

Kampfbeginn:

- 32: bei offenem ImprovedForever-Fenster, vorn und im Hintergrund: es schließt ohne Blockade; im Kampf öffnet `/if addons` nicht, Hinweis im Chat.
- 155: Einstellungsfenster offen: es schließt; nach dem Kampf der Reihe nach Menü×2, `/if` und die Taste „Toggle Improved Forever panel“. Erwartet: jeder Weg öffnet es, kein Fehlerfenster; sonst melden, welcher Weg nicht öffnet, und den Fehlertext (Foto genügt).
- 208: im Angelmodus, mit der Angel aus der Tasche angelegt: die Waffen kommen zurück, ohne Blockade.
