*> ============================================================
*> Projekt 3: Mini-Autohaus - Fahrzeugverwaltung
*>
*> Verwaltet den Fahrzeugbestand eines kleinen Autohauses in
*> einer indizierten Datei (ISAM, Schluessel = Fahrzeug-Nr.):
*> Ankauf, Bestandsliste, Suche, Bearbeiten, Reservieren,
*> Verkauf, Loeschen und eine Statistik mit Lagerwert, Gewinn
*> und Standzeiten.
*>
*> Kompilieren:  cobc -x -free autohaus.cob -o autohaus
*> Starten:      ./autohaus        (Daten liegen in fahrzeuge.dat)
*> ============================================================
IDENTIFICATION DIVISION.
PROGRAM-ID. AUTOHAUS.

ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.

INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT FAHRZEUG-DATEI ASSIGN TO "fahrzeuge.dat"
        ORGANIZATION IS INDEXED
        ACCESS MODE IS DYNAMIC
        RECORD KEY IS FZ-NR
        FILE STATUS IS WS-DATEI-STATUS.

DATA DIVISION.
FILE SECTION.
FD FAHRZEUG-DATEI.
01 FZ-SATZ.
   05 FZ-NR                 PIC 9(5).
   05 FZ-MARKE              PIC X(12).
   05 FZ-MODELL             PIC X(18).
   05 FZ-BAUJAHR            PIC 9(4).
   05 FZ-KM                 PIC 9(7).
   05 FZ-EK-PREIS           PIC 9(7)V99.
   05 FZ-VK-PREIS           PIC 9(7)V99.
   05 FZ-ANKAUF-DATUM       PIC 9(8).
   05 FZ-STATUS             PIC X.
      88 FZ-VERFUEGBAR                VALUE "V".
      88 FZ-RESERVIERT                VALUE "R".
      88 FZ-VERKAUFT                  VALUE "K".
   05 FZ-ERLOES             PIC 9(7)V99.
   05 FZ-VERKAUF-DATUM      PIC 9(8).

WORKING-STORAGE SECTION.
01 WS-DATEI-STATUS          PIC XX VALUE SPACES.

01 WS-ENDE-FLAG             PIC X VALUE "N".
   88 PROGRAMM-ENDE                   VALUE "J".
01 WS-EOF-FLAG              PIC X VALUE "N".
   88 DATEI-ENDE                      VALUE "J".
01 WS-GEFUNDEN-FLAG         PIC X VALUE "N".
   88 FAHRZEUG-GEFUNDEN               VALUE "J".
   88 FAHRZEUG-FEHLT                  VALUE "N".

01 WS-AUSWAHL               PIC X(30).
01 WS-NEUE-NR               PIC 9(5).

*> Heutiges Datum (JJJJMMTT)
01 WS-HEUTE                 PIC 9(8).
01 WS-HEUTE-TEILE REDEFINES WS-HEUTE.
   05 WS-HEUTE-JAHR         PIC 9(4).
   05 FILLER                PIC 9(4).

*> Eingabe-Hilfsfelder (Parameter fuer die Eingabe-Absaetze)
01 WS-EINGABE               PIC X(30).
01 WS-PROMPT                PIC X(60).
01 WS-TEXT                  PIC X(30).
01 WS-TEXT-MAX              PIC 99.
01 WS-ZAHL                  PIC S9(9)V99.
01 WS-ZAHL-MIN              PIC S9(9)V99.
01 WS-ZAHL-MAX              PIC S9(9)V99.
01 WS-ANTWORT               PIC X.
   88 ANTWORT-JA                      VALUE "J".
   88 ANTWORT-NEIN                    VALUE "N".
01 WS-GANZZAHL-FLAG         PIC X VALUE "N".
   88 NUR-GANZZAHL                    VALUE "J".
01 WS-LEER-FLAG             PIC X VALUE "N".
   88 LEER-ERLAUBT                    VALUE "J".
01 WS-LEER-EINGABE-FLAG     PIC X VALUE "N".
   88 EINGABE-LEER                    VALUE "J".
01 WS-OK-FLAG               PIC X VALUE "N".
   88 EINGABE-OK                      VALUE "J".

*> Hilfsfelder zum Aufbereiten einer Zahleneingabe
01 WS-ZAHL-TEXT             PIC X(30).
01 WS-EINGABE-LAENGE        PIC 99.
01 WS-ANZ-PUNKTE            PIC 99.
01 WS-ANZ-KOMMAS            PIC 99.
01 WS-LETZTER-PUNKT         PIC 99.
01 WS-POS                   PIC 99.
01 WS-ZIEL                  PIC 99.
01 WS-PUNKT-FLAG            PIC X VALUE "N".
   88 PUNKT-IST-DEZIMAL               VALUE "J".

*> Hilfsfelder zum Zerlegen einer Datumseingabe (T.M.JJJJ)
01 WS-DT-TEILE.
   05 WS-DT-TEIL            PIC X(10) OCCURS 4 TIMES.
01 WS-DT-ZAHLEN.
   05 WS-DT-ZAHL            PIC 9(4)  OCCURS 3 TIMES.
01 WS-DT-ANZAHL             PIC 99.
01 WS-DT-LAENGE             PIC 99.
01 WS-K                     PIC 9.
01 WS-DT-FLAG               PIC X VALUE "J".
   88 DATUM-FORMAT-OK                 VALUE "J".

*> Datum zerlegt (JJJJMMTT)
01 WS-DATUM-TEILE.
   05 WS-D-JAHR             PIC 9(4).
   05 WS-D-MONAT            PIC 99.
   05 WS-D-TAG              PIC 99.
01 WS-DATUM REDEFINES WS-DATUM-TEILE PIC 9(8).

