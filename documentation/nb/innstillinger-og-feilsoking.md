# Innstillinger og feilsøking

[Tilbake til innholdet](README.md)

Innstillingene ligger under **Settings** (tannhjulet, eller ⋮ → Settings). Innstillinger for selve radioen ligger øverst. **App Settings** gjelder bare appen.

## Se etter ny versjon

*LA8DKA-tillegg, Android og Windows.*

**Settings → About → Check for updates** spør GitHub om siste bygg og sammenligner med appen du har:

- **Up to date**: du har det nyeste bygget.
- **New version available**: viser nummeret på det nye bygget, når det ble lagt ut og hvilket du har. **Download** åpner nedlastingssiden i nettleseren.
- **Not a published build**: appen er bygget utenfor den vanlige utgivelsen. **Download** åpner siden med det publiserte bygget.
- **Could not check**: ingen svar fra GitHub. Sjekk nettet og trykk **Try again**.

Byggnummeret står også i tittelen på utgivelsen på GitHub («build 215»).

## Topplinjen

*LA8DKA-tillegg.*

Til høyre i topplinjen står batteriet til radioen, signalstreker og en blå prikk. Trykk hvor som helst på dem for å få en forklaring:

- **Connected by**: hvordan appen er koblet til radioen (Bluetooth, USB eller WiFi/nett med adresse).
- **Radio battery**: prosent og spenning.
- **Repeaters heard directly**: repeaterne radioen din hører uten mellomledd de siste 30 minuttene, med SNR. Signalstrekene viser den beste av dem. De viser altså ikke WiFi-styrken. Radioen sender ikke WiFi-styrken til appen.
- **Radio activity**: den blå prikken blinker når radioen sender eller tar imot. Trykk for radiostatistikk.

## Innstillinger fra LA8DKA-utgaven

Under **App Settings → Messaging**:

