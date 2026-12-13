# Repeatere

[Tilbake til innholdet](README.md)

## Finjustere ventetidene

*LA8DKA-tillegg.*

**Tune delays** setter ventetidene på en repeater ut fra naboene den faktisk hører, på samme måte som automatisk finjustering i [MeshNO](https://meshno.github.io/?lang=nb). Det går over meshet, så det virker også mot en repeater flere hopp unna, og med companion over WiFi (TCP), USB eller Bluetooth.

**Hvorfor:** Når en melding sendes, prøver alle repeatere som hører den å sende den videre. En repeater som hører mange naboer må vente litt lenger og mer tilfeldig før den sender, ellers kolliderer sendingene. En repeater med få naboer kan sende raskere. Ventetidene er `txdelay` (flood), `direct.txdelay` (direkte trafikk) og `rxdelay`.

**Når:** Når repeateren har stått der den skal stå i omtrent en uke, og på nytt når naboer kommer til eller forsvinner. Repeaterne sender advert med noen døgns mellomrom, så naboetabellen trenger tid til å fylles.

### Slik gjør du det

1. Åpne repeateren og logg inn som admin (**Manage Repeater**).
2. Velg **Tune delays** og trykk **Start**.
3. Vent. Appen viser hva den gjør og omtrent hvor lang tid som gjenstår. **Stop** avbryter uten å endre noe.
4. Du får ett av tre svar:
   - **All OK**: ventetidene passer allerede. Trykk **Close**.
   - **New delays recommended**: appen viser dagens og nye verdier. Trykk **Apply** for å sende dem, eller **Close** for å la være.
   - **Could not finish**: repeateren svarte ikke. Logg inn på nytt og trykk **Try again**.
5. Etter **Apply** leser appen verdiene tilbake og viser **Done** når repeateren har dem.

Under svaret ligger **Neighbours** sammenslått. Trykk på den for å se hvilke naboer som ble talt med.

### Hva appen gjør

1. Stiller klokka på repeateren (`clock sync`). Klokka må stemme fordi naboetabellen regner «sist hørt» ut fra den. Går klokka foran, kan den ikke stilles tilbake. Det vises som informasjon, ikke som feil.
2. Leser oppetiden.
3. **Neighbour discovery** (`discover.neighbors`): ber repeaterne rundt om å svare, venter 20 s og leser tabellen. Minst 2 og maks 4 runder. Etter runde 2 fortsetter den bare hvis forrige runde fant nye naboer.
   - **Automatic**: kjøres når repeateren har vært oppe i 85 timer eller mindre. Etter det er tabellen allerede full.
   - **Always** / **Never**: kjøres alltid / aldri.
   - Under 24 timers oppetid kjøres den uansett, fordi tabellen ikke kan stoles på ennå.
   - **Stop discovering** avslutter etter runden som pågår.
4. Leser hele naboetabellen, side for side.
5. Teller **sterke naboer**: repeatere hørt de siste 4 døgnene med SNR over 0 dB.
6. Leser dagens `txdelay`, `direct.txdelay` og `rxdelay`.
7. Velger verdier fra tabellen og venter på at du bekrefter.

| Sterke naboer | `txdelay` | `direct.txdelay` | `rxdelay` |
|---|---|---|---|
| 0 til 3 | 1.2 | 0.6 | 3 |
| 4 | 1.3 | 0.7 | 3 |
| 5 | 1.4 | 0.7 | 3 |
| 6 | 1.5 | 0.7 | 4 |
| 7 | 1.6 | 0.8 | 4 |
| 8 | 1.7 | 0.8 | 4 |
| 9 | 1.8 | 0.8 | 5 |
| 10 | 1.9 | 0.9 | 6 |
| 11 | 2.0 | 0.9 | 7 |
| 12 eller flere | 2.0 | 0.9 | 8 |

Tabellen og reglene er hentet fra MeshNO v2.6.4 (november 2026). Endrer MeshNO dem, må appen oppdateres.

### Svartider over flere hopp

Hver forespørsel går hele veien til repeateren og svaret samme vei tilbake. Hvert hopp legger til tid, så flere hopp unna kan en kjøring ta noen minutter. Appen viser omtrent hvor lang tid som gjenstår når første svar er kommet.

Hver forespørsel prøves opptil 4 ganger, de to siste som flood i tilfelle ruten er brutt. Hver forespørsel venter minst 8 s, og nabolisten (det største svaret) like lenge som en pakke i full størrelse.

Detaljene står i appens logg, merket `TuneDelays`. Slå på **App Debug Logging** i appinnstillingene først, og les loggen under **Settings → App Debug Log**. Loggen viser rute, ventetid og svartid for hver forespørsel, forsøk, flood, klokke, oppetid, alle naboer med SNR og hvilke verdier som ble lest og sendt.

### Begrensninger

- Krever admin-innlogging på repeateren.
- Bare for repeatere, ikke romservere.
- Nabotabellen viser bare repeatere den har hørt advert fra. En nabo som er hørt, men ikke står i kontaktlisten din, vises med ID (prefiks) i stedet for navn.
- Hvor lang tid en kjøring tar på 4 hopp er ikke målt ennå.
