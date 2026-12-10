*> ============================================================
*> Projekt 2: CSV-Kontoumsatz-Auswerter
*>
*> Liest Kontoumsaetze aus einer CSV-Datei (Trennzeichen ";")
*> und wertet sie nach Einnahmen, Ausgaben und Kategorien aus.
*>
*> CSV-Format (erste Zeile = Kopfzeile, wird uebersprungen):
*>   Datum;Empfaenger;Kategorie;Betrag
*>   03.11.2026;REWE Markt;Lebensmittel;-45,90
*>
*> Kompilieren:  cobc -x -free konto.cob -o konto
*> Starten:      ./konto [datei.csv]    (Standard: umsaetze.csv)
*> ============================================================
IDENTIFICATION DIVISION.
PROGRAM-ID. KONTOUMSATZ.

ENVIRONMENT DIVISION.
CONFIGURATION SECTION.
SPECIAL-NAMES.
    DECIMAL-POINT IS COMMA.

INPUT-OUTPUT SECTION.
FILE-CONTROL.
    SELECT UMSATZ-DATEI ASSIGN TO WS-DATEINAME
        ORGANIZATION IS LINE SEQUENTIAL
        FILE STATUS IS WS-DATEI-STATUS.

DATA DIVISION.
FILE SECTION.
FD UMSATZ-DATEI.
01 UMSATZ-ZEILE          PIC X(200).

WORKING-STORAGE SECTION.
01 WS-DATEINAME          PIC X(100) VALUE SPACES.
01 WS-DATEI-STATUS       PIC XX     VALUE SPACES.

01 WS-EOF-FLAG           PIC X      VALUE "N".
   88 DATEI-ENDE                    VALUE "J".
01 WS-ZEILEN-FLAG        PIC X      VALUE "J".
   88 ZEILE-OK                      VALUE "J".
   88 ZEILE-FEHLERHAFT              VALUE "N".

*> Felder einer CSV-Zeile
01 WS-DATUM              PIC X(10).
01 WS-EMPFAENGER         PIC X(25).
01 WS-KATEGORIE          PIC X(20).
01 WS-BETRAG-TEXT        PIC X(20).
01 WS-BETRAG-SAUBER      PIC X(20).
01 WS-BETRAG             PIC S9(7)V99.
01 WS-FELD-ANZAHL        PIC 99.

*> Hilfsfelder fuer die Betragsumwandlung
01 WS-POS                PIC 99.
01 WS-LAENGE             PIC 99.
01 WS-ZEICHEN            PIC X.

*> Zaehler
01 WS-ZEILEN-NR          PIC 9(5) VALUE 0.
01 WS-ANZ-BUCHUNGEN      PIC 9(5) VALUE 0.
01 WS-ANZ-EINNAHMEN      PIC 9(5) VALUE 0.
01 WS-ANZ-AUSGABEN       PIC 9(5) VALUE 0.
01 WS-ANZ-FEHLER         PIC 9(5) VALUE 0.

*> Summen
01 WS-SUMME-EIN          PIC S9(9)V99 VALUE 0.
01 WS-SUMME-AUS          PIC S9(9)V99 VALUE 0.
01 WS-SALDO              PIC S9(9)V99 VALUE 0.

*> Groesste Einnahme / Ausgabe
01 WS-MAX-EIN            PIC S9(7)V99 VALUE 0.
01 WS-MAX-EIN-DATUM      PIC X(10)    VALUE SPACES.
01 WS-MAX-EIN-WER        PIC X(25)    VALUE SPACES.
01 WS-MAX-AUS            PIC S9(7)V99 VALUE 0.
01 WS-MAX-AUS-DATUM      PIC X(10)    VALUE SPACES.
01 WS-MAX-AUS-WER        PIC X(25)    VALUE SPACES.

*> Kategorien-Tabelle
01 WS-KAT-MAX            PIC 99 VALUE 30.
01 WS-KAT-ANZAHL         PIC 99 VALUE 0.
01 WS-KAT-TABELLE.
   05 WS-KAT-EINTRAG OCCURS 30 TIMES.
      10 WS-KAT-NAME     PIC X(20).
      10 WS-KAT-ANZ      PIC 9(5).
      10 WS-KAT-SUMME    PIC S9(9)V99.
01 WS-KAT-TAUSCH         PIC X(36).
01 WS-KAT-GEFUNDEN       PIC 99.
01 WS-I                  PIC 99.
01 WS-J                  PIC 99.
01 WS-PROZENT            PIC 999V9.

