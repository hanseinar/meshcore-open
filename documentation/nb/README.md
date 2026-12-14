# MeshCore Open LA8DKA: brukerveiledning

MeshCore Open LA8DKA er en Android-app for MeshCore-radioer. Den bygger på [MeshCore Open](https://github.com/zjs81/meshcore-open) (åpen kildekode, MIT-lisens) og har noen tillegg for det norske MeshCore-nettet, laget av Hans Einar Steinsland, LA8DKA. Det meste i appen er laget av utviklerne bak MeshCore Open.

Appen kobler seg til din egen MeshCore-radio (companion) med Bluetooth, USB eller WiFi (TCP), og lar deg sende meldinger til kontakter og i kanaler, se noder på kart og administrere repeatere.

Menyene i appen er på engelsk. Veiledningen bruker de engelske navnene på knapper og menyer, slik du ser dem i appen.

## Innhold

1. [Installere og koble til](installere-og-koble-til.md)
2. [Kanaler og meldinger](kanaler-og-meldinger.md): kanalsjekk, regioner, skjulte kanaler, deltakere, hurtigmeldinger
3. [Kart og dekning](kart-og-dekning.md): kartvalg, dekningskart med flere lag, line of sight
4. [Innstillinger og feilsøking](innstillinger-og-feilsoking.md)
5. [Enkel modus](enkel-modus.md): enkel utgave av appen for barn og nye brukere, med avansert modus bak PIN-kode
6. [Repeatere](repeatere.md): finjustere ventetidene på en repeater ut fra naboene den hører

## Det LA8DKA-utgaven har i tillegg

| Funksjon | Hvor | Beskrevet i |
|---|---|---|
| Kanalsjekk: sjekker #kanaler og regioner mot MeshNO-reglene for stedet ditt, og retter feil | Settings → Channel check | [Kanaler og meldinger](kanaler-og-meldinger.md#kanalsjekk) |
| Skjule kanaler fra lista, eller velge alle skjulte med avkryssing; de er fortsatt aktive og dukker opp ved ny melding | Langt trykk på en kanal, ⋮ i kanalen, eller ⋮ over kanallista → Hidden channels | [Kanaler og meldinger](kanaler-og-meldinger.md#skjule-kanaler) |
| Deltakerliste for en kanal | ⋮ i kanalen → Participants | [Kanaler og meldinger](kanaler-og-meldinger.md#deltakere-i-en-kanal) |
| Navneforslag når du skriver @ i en kanal | Meldingsfeltet i en kanal | [Kanaler og meldinger](kanaler-og-meldinger.md#navneforslag-når-du-skriver-) |
| Ta bilde med kameraet eller velge fra galleriet når du sender bilde | Bildeknappen i en kanal | [Innstillinger](innstillinger-og-feilsoking.md) |
| Hurtigmeldinger | + i meldingsfeltet → Quick message | [Kanaler og meldinger](kanaler-og-meldinger.md#hurtigmeldinger) |
| Enter gir linjeskift; meldingen sendes med send-knappen | Meldingsfeltet | [Kanaler og meldinger](kanaler-og-meldinger.md#meldingsfeltet) |
| Kopiere ruten baklengs (reverse path) | Rutevisningen for en melding | [Kanaler og meldinger](kanaler-og-meldinger.md#rute-og-reverse-path) |
| Dekningskart med flere lag, opp til 150 km | Kart → ⋮ → Antenna Coverage | [Kart og dekning](kart-og-dekning.md#dekningskart) |
| Topografisk kart og satellittbilder med rask bytting | Kartknappen øverst på kartene | [Kart og dekning](kart-og-dekning.md#kartvalg) |
| Line of Sight uten forhåndsvalgte punkter, med veiledning og Use my position | Kart → ⋮ → Line of Sight | [Kart og dekning](kart-og-dekning.md#line-of-sight) |
| Se om det finnes en nyere versjon, med lenke til nedlasting | Settings → About → Check for updates | [Innstillinger](innstillinger-og-feilsoking.md#se-etter-ny-versjon) |
| Ett trykk på batteri og signal i topplinjen forklarer tilkobling, batteri, nærmeste repeatere og radioaktivitet | Topplinjen | [Innstillinger](innstillinger-og-feilsoking.md#topplinjen) |
| Hold skjermen på i samtaler | App Settings → Messaging | [Innstillinger](innstillinger-og-feilsoking.md#innstillinger-fra-la8dka-utgaven) |
| Engelsk når telefonens språk ikke finnes i appen | Automatisk | [Innstillinger](innstillinger-og-feilsoking.md#språk) |
| Enkel modus for barn og nye brukere, avansert modus bak PIN-kode | Settings → Simple Mode | [Enkel modus](enkel-modus.md) |
| Finjustere ventetidene på en repeater etter naboene den hører (som MeshNO), også flere hopp unna | Manage Repeater → Tune delays | [Repeatere](repeatere.md#finjustere-ventetidene) |

## Kildekode og lisens

- Kildekoden til LA8DKA-utgaven: [hanseinar/meshcore-open](https://github.com/hanseinar/meshcore-open), grenen `hes`.
- Opprinnelig prosjekt: [zjs81/meshcore-open](https://github.com/zjs81/meshcore-open), MIT-lisens.
- Reglene for kanalsjekken: [hanseinar/meshcore-no-scopes](https://github.com/hanseinar/meshcore-no-scopes), etter MeshNO-standarden ([meshno.github.io](https://meshno.github.io)).
- Den engelske dokumentasjonen i [documentation/](../README.md) beskriver hele appen i detalj, også det som ikke er tatt med her.

Appen er skrevet med hjelp fra AI. Den er testet med automatiske tester og i bruk, men på få radioer og telefoner. Sjekk at meldingene kommer fram før du stoler på den.