01 WS-DATUM-ANZEIGE.
   05 WS-DA-TAG             PIC 99.
   05 FILLER                PIC X VALUE ".".
   05 WS-DA-MONAT           PIC 99.
   05 FILLER                PIC X VALUE ".".
   05 WS-DA-JAHR            PIC 9(4).

01 WS-STANDZEIT             PIC 9(5).
01 WS-DIFFERENZ             PIC S9(9)V99.
01 WS-STATUS-TEXT           PIC X(10).

*> Statistik
01 WS-STATISTIK.
   05 ST-GESAMT             PIC 9(5).
   05 ST-VERFUEGBAR         PIC 9(5).
   05 ST-RESERVIERT         PIC 9(5).
   05 ST-VERKAUFT           PIC 9(5).
   05 ST-BESTAND            PIC 9(5).
   05 ST-LAGERWERT          PIC S9(9)V99.
   05 ST-ANGEBOTSWERT       PIC S9(9)V99.
   05 ST-UMSATZ             PIC S9(9)V99.
   05 ST-GEWINN             PIC S9(9)V99.
   05 ST-STANDZEIT-SUMME    PIC 9(9).
   05 ST-STANDZEIT-SCHNITT  PIC 9(5).
   05 ST-STANDZEIT-MAX      PIC 9(5).
   05 ST-MAX-NR             PIC 9(5).
   05 ST-MAX-MARKE          PIC X(12).
   05 ST-MAX-MODELL         PIC X(18).

*> Anzeigefelder (deutsches Format: 1.234,56)
01 WS-ANZ-BETRAG            PIC -.---.---.--9,99.
01 WS-ANZ-ZAHL              PIC ZZZZ9.
01 WS-ANZ-KM                PIC Z.ZZZ.ZZ9.
01 WS-ANZ-GANZ-MIN          PIC Z(8)9.
01 WS-ANZ-GANZ-MAX          PIC Z(8)9.
01 WS-ANZ-BETRAG-MIN        PIC Z.ZZZ.ZZ9,99.
01 WS-ANZ-BETRAG-MAX        PIC Z.ZZZ.ZZ9,99.

01 WS-LISTEN-KOPF           PIC X(78) VALUE
   "Nr.    Marke        Modell             Bj.         km        Preis  Status".
01 WS-LISTEN-ZEILE.
   05 LZ-NR                 PIC 9(5).
   05 FILLER                PIC X(2)  VALUE SPACES.
   05 LZ-MARKE              PIC X(12).
   05 FILLER                PIC X     VALUE SPACE.
   05 LZ-MODELL             PIC X(18).
   05 FILLER                PIC X     VALUE SPACE.
   05 LZ-BAUJAHR            PIC 9(4).
   05 FILLER                PIC X     VALUE SPACE.
   05 LZ-KM                 PIC Z.ZZZ.ZZ9.
   05 FILLER                PIC X     VALUE SPACE.
   05 LZ-PREIS              PIC Z.ZZZ.ZZ9,99.
   05 FILLER                PIC X(2)  VALUE SPACES.
   05 LZ-STATUS             PIC X(10).
01 WS-TRENNLINIE            PIC X(78) VALUE ALL "-".

PROCEDURE DIVISION.
HAUPTPROGRAMM.
    MOVE FUNCTION CURRENT-DATE(1:8) TO WS-HEUTE
    PERFORM DATEI-OEFFNEN

    PERFORM UNTIL PROGRAMM-ENDE
        PERFORM MENUE-ANZEIGEN
        PERFORM EINGABE-LESEN
        MOVE FUNCTION TRIM(WS-EINGABE) TO WS-AUSWAHL
        EVALUATE WS-AUSWAHL
            WHEN "1"   PERFORM FAHRZEUG-ANKAUFEN
            WHEN "2"   PERFORM BESTAND-AUFLISTEN
            WHEN "3"   PERFORM FAHRZEUG-ANZEIGEN
            WHEN "4"   PERFORM FAHRZEUG-BEARBEITEN
            WHEN "5"   PERFORM FAHRZEUG-RESERVIEREN
            WHEN "6"   PERFORM FAHRZEUG-VERKAUFEN
            WHEN "7"   PERFORM FAHRZEUG-LOESCHEN
            WHEN "8"   PERFORM STATISTIK-ANZEIGEN
            WHEN "0"   SET PROGRAMM-ENDE TO TRUE
            WHEN OTHER DISPLAY "Ungueltige Auswahl."
        END-EVALUATE
    END-PERFORM

    PERFORM PROGRAMM-BEENDEN.

PROGRAMM-BEENDEN.
    CLOSE FAHRZEUG-DATEI
    DISPLAY "Auf Wiedersehen!"
    STOP RUN.

*> ------------------------------------------------------------
*> Datei und Menue
*> ------------------------------------------------------------
DATEI-OEFFNEN.
    OPEN I-O FAHRZEUG-DATEI
    *> Status 35 = Datei existiert noch nicht -> leer anlegen
    IF WS-DATEI-STATUS = "35"
        OPEN OUTPUT FAHRZEUG-DATEI
        CLOSE FAHRZEUG-DATEI
        OPEN I-O FAHRZEUG-DATEI
        DISPLAY "Hinweis: Neue, leere Datendatei fahrzeuge.dat "
                "im aktuellen Ordner angelegt."
    END-IF
    IF WS-DATEI-STATUS NOT = "00"
        DISPLAY "Fehler: fahrzeuge.dat kann nicht geoeffnet werden "
                "(Status " WS-DATEI-STATUS ")."
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF.