*> Anzeigefelder (deutsches Format: 1.234,56)
01 WS-ANZEIGE-BETRAG     PIC -.---.---.--9,99.
01 WS-ANZEIGE-ZAHL       PIC ZZZZ9.

01 WS-KAT-ZEILE.
   05 WK-NAME            PIC X(20).
   05 FILLER             PIC X(2)  VALUE SPACES.
   05 WK-ANZ             PIC ZZZZ9.
   05 FILLER             PIC X(2)  VALUE SPACES.
   05 WK-SUMME           PIC -.---.---.--9,99.
   05 FILLER             PIC X(4)  VALUE SPACES.
   05 WK-PROZENT         PIC ZZ9,9 BLANK WHEN ZERO.
   05 WK-PROZENT-ZEICHEN PIC X(2).

PROCEDURE DIVISION.
HAUPTPROGRAMM.
    ACCEPT WS-DATEINAME FROM COMMAND-LINE
    IF WS-DATEINAME = SPACES
        MOVE "umsaetze.csv" TO WS-DATEINAME
    END-IF

    OPEN INPUT UMSATZ-DATEI
    IF WS-DATEI-STATUS NOT = "00"
        DISPLAY "Fehler: Datei '" FUNCTION TRIM(WS-DATEINAME)
                "' kann nicht geoeffnet werden (Status "
                WS-DATEI-STATUS ")."
        IF WS-DATEI-STATUS = "35"
            DISPLAY "Die Datei wurde im aktuellen Ordner nicht gefunden."
            DISPLAY "Starte das Programm im Projektordner oder gib den "
                    "Pfad an, z.B.:  ./konto /pfad/zu/umsaetze.csv"
        END-IF
        MOVE 1 TO RETURN-CODE
        STOP RUN
    END-IF

    PERFORM ZEILE-LESEN
    PERFORM UNTIL DATEI-ENDE
        PERFORM ZEILE-VERARBEITEN
        PERFORM ZEILE-LESEN
    END-PERFORM

    CLOSE UMSATZ-DATEI

    COMPUTE WS-SALDO = WS-SUMME-EIN + WS-SUMME-AUS
    PERFORM KATEGORIEN-SORTIEREN
    PERFORM BERICHT-AUSGEBEN

    STOP RUN.

ZEILE-LESEN.
    READ UMSATZ-DATEI
        AT END     SET DATEI-ENDE TO TRUE
        NOT AT END ADD 1 TO WS-ZEILEN-NR
    END-READ.

ZEILE-VERARBEITEN.
    *> Windows-Zeilenende (CR) entfernen
    INSPECT UMSATZ-ZEILE REPLACING ALL X"0D" BY SPACE

    *> Kopfzeile und Leerzeilen ueberspringen
    IF WS-ZEILEN-NR = 1 OR UMSATZ-ZEILE = SPACES
        EXIT PARAGRAPH
    END-IF

    MOVE SPACES TO WS-DATUM WS-EMPFAENGER WS-KATEGORIE WS-BETRAG-TEXT
    MOVE 0 TO WS-FELD-ANZAHL
    UNSTRING UMSATZ-ZEILE DELIMITED BY ";"
        INTO WS-DATUM WS-EMPFAENGER WS-KATEGORIE WS-BETRAG-TEXT
        TALLYING IN WS-FELD-ANZAHL
    END-UNSTRING

    SET ZEILE-OK TO TRUE
    IF WS-FELD-ANZAHL < 4
        SET ZEILE-FEHLERHAFT TO TRUE
    ELSE
        PERFORM BETRAG-UMWANDELN
    END-IF

    IF ZEILE-FEHLERHAFT
        ADD 1 TO WS-ANZ-FEHLER
        MOVE WS-ZEILEN-NR TO WS-ANZEIGE-ZAHL
        DISPLAY "Warnung: Zeile " FUNCTION TRIM(WS-ANZEIGE-ZAHL)
                " uebersprungen: " FUNCTION TRIM(UMSATZ-ZEILE)
        EXIT PARAGRAPH
    END-IF

    MOVE FUNCTION TRIM(WS-EMPFAENGER) TO WS-EMPFAENGER
    MOVE FUNCTION TRIM(WS-KATEGORIE)  TO WS-KATEGORIE
    ADD 1 TO WS-ANZ-BUCHUNGEN

    EVALUATE TRUE
        WHEN WS-BETRAG > 0
            ADD 1 TO WS-ANZ-EINNAHMEN
            ADD WS-BETRAG TO WS-SUMME-EIN
            IF WS-BETRAG > WS-MAX-EIN
                MOVE WS-BETRAG     TO WS-MAX-EIN
                MOVE WS-DATUM      TO WS-MAX-EIN-DATUM
                MOVE WS-EMPFAENGER TO WS-MAX-EIN-WER
            END-IF
        WHEN WS-BETRAG < 0
            ADD 1 TO WS-ANZ-AUSGABEN
            ADD WS-BETRAG TO WS-SUMME-AUS
            IF WS-BETRAG < WS-MAX-AUS
                MOVE WS-BETRAG     TO WS-MAX-AUS
                MOVE WS-DATUM      TO WS-MAX-AUS-DATUM
                MOVE WS-EMPFAENGER TO WS-MAX-AUS-WER
            END-IF
    END-EVALUATE

    PERFORM KATEGORIE-BUCHEN.

