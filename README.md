# COBOL-Projekte

Drei kleine Konsolenprogramme in COBOL. Jedes Projekt liegt in einem eigenen Ordner und lässt sich unabhängig von den anderen kompilieren und starten.

## Übersicht

| Projekt | Ordner | Zweck |
|---|---|---|
| 1 | `Projekt1KonsolenKassenbonMwStRechner` | Kassenbon mit Netto-, MwSt.- und Brutto-Summe |
| 2 | `Projekt2CSVKontoumsatz-Auswerter` | Auswertung einer CSV-Datei mit Kontoumsätzen |
| 3 | `Projekt3Mini-Autohaus-oderLagerverwaltung` | Fahrzeugverwaltung für ein kleines Autohaus |

## Voraussetzungen

Alle Projekte benötigen einen COBOL-Compiler. Getestet wird mit [GnuCOBOL](https://gnucobol.sourceforge.io/), dem Befehl `cobc`.

- Debian/Ubuntu: `sudo apt install gnucobol`
- macOS: `brew install gnucobol`

## Projekt 1: Kassenbon mit MwSt.-Rechner

Netto-Preise werden einzeln erfasst. Am Ende berechnet das Programm die Mehrwertsteuer mit 19 % und die Brutto-Summe.

**Starten**

```bash
cd Projekt1KonsolenKassenbonMwStRechner
cobc -x -free kasse.cob -o kasse
./kasse
```

**Bedienung**

- Netto-Preis eingeben, z. B. `19.99`, und mit Enter bestätigen.
- Mit `0` wird der Bon abgeschlossen.
- Ausgegeben werden Artikelanzahl, Netto-Summe, MwSt. und Brutto-Summe.

## Projekt 2: CSV-Kontoumsatz-Auswerter

Liest Kontoumsätze aus einer CSV-Datei und wertet sie aus: Einnahmen, Ausgaben, Saldo, größte Einzelbuchungen und Summen je Kategorie.

**Starten**

```bash
cd Projekt2CSVKontoumsatz-Auswerter
cobc -x -free konto.cob -o konto
./konto                       # liest umsaetze.csv
./konto /pfad/zu/datei.csv    # eigene Datei angeben
```

**Format der CSV-Datei**

Trennzeichen ist `;`. Die erste Zeile ist die Kopfzeile und wird übersprungen.

```csv
Datum;Empfaenger;Kategorie;Betrag
03.11.2026;REWE Markt;Lebensmittel;-45,90
01.11.2026;Muster GmbH Gehalt;Einkommen;2.850,00
```

Beträge stehen im deutschen Format, also Komma als Dezimaltrenner und Punkt als Tausendertrenner.

**Verhalten**

- Fehlerhafte Zeilen werden mit einer Warnung übersprungen und gezählt.
- Es werden bis zu 30 Kategorien unterschieden.
- Die Kategorien sind nach Summe sortiert, die größten Ausgaben stehen oben.
- Die mitgelieferte `umsaetze.csv` enthält Beispieldaten für November 2026, darunter eine absichtlich fehlerhafte Zeile.

## Projekt 3: Mini-Autohaus, Fahrzeugverwaltung

Verwaltet den Fahrzeugbestand in einer indizierten Datei (ISAM, Schlüssel ist die Fahrzeug-Nr.). Die Daten liegen in `fahrzeuge.dat`. Fehlt diese Datei beim Start, legt das Programm sie leer an.

**Starten**

```bash
cd Projekt3Mini-Autohaus-oderLagerverwaltung
cobc -x -free autohaus.cob -o autohaus
./autohaus
```

**Menü**

| Nr. | Funktion |
|---|---|
| 1 | Fahrzeug ankaufen |
| 2 | Bestand anzeigen |
| 3 | Fahrzeug suchen, mit Details |
| 4 | Fahrzeug bearbeiten (Kilometerstand, Verkaufspreis) |
| 5 | Reservieren bzw. Reservierung aufheben |
| 6 | Fahrzeug verkaufen (Erlös, Gewinn, Standzeit) |
| 7 | Fahrzeug löschen |
| 8 | Statistik (Lagerwert, Angebotswert, Umsatz, realisierter Gewinn, Standzeiten) |
| 0 | Beenden |

**Eingaben**

- Fehlerhafte Eingaben werden mit einem Hinweis wiederholt.
- Datum im Format `TT.MM.JJJJ`. Leere Eingabe steht für heute.
- Ein Verkauf wird erst nach Bestätigung gebucht.

## Hinweis

Die Dateien `kasse`, `konto` und `autohaus` sind kompilierte Programme. Sie lassen sich jederzeit mit `cobc` neu erzeugen.