MENUE-ANZEIGEN.
    DISPLAY " "
    DISPLAY "=========================================="
    DISPLAY "   MINI-AUTOHAUS - Fahrzeugverwaltung"
    DISPLAY "=========================================="
    DISPLAY " 1  Fahrzeug ankaufen"
    DISPLAY " 2  Bestand anzeigen"
    DISPLAY " 3  Fahrzeug suchen"
    DISPLAY " 4  Fahrzeug bearbeiten (km, Preis)"
    DISPLAY " 5  Reservieren / Reservierung aufheben"
    DISPLAY " 6  Fahrzeug verkaufen"
    DISPLAY " 7  Fahrzeug loeschen"
    DISPLAY " 8  Statistik"
    DISPLAY " 0  Beenden"
    DISPLAY "------------------------------------------"
    DISPLAY "Auswahl: " WITH NO ADVANCING.

*> ------------------------------------------------------------
*> 1 - Fahrzeug ankaufen (neuen Datensatz anlegen)
*> ------------------------------------------------------------
FAHRZEUG-ANKAUFEN.
    DISPLAY " "
    DISPLAY "--- Fahrzeug ankaufen ---"
    PERFORM NAECHSTE-NR-ERMITTELN
    INITIALIZE FZ-SATZ
    MOVE WS-NEUE-NR TO FZ-NR

    MOVE "Marke (max. 12 Zeichen)" TO WS-PROMPT
    MOVE 12 TO WS-TEXT-MAX
    PERFORM TEXT-EINGEBEN
    MOVE WS-TEXT TO FZ-MARKE

    MOVE "Modell (max. 18 Zeichen)" TO WS-PROMPT
    MOVE 18 TO WS-TEXT-MAX
    PERFORM TEXT-EINGEBEN
    MOVE WS-TEXT TO FZ-MODELL

    MOVE "Baujahr" TO WS-PROMPT
    MOVE 1950 TO WS-ZAHL-MIN
    COMPUTE WS-ZAHL-MAX = WS-HEUTE-JAHR + 1
    PERFORM GANZZAHL-EINGEBEN
    MOVE WS-ZAHL TO FZ-BAUJAHR

    MOVE "Kilometerstand" TO WS-PROMPT
    MOVE 0 TO WS-ZAHL-MIN
    MOVE 9999999 TO WS-ZAHL-MAX
    PERFORM GANZZAHL-EINGEBEN
    MOVE WS-ZAHL TO FZ-KM

    MOVE "Einkaufspreis in EUR (z.B. 12500,00)" TO WS-PROMPT
    MOVE 0 TO WS-ZAHL-MIN
    MOVE 9999999,99 TO WS-ZAHL-MAX
    PERFORM BETRAG-EINGEBEN
    MOVE WS-ZAHL TO FZ-EK-PREIS

    MOVE "Verkaufspreis in EUR" TO WS-PROMPT
    PERFORM BETRAG-EINGEBEN
    MOVE WS-ZAHL TO FZ-VK-PREIS
    IF FZ-VK-PREIS < FZ-EK-PREIS
        DISPLAY "  Hinweis: Verkaufspreis liegt unter dem Einkaufspreis."
    END-IF

    MOVE "Ankaufsdatum TT.MM.JJJJ (leer = heute)" TO WS-PROMPT
    PERFORM DATUM-EINGEBEN
    MOVE WS-DATUM TO FZ-ANKAUF-DATUM

    SET FZ-VERFUEGBAR TO TRUE
    MOVE 0 TO FZ-ERLOES FZ-VERKAUF-DATUM

    WRITE FZ-SATZ
        INVALID KEY
            DISPLAY "Fehler beim Speichern (Status " WS-DATEI-STATUS ")."
        NOT INVALID KEY
            DISPLAY "Fahrzeug wurde unter Nr. " FZ-NR " gespeichert."
    END-WRITE.

NAECHSTE-NR-ERMITTELN.
    *> Die Datei ist nach Nr. sortiert: der letzte Satz hat die hoechste.
    MOVE 0 TO WS-NEUE-NR
    PERFORM LESEN-STARTEN
    PERFORM UNTIL DATEI-ENDE
        MOVE FZ-NR TO WS-NEUE-NR
        PERFORM NAECHSTEN-LESEN
    END-PERFORM
    ADD 1 TO WS-NEUE-NR.

*> ------------------------------------------------------------
*> 2 - Bestand auflisten (sequentiell nach Nr.)
*> ------------------------------------------------------------
BESTAND-AUFLISTEN.
    DISPLAY " "
    DISPLAY WS-LISTEN-KOPF
    DISPLAY WS-TRENNLINIE
    MOVE 0 TO ST-GESAMT
    PERFORM LESEN-STARTEN
    PERFORM UNTIL DATEI-ENDE
        ADD 1 TO ST-GESAMT
        MOVE FZ-NR       TO LZ-NR
        MOVE FZ-MARKE    TO LZ-MARKE
        MOVE FZ-MODELL   TO LZ-MODELL
        MOVE FZ-BAUJAHR  TO LZ-BAUJAHR
        MOVE FZ-KM       TO LZ-KM
        MOVE FZ-VK-PREIS TO LZ-PREIS
        PERFORM STATUS-TEXT-ERMITTELN
        MOVE WS-STATUS-TEXT TO LZ-STATUS
        DISPLAY WS-LISTEN-ZEILE
        PERFORM NAECHSTEN-LESEN
    END-PERFORM
    DISPLAY WS-TRENNLINIE
    IF ST-GESAMT = 0
        DISPLAY "Keine Fahrzeuge vorhanden."
    ELSE
        MOVE ST-GESAMT TO WS-ANZ-ZAHL
        DISPLAY FUNCTION TRIM(WS-ANZ-ZAHL) " Fahrzeug(e)."
    END-IF.

*> ------------------------------------------------------------
*> 3 - Fahrzeug suchen und Details anzeigen
*> ------------------------------------------------------------
FAHRZEUG-ANZEIGEN.
    DISPLAY " "
    DISPLAY "--- Fahrzeug suchen ---"
    PERFORM FAHRZEUG-SUCHEN
    IF FAHRZEUG-GEFUNDEN
        PERFORM DETAILS-AUSGEBEN
    END-IF.

