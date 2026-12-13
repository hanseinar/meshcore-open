# Kart og dekning

[Tilbake til innholdet](README.md)

## Kartet

Fanen **Map** (**Node Map**) viser nodene som har sendt posisjon: repeatere, rom, sensorer og andre brukere. Nærliggende noder slås sammen til en sirkel med antall når du zoomer ut.

- **Local / Online / Both** velger om du ser noder radioen har hørt, noder fra nettkartet, eller begge.
- Trykk på en node for detaljer: sist hørt, antall hopp, ID og posisjon. For repeatere kan du åpne **Manage Repeater**.
- ⋮ øverst gir **Path Trace**, **Line of Sight** og **Antenna Coverage**.

<img src="bilder/kart-verktoy.jpg" width="270" alt="Kartet med en repeater valgt og menyen med Path Trace, Line of Sight og Antenna Coverage">

## Kartvalg

*LA8DKA-tillegg.*

Kartknappen (lag-ikonet) øverst på kartet, i Line of Sight og i Antenna Coverage bytter kart overalt på én gang. Øverst står **OpenTopoMap**, **OpenStreetMap Standard** og **Satellite (Esri World Imagery)**. De andre ligger under **More maps**. Velger du et kart derfra, står det sammen med de tre neste gang. Det er samme innstilling som **App Settings → Raster Tile Source**.

I tillegg til OpenStreetMap har appen to karttyper som ikke krever API-nøkkel:

- **OpenTopoMap**: topografisk kart med høydekurver og terrengskygge. Godt til å finne fjelltopper og høyder.
- **Satellite (Esri World Imagery)**: satellitt- og flybilder. Godt til å finne radiohytter, master og veier som ikke står på kartet.

<img src="bilder/kart-topo.jpg" width="270" alt="Kartet med OpenTopoMap over Rogaland"> <img src="bilder/kart-satellitt.jpg" width="270" alt="Kartet med satellittbilder over Rogaland">

Kartflisene lagres på telefonen etter hvert som de lastes. Svarer en kartserver ikke, gir appen opp etter 15 sekunder, så andre fliser ikke blir stående og vente.

## Dekningskart

*LA8DKA-tillegg.*

Dekningskartet viser hvor en antenne har fri sikt over terrenget, fra flere punkter samtidig. Lagene legges oppå hverandre med hver sin farge, så du ser hvor dekningen overlapper og hvor det er mulig med linker mellom repeatere.

<img src="bilder/dekning-kart.jpg" width="270" alt="Dekningskart fra NO-4139 Lauvåsen med 100 km radius"> <img src="bilder/dekning-morkt.jpg" width="270" alt="Samme dekningskart med mørkt kart">

**Åpne:** kartet → ⋮ → **Antenna Coverage**.

**Legge til et punkt:**

- **Trykk lenge på kartet** der du vil ha punktet. Det får navnet «Site 1», «Site 2» og så videre.
- Eller **trykk på en node** på kartet for å legge punktet der, med nodens navn.

**For hvert lag** står navn, radius, antennehøyder og resultatet: hvor stor del av området som har fri sikt, og bakkehøyden der punktet står. Øyet viser og skjuler laget. Trykk på et lag for **Layer Settings**, **Rename**, **Go to site** og **Remove**.

<img src="bilder/dekning-innstillinger.jpg" width="270" alt="Layer Settings med radius 100 km, antennehøyde 10 m, mottakshøyde 2 m og fargevalg">

**Layer Settings:**

- **Radius**: 5, 10, 20, 40, 70, 100 eller 150 km.
- **Antenna height at site**: antennehøyden over bakken der punktet står (0 til 120 m, standard 10 m).
- **Receiving antenna height**: høyden på mottakerens antenne over bakken (standard 2 m, omtrent en håndholdt radio).
- **Color**: fargen på laget.

Endringene gjelder når du går tilbake, og da regnes laget ut på nytt. **Remove all layers** i ⋮ fjerner alle lagene. Lagene lagres på telefonen.

### Slik regnes det

- Terrenget kommer fra åpne terrengfliser hos AWS (Mapzen/Tilezen). For Norge bygger de på Kartverkets høydemodell med 10 m oppløsning.
- Jo større radius, desto grovere terreng: omtrent 10 m per punkt ved 5 km, 76 m ved 40 km, 153 m ved 70 og 100 km og 306 m ved 150 km.
- Jordkrumningen er tatt med, med vanlig korreksjon for radiobølger (k = 4/3). Fjorder og sjø regnes som havnivå.
- Fliser som er lastet ned, lagres i et år, så et lag kan regnes ut uten nett etterpå.
- Kantene glattes ut, så kartet ikke ser trappete ut. Prosenten med fri sikt regnes på de ugjorte dataene.

### Det dekningskartet ikke viser

- **Bare terreng.** Trær, bygninger og annet er ikke med, så virkelig dekning er som regel mindre.
- **Bare fri sikt.** Fresnel-sone, linkbudsjett, antenneforsterkning og diffraksjon er ikke med. Du kan få kontakt utenfor det fargede området, og et farget område er ingen garanti for kontakt.
- **Punktet må stå riktig.** Prosenten faller raskt hvis punktet ligger ved siden av toppen. Sjekk at bakkehøyden for laget stemmer med høyden på stedet.

Målt dekning finner du på [MeshMapper](https://svg.meshmapper.net).

## Line of Sight

Kartet → ⋮ → **Line of Sight** viser terrengprofilen mellom to punkter A og B, med avstanden. Appen sier om linjen er fri eller blokkert, og ved blokkering hvor mye terrenget stikker opp (**Blocked by**) og hvor langt fra A hindringen ligger (**Obstruction**).

Ingen punkter er valgt når du åpner den. Feltet øverst sier hva du skal gjøre:

1. **Choose point A**: trykk på en node, eller trykk lenge på kartet for et vilkårlig sted.
2. **Now choose point B**: gjør det samme for B. Beregningen starter av seg selv.

Knappen med sikte-ikonet i feltet setter inn din egen posisjon som neste punkt. Krysset fjerner A og B, så du kan begynne på nytt. Firkanten med prikk i kartknappene viser A og B, eller området rundt deg når ingen er valgt.

<img src="bilder/line-of-sight.jpg" width="270" alt="Line of Sight mellom to repeatere: blokkert, 30,16 km, terrenget stikker 43,5 m over linjen 28,65 km fra A">

Neste: [Innstillinger og feilsøking](innstillinger-og-feilsoking.md)
