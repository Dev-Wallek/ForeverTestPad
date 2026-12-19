# Die 10 wichtigsten Tests

Kurzfassung von `tests.md`, geordnet nach dem, was ein Test freischaltet. Die Nummern sind die aus `tests.md`, dort steht jeder Schritt ausführlich; die übrigen offenen Tests stehen nur dort. Jedes Mal mit `/console taintLog 1` spielen, wo ein Taint-Log verlangt ist.

| # | Tests | Was zu tun ist | Schaltet frei |
|---|---|---|---|
| 1 | 255, 257, 258, 92, 260–264, 237–254 | Abtrennung und Entfernen im Spiel (auch Rauten-Leiste, Plaketten nach Spieloptionen, Angel-Chat, Atem, Räder ohne Group): Rad, Ränge, Zauberstab, Immersion, Questkarten, Junk-Schalter, Warnung unter Händlerpreis, Daten aus QuestieDB (mit und ohne); alte SavedVariables ohne Fehler, kein Symbol fehlt, eckige Minikarte | S-191 bis S-198, S-276 bis S-278 und S-289 bis S-296 im Spiel fertig |
| 2 | 224–229, 266–270 | Auktionsfenster: je ein Item mit Maus und Pad einstellen und wieder abbrechen; Filterleiste auf, jeder Haken wirkt sofort, zu; Tab „Settings“; „My trades“ mit Filter und Käufen über `/reload`; Verkaufstempo als Zahlen; Angebote als Balken (Verkaufen: neben dem schmalen Graphen); Abzeichen „live“ / „scan … ago“; Ränder ansehen; „+ Add Task“ im Berufsfenster mit Maus und R2 + A; Party casting in einer Gruppe; Twink-Punkt in der Tasche (Twinks vorher einmal einloggen) | S-258, S-259, S-221, S-222, S-269, S-270, S-271, S-273, S-279, S-281, S-298 |
| 3 | 181, 182, 184, 230, 233, 234, 235, 161, 259 | Kaufen-Ansicht: Ware über „All“, 5 und eigene Menge, je mit Maus und Pad; Ausrüstung mehrmals hintereinander; „Below vendor price“ aus der Liste; Deal-Listen und Watchlist mit Maus und Pad; Schnäppchen-Abzeichen bei fallendem und stabilem Preis | S-257, S-262, S-265, S-284 |
| 4 | 236, 232 (beide zuerst), 231, 265 | Sonden: Live-Log ohne `/reload`, Merkliste in einer Anfrage, Kauftempo, Versionen von Ausrüstung | S-260, S-266, S-297, debug-live |
| 5 | 94 | Test-Fenster `/tp tests` ausprobieren; danach laufen alle weiteren Tests darüber | S-74 |
| 6 | 155, 136 | Zuerst mit `/console scriptErrors 1`: Einstellungsfenster per Menü×2 öffnen, Kampf, danach Menü×2, `/if`, Taste (welcher Weg öffnet, Fehlertext); Fehlerzeile im Chat melden | Hänger im Einstellungsfenster finden |
| 7 | 199–205, 218–223 | Spiel neu starten. Nach einer Runde mit Loot, Quest mit Gold, Händler, Reparatur und wenn möglich verkaufter Auktion: Journal mit Ledger (Today, History, Places) und die Seite Damage | Ledger und Damage fertig |
| 8 | 206–210 | Angeln: Köder mit R2 R2 gleich nach dem Auswurf; Angel anlegen und B / Esc / Kampfbeginn / `/reload` im Kampf / Wiederbeleben legen die Waffen zurück (Taint-Log mit Kampf) | Angeln fertig |
| 9 | 213, 214, 211, 212, 107, 108 | Spokens Stimme beim Umblättern, Schließen und per Taste beenden; Equipment in Bags & Bank mit zwei Charakteren; Berufskarte an drei Rezepten und `/if prof audit` | PR 1, PR 5, PR 6 (`prs.md`), S-186 |
| 10 | 156, 164, 117, 125, 140, 48 | Alte Sonden und die Messung mit `/if perf 30`: Realm-Name (auch vom Deck), Texteingabe im Rad, Peek map auf L3, Rad loslassen, Rares; danach `/reload` und `ImprovedForever.lua` bereitstellen | S-151, S-152, S-104, S-116, Rare-Erkennung |