*> ------------------------------------------------------------
*> 4 - Kilometerstand und Verkaufspreis aendern
*> ------------------------------------------------------------
FAHRZEUG-BEARBEITEN.
    DISPLAY " "
    DISPLAY "--- Fahrzeug bearbeiten ---"
    PERFORM FAHRZEUG-SUCHEN
    IF FAHRZEUG-FEHLT
        EXIT PARAGRAPH
    END-IF
    IF FZ-VERKAUFT
        DISPLAY "Verkaufte Fahrzeuge koennen nicht bearbeitet werden."
        EXIT PARAGRAPH
    END-IF
    PERFORM DETAILS-AUSGEBEN
    DISPLAY " "

    *> Der Kilometerstand darf nicht kleiner werden
    MOVE "Neuer Kilometerstand (leer = unveraendert)" TO WS-PROMPT
    MOVE FZ-KM TO WS-ZAHL-MIN
    MOVE 9999999 TO WS-ZAHL-MAX
    SET LEER-ERLAUBT TO TRUE
    PERFORM GANZZAHL-EINGEBEN
    IF NOT EINGABE-LEER
        MOVE WS-ZAHL TO FZ-KM
    END-IF

    MOVE "Neuer Verkaufspreis in EUR (leer = unveraendert)" TO WS-PROMPT
    MOVE 0 TO WS-ZAHL-MIN
    MOVE 9999999,99 TO WS-ZAHL-MAX
    SET LEER-ERLAUBT TO TRUE
    PERFORM BETRAG-EINGEBEN
    IF NOT EINGABE-LEER
        MOVE WS-ZAHL TO FZ-VK-PREIS
    END-IF

    PERFORM SATZ-ZURUECKSCHREIBEN.

*> ------------------------------------------------------------
*> 5 - Reservieren / Reservierung aufheben
*> ------------------------------------------------------------
FAHRZEUG-RESERVIEREN.
    DISPLAY " "
    DISPLAY "--- Reservierung ---"
    PERFORM FAHRZEUG-SUCHEN
    IF FAHRZEUG-FEHLT
        EXIT PARAGRAPH
    END-IF
    EVALUATE TRUE
        WHEN FZ-VERKAUFT
            DISPLAY "Das Fahrzeug ist bereits verkauft."
        WHEN FZ-VERFUEGBAR
            SET FZ-RESERVIERT TO TRUE
            PERFORM SATZ-ZURUECKSCHREIBEN
            DISPLAY FUNCTION TRIM(FZ-MARKE) " " FUNCTION TRIM(FZ-MODELL)
                    " ist jetzt reserviert."
        WHEN FZ-RESERVIERT
            MOVE "Fahrzeug ist reserviert. Reservierung aufheben?"
                TO WS-PROMPT
            PERFORM JA-NEIN-FRAGEN
            IF ANTWORT-JA
                SET FZ-VERFUEGBAR TO TRUE
                PERFORM SATZ-ZURUECKSCHREIBEN
                DISPLAY "Reservierung aufgehoben."
            END-IF
    END-EVALUATE.

*> ------------------------------------------------------------
*> 6 - Fahrzeug verkaufen
*> ------------------------------------------------------------
FAHRZEUG-VERKAUFEN.
    DISPLAY " "
    DISPLAY "--- Fahrzeug verkaufen ---"
    PERFORM FAHRZEUG-SUCHEN
    IF FAHRZEUG-FEHLT
        EXIT PARAGRAPH
    END-IF
    IF FZ-VERKAUFT
        DISPLAY "Das Fahrzeug ist bereits verkauft."
        EXIT PARAGRAPH
    END-IF
    PERFORM DETAILS-AUSGEBEN
    DISPLAY " "

    MOVE "Erzielter Preis in EUR (leer = Verkaufspreis)" TO WS-PROMPT
    MOVE 0 TO WS-ZAHL-MIN
    MOVE 9999999,99 TO WS-ZAHL-MAX
    SET LEER-ERLAUBT TO TRUE
    PERFORM BETRAG-EINGEBEN
    IF EINGABE-LEER
        MOVE FZ-VK-PREIS TO WS-ZAHL
    END-IF

    MOVE WS-ZAHL TO WS-ANZ-BETRAG
    DISPLAY "Verkauf fuer " FUNCTION TRIM(WS-ANZ-BETRAG) " EUR."
    MOVE "Verkauf jetzt buchen?" TO WS-PROMPT
    PERFORM JA-NEIN-FRAGEN
    IF ANTWORT-NEIN
        DISPLAY "Verkauf abgebrochen."
        EXIT PARAGRAPH
    END-IF

    MOVE WS-ZAHL  TO FZ-ERLOES
    MOVE WS-HEUTE TO FZ-VERKAUF-DATUM
    SET FZ-VERKAUFT TO TRUE
    PERFORM SATZ-ZURUECKSCHREIBEN

    COMPUTE WS-DIFFERENZ = FZ-ERLOES - FZ-EK-PREIS
    MOVE WS-DIFFERENZ TO WS-ANZ-BETRAG
    DISPLAY "Verkauf gebucht. Gewinn: " FUNCTION TRIM(WS-ANZ-BETRAG) " EUR".

*> ------------------------------------------------------------
*> 7 - Fahrzeug loeschen
*> ------------------------------------------------------------
FAHRZEUG-LOESCHEN.
    DISPLAY " "
    DISPLAY "--- Fahrzeug loeschen ---"
    PERFORM FAHRZEUG-SUCHEN
    IF FAHRZEUG-FEHLT
        EXIT PARAGRAPH
    END-IF
    PERFORM DETAILS-AUSGEBEN
    DISPLAY " "
    MOVE "Dieses Fahrzeug wirklich loeschen?" TO WS-PROMPT
    PERFORM JA-NEIN-FRAGEN
    IF ANTWORT-NEIN
        DISPLAY "Loeschen abgebrochen."
        EXIT PARAGRAPH
    END-IF
    DELETE FAHRZEUG-DATEI RECORD
        INVALID KEY
            DISPLAY "Fehler beim Loeschen (Status " WS-DATEI-STATUS ")."
        NOT INVALID KEY
            DISPLAY "Fahrzeug Nr. " FZ-NR " wurde geloescht."
    END-DELETE.

