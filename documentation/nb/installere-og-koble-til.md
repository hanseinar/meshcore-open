# Installere og koble til

[Tilbake til innholdet](README.md)

## Hva du trenger

- En Android-telefon med 64-bit ARM-prosessor (de fleste telefoner fra de siste årene).
- En MeshCore-radio med **companion**-firmware: Bluetooth, USB eller WiFi, etter hvordan du vil koble til.
- Riktige radioinnstillinger for nettet du skal bruke. I Norge følger nettet [MeshNO-standarden](https://meshno.github.io).

## Installere

1. Last ned [MeshCore-Open-LA8DKA.apk](https://github.com/hanseinar/meshcore-open/releases/download/la8dka-latest/MeshCore-Open-LA8DKA.apk) på telefonen.
2. Tillat installasjon fra nettleseren: **Innstillinger → Apper → Spesiell tilgang → Installer ukjente apper**, velg nettleseren og slå på.
3. Åpne filen og trykk **Installer**.
4. Sett batteribruk for appen til **Ubegrenset**: **Innstillinger → Apper → MeshCore Open LA8DKA → Batteri**. Ellers kan Android koble fra radioen når appen ligger i bakgrunnen, og du får ikke meldinger.

Appen heter **MeshCore Open LA8DKA** og installeres ved siden av den vanlige MeshCore-appen og MeshCore Open, med egne data.

### Oppdatere

Appen oppdateres ikke automatisk og ligger ikke i Play Butikk. Last ned fila fra samme lenke og installer over den gamle. Meldinger, kontakter og innstillinger blir liggende. Versjonsnummeret slutter på `-la8dka.N`, der N er byggenummeret.

## Koble til radioen

Åpne appen og trykk **Connect a radio**. Velg fane etter hvordan radioen er koblet til:

- **Bluetooth**: trykk **Scan**. Radioer med MeshCore vises med navn og signalstyrke. Trykk på radioen din. Første gang kan Android be om sammenkobling og en PIN-kode. Den står på skjermen til radioen eller i oppsettet for radioen.
- **USB**: koble radioen til med kabel (USB-C/OTG) og velg den i lista. Android spør om tillatelse til USB-enheten.
- **TCP**: for en WiFi-companion. Skriv inn IP-adressen (**Endpoint**) og porten (**Port**) som er satt på radioen, og trykk **Connect**. Appen husker dem til neste gang.

Etter tilkobling henter appen kontakter, kanaler og meldinger fra radioen. Navnet på radioen, batteriet og signalet står øverst på skjermen.

Står radioen hjemme ved en datamaskin med MeshCore Fjernradio, trykker du **Legg til radio** og **Ny datamaskin**, og skanner koden den viser. Se [Radioen hjemme på mobilen](https://la8dka.steinsland.net/meshcore/radio-hjemme/).

Mister appen forbindelsen, prøver den å koble til igjen av seg selv.

## Første oppsett

1. **Navn og posisjon**: under **Settings** setter du navnet på noden og eventuelt posisjonen. Navnet vises for andre i kanaler og i kontaktlister.
2. **Radioinnstillinger**: **Settings → Radio Settings**. Frekvens og LoRa-oppsett må være likt resten av nettet.
3. **Kanaler og regioner**: kjør **kanalsjekken**, så får du riktige #kanaler med riktig region for stedet ditt. Se [Kanaler og meldinger](kanaler-og-meldinger.md#kanalsjekk).

Neste: [Kanaler og meldinger](kanaler-og-meldinger.md)