BETRAG-UMWANDELN.
    *> Deutsches Format wie "-1.250,00" in eine Zahl umwandeln:
    *> Tausenderpunkte und Leerzeichen fallen weg, das Komma bleibt
    *> Dezimaltrenner (DECIMAL-POINT IS COMMA). Andere Zeichen
    *> (z.B. Buchstaben) machen die Zeile ungueltig.
    MOVE SPACES TO WS-BETRAG-SAUBER
    MOVE 0 TO WS-LAENGE
    PERFORM VARYING WS-POS FROM 1 BY 1 UNTIL WS-POS > 20
        MOVE WS-BETRAG-TEXT(WS-POS:1) TO WS-ZEICHEN
        EVALUATE TRUE
            WHEN WS-ZEICHEN IS NUMERIC
            WHEN WS-ZEICHEN = "-" OR "+" OR ","
                ADD 1 TO WS-LAENGE
                MOVE WS-ZEICHEN TO WS-BETRAG-SAUBER(WS-LAENGE:1)
            WHEN WS-ZEICHEN = "." OR SPACE
                CONTINUE
            WHEN OTHER
                SET ZEILE-FEHLERHAFT TO TRUE
        END-EVALUATE
    END-PERFORM

    IF WS-LAENGE = 0
        SET ZEILE-FEHLERHAFT TO TRUE
    END-IF

    IF ZEILE-OK
        IF FUNCTION TEST-NUMVAL(WS-BETRAG-SAUBER) NOT = 0
            SET ZEILE-FEHLERHAFT TO TRUE
        ELSE
            COMPUTE WS-BETRAG = FUNCTION NUMVAL(WS-BETRAG-SAUBER)
                ON SIZE ERROR SET ZEILE-FEHLERHAFT TO TRUE
            END-COMPUTE
        END-IF
    END-IF.

KATEGORIE-BUCHEN.
    IF WS-KATEGORIE = SPACES
        MOVE "Sonstiges" TO WS-KATEGORIE
    END-IF

    *> Kategorie in der Tabelle suchen
    MOVE 0 TO WS-KAT-GEFUNDEN
    PERFORM VARYING WS-I FROM 1 BY 1
            UNTIL WS-I > WS-KAT-ANZAHL OR WS-KAT-GEFUNDEN > 0
        IF WS-KAT-NAME(WS-I) = WS-KATEGORIE
            MOVE WS-I TO WS-KAT-GEFUNDEN
        END-IF
    END-PERFORM

    *> Nicht gefunden: neue Kategorie anlegen
    IF WS-KAT-GEFUNDEN = 0
        IF WS-KAT-ANZAHL >= WS-KAT-MAX
            DISPLAY "Warnung: Mehr als 30 Kategorien, '"
                    FUNCTION TRIM(WS-KATEGORIE)
                    "' wird nicht einzeln ausgewertet."
            EXIT PARAGRAPH
        END-IF
        ADD 1 TO WS-KAT-ANZAHL
        MOVE WS-KAT-ANZAHL TO WS-KAT-GEFUNDEN
        MOVE WS-KATEGORIE  TO WS-KAT-NAME(WS-KAT-GEFUNDEN)
        MOVE 0             TO WS-KAT-ANZ(WS-KAT-GEFUNDEN)
        MOVE 0             TO WS-KAT-SUMME(WS-KAT-GEFUNDEN)
    END-IF

    ADD 1         TO WS-KAT-ANZ(WS-KAT-GEFUNDEN)
    ADD WS-BETRAG TO WS-KAT-SUMME(WS-KAT-GEFUNDEN).