*> ------------------------------------------------------------
*> 8 - Statistik
*> ------------------------------------------------------------
STATISTIK-ANZEIGEN.
    INITIALIZE WS-STATISTIK
    PERFORM LESEN-STARTEN
    PERFORM UNTIL DATEI-ENDE
        ADD 1 TO ST-GESAMT
        EVALUATE TRUE
            WHEN FZ-VERKAUFT
                ADD 1 TO ST-VERKAUFT
                ADD FZ-ERLOES TO ST-UMSATZ
                COMPUTE ST-GEWINN = ST-GEWINN + FZ-ERLOES - FZ-EK-PREIS
            WHEN OTHER
                IF FZ-RESERVIERT
                    ADD 1 TO ST-RESERVIERT
                ELSE
                    ADD 1 TO ST-VERFUEGBAR
                END-IF
                ADD FZ-EK-PREIS TO ST-LAGERWERT
                ADD FZ-VK-PREIS TO ST-ANGEBOTSWERT
                PERFORM STANDZEIT-BERECHNEN
                ADD WS-STANDZEIT TO ST-STANDZEIT-SUMME
                IF WS-STANDZEIT > ST-STANDZEIT-MAX OR ST-MAX-NR = 0
                    MOVE WS-STANDZEIT TO ST-STANDZEIT-MAX
                    MOVE FZ-NR        TO ST-MAX-NR
                    MOVE FZ-MARKE     TO ST-MAX-MARKE
                    MOVE FZ-MODELL    TO ST-MAX-MODELL
                END-IF
        END-EVALUATE
        PERFORM NAECHSTEN-LESEN
    END-PERFORM
    COMPUTE ST-BESTAND = ST-VERFUEGBAR + ST-RESERVIERT

    DISPLAY " "
    DISPLAY "================ STATISTIK ================"
    MOVE ST-GESAMT     TO WS-ANZ-ZAHL
    DISPLAY "Fahrzeuge gesamt     : " WS-ANZ-ZAHL
    MOVE ST-VERFUEGBAR TO WS-ANZ-ZAHL
    DISPLAY "  verfuegbar         : " WS-ANZ-ZAHL
    MOVE ST-RESERVIERT TO WS-ANZ-ZAHL
    DISPLAY "  reserviert         : " WS-ANZ-ZAHL
    MOVE ST-VERKAUFT   TO WS-ANZ-ZAHL
    DISPLAY "  verkauft           : " WS-ANZ-ZAHL

    DISPLAY "--- Bestand -------------------------------"
    MOVE ST-LAGERWERT TO WS-ANZ-BETRAG
    DISPLAY "Lagerwert (EK)       : " WS-ANZ-BETRAG " EUR"
    MOVE ST-ANGEBOTSWERT TO WS-ANZ-BETRAG
    DISPLAY "Angebotswert (VK)    : " WS-ANZ-BETRAG " EUR"
    COMPUTE WS-DIFFERENZ = ST-ANGEBOTSWERT - ST-LAGERWERT
    MOVE WS-DIFFERENZ TO WS-ANZ-BETRAG
    DISPLAY "Kalkulierter Gewinn  : " WS-ANZ-BETRAG " EUR"
    IF ST-BESTAND > 0
        COMPUTE ST-STANDZEIT-SCHNITT ROUNDED =
            ST-STANDZEIT-SUMME / ST-BESTAND
        MOVE ST-STANDZEIT-SCHNITT TO WS-ANZ-ZAHL
        DISPLAY "Standzeit Durchschn. : " WS-ANZ-ZAHL " Tage"
        MOVE ST-STANDZEIT-MAX TO WS-ANZ-ZAHL
        DISPLAY "Laengste Standzeit   : " WS-ANZ-ZAHL " Tage (Nr. "
                ST-MAX-NR " " FUNCTION TRIM(ST-MAX-MARKE) " "
                FUNCTION TRIM(ST-MAX-MODELL) ")"
    END-IF

    DISPLAY "--- Verkaeufe -----------------------------"
    MOVE ST-UMSATZ TO WS-ANZ-BETRAG
    DISPLAY "Umsatz               : " WS-ANZ-BETRAG " EUR"
    MOVE ST-GEWINN TO WS-ANZ-BETRAG
    DISPLAY "Realisierter Gewinn  : " WS-ANZ-BETRAG " EUR"
    DISPLAY "===========================================".

*> ------------------------------------------------------------
*> Gemeinsame Datei-Absaetze
*> ------------------------------------------------------------
LESEN-STARTEN.
    *> Auf den ersten Satz positionieren und ihn lesen
    MOVE "N" TO WS-EOF-FLAG
    MOVE 0 TO FZ-NR
    START FAHRZEUG-DATEI KEY IS NOT LESS THAN FZ-NR
        INVALID KEY SET DATEI-ENDE TO TRUE
    END-START
    IF NOT DATEI-ENDE
        PERFORM NAECHSTEN-LESEN
    END-IF.

NAECHSTEN-LESEN.
    READ FAHRZEUG-DATEI NEXT RECORD
        AT END SET DATEI-ENDE TO TRUE
    END-READ.

