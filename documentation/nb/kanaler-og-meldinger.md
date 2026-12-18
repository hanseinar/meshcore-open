# Kanaler og meldinger

[Tilbake til innholdet](README.md)

## Kanaler

Fanen **Channels** viser kanalene på radioen. En kanal er en gruppesamtale. Alle med samme kanal (samme navn og nøkkel) kan lese meldingene.

- **Public** er felles for alle MeshCore-radioer.
- **#hashtag-kanaler**, for eksempel `#rogaland` og `#hjelmeland`, har en nøkkel som er avledet av navnet. Alle som legger inn samme navn, kommer i samme kanal.
- **Private kanaler** har en hemmelig nøkkel som du må få av den som laget kanalen.

Under hvert kanalnavn står regionen kanalen sendes i, og den siste meldingen.

### Regioner

En region bestemmer hvor langt en kanalmelding sendes videre. Repeaterne er satt opp med regioner, og sender bare videre meldinger i regioner de har. En melding i `#hjelmeland` med regionen `no-1133` blir i Hjelmeland, mens en melding uten region kan gå over hele nettet.

**Regionen for hver kanal lagres i appen, ikke på radioen.** MeshCore-radioen har ingen region per kanal, bare én standardregion. Bruker du en annen app på samme radio, får den ikke regionene du har satt her. Det er derfor kanalsjekken under ligger i appen.

<img src="bilder/regioner.jpg" width="270" alt="Region Management med standardregion, radioens standardregion og lista over regioner">

**Settings → Regions** viser regionene appen kjenner:

- **Default region**: brukes av kanaler som ikke har sin egen region. Lagres i appen.
- **Radio default region**: lagres på radioen og gjelder alle meldinger som sendes uten region, også fra andre apper. Krever companion-firmware 1.15 eller nyere.
- **+** legger til en region for hånd. Søkeknappen henter regioner fra repeatere i nærheten.

Inne i en kanal trykker du på tittelen for å velge en annen region for akkurat den kanalen.

## Kanalsjekk

*LA8DKA-tillegg.*

Det største problemet i nettet nå er kanaler med feil eller manglende region. Da går lokale meldinger ut over et altfor stort område og tar plass for alle andre. Kanalsjekken finner dette og retter det.

<img src="bilder/kanalsjekk.jpg" width="270" alt="Channel check for 4130 Hjelmeland der alle kanaler er OK">

1. Koble til radioen og vent til kanalene er lastet.
2. Gå til **Settings → Channel check**.
3. Velg sted:
   - **Node position**: radioens egen posisjon.
   - **Postcode**: skriv inn postnummer.
   - **Map**: pek på kartet.

   Med posisjon og kart brukes nærmeste postnummer innenfor 50 km.
4. Se over lista. Hver kanal er merket slik:
   - **OK**: kanalen er på radioen med riktig nøkkel og har riktig region i appen.
   - **Missing**: kanalen mangler på radioen. Kanaler for nabokommuner vises, men er ikke valgt.
   - **Wrong region**: kanalen er på radioen, men har feil eller ingen region i appen.
   - **Wrong key**: en kanal med dette navnet er på radioen, men med en annen nøkkel.
5. **Fetch regions from repeaters** henter regionene repeaterne rundt deg har. En kanal med en region ingen repeater i nærheten har, blir ikke valgt automatisk.
6. Trykk **Fix selected**. Appen legger manglende kanaler i ledige plasser, skriver om kanaler med feil nøkkel og setter riktig region. Står det «Everything selected matches the rules», er alt i orden.

Kanaler reglene ikke dekker, for eksempel Public, private kanaler og andre #kanaler, vises i lista, men endres ikke.