KATEGORIEN-SORTIEREN.
    *> Bubble-Sort: groesste Ausgaben (kleinste Summe) zuerst
    PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I >= WS-KAT-ANZAHL
        PERFORM VARYING WS-J FROM 1 BY 1
                UNTIL WS-J > WS-KAT-ANZAHL - WS-I
            IF WS-KAT-SUMME(WS-J) > WS-KAT-SUMME(WS-J + 1)
                MOVE WS-KAT-EINTRAG(WS-J)     TO WS-KAT-TAUSCH
                MOVE WS-KAT-EINTRAG(WS-J + 1) TO WS-KAT-EINTRAG(WS-J)
                MOVE WS-KAT-TAUSCH            TO WS-KAT-EINTRAG(WS-J + 1)
            END-IF
        END-PERFORM
    END-PERFORM.

BERICHT-AUSGEBEN.
    DISPLAY " "
    DISPLAY "========================================================"
    DISPLAY "               KONTOUMSATZ-AUSWERTUNG"
    DISPLAY "========================================================"
    DISPLAY "Datei              : " FUNCTION TRIM(WS-DATEINAME)
    MOVE WS-ANZ-BUCHUNGEN TO WS-ANZEIGE-ZAHL
    DISPLAY "Buchungen gesamt   : " WS-ANZEIGE-ZAHL
    MOVE WS-ANZ-EINNAHMEN TO WS-ANZEIGE-ZAHL
    DISPLAY "  davon Einnahmen  : " WS-ANZEIGE-ZAHL
    MOVE WS-ANZ-AUSGABEN  TO WS-ANZEIGE-ZAHL
    DISPLAY "  davon Ausgaben   : " WS-ANZEIGE-ZAHL
    MOVE WS-ANZ-FEHLER    TO WS-ANZEIGE-ZAHL
    DISPLAY "Fehlerhafte Zeilen : " WS-ANZEIGE-ZAHL
    DISPLAY "--------------------------------------------------------"
    MOVE WS-SUMME-EIN TO WS-ANZEIGE-BETRAG
    DISPLAY "Summe Einnahmen    : " WS-ANZEIGE-BETRAG " EUR"
    MOVE WS-SUMME-AUS TO WS-ANZEIGE-BETRAG
    DISPLAY "Summe Ausgaben     : " WS-ANZEIGE-BETRAG " EUR"
    MOVE WS-SALDO     TO WS-ANZEIGE-BETRAG
    DISPLAY "Saldo              : " WS-ANZEIGE-BETRAG " EUR"
    DISPLAY "--------------------------------------------------------"

    IF WS-ANZ-EINNAHMEN > 0
        MOVE WS-MAX-EIN TO WS-ANZEIGE-BETRAG
        DISPLAY "Groesste Einnahme  : " WS-ANZEIGE-BETRAG " EUR"
        DISPLAY "                     " WS-MAX-EIN-DATUM "  "
                FUNCTION TRIM(WS-MAX-EIN-WER)
    END-IF
    IF WS-ANZ-AUSGABEN > 0
        MOVE WS-MAX-AUS TO WS-ANZEIGE-BETRAG
        DISPLAY "Groesste Ausgabe   : " WS-ANZEIGE-BETRAG " EUR"
        DISPLAY "                     " WS-MAX-AUS-DATUM "  "
                FUNCTION TRIM(WS-MAX-AUS-WER)
    END-IF

    IF WS-KAT-ANZAHL > 0
        DISPLAY "--------------------------------------------------------"
        DISPLAY "Kategorie              Anz.             Summe    Anteil"
        DISPLAY "--------------------------------------------------------"
        PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > WS-KAT-ANZAHL
            MOVE WS-KAT-NAME(WS-I)  TO WK-NAME
            MOVE WS-KAT-ANZ(WS-I)   TO WK-ANZ
            MOVE WS-KAT-SUMME(WS-I) TO WK-SUMME
            IF WS-KAT-SUMME(WS-I) < 0 AND WS-SUMME-AUS < 0
                COMPUTE WS-PROZENT ROUNDED =
                    WS-KAT-SUMME(WS-I) * 100 / WS-SUMME-AUS
                MOVE WS-PROZENT TO WK-PROZENT
                MOVE " %"       TO WK-PROZENT-ZEICHEN
            ELSE
                MOVE 0          TO WK-PROZENT
                MOVE SPACES     TO WK-PROZENT-ZEICHEN
            END-IF
            DISPLAY WS-KAT-ZEILE
        END-PERFORM
    END-IF
    DISPLAY "========================================================".