FAHRZEUG-SUCHEN.
    MOVE "Fahrzeug-Nr." TO WS-PROMPT
    MOVE 1 TO WS-ZAHL-MIN
    MOVE 99999 TO WS-ZAHL-MAX
    PERFORM GANZZAHL-EINGEBEN
    MOVE WS-ZAHL TO FZ-NR
    READ FAHRZEUG-DATEI
        KEY IS FZ-NR
        INVALID KEY
            SET FAHRZEUG-FEHLT TO TRUE
            DISPLAY "Fahrzeug Nr. " FZ-NR " nicht gefunden."
        NOT INVALID KEY
            SET FAHRZEUG-GEFUNDEN TO TRUE
    END-READ.

SATZ-ZURUECKSCHREIBEN.
    REWRITE FZ-SATZ
        INVALID KEY
            DISPLAY "Fehler beim Speichern (Status " WS-DATEI-STATUS ")."
        NOT INVALID KEY
            DISPLAY "Gespeichert."
    END-REWRITE.

*> ------------------------------------------------------------
*> Anzeige-Hilfen
*> ------------------------------------------------------------
DETAILS-AUSGEBEN.
    DISPLAY "Fahrzeug-Nr.     : " FZ-NR
    DISPLAY "Marke / Modell   : " FUNCTION TRIM(FZ-MARKE) " "
            FUNCTION TRIM(FZ-MODELL)
    DISPLAY "Baujahr          : " FZ-BAUJAHR
    MOVE FZ-KM TO WS-ANZ-KM
    DISPLAY "Kilometerstand   : " FUNCTION TRIM(WS-ANZ-KM) " km"
    MOVE FZ-EK-PREIS TO WS-ANZ-BETRAG
    DISPLAY "Einkaufspreis    : " WS-ANZ-BETRAG " EUR"
    MOVE FZ-VK-PREIS TO WS-ANZ-BETRAG
    DISPLAY "Verkaufspreis    : " WS-ANZ-BETRAG " EUR"
    MOVE FZ-ANKAUF-DATUM TO WS-DATUM
    PERFORM DATUM-FORMATIEREN
    DISPLAY "Angekauft am     : " WS-DATUM-ANZEIGE
    PERFORM STATUS-TEXT-ERMITTELN
    DISPLAY "Status           : " WS-STATUS-TEXT
    PERFORM STANDZEIT-BERECHNEN
    MOVE WS-STANDZEIT TO WS-ANZ-ZAHL
    IF FZ-VERKAUFT
        MOVE FZ-VERKAUF-DATUM TO WS-DATUM
        PERFORM DATUM-FORMATIEREN
        DISPLAY "Verkauft am      : " WS-DATUM-ANZEIGE
        MOVE FZ-ERLOES TO WS-ANZ-BETRAG
        DISPLAY "Erloes           : " WS-ANZ-BETRAG " EUR"
        COMPUTE WS-DIFFERENZ = FZ-ERLOES - FZ-EK-PREIS
        MOVE WS-DIFFERENZ TO WS-ANZ-BETRAG
        DISPLAY "Gewinn           : " WS-ANZ-BETRAG " EUR"
        DISPLAY "Standzeit        : " FUNCTION TRIM(WS-ANZ-ZAHL)
                " Tage bis zum Verkauf"
    ELSE
        COMPUTE WS-DIFFERENZ = FZ-VK-PREIS - FZ-EK-PREIS
        MOVE WS-DIFFERENZ TO WS-ANZ-BETRAG
        DISPLAY "Kalk. Gewinn     : " WS-ANZ-BETRAG " EUR"
        DISPLAY "Standzeit        : " FUNCTION TRIM(WS-ANZ-ZAHL) " Tage"
    END-IF.

STATUS-TEXT-ERMITTELN.
    EVALUATE TRUE
        WHEN FZ-VERFUEGBAR MOVE "verfuegbar" TO WS-STATUS-TEXT
        WHEN FZ-RESERVIERT MOVE "reserviert" TO WS-STATUS-TEXT
        WHEN FZ-VERKAUFT   MOVE "verkauft"   TO WS-STATUS-TEXT
        WHEN OTHER         MOVE "unbekannt"  TO WS-STATUS-TEXT
    END-EVALUATE.

STANDZEIT-BERECHNEN.
    *> Tage vom Ankauf bis heute bzw. bis zum Verkauf
    IF FZ-VERKAUFT
        COMPUTE WS-STANDZEIT =
              FUNCTION INTEGER-OF-DATE(FZ-VERKAUF-DATUM)
            - FUNCTION INTEGER-OF-DATE(FZ-ANKAUF-DATUM)
    ELSE
        COMPUTE WS-STANDZEIT =
              FUNCTION INTEGER-OF-DATE(WS-HEUTE)
            - FUNCTION INTEGER-OF-DATE(FZ-ANKAUF-DATUM)
    END-IF.

DATUM-FORMATIEREN.
    *> WS-DATUM (JJJJMMTT) -> WS-DATUM-ANZEIGE (TT.MM.JJJJ)
    MOVE WS-D-TAG   TO WS-DA-TAG
    MOVE WS-D-MONAT TO WS-DA-MONAT
    MOVE WS-D-JAHR  TO WS-DA-JAHR.

*> ------------------------------------------------------------
*> Eingabe-Absaetze mit Pruefung (wiederholen bis gueltig)
*> ------------------------------------------------------------
EINGABE-LESEN.
    *> Eine Zeile von der Tastatur lesen. Bei Eingabeende (Strg+D)
    *> sauber beenden, statt endlos weiter zu fragen.
    MOVE SPACES TO WS-EINGABE
    ACCEPT WS-EINGABE
    IF FUNCTION EXCEPTION-STATUS = "EC-IMP-ACCEPT"
        DISPLAY " "
        DISPLAY "Eingabe beendet."
        PERFORM PROGRAMM-BEENDEN
    END-IF.

