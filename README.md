COBOL-Projekte

Kleine Konsolenprogramme in COBOL, geschrieben als Übungs- und Lernprojekte. Jedes Projekt liegt in einem eigenen Ordner und ist unabhängig von den anderen.

Projekt	Ordner	Was es macht
1	Projekt1KonsolenKassenbonMwStRechner	Kassenbon mit 19 % MwSt.
2	Projekt2CSVKontoumsatz-Auswerter	Auswertung einer CSV-Datei mit Kontoumsätzen
3	Projekt3Mini-Autohaus-oderLagerverwaltung	Fahrzeugverwaltung eines kleinen Autohauses
Voraussetzungen
Einen COBOL-Compiler, z. B. GnuCOBOL (Befehl cobc)
Unter Debian/Ubuntu: sudo apt install gnucobol
Unter macOS: brew install gnucobol
Projekt 1: Konsolen-Kassenbon mit MwSt.-Rechner

Erfasst Netto-Preise einzeln und berechnet daraus Netto-Summe, Mehrwertsteuer (19 %) und Brutto-Summe.

bash
cd Projekt1KonsolenKassenbonMwStRechner
cobc -x -free kasse.cob -o kasse
./kasse
Preise eingeben, z. B. 19.99. Mit 0 wird der Bon abgeschlossen.
Am Ende werden Artikelanzahl, Netto-Summe, MwSt. und Brutto-Summe ausgegeben.
Projekt 2: CSV-Kontoumsatz-Auswerter

Liest Kontoumsätze aus einer CSV-Datei und wertet sie aus: Einnahmen, Ausgaben, Saldo, größte Einzelbuchungen und Summen je Kategorie.

bash
cd Projekt2CSVKontoumsatz-Auswerter
cobc -x -free konto.cob -o konto
./konto                      # liest umsaetze.csv im aktuellen Ordner
./konto /pfad/zu/datei.csv   # oder eine eigene Datei angeben

Format der CSV-Datei (Trennzeichen ;, erste Zeile ist die Kopfzeile):

csv
Datum;Empfaenger;Kategorie;Betrag
03.11.2026;REWE Markt;Lebensmittel;-45,90
01.11.2026;Muster GmbH Gehalt;Einkommen;2.850,00
Beträge im deutschen Format (Komma als Dezimaltrenner, Punkt als Tausendertrenner).
Fehlerhafte Zeilen werden mit einer Warnung übersprungen und gezählt.
Es werden bis zu 30 verschiedene Kategorien unterschieden. Die Kategorien werden nach Summe sortiert, die größten Ausgaben stehen oben.
Die Beispieldatei umsaetze.csv enthält Testdaten für November 2026, inklusive einer absichtlich fehlerhaften Zeile.
Projekt 3: Mini-Autohaus, Fahrzeugverwaltung

Verwaltet den Fahrzeugbestand in einer indizierten Datei (ISAM, Schlüssel = Fahrzeug-Nr.). Die Daten liegen in fahrzeuge.dat.

bash
cd Projekt3Mini-Autohaus-oderLagerverwaltung
cobc -x -free autohaus.cob -o autohaus
./autohaus

Die Datei fahrzeuge.dat wird beim ersten Start automatisch angelegt, falls sie fehlt.

Menüpunkte:

Fahrzeug ankaufen
Bestand anzeigen
Fahrzeug suchen (mit Details)
Fahrzeug bearbeiten (Kilometerstand, Verkaufspreis)
Reservieren bzw. Reservierung aufheben
Fahrzeug verkaufen (Erlös, Gewinn, Standzeit)
Fahrzeug löschen
Statistik (Lagerwert, Angebotswert, Umsatz, realisierter Gewinn, Standzeiten)
Beenden

Eingaben werden geprüft und bei Fehlern wiederholt. Datumseingaben im Format TT.MM.JJJJ, leer = heute. Ein Verkauf wird erst nach Bestätigung gebucht.

Hinweise
Die Dateien kasse, konto und autohaus sind kompilierte Programme. Sie lassen sich jederzeit mit cobc neu erzeugen.
Lizenz

Noch keine Lizenz festgelegt.