- **Quick messages (N)**: siden med hurtigmeldinger. Se [Hurtigmeldinger](kanaler-og-meldinger.md#hurtigmeldinger).
- **Keep screen on in chats**: skjermen holdes på mens en samtale er åpen, og slipper når du går ut av den. Av som standard.

Under **Settings**:

- **Channel check**: se [Kanalsjekk](kanaler-og-meldinger.md#kanalsjekk).

### Språk

Appen har ikke norsk språk. Når telefonen står på et språk appen ikke har, for eksempel norsk, bruker appen **engelsk**. Språket kan også velges under **App Settings → Appearance**.

## Nyttige innstillinger fra MeshCore Open

- **Settings → Regions**: regionene appen kjenner, standardregion for appen og for radioen. Se [Regioner](kanaler-og-meldinger.md#regioner).
- **Settings → Radio stats**: støynivå, siste RSSI og SNR, og total sende- og mottakstid for radioen. Krever companion-firmware som støtter det.
- **App Settings → Map Display → Raster Tile Source**: karttypen. Kan også byttes med kartknappen på kartene.
- **App Settings → Translation**: oversetting av meldinger på telefonen. Språkmodellen lastes ned én gang og kjører lokalt, ingenting sendes til nettet.
- **App Settings → Messaging → Enable image messages**: bilder i kanaler, komprimert for LoRa. Krever at en bildemodell lastes ned (rundt 1 GB). **Process images automatically** gjenskaper bildene med en gang de kommer, men bruker rundt 2 GB minne et øyeblikk hver gang. La den være av hvis telefonen har lite minne, så trykker du på bildet for å gjenskape det.

  Bildeknappen i en kanal spør om du vil ta et bilde med kameraet (**Take Photo**) eller velge et fra galleriet (**Choose from Gallery**). Bilder kan bare sendes i kanaler, ikke i direktemeldinger, fordi radioen bare kan sende slike datapakker til kanaler.
- **Settings → Message Filter**: skjuler spam og gjentatte kanalmeldinger med egne regler og læring på telefonen.
- **Backup & Restore**: sikkerhetskopi av appdata og radioinnstillinger til en fil, med passord. Kan også lese sikkerhetskopier fra den vanlige MeshCore-appen. Sikkerhetskopien kan inneholde radioens private nøkkel, kanalnøkler og meldinger, så ta godt vare på den.

  På Android velger du selv hvor filen skal ligge, for eksempel i Downloads eller Google Disk. Etterpå viser appen mappen, filnavnet og antall kontakter og kanaler, og med **Share** kan du sende en kopi videre.

  Ved gjenoppretting må du selv krysse av **Contacts** og **Channels**, fordi de erstatter listene på radioen. Appen leser radioen etterpå og viser hvor mange som kom inn, for eksempel 212 of 212.

<img src="bilder/radiostatistikk.jpg" width="270" alt="Radio stats med støynivå, RSSI, SNR og sendetid"> <img src="bilder/bildemeldinger.jpg" width="270" alt="App Settings med bildemeldinger slått på og bildemodellen lastet ned">

Alle innstillingene er beskrevet på engelsk i [Settings](../settings.md).

## Feilsøking

**Appen kobler fra når den ligger i bakgrunnen, eller jeg får ikke meldinger.**
Sett batteribruk for appen til **Ubegrenset**: **Innstillinger → Apper → MeshCore Open LA8DKA → Batteri**. LA8DKA-utgaven er en egen app for Android og arver ikke unntakene du har gitt andre MeshCore-apper.

**Det står «The radio does not answer» øverst i stedet for navnet på radioen.**
*LA8DKA-tillegg.* Gjelder radioer hjemme gjennom MeshCore Fjernradio. Appen når datamaskinen, men radioen svarer den ikke. Sjekk strøm og WiFi på radioen, og start den på nytt der den står. Navnet kommer tilbake av seg selv når radioen svarer igjen. Meldinger du sender imens, venter opptil 20 sekunder på radioen før de blir røde. **Reboot** i appen sendes bare hvis radioen svarer.

**Kartet er grått, eller laster sakte.**
Bytt karttype med kartknappen. Svarer en kartserver ikke, venter appen opptil 15 sekunder per flis før den gir opp. Bilder som er lastet, lagres på telefonen.

**Live er på, men jeg ser ingen pakker.**
Når det er stille i nettet, kan det gå flere minutter mellom pakkene. Sjekk linjen under bryteren øverst på kartet: «Live: connect a radio» betyr at radioen ikke er tilkoblet, og «Live: no contact with MeshView» at appen ikke når MeshView. Den prøver igjen av seg selv. Pakker fra repeatere uten kjent posisjon kan ikke tegnes.

**Dekningskartet sier «Terrain data unavailable».**
Appen fikk ikke hentet terrengflisene. Sjekk nettforbindelsen og prøv igjen. Fliser som er lastet én gang, ligger lagret i et år.

**Dekningen ser for liten ut fra en fjelltopp.**
Sjekk bakkehøyden for laget. Er den klart lavere enn toppen, står punktet ved siden av. Trykk lenge nøyaktig på toppen, gjerne med topografisk kart og godt innzoomet.

**Kanalen fikk ikke regionen fra kanalsjekken i en annen app.**
Regionen per kanal lagres i appen, ikke på radioen. Andre apper på samme radio får den ikke.

**Meldingene mine når ikke fram i en kanal med region.**
Repeaterne rundt deg må ha regionen. Bruk **Fetch regions from repeaters** i kanalsjekken eller under **Settings → Regions** for å se hvilke regioner de har.

**Jeg finner ikke en funksjon som er beskrevet her.**
Sjekk at du har siste versjon. Versjonsnummeret står under **Settings → About the App** og slutter på `-la8dka.N`. Last ned på nytt fra [releases](https://github.com/hanseinar/meshcore-open/releases/tag/la8dka-latest).

## Melde feil

Feil i LA8DKA-tilleggene meldes til LA8DKA, for eksempel i Facebook-gruppa. Feil i resten av appen hører hjemme hos [MeshCore Open](https://github.com/zjs81/meshcore-open/issues), men sjekk først at feilen også finnes i den opprinnelige appen.