TEXT-EINGEBEN.
    *> Parameter: WS-PROMPT, WS-TEXT-MAX  ->  Ergebnis: WS-TEXT
    MOVE "N" TO WS-OK-FLAG
    PERFORM UNTIL EINGABE-OK
        DISPLAY FUNCTION TRIM(WS-PROMPT TRAILING) ": " WITH NO ADVANCING
        PERFORM EINGABE-LESEN
        EVALUATE TRUE
            WHEN WS-EINGABE = SPACES
                DISPLAY "  Bitte einen Text eingeben."
            WHEN FUNCTION LENGTH(FUNCTION TRIM(WS-EINGABE)) > WS-TEXT-MAX
                DISPLAY "  Zu lang, hoechstens " WS-TEXT-MAX " Zeichen."
            WHEN OTHER
                MOVE FUNCTION TRIM(WS-EINGABE) TO WS-TEXT
                SET EINGABE-OK TO TRUE
        END-EVALUATE
    END-PERFORM.

GANZZAHL-EINGEBEN.
    SET NUR-GANZZAHL TO TRUE
    PERFORM ZAHL-EINGEBEN.

BETRAG-EINGEBEN.
    MOVE "N" TO WS-GANZZAHL-FLAG
    PERFORM ZAHL-EINGEBEN.

ZAHL-EINGEBEN.
    *> Parameter: WS-PROMPT, WS-ZAHL-MIN, WS-ZAHL-MAX, NUR-GANZZAHL,
    *>            LEER-ERLAUBT  ->  Ergebnis: WS-ZAHL, EINGABE-LEER
    MOVE "N" TO WS-OK-FLAG
    MOVE "N" TO WS-LEER-EINGABE-FLAG
    PERFORM UNTIL EINGABE-OK
        DISPLAY FUNCTION TRIM(WS-PROMPT TRAILING) ": " WITH NO ADVANCING
        PERFORM EINGABE-LESEN
        IF WS-EINGABE NOT = SPACES
            PERFORM ZAHL-AUFBEREITEN
        END-IF
        EVALUATE TRUE
            WHEN WS-EINGABE = SPACES AND LEER-ERLAUBT
                SET EINGABE-LEER TO TRUE
                SET EINGABE-OK TO TRUE
            WHEN WS-EINGABE = SPACES
                DISPLAY "  Bitte einen Wert eingeben."
            WHEN FUNCTION TEST-NUMVAL(WS-ZAHL-TEXT) NOT = 0
                DISPLAY "  Ungueltige Zahl. Beispiele: 15990  15990,50  "
                        "15990.50  15.990"
            WHEN OTHER
                COMPUTE WS-ZAHL = FUNCTION NUMVAL(WS-ZAHL-TEXT)
                    ON SIZE ERROR MOVE 999999999 TO WS-ZAHL
                END-COMPUTE
                PERFORM ZAHL-PRUEFEN
        END-EVALUATE
    END-PERFORM
    MOVE "N" TO WS-LEER-FLAG.

ZAHL-AUFBEREITEN.
    *> Erlaubt sind z.B. 17500  17500,50  17500.50  17.500  17.500,50
    *> Ergebnis in WS-ZAHL-TEXT: Komma als Dezimalzeichen (passend zu
    *> DECIMAL-POINT IS COMMA), ohne Tausenderpunkte.
    MOVE FUNCTION TRIM(WS-EINGABE) TO WS-EINGABE
    MOVE 0 TO WS-ANZ-PUNKTE WS-ANZ-KOMMAS WS-LETZTER-PUNKT
    MOVE 0 TO WS-EINGABE-LAENGE
    INSPECT WS-EINGABE TALLYING WS-ANZ-PUNKTE FOR ALL "."
                                WS-ANZ-KOMMAS FOR ALL ","
    INSPECT WS-EINGABE TALLYING WS-EINGABE-LAENGE
        FOR CHARACTERS BEFORE INITIAL SPACE
    PERFORM VARYING WS-POS FROM 1 BY 1 UNTIL WS-POS > WS-EINGABE-LAENGE
        IF WS-EINGABE(WS-POS:1) = "."
            MOVE WS-POS TO WS-LETZTER-PUNKT
        END-IF
    END-PERFORM

    *> Ein einzelner Punkt ohne Komma, gefolgt von hoechstens zwei
    *> Ziffern, ist ein Dezimalpunkt (17500.50). Sonst sind Punkte
    *> Tausendertrenner (17.500) und fallen weg.
    MOVE "N" TO WS-PUNKT-FLAG
    IF WS-ANZ-KOMMAS = 0 AND WS-ANZ-PUNKTE = 1
       AND WS-EINGABE-LAENGE - WS-LETZTER-PUNKT <= 2
        SET PUNKT-IST-DEZIMAL TO TRUE
    END-IF

    MOVE SPACES TO WS-ZAHL-TEXT
    MOVE 0 TO WS-ZIEL
    PERFORM VARYING WS-POS FROM 1 BY 1 UNTIL WS-POS > WS-EINGABE-LAENGE
        EVALUATE TRUE
            WHEN WS-EINGABE(WS-POS:1) = "." AND PUNKT-IST-DEZIMAL
                ADD 1 TO WS-ZIEL
                MOVE "," TO WS-ZAHL-TEXT(WS-ZIEL:1)
            WHEN WS-EINGABE(WS-POS:1) = "."
                CONTINUE
            WHEN OTHER
                ADD 1 TO WS-ZIEL
                MOVE WS-EINGABE(WS-POS:1) TO WS-ZAHL-TEXT(WS-ZIEL:1)
        END-EVALUATE
    END-PERFORM
    *> Leerzeichen mitten in der Zahl (z.B. "17 500") sind ungueltig
    IF WS-EINGABE-LAENGE < 30
        IF WS-EINGABE(WS-EINGABE-LAENGE + 1:) NOT = SPACES
            MOVE "X" TO WS-ZAHL-TEXT
        END-IF
    END-IF.

