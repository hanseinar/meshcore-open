# Repeatere

[Tilbake til innholdet](README.md)

## Finjustere ventetidene

*LA8DKA-tillegg.*

**Tune delays** setter ventetidene på en repeater ut fra naboene den faktisk hører, på samme måte som automatisk finjustering i [MeshNO](https://meshno.github.io/?lang=nb). Det går over meshet, så det virker også mot en repeater flere hopp unna, og med companion over WiFi (TCP), USB eller Bluetooth.

**Hvorfor:** Når en melding sendes, prøver alle repeatere som hører den å sende den videre. En repeater som hører mange naboer må vente litt lenger og mer tilfeldig før den sender, ellers kolliderer sendingene. En repeater med få naboer kan sende raskere. Ventetidene er `txdelay` (flood), `direct.txdelay` (direkte trafikk) og `rxdelay`.

**Når:** Når repeateren har stått der den skal stå i omtrent en uke, og på nytt når naboer kommer til eller forsvinner. Repeaterne sender advert med noen døgns mellomrom, så naboetabellen trenger tid til å fylles.

### Slik gjør du det

1. Åpne repeateren og logg inn som admin (**Manage Repeater**).
2. Velg **Tune delays**.
3. Les **Expected response times** (se under) og velg **Neighbour discovery**.
4. Trykk **Count neighbours**. Fremdriften vises underveis, og **Stop** avbryter når som helst.
5. Appen viser antall sterke naboer, hva repeateren har nå (**Now**) og hva MeshNO-tabellen gir (**MeshNO**). Trykk **Send these values** for å sende dem. Ingenting endres før du trykker.
6. Appen leser verdiene tilbake og viser **Set and checked** når repeateren har fått dem.

Er verdiene allerede riktige, står det **Already right**, og det er ingenting å sende.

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

Hver forespørsel går hele veien til repeateren og svaret samme vei tilbake. Hver repeater på veien venter et tilfeldig øyeblikk før den sender videre, så hvert hopp legger til tid. Flere hopp unna kan et svar ta mange sekunder.

Det appen viser under **Expected response times**:

- **Route now**: antall hopp på ruten appen bruker, eller flood når ingen rute er kjent.
- Hvor lenge hver forespørsel venter på svar. Det er aldri under 8 s, og lengre når ruten er lang. Tar firmwaren selv høyde for mer (anslaget den gir når den sender), venter appen dobbelt så lenge pluss 3 s.
- Hver forespørsel prøves opptil 4 ganger, med 0,5, 1 og 2 s pause mellom. De to siste forsøkene går som flood, i tilfelle ruten er brutt.
- Antall forespørsler: 6 uten nabooppdaging, 9 til 13 med. Nabooppdaging legger i tillegg til 20 s stille tid per runde, 40 til 80 s til sammen.
- Når det første svaret er kommet, viser appen typisk svartid og omtrent hvor lang tid som gjenstår. Typisk svartid er medianen av svarene så langt.

Sending av verdiene er 6 forespørsler til (3 `set` og 3 `get` for kontroll).

### Begrensninger

- Krever admin-innlogging på repeateren.
- Bare for repeatere, ikke romservere.
- Nabotabellen viser bare repeatere den har hørt advert fra. En nabo som er hørt, men ikke står i kontaktlisten din, vises med ID (prefiks) i stedet for navn.
- Hvor lang tid en kjøring tar på 4 hopp er ikke målt ennå.
