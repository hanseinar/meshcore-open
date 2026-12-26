# MeshCore Open LA8DKA

**Norsk Android-utgave av [MeshCore Open](https://github.com/zjs81/meshcore-open), med tillegg for det norske MeshCore-nettet.**

MeshCore er et radionett for tekstmeldinger over LoRa, uten mobilnett eller internett. Du kobler telefonen til din egen MeshCore-radio, og meldingene går fra radio til radio via repeatere.

Den vanlige MeshCore-appen er gratis, men har lukket kildekode. MeshCore Open er et åpent alternativ (MIT-lisens), laget av zjs81 og bidragsytere. MeshCore Open LA8DKA er en forgreining (fork) av den, laget av Hans Einar Steinsland, LA8DKA, med noen få tillegg. Det meste i appen er de opprinnelige utviklernes arbeid.

**[Last ned for Android (APK)](https://github.com/hanseinar/meshcore-open/releases/download/la8dka-latest/MeshCore-Open-LA8DKA.apk)** · **[Norsk brukerveiledning](documentation/nb/README.md)**

- Bare Android er bygget, for telefoner med 64-bit ARM-prosessor.
- Appen installeres ved siden av den vanlige MeshCore-appen, med egne data.
- Den ligger ikke i Play Butikk og oppdateres ikke automatisk. Ny versjon lastes ned fra samme lenke og installeres over den gamle.
- Appen finnes på norsk bokmål og følger språket på telefonen. Språket kan også velges i appen.

## Tillegg i LA8DKA-utgaven

- **Radioen hjemme på mobilen**: en datamaskin med Windows eller Debian deler radioene hjemme med programmet [MeshCore Fjernradio](https://github.com/hanseinar/meshcore-fjernradio), og mobilen bruker dem uansett hvor du er. Du legger til, bytter og fjerner radioer fra mobilen. Uten VPN, konto eller åpne porter i ruteren. Se [veiledningen](https://la8dka.steinsland.net/meshcore/radio-hjemme/) og [teknikken](documentation/remote-radio.md) (engelsk).
- **Kanalsjekk**: sjekker #kanalene og regionene dine mot MeshNO-reglene for stedet ditt, og retter feil. Reglene ligger i [meshcore-no-scopes](https://github.com/hanseinar/meshcore-no-scopes).
- **Skjule kanaler**: kanaler du sjelden bruker, kan skjules fra lista. De er fortsatt aktive og varsler, og dukker opp igjen når det kommer en melding.
- **Dekningskart med flere lag**: fri sikt over terrenget fra flere punkter samtidig, opp til 150 km, for å planlegge linker mellom repeatere.
- **Radio eller internett på kartet**: tydelig forskjell på noder din egen radio har hørt (RF) og noder som bare er sett på internett.
- **Live-pakker på kartet**: se pakkene gå fra node til node, fra din egen radio eller fra [MeshView](https://meshview.info-web.no) (Rogaland).
- **Mørkt kart, topografisk kart og satellittbilder**, med rask bytting fra kartknappen. Det mørke er standard.
- **Hurtigmeldinger**, **deltakerliste i kanaler**, **kopier reverse path**, **hold skjermen på i samtaler**, **bedre fjerning av gjentatte direktemeldinger**, **lange tekster sendes del for del når du trykker send**, **søkefeltet først i kontakter** og **ingen reklame for kjøp av noder** i tilkoblingsbildet.

## Fra MeshCore Open

Alt det andre i appen er laget av utviklerne bak MeshCore Open. Et utvalg:

- **Meldinger**: direktemeldinger og kanaler (offentlige, #hashtag, private og fellesskapskanaler), reaksjoner, svar i tråd, kontaktgrupper og demping av kanaler.
- **Regioner**: begrenser hvor langt kanalmeldinger sendes, og svar kan sendes i samme region som meldingen kom fra.
- **Nett og ruter**: rute og signal (SNR) per kontakt, manuell rute, nodesøk, line of sight og sporing av ruter.
- **Kart**: noder på kart med filter på type og tid, deling av posisjon og MGRS-koordinater.
- **Repeatere**: kommandolinje, innstillinger, trafikkstatistikk og administrasjon over nettet.
- **Tilkobling**: Bluetooth, USB eller TCP (WiFi-companion).
- **Meldingsfilter** mot spam og gjentatte meldinger, med egne regler og læring på telefonen.
- **Sikkerhetskopi** av appdata og radioinnstillinger, også fra den vanlige MeshCore-appen.

To funksjoner bruker **AI som kjører lokalt på telefonen**, uten at noe sendes til nettet:

- **Bilder over LoRa**: bilder i kanaler komprimeres kraftig med en AI-modell, sendes over radio i små pakker og gjenskapes av modellen hos mottakeren. Det gjenskapte bildet kan avvike fra originalen, og er merket som AI-gjenskapt. Modellen lastes ned én gang (rundt 1 GB).
- **Oversetting** av meldinger inn og ut, med en språkmodell på telefonen.

Alt om MeshCore Open, også byggeinstruksjoner og plattformene den finnes for, står i [README-en til MeshCore Open](https://github.com/zjs81/meshcore-open#readme) (engelsk) og i den engelske dokumentasjonen i [documentation/](documentation/README.md).

## Skjermbilder

| Kanalsjekk | Skjulte kanaler | Dekningskart |
|:-:|:-:|:-:|
| <img src="documentation/nb/bilder/kanalsjekk.jpg" width="220" alt="Kanalsjekk"> | <img src="documentation/nb/bilder/kanaler-skjulte.jpg" width="220" alt="Kanallista med skjulte kanaler"> | <img src="documentation/nb/bilder/dekning-kart.jpg" width="220" alt="Dekningskart"> |
| **Lag for dekningskart** | **Topografisk kart** | **Satellittbilder** |
| <img src="documentation/nb/bilder/dekning-innstillinger.jpg" width="220" alt="Innstillinger for et lag i dekningskartet"> | <img src="documentation/nb/bilder/kart-topo.jpg" width="220" alt="OpenTopoMap"> | <img src="documentation/nb/bilder/kart-satellitt.jpg" width="220" alt="Satellittbilder"> |
| **Live-pakker på kartet** | **Radio (RF) og internett** | **Node fra internett** |
| <img src="documentation/nb/bilder/kart-live.jpg" width="220" alt="Mørkt kart der en oransje pakke går mellom repeatere"> | <img src="documentation/nb/bilder/kart-begge.jpg" width="220" alt="Kartet med noder hørt på radio og noder fra internett"> | <img src="documentation/nb/bilder/kart-internettnode.jpg" width="220" alt="Detaljer for en node som bare er sett på internett"> |
| **Bilder over LoRa** (MeshCore Open) | **Line of sight** (MeshCore Open) | **Regioner** (MeshCore Open) |
| <img src="documentation/nb/bilder/bildemeldinger.jpg" width="220" alt="Innstillinger for bildemeldinger med AI-modell"> | <img src="documentation/nb/bilder/line-of-sight.jpg" width="220" alt="Line of sight mellom to repeatere"> | <img src="documentation/nb/bilder/regioner.jpg" width="220" alt="Regionoppsett"> |

## Kildekode og lisens

- Kildekoden for LA8DKA-utgaven ligger i grenen `hes` i dette repoet. Android-appen bygges og publiseres automatisk med GitHub Actions ved hver endring.
- Lisens: MIT, som MeshCore Open. Se [LICENSE](LICENSE).
- Appen er skrevet med hjelp fra AI. Den er testet med automatiske tester og i bruk, men på få radioer og telefoner. Sjekk at meldingene kommer fram før du stoler på den.
- Feil i LA8DKA-tilleggene meldes til LA8DKA. Feil i resten av appen hører hjemme hos [MeshCore Open](https://github.com/zjs81/meshcore-open/issues), men sjekk først at feilen også finnes der.

## Building (English)

Build instructions are in [documentation/building.md](documentation/building.md), taken from the upstream README. The headings below keep the upstream links in `CLAUDE.md` and the documentation working.

### Building without ONNX Runtime

See [Building without ONNX Runtime](documentation/building.md#building-without-onnx-runtime).

### Linux AppImage

See [Linux AppImage](documentation/building.md#linux-appimage).

### Linux with Nix

See [Linux with Nix](documentation/building.md#linux-with-nix).

### Web (self-host)

See [Web (self-host)](documentation/building.md#web-self-host).