ZAHL-PRUEFEN.
    EVALUATE TRUE
        WHEN NUR-GANZZAHL
         AND WS-ZAHL NOT = FUNCTION INTEGER-PART(WS-ZAHL)
            DISPLAY "  Bitte eine ganze Zahl eingeben."
        WHEN WS-ZAHL < WS-ZAHL-MIN OR WS-ZAHL > WS-ZAHL-MAX
            IF NUR-GANZZAHL
                MOVE WS-ZAHL-MIN TO WS-ANZ-GANZ-MIN
                MOVE WS-ZAHL-MAX TO WS-ANZ-GANZ-MAX
                DISPLAY "  Erlaubt ist " FUNCTION TRIM(WS-ANZ-GANZ-MIN)
                        " bis " FUNCTION TRIM(WS-ANZ-GANZ-MAX) "."
            ELSE
                MOVE WS-ZAHL-MIN TO WS-ANZ-BETRAG-MIN
                MOVE WS-ZAHL-MAX TO WS-ANZ-BETRAG-MAX
                DISPLAY "  Erlaubt ist " FUNCTION TRIM(WS-ANZ-BETRAG-MIN)
                        " bis " FUNCTION TRIM(WS-ANZ-BETRAG-MAX) "."
            END-IF
        WHEN OTHER
            SET EINGABE-OK TO TRUE
    END-EVALUATE.

DATUM-EINGEBEN.
    *> Parameter: WS-PROMPT  ->  Ergebnis: WS-DATUM (JJJJMMTT)
    MOVE "N" TO WS-OK-FLAG
    PERFORM UNTIL EINGABE-OK
        DISPLAY FUNCTION TRIM(WS-PROMPT TRAILING) ": " WITH NO ADVANCING
        PERFORM EINGABE-LESEN
        MOVE FUNCTION TRIM(WS-EINGABE) TO WS-EINGABE
        IF WS-EINGABE NOT = SPACES
            PERFORM DATUM-ZERLEGEN
        END-IF
        EVALUATE TRUE
            WHEN WS-EINGABE = SPACES
                MOVE WS-HEUTE TO WS-DATUM
                SET EINGABE-OK TO TRUE
            WHEN NOT DATUM-FORMAT-OK
                DISPLAY "  Bitte als TT.MM.JJJJ eingeben (z.B. 15.08.2026)."
            WHEN OTHER
                MOVE WS-DT-ZAHL(1) TO WS-D-TAG
                MOVE WS-DT-ZAHL(2) TO WS-D-MONAT
                MOVE WS-DT-ZAHL(3) TO WS-D-JAHR
                EVALUATE TRUE
                    WHEN FUNCTION TEST-DATE-YYYYMMDD(WS-DATUM) NOT = 0
                        DISPLAY "  Dieses Datum gibt es nicht."
                    WHEN WS-DATUM > WS-HEUTE
                        DISPLAY "  Das Datum darf nicht in der Zukunft liegen."
                    WHEN OTHER
                        SET EINGABE-OK TO TRUE
                END-EVALUATE
        END-EVALUATE
    END-PERFORM.

DATUM-ZERLEGEN.
    *> "T.M.JJJJ" oder "TT.MM.JJ" in Tag/Monat/Jahr zerlegen.
    *> Ergebnis: WS-DT-ZAHL(1..3) und DATUM-FORMAT-OK
    MOVE SPACES TO WS-DT-TEILE
    MOVE 0 TO WS-DT-ANZAHL
    UNSTRING WS-EINGABE DELIMITED BY "."
        INTO WS-DT-TEIL(1) WS-DT-TEIL(2) WS-DT-TEIL(3) WS-DT-TEIL(4)
        TALLYING IN WS-DT-ANZAHL
    END-UNSTRING
    SET DATUM-FORMAT-OK TO TRUE
    IF WS-DT-ANZAHL NOT = 3
        MOVE "N" TO WS-DT-FLAG
        EXIT PARAGRAPH
    END-IF
    *> Jeder Teil muss aus 1 bis 4 Ziffern bestehen
    PERFORM VARYING WS-K FROM 1 BY 1 UNTIL WS-K > 3
        MOVE 0 TO WS-DT-LAENGE
        INSPECT WS-DT-TEIL(WS-K) TALLYING WS-DT-LAENGE
            FOR CHARACTERS BEFORE INITIAL SPACE
        IF WS-DT-LAENGE = 0 OR WS-DT-LAENGE > 4
            MOVE "N" TO WS-DT-FLAG
        ELSE
            IF WS-DT-TEIL(WS-K)(1:WS-DT-LAENGE) IS NOT NUMERIC
               OR WS-DT-TEIL(WS-K)(WS-DT-LAENGE + 1:) NOT = SPACES
                MOVE "N" TO WS-DT-FLAG
            ELSE
                MOVE FUNCTION NUMVAL(WS-DT-TEIL(WS-K)(1:WS-DT-LAENGE))
                    TO WS-DT-ZAHL(WS-K)
            END-IF
        END-IF
    END-PERFORM
    *> Zweistelliges Jahr: 26 -> 2026
    IF DATUM-FORMAT-OK AND WS-DT-ZAHL(3) < 100
        ADD 2000 TO WS-DT-ZAHL(3)
    END-IF.

JA-NEIN-FRAGEN.
    *> Parameter: WS-PROMPT  ->  Ergebnis: ANTWORT-JA / ANTWORT-NEIN
    MOVE SPACE TO WS-ANTWORT
    PERFORM UNTIL ANTWORT-JA OR ANTWORT-NEIN
        DISPLAY FUNCTION TRIM(WS-PROMPT TRAILING) " (J/N): "
                WITH NO ADVANCING
        PERFORM EINGABE-LESEN
        MOVE FUNCTION UPPER-CASE(FUNCTION TRIM(WS-EINGABE)) TO WS-ANTWORT
    END-PERFORM.