Reglene ligger åpent i [meshcore-no-scopes](https://github.com/hanseinar/meshcore-no-scopes) og følger MeshNO-standarden. De dekker fastlands-Norge og svenske områder nær grensen, men ikke Svalbard og Jan Mayen. Regioner i meldinger krever companion-firmware som støtter dem, og repeatere som har regionene.

## Skjule kanaler

*LA8DKA-tillegg.*

Har du mange kanaler du vil ha, men sjelden bruker, kan du skjule dem fra lista. **De er fortsatt aktive**: radioen tar imot meldingene, og appen lagrer dem og varsler som før.

- **Skjul en kanal**: trykk lenge på kanalen i lista, eller åpne ⋮ inne i kanalen, og velg **Hide from channel list**. Du får en bekreftelse med **Undo**.
- **Ny melding**: kommer det en melding i en skjult kanal, dukker den opp i lista igjen. Den blir liggende til du skjuler den på nytt. Meldinger som stoppes av meldingsfilteret, henter den ikke fram.
- **Hold skjult** (*LA8DKA-tillegg*): velg **Keep hidden** i samme meny i stedet. Da blir kanalen liggende skjult selv om det kommer meldinger, til du viser den igjen med **Show in channel list** eller fjerner krysset under **Choose**. Den er fortsatt aktiv og varsler som før. I lista over skjulte kanaler har den et hengelås-ikon i stedet for øyet. Velger du **Hide from channel list** på en kanal som holdes skjult, går den tilbake til å dukke opp ved nye meldinger.
- **Velg hvilke som er skjult**: under søkefeltet står for eksempel «9 hidden channels» med knappen **Choose**. Den, og **Hidden channels** i ⋮ over kanallista, åpner en liste over alle kanaler med avkryssing. Kryss av de du vil skjule, fjern krysset for de du vil se igjen, og trykk **Apply**. **Cancel** endrer ingenting.
- **Søk** finner alltid skjulte kanaler.
- **Vis igjen**: **Show in channel list** viser én kanal igjen, eller fjern krysset i **Hidden channels**.
- I manuell sortering beholder skjulte kanaler plassen sin når du drar de andre.

Skjulingen lagres i appen for alle radioer, etter kanalnavnet.

## Deltakere i en kanal

*LA8DKA-tillegg.*

⋮ inne i en kanal → **Participants** viser hvem som har skrevet i kanalen, med antall meldinger og tidspunktet for den siste. Lista lages fra meldingene som er lagret på telefonen, med den nyeste øverst.

Kanalmeldinger har bare avsenderens navn, ikke nøkkelen, så to personer med samme navn regnes som én. Dine egne meldinger og meldinger stoppet av meldingsfilteret er ikke med.

Trykker du på et navn, lukkes lista og `@[navn] ` settes inn først i meldingsfeltet.

## Navneforslag når du skriver @

*LA8DKA-tillegg.*

Skriver du `@` i meldingsfeltet i en kanal, kommer en rad med navn over feltet. Skriv noen bokstaver for å snevre inn. Trykker du på et navn, blir `@navn` byttet ut med `@[navn] `, slik at mottakeren får det som en omtale.

- `@` må stå først i meldingen eller etter et mellomrom. En e-postadresse gir ingen forslag.
- Først kommer de som har skrevet i kanalen nylig, deretter resten av kanalens historikk på telefonen, og til slutt personer i kontaktlista. Repeatere og romservere er ikke med, og heller ikke ditt eget navn.
- Navn som begynner med bokstavene du har skrevet, står før navn som bare inneholder dem. Store og små bokstaver regnes likt.
- Høyst seks navn vises om gangen.

I denne appen får den du nevner varsel også når kanalen står på **Mentions only**. Om andre MeshCore-apper gjør det samme, er usikkert.

## Søk i kontakter

*LA8DKA-tillegg.*

Øverst i **Contacts** står søkefeltet klart, du trenger ikke trykke på noe først. Skriv, så filtreres lista. **X** tømmer søket.

Til høyre i feltet er to knapper:

- **Gruppeknappen** (personikon) velger gruppe og har **Manage groups** nederst. Er en gruppe valgt, blir ikonet fylt og gruppenavnet står ved siden av, så du ser at lista er filtrert. Velg **All** for å se alle igjen.
- **Filterknappen** sorterer og filtrerer på type og uleste, som før.

## Meldingsfeltet

Meldingsfeltet nederst i samtalen vokser til fem linjer. Den runde knappen til høyre viser **+** når feltet er tomt, og **send** når du har skrevet noe.

*LA8DKA-tillegg:* Enter på tastaturet gir **linjeskift**. Meldingen sendes med den runde send-knappen. Om andre apper viser linjeskiftet som linjeskift, er ikke testet.

**+** åpner en meny med blant annet **Quick message**, **Send GIF**, **Share my location** og **Share contact**.

### Lange meldinger

*LA8DKA-tillegg.*

En melding over nettet har plass til litt under 150 tegn, færre med æ, ø, å og emoji. Er teksten lengre, deler appen den i flere meldinger når du trykker send. Du kan skrive eller lime inn hele teksten på én gang.

- Under feltet står det **Sends as N messages** når teksten blir delt.
- Hver del starter med nummeret, for eksempel `(1/3)`, og alle deler unntatt den siste slutter med `..`, så mottakeren ser at det kommer mer.
- Teksten deles mellom ord, og ved linjeskift når det passer. Bare et ord som er lengre enn en hel melding, deles inne i ordet.
- **Kanaler:** høyst 5 deler. Når radioen har tatt imot en del, venter appen en pause før neste (standard 30 sekunder), så repetisjonene av forrige del er ferdige og delene oftere kommer i riktig rekkefølge. Svarer du på en melding, er det første del som er svaret.
- **Direktemeldinger:** høyst 10 deler. Neste del sendes først når den forrige er levert, og så pausen etter det.

Over meldingsfeltet står det hvilken del som sendes, eller hvor mange sekunder det er til neste, med en fremdriftslinje og **Stop sending**. Sendingen fortsetter selv om du går ut av samtalen. Mens den pågår, kan du ikke sende andre meldinger i samme samtale.

Kommer en del i en direktemelding ikke fram etter alle forsøkene, eller svarer ikke mottakeren innen 5 minutter, stopper sendingen. Det samme skjer om du trykker **Stop sending**. **Put back** legger teksten som ikke ble sendt tilbake i meldingsfeltet, så du kan sende den på nytt.

**Mottak:** LA8DKA-appen viser delene av en lang melding som **én melding**, i riktig rekkefølge etter nummeret, selv om de kom i feil rekkefølge. Delene må komme fra samme avsender innenfor 10 minutter. Mangler en del, står det for eksempel «[part 2 of 4 not received]» på riktig sted, og teksten fylles inn hvis delen kommer senere. I dine egne meldinger vises ingen slik merknad mens delene sendes, der viser feltet over meldingsfeltet hvor langt sendingen har kommet. Den samlede meldingen vises der siste del kom inn. Hver del er fortsatt lagret for seg, så dette endrer bare visningen. Det gjelder også lange meldinger fra andre som bruker samme nummerering. Andre apper viser delene hver for seg. Slås av under **Settings → App Settings → Messaging → Combine message parts**.

Pausen stilles under **Settings → App Settings → Messaging → Pause between message parts**, fra 5 til 120 sekunder. Over mange hopp kan delene komme i feil rekkefølge eller en del falle ut, fordi hver del finner sin egen vei gjennom nettet. En lengre pause gjør feil rekkefølge sjeldnere, men ingen pause kan garantere rekkefølgen i en kanal. Med 30 sekunder tar en melding på 5 deler minst 2 minutter.

### Hurtigmeldinger

*LA8DKA-tillegg.*

Ferdige tekster du sender ofte, for eksempel «QRV» eller «På vei».

- **+ → Quick message** viser hurtigmeldingene. Trykk på en for å sette den inn i meldingsfeltet. Den sendes ikke før du trykker send, så du kan endre den først.
- **Edit quick messages** nederst i lista, eller **App Settings → Messaging → Quick messages**, åpner siden der du legger til, endrer og sletter dem. **Add quick message** legger til en ny. Teksten lagres mens du skriver, og kan være opptil 100 tegn. Søppelbøtta sletter, med **Undo**.

### Gjentatte direktemeldinger

*LA8DKA-tillegg.*

Får ikke avsenderen bekreftelse (ACK) tilbake, sender den meldingen på nytt. Noen apper og firmwarer, for eksempel Wadamesh på T-Deck, gir hvert forsøk nytt tidsstempel. Appen viser likevel bare den første kopien når samme person sender samme tekst på nytt innen 3 minutter, også om du har svart i mellomtiden. Hver ny kopi forlenger tidsrommet, så en lang rekke forsøk blir også kjent igjen.

Ulempen er at samme tekst sendt med vilje to ganger innen 3 minutter, for eksempel «ok» og «ok», bare vises én gang.

*LA8DKA-tillegg:* Sender du selv fra appen via en radio med Wadamesh (for eksempel T-Deck), setter radioen sitt eget tidsstempel på meldingen. Appen kjenner nå igjen bekreftelsen likevel, så meldingen merkes som levert og sendes ikke på nytt unødig.

Det kan også hjelpe å slå på **Settings → Privacy Settings → Messaging → Multi-ACKs** på din radio. Da sender radioen 2 bekreftelser i stedet for 1, og avsenderen må sjeldnere prøve på nytt.

## Rute og reverse path

Trykk lenge på en melding og velg **Path** for å se ruten meldingen tok gjennom repeaterne, med hopp, signal og kart.

*LA8DKA-tillegg:* For en mottatt melding er det en kopi-knapp øverst. Den kopierer ruten **baklengs**, som hex-prefikser skilt med komma (for eksempel `12,BC,AA`). Det er ruten tilbake til avsenderen. Appen viser det som ble kopiert.

Du kan lime den inn som manuell rute til en kontakt: i en direktesamtale åpner du **Routing** (trykk på linja under navnet, for eksempel «Flood (auto)»), velger **Manual** og limer inn i hex-feltet i **Build Path**.

Neste: [Kart og dekning](kart-og-dekning.md)
