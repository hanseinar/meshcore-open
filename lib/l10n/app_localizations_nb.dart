// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Norwegian Bokmål (`nb`).
class AppLocalizationsNb extends AppLocalizations {
  AppLocalizationsNb([String locale = 'nb']) : super(locale);

  @override
  String get appTitle => 'MeshCore Open';

  @override
  String get nav_contacts => 'Kontakter';

  @override
  String get nav_channels => 'Kanaler';

  @override
  String get nav_map => 'Kart';

  @override
  String get common_cancel => 'Avbryt';

  @override
  String get common_ok => 'OK';

  @override
  String get common_connect => 'Koble til';

  @override
  String get common_unknownDevice => 'Ukjent enhet';

  @override
  String get common_save => 'Lagre';

  @override
  String get common_delete => 'Slett';

  @override
  String get common_deleteAll => 'Slett alle';

  @override
  String get common_close => 'Lukk';

  @override
  String get common_done => 'Ferdig';

  @override
  String get common_edit => 'Rediger';

  @override
  String get common_add => 'Legg til';

  @override
  String get common_settings => 'Innstillinger';

  @override
  String get common_disconnect => 'Koble fra';

  @override
  String get common_connected => 'Tilkoblet';

  @override
  String get common_disconnected => 'Frakoblet';

  @override
  String get common_create => 'Opprett';

  @override
  String get common_continue => 'Fortsett';

  @override
  String get common_share => 'Del';

  @override
  String get common_copy => 'Kopier';

  @override
  String get common_retry => 'Prøv igjen';

  @override
  String get common_hide => 'Skjul';

  @override
  String get common_remove => 'Fjern';

  @override
  String get common_enable => 'Slå på';

  @override
  String get common_disable => 'Slå av';

  @override
  String get common_undo => 'Angre';

  @override
  String get messageStatus_sent => 'Sendt';

  @override
  String get messageStatus_delivered =>
      'Levert. Kontakten bekreftet at den kom fram.';

  @override
  String get messageStatus_pending => 'Sender';

  @override
  String get messageStatus_failed => 'Ble ikke sendt';

  @override
  String get messageStatus_repeated => 'Hørt videresendt';

  @override
  String get messageStatus_failedChannel =>
      'Radioen din kunne ikke sende denne meldingen.';

  @override
  String messageStatus_resending(int resends, int maxResends) {
    return 'Ikke hørt gjennom nok repeatere ennå. Sendt på nytt $resends av $maxResends ganger.';
  }

  @override
  String messageStatus_hopsNotReached(int hops, int required) {
    return 'Sendt, men bare hørt tilbake gjennom $hops av $required repeatere. Den kan likevel ha gått lenger enn radioen din kan høre.';
  }

  @override
  String get messageStatus_sentChannel =>
      'Sendt. Kanaler bekrefter ikke levering, så dette betyr bare at radioen din sendte den.';

  @override
  String get messageStatus_sentDirect =>
      'Sendt. Venter på at kontakten bekrefter.';

  @override
  String messageStatus_heardRepeatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ganger',
      one: 'én gang',
    );
    return 'Hørt videresendt $_temp0. Repeatere i nærheten sendte den videre.';
  }

  @override
  String get urlImage_enable => 'Slå på lenkebilder';

  @override
  String get urlImage_possible =>
      'Mulig lenkebilde; slå det på i Innstillinger.';

  @override
  String get urlImage_disabledInAppSettings => 'Slått av i appinnstillingene';

  @override
  String get common_reboot => 'Start på nytt';

  @override
  String get common_loading => 'Laster inn...';

  @override
  String get common_notAvailable => '—';

  @override
  String common_percentValue(int percent) {
    return '$percent %';
  }

  @override
  String get common_autoRefresh => 'Automatisk oppdatering';

  @override
  String get common_interval => 'Intervall';

  @override
  String get connectionChoiceUsbLabel => 'USB';

  @override
  String get connectionChoiceBluetoothLabel => 'Bluetooth';

  @override
  String get connectionChoiceTcpLabel => 'TCP';

  @override
  String get tcpHostLabel => 'Adresse';

  @override
  String get tcpHostHint => '192.168.40.10 / eksempel.no';

  @override
  String get tcpPortLabel => 'Port';

  @override
  String get tcpPortHint => '5000';

  @override
  String get tcpErrorHostRequired => 'Adressen må fylles inn.';

  @override
  String get tcpErrorPortInvalid => 'Porten må være mellom 1 og 65535.';

  @override
  String get tcpErrorUnsupported =>
      'TCP-tilkobling støttes ikke på denne plattformen.';

  @override
  String get tcpErrorTimedOut => 'Tidsavbrudd for TCP-tilkoblingen.';

  @override
  String tcpConnectionFailed(String error) {
    return 'TCP-tilkoblingen mislyktes: $error';
  }

  @override
  String get usbScreenSubtitle =>
      'Velg en seriell enhet som er funnet, og koble direkte til MeshCore-noden din.';

  @override
  String get usbScreenStatus => 'Velg en USB-enhet';

  @override
  String get usbScreenNote =>
      'Seriell USB virker på Android-enheter som støtter det, og på datamaskiner.';

  @override
  String get usbScreenEmptyState =>
      'Fant ingen USB-enheter. Koble til en og oppdater.';

  @override
  String get usbScreenEmptyStateAuto =>
      'Fant ingen USB-enheter. Koble til en, så dukker den opp her.';

  @override
  String get usbErrorPermissionDenied => 'Tilgang til USB ble avvist.';

  @override
  String get usbErrorDeviceMissing =>
      'Den valgte USB-enheten er ikke lenger tilgjengelig.';

  @override
  String get usbErrorInvalidPort => 'Velg en gyldig USB-enhet.';

  @override
  String get usbErrorBusy => 'En annen USB-tilkobling er allerede på gang.';

  @override
  String get usbErrorNotConnected => 'Ingen USB-enhet er tilkoblet.';

  @override
  String get usbErrorOpenFailed => 'Kunne ikke åpne den valgte USB-enheten.';

  @override
  String get usbErrorConnectFailed =>
      'Kunne ikke koble til den valgte USB-enheten.';

  @override
  String get usbErrorUnsupported =>
      'Seriell USB støttes ikke på denne plattformen.';

  @override
  String get usbErrorAlreadyActive => 'En USB-tilkobling er allerede aktiv.';

  @override
  String get usbErrorNoDeviceSelected => 'Ingen USB-enhet er valgt.';

  @override
  String get usbErrorPortClosed => 'USB-tilkoblingen er ikke åpen.';

  @override
  String get usbErrorConnectTimedOut =>
      'Tidsavbrudd for tilkoblingen. Sjekk at enheten har USB companion-firmware.';

  @override
  String get usbFallbackDeviceName => 'Web Serial-enhet';

  @override
  String get usbStatus_searching => 'Søker etter USB-enheter...';

  @override
  String usbConnectionFailed(String error) {
    return 'USB-tilkoblingen mislyktes: $error';
  }

  @override
  String get scanner_scanning => 'Søker etter enheter...';

  @override
  String get scanner_connecting => 'Kobler til...';

  @override
  String get scanner_disconnecting => 'Kobler fra...';

  @override
  String get scanner_notConnected => 'Ikke tilkoblet';

  @override
  String scanner_connectedTo(String deviceName) {
    return 'Koblet til $deviceName';
  }

  @override
  String get scanner_searchingDevices => 'Søker etter MeshCore-enheter...';

  @override
  String get scanner_tapToScan => 'Trykk Søk for å finne MeshCore-enheter';

  @override
  String scanner_connectionFailed(String error) {
    return 'Tilkoblingen mislyktes: $error';
  }

  @override
  String get scanner_stop => 'Stopp';

  @override
  String get scanner_scan => 'Søk';

  @override
  String get scanner_bluetoothOff => 'Bluetooth er av';

  @override
  String get scanner_bluetoothOffMessage =>
      'Slå på Bluetooth for å søke etter enheter';

  @override
  String get scanner_browserCannotConnect =>
      'Denne nettleseren kan ikke koble til en radio';

  @override
  String get scanner_browserCannotConnectMessage =>
      'Åpne siden over HTTPS i Chrome eller Edge på en datamaskin, eller i Chrome på Android. Eller bruk appen MeshCore Open.';

  @override
  String get scanner_enableBluetooth => 'Slå på Bluetooth';

  @override
  String get scanner_getNodeTitle => 'Trenger du en ny node?';

  @override
  String get scanner_getNodeBody =>
      'På størrelse med en lommebok, kjører MeshCore, GPS med to bånd, vanntett, batteri for 5 dager.';

  @override
  String get scanner_getNodeAction => 'Skaff en her';

  @override
  String get scanner_getNodeDisclosure =>
      'Affiliate-lenke: hvert kjøp støtter MeshCore Open.';

  @override
  String get scanner_bluetoothWebUnsupported =>
      'Bluetooth er ikke tilgjengelig i denne nettleseren eller på denne enheten. Koble til med USB i stedet.';

  @override
  String get scanner_webNoAnswer =>
      'Ingen svar fra radioen. Sjekk at den er på, innenfor rekkevidde og ikke koblet til en annen enhet. Har den vært paret med denne enheten før, fjern den fra systemets Bluetooth-innstillinger og prøv igjen.';

  @override
  String get scanner_webPairingFailed =>
      'Paringen ble ikke fullført. Prøv igjen, og skriv inn PIN-koden til radioen når systemet ber om den.';

  @override
  String get scanner_webPickAgain =>
      'Nettleseren mistet radioen. Trykk Søk og velg den på nytt.';

  @override
  String get device_quickSwitch => 'Hurtigbytte';

  @override
  String get device_meshcore => 'MeshCore';

  @override
  String get settings_title => 'Innstillinger';

  @override
  String get settings_deviceInfo => 'Enhetsinfo';

  @override
  String get settings_appSettings => 'Appinnstillinger';

  @override
  String get settings_appSettingsSubtitle => 'Varsler, meldinger og kart';

  @override
  String get settings_exportData => 'Eksporter data';

  @override
  String get settings_exportSubtitle => 'Bokmerker og posisjoner til kontakter';

  @override
  String get backupRestore_title => 'Sikkerhetskopi og gjenoppretting';

  @override
  String get backupRestore_backupSubtitle =>
      'Lagre appdata og radioinnstillinger i en fil';

  @override
  String get backupRestore_restoreTitle => 'Gjenopprett sikkerhetskopi';

  @override
  String get backupRestore_restoreSubtitle =>
      'Hent appdata og radioinnstillinger fra en fil';

  @override
  String get backupRestore_backupWarning =>
      'Sikkerhetskopier kan inneholde den private nøkkelen til radioen, kanalnøkler, meldingshistorikk, lagrede passord og API-nøkler. Oppbevar fila et trygt sted.';

  @override
  String get backupRestore_passwordOptional =>
      'Valgfritt: et passord krypterer fila. Uten passord lagres fila som ren tekst.';

  @override
  String get backupRestore_importUnavailable =>
      'Sjekk passordet, eller velg en sikkerhetskopi som støttes.';

  @override
  String get backupRestore_unsupportedFile =>
      'Fila er ikke en sikkerhetskopi som støttes.';

  @override
  String get backupRestore_restoreInfo =>
      'Det som gjenopprettes, erstatter det som er i appen og på radioen. Det meste krever en tilkoblet radio.';

  @override
  String get backupRestore_fileHeader => 'Sikkerhetskopifil';

  @override
  String get backupRestore_chooseFile => 'Velg fil';

  @override
  String get backupRestore_chooseFileHint =>
      'Trykk for å åpne en sikkerhetskopi';

  @override
  String get backupRestore_deviceName => 'Enhetsnavn';

  @override
  String get backupRestore_privateKey => 'Privat nøkkel (sensitiv)';

  @override
  String get backupRestore_publicKey => 'Offentlig nøkkel';

  @override
  String get backupRestore_radioSettings => 'Radioinnstillinger';

  @override
  String get backupRestore_regions => 'Regioner';

  @override
  String get backupRestore_location => 'Posisjon';

  @override
  String get backupRestore_contactSettings => 'Kontaktinnstillinger';

  @override
  String get backupRestore_privacySettings => 'Personvern';

  @override
  String get backupRestore_contactsData => 'Kontakter';

  @override
  String get backupRestore_perContactSettings => 'Innstillinger per kontakt';

  @override
  String get backupRestore_contactGroups => 'Kontaktgrupper';

  @override
  String get backupRestore_contactHistory => 'Kontakthistorikk';

  @override
  String get backupRestore_channelsData => 'Kanaler';

  @override
  String get backupRestore_channelFilters => 'Innstillinger for meldingsfilter';

  @override
  String get backupRestore_channelSettings => 'Kanalinnstillinger';

  @override
  String get backupRestore_communities => 'Fellesskap';

  @override
  String get backupRestore_channelHistory => 'Kanalhistorikk';

  @override
  String get backupRestore_appSettings => 'Appinnstillinger';

  @override
  String get backupRestore_ipfsKey => 'IPFS API-nøkkel (sensitiv)';

  @override
  String get backupRestore_stadiaMapKey => 'Stadia Maps API-nøkkel (sensitiv)';

  @override
  String get backupRestore_contacts => 'Kontakter';

  @override
  String get backupRestore_discoveredContacts => 'Oppdagede kontakter';

  @override
  String get backupRestore_bookmarks => 'Bokmerker';

  @override
  String get backupRestore_messages => 'Meldinger';

  @override
  String get backupRestore_itemsHeader => 'Innhold';

  @override
  String get backupRestore_selectAll => 'Velg alle';

  @override
  String get backupRestore_channels => 'Kanaler';

  @override
  String get backupRestore_backup => 'Lag sikkerhetskopi';

  @override
  String get backupRestore_restore => 'Gjenopprett valgte';

  @override
  String get backupRestore_backupComplete => 'Sikkerhetskopien er laget.';

  @override
  String get backupRestore_savedTitle => 'Sikkerhetskopien er lagret';

  @override
  String get backupRestore_savedLocation => 'Lagret i';

  @override
  String get backupRestore_savedFileName => 'Filnavn';

  @override
  String get backupRestore_restoreComplete =>
      'Gjenopprettingen er ferdig. Koble til igjen hvis du gjenopprettet identiteten til radioen.';

  @override
  String get backupRestore_restoredTitle => 'Sikkerhetskopien er gjenopprettet';

  @override
  String get backupRestore_restoredPartlyTitle => 'Noe mangler';

  @override
  String get backupRestore_restoredPartlyHint =>
      'Hold deg nær radioen, og gjenopprett samme fil én gang til.';

  @override
  String backupRestore_restoredCount(int restored, int total) {
    return '$restored av $total';
  }

  @override
  String get backupRestore_notSelected => 'Ikke valgt';

  @override
  String get backupRestore_missingModelsTitle => 'Modeller er ikke lastet ned';

  @override
  String get backupRestore_missingModelsMessage =>
      'De gjenopprettede innstillingene velger modeller som ikke finnes på denne enheten. Laste dem ned nå?';

  @override
  String get backupRestore_downloadModels => 'Last ned modeller';

  @override
  String get backupRestore_downloading => 'Laster ned…';

  @override
  String get backupRestore_cancelDownload => 'Avbryt nedlastingen';

  @override
  String backupRestore_failed(String error) {
    return 'Sikkerhetskopieringen mislyktes: $error';
  }

  @override
  String get backupRestore_fileTooLarge =>
      'Sikkerhetskopien er større enn grensen på 100 MB.';

  @override
  String get backupRestore_replaceIdentityTitle =>
      'Erstatte identiteten til radioen?';

  @override
  String get backupRestore_replaceIdentityMessage =>
      'Dette erstatter den private nøkkelen til den tilkoblede radioen og endrer identiteten dens. Fortsett bare hvis det er meningen.';

  @override
  String get backupRestore_confirmRestoreTitle =>
      'Gjenopprette det som er valgt?';

  @override
  String get backupRestore_confirmRestoreMessage =>
      'Det som er valgt, erstatter det som er i appen og på radioen nå. Det kan ikke angres.';

  @override
  String get settings_nodeSettings => 'Nodeinnstillinger';

  @override
  String get settings_nodeName => 'Nodenavn';

  @override
  String get settings_nodeNameNotSet => 'Ikke satt';

  @override
  String get settings_nodeNameHint => 'Skriv inn nodenavn';

  @override
  String get nodeName_info =>
      'Hver byte navnet ditt bruker, er én byte mindre til kanalmeldinger. Spesialtegn og emojier kan bruke mer enn én byte.';

  @override
  String get nodeName_messageLength => 'Meldingslengde';

  @override
  String get nodeName_channelMessages => 'Kanalmeldinger';

  @override
  String get nodeName_channelMessagesSubtitle => 'Blir kortere av navnet ditt';

  @override
  String get nodeName_directMessages => 'Direktemeldinger';

  @override
  String get nodeName_directMessagesSubtitle => 'Påvirkes ikke av navnet ditt';

  @override
  String nodeName_bytesAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count byte ledig',
      one: '1 byte ledig',
    );
    return '$_temp0';
  }

  @override
  String nodeName_bytesOver(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count byte over grensen',
      one: '1 byte over grensen',
    );
    return '$_temp0';
  }

  @override
  String get settings_nodeNameUpdated => 'Navnet er oppdatert';

  @override
  String get settings_radioSettings => 'Radioinnstillinger';

  @override
  String get settings_radioSettingsSubtitle =>
      'Frekvens, sendeeffekt, spreading factor';

  @override
  String get settings_unsavedChangesMessage =>
      'Endringene dine er ikke lagret på radioen.';

  @override
  String get settings_radioSettingsUpdated =>
      'Radioinnstillingene er oppdatert';

  @override
  String get settings_radioSettingsNotApplied =>
      'Radioen tok ikke i bruk disse innstillingene';

  @override
  String get settings_pathHashModeNotApplied =>
      'Radioinnstillingene er tatt i bruk, men radioen bekreftet ikke den nye størrelsen på path hash';

  @override
  String get settings_regionSettings => 'Regioner';

  @override
  String get settings_regionSettingsSubtitle =>
      'Begrens flood i kanaler til et område';

  @override
  String get settings_regionEmptyExplanation =>
      'Regioner begrenser flood-meldinger til repeatere i et område. Hent dem fra repeatere i nærheten, eller legg til en med navn.';

  @override
  String get settings_regionFetchFromRepeaters => 'Hent fra repeatere';

  @override
  String get settings_regionDefault => 'Standardregion';

  @override
  String get settings_regionDefaultSubtitle =>
      'Brukes av kanaler som ikke har egen region';

  @override
  String get settings_regionDefaultNone => 'Ingen';

  @override
  String settings_regionUseRadioDefault(String region) {
    return 'Radioens standard ($region)';
  }

  @override
  String get settings_regionNoRegion => 'Ingen region (uten scope)';

  @override
  String get settings_regionRadioDefault => 'Radioens standardregion';

  @override
  String get settings_regionRadioDefaultSubtitle =>
      'Lagret på radioen. Flood som sendes uten region, bruker den, både fra denne appen og fra andre apper som er koblet til radioen.';

  @override
  String get settings_regionRadioDefaultUpdated =>
      'Radioens standardregion er oppdatert';

  @override
  String get settings_regionRadioDefaultFailed =>
      'Kunne ikke oppdatere radioens standardregion';

  @override
  String get settings_regionManagement_screenTitle => 'Administrer regioner';

  @override
  String get settings_regionNameHint => 'Skriv inn regionnavn';

  @override
  String get settings_regionAddRegion => 'Legg til region';

  @override
  String get settings_regionFetchRegions => 'Hent regioner fra repeatere';

  @override
  String get settings_regionFetchRegionsFail => 'Fant ingen regioner';

  @override
  String get settings_regionFetchRegionsAlreadyExists =>
      'Denne regionen er allerede lagt til';

  @override
  String get settings_regionName => 'Regionnavn';

  @override
  String get settings_regionDeleted => 'Regionen er slettet';

  @override
  String get settings_deleteRegion => 'Slett region';

  @override
  String settings_deleteRegionConfirm(String region) {
    return 'Fjerne «$region» fra regionlista?';
  }

  @override
  String get settings_location => 'Posisjon';

  @override
  String get settings_locationSubtitle => 'GPS-koordinater';

  @override
  String get location_coordinates => 'Koordinater';

  @override
  String get location_coordinatesDescription =>
      'Posisjonen til noden din. Den vises på kartet, brukes når du deler posisjonen din, og sendes i adverts når Posisjon i advert er på (Personvern).';

  @override
  String get location_pickOnMap => 'Velg på kartet';

  @override
  String get locationPicker_hint => 'Dra kartet eller trykk for å sette nålen.';

  @override
  String get locationPicker_useLocation => 'Bruk denne posisjonen';

  @override
  String get settings_locationUpdated =>
      'Posisjon og GPS-innstillinger er oppdatert';

  @override
  String get settings_locationBothRequired =>
      'Skriv inn både breddegrad og lengdegrad.';

  @override
  String get settings_locationInvalid => 'Ugyldig breddegrad eller lengdegrad.';

  @override
  String get settings_locationGPSEnable => 'Slå på GPS';

  @override
  String get settings_locationGPSEnableSubtitle =>
      'Holder posisjonen oppdatert fra GPS-en i radioen.';

  @override
  String get settings_locationIntervalSec => 'Oppdateringsintervall (sekunder)';

  @override
  String get settings_locationIntervalHelper => '60 til 86399 sekunder';

  @override
  String get settings_locationIntervalInvalid =>
      'Intervallet må være minst 60 sekunder og under 86400 sekunder.';

  @override
  String get settings_latitude => 'Breddegrad';

  @override
  String get settings_longitude => 'Lengdegrad';

  @override
  String get settings_contactSettings => 'Kontaktinnstillinger';

  @override
  String get settings_contactSettingsSubtitle =>
      'Innstillinger for hvordan kontakter legges til';

  @override
  String get settings_privacyMode => 'Personvernmodus';

  @override
  String get settings_privacyModeSubtitle => 'Skjul navn og posisjon i adverts';

  @override
  String get settings_privacyModeToggle =>
      'Slå personvernmodus av eller på for å skjule navnet og posisjonen din i adverts.';

  @override
  String get settings_privacyModeEnabled => 'Personvernmodus er på';

  @override
  String get settings_privacyModeDisabled => 'Personvernmodus er av';

  @override
  String get settings_privacy => 'Personvern';

  @override
  String get settings_privacySubtitle => 'Bestem hvilken informasjon som deles';

  @override
  String get settings_privacySettingsDescription =>
      'Velg hvilken informasjon enheten din deler med andre.';

  @override
  String get settings_denyAll => 'Avvis alle';

  @override
  String get settings_allowByContact => 'Bare kontakter jeg tillater';

  @override
  String get settings_allowAll => 'Tillat alle';

  @override
  String get settings_telemetryBaseMode =>
      'Hvem som kan be om batteri og status';

  @override
  String get settings_telemetryLocationMode =>
      'Hvem som kan be om posisjonen min';

  @override
  String get settings_telemetryEnvironmentMode =>
      'Hvem som kan be om sensordata';

  @override
  String get settings_telemetryPerContactHint =>
      'For å tillate én bestemt kontakt, åpne samtalen med kontakten og velg Kontaktinnstillinger i menyen.';

  @override
  String get settings_advertLocation => 'Posisjon i advert';

  @override
  String get settings_advertLocationSubtitle => 'Ta med posisjonen i adverten.';

  @override
  String get settings_autoZeroHopAdvertOnGpsUpdate =>
      'Automatisk nullhopp-advert ved ny GPS-posisjon';

  @override
  String get settings_autoZeroHopAdvertOnGpsUpdateSubtitle =>
      'Appinnstilling: når GPS-posisjonen din endres, sendes den nye posisjonen automatisk som advert bare til noder i nærheten (krever Posisjon i advert).';

  @override
  String get settings_multiAck => 'Flere ACK-er';

  @override
  String get settings_multiAckSubtitle =>
      'Send 2 kvitteringer (ACK-er) i stedet for 1 når ACK går tilbake over en direkte rute. Sikrere, men bruker mer sendetid.';

  @override
  String get settings_telemetryModeUpdated => 'Telemetrimodus er oppdatert';

  @override
  String get settings_actions => 'Handlinger';

  @override
  String get settings_deleteAllPaths => 'Slett alle ruter';

  @override
  String get settings_deleteAllPathsSubtitle =>
      'Tøm appens rutehistorikk for alle kontakter';

  @override
  String get settings_allPathsDeleted => 'Rutene er slettet';

  @override
  String get settings_deleteAllContacts => 'Slett alle kontakter';

  @override
  String get settings_deleteAllContactsSubtitle =>
      'Fjern alle kontaktene som er lagret på radioen';

  @override
  String get settings_deleteAllContactsConfirm =>
      'Alle kontaktene fjernes fra radioen, samtalehistorikken deres slettes, og dette kan ikke angres.';

  @override
  String settings_deleteAllContactsProgress(int done, int total) {
    return 'Fjerner $done av $total';
  }

  @override
  String settings_allContactsDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kontakter fjernet',
      one: '1 kontakt fjernet',
    );
    return '$_temp0';
  }

  @override
  String get settings_contactsRefreshed => 'Kontaktene er oppdatert';

  @override
  String get settings_rebootSent => 'Omstart er sendt. Radioen kobles fra.';

  @override
  String get settings_sendAdvertisement => 'Send advert';

  @override
  String get settings_sendAdvertisementSubtitle =>
      'Gi beskjed om at du er her, nå';

  @override
  String get settings_advertisementSent => 'Advert er sendt';

  @override
  String get settings_syncTime => 'Synkroniser klokka';

  @override
  String get settings_syncTimeSubtitle =>
      'Still klokka i enheten etter telefonen';

  @override
  String get settings_timeSent => 'Tiden er sendt til radioen';

  @override
  String get settings_radioNoReply => 'Ikke noe svar fra radioen';

  @override
  String get settings_refreshContacts => 'Oppdater kontakter';

  @override
  String get settings_refreshContactsSubtitle =>
      'Last inn kontaktlista fra enheten på nytt';

  @override
  String get settings_rebootDevice => 'Start enheten på nytt';

  @override
  String get settings_rebootDeviceSubtitle => 'Start MeshCore-enheten på nytt';

  @override
  String get settings_rebootDeviceConfirm =>
      'Er du sikker på at du vil starte enheten på nytt? Du blir koblet fra.';

  @override
  String get settings_debug => 'Feilsøking';

  @override
  String get settings_companionDebugLog => 'Feilsøkingslogg for companion';

  @override
  String get settings_companionDebugLogSubtitle =>
      'BLE/TCP/USB-kommandoer, svar og rådata';

  @override
  String get settings_appDebugLog => 'Feilsøkingslogg for appen';

  @override
  String get settings_appDebugLogSubtitle => 'Feilsøkingsmeldinger fra appen';

  @override
  String get settings_about => 'Om';

  @override
  String get settings_aboutTheApp => 'Om appen';

  @override
  String settings_aboutLegalese(String year) {
    return '$year MeshCore Open Source Project';
  }

  @override
  String get settings_aboutDescription =>
      'En Flutter-klient med åpen kildekode for MeshCore-enheter med LoRa-meshnett.';

  @override
  String get settings_aboutOpenMeteoAttribution =>
      'Høydedata for siktlinje: Open-Meteo (CC BY 4.0)';

  @override
  String get about_project => 'Prosjekt';

  @override
  String get about_sourceCode => 'Kildekode';

  @override
  String get about_license => 'Lisens';

  @override
  String get about_openSourceLicenses => 'Lisenser for åpen kildekode';

  @override
  String get about_credits => 'Takk til';

  @override
  String get about_contributors => 'Bidragsytere';

  @override
  String get settings_infoName => 'Navn';

  @override
  String get settings_infoStatus => 'Status';

  @override
  String get settings_infoBattery => 'Batteri';

  @override
  String get settings_infoPublicKey => 'Offentlig nøkkel';

  @override
  String get settings_publicKeyCopied => 'Den offentlige nøkkelen er kopiert';

  @override
  String get settings_infoFirmware => 'Firmware';

  @override
  String get settings_presets => 'Forhåndsoppsett';

  @override
  String get settings_radioParameters => 'Parametere';

  @override
  String get settings_presetCustom => 'Egendefinert';

  @override
  String get settings_frequency => 'Frekvens (MHz)';

  @override
  String get settings_frequencyHelper => '150.0 - 2500.0 MHz';

  @override
  String get settings_frequencyInvalid => 'Ugyldig frekvens (150-2500 MHz)';

  @override
  String get settings_bandwidth => 'Båndbredde';

  @override
  String get settings_spreadingFactor => 'Spreading factor';

  @override
  String get settings_codingRate => 'Coding rate';

  @override
  String get settings_txPower => 'Sendeeffekt (dBm)';

  @override
  String settings_txPowerRangeHelper(int min, int max) {
    return '$min til $max dBm';
  }

  @override
  String get settings_txPowerInvalid => 'Ugyldig sendeeffekt';

  @override
  String get settings_clientRepeat => 'Videresending uten repeatere';

  @override
  String get settings_clientRepeatDescription =>
      'Lar denne enheten videresende pakker. Ment for steder der det ikke finnes dekning fra repeatere.\n\nModusen bruker et begrenset sett med frekvenser. Slår du den PÅ, mister du trolig kontakten med resten av nettet. Alle noder du snakker med, må bruke samme frekvens, båndbredde og spreading factor (SF). Bare coding rate (CR) kan være forskjellig.';

  @override
  String get settings_clientRepeatSwitch => 'Videresending';

  @override
  String get settings_clientRepeatNote =>
      'Merk: Slår du den AV, går radioen tilbake til forrige frekvens. Sjekk forhåndsoppsett og parametere hvis du ikke kommer inn på nettet etterpå.';

  @override
  String settings_clientRepeatFrequencyNote(String freq) {
    return 'Frekvensen er satt til $freq MHz for videresending uten repeatere';
  }

  @override
  String get settings_clientRepeatFreqWarning =>
      'Videresending uten repeatere krever frekvensen 433, 869.495 eller 918 MHz';

  @override
  String settings_error(String message) {
    return 'Feil: $message';
  }

  @override
  String get appSettings_title => 'Appinnstillinger';

  @override
  String get appSettings_appearance => 'Utseende';

  @override
  String get appSettings_theme => 'Tema';

  @override
  String get appSettings_themeSystem => 'Systemstandard';

  @override
  String get appSettings_themeLight => 'Lyst';

  @override
  String get appSettings_themeDark => 'Mørkt';

  @override
  String get appSettings_colorTheme => 'Fargetema';

  @override
  String get appSettings_holidayAnimations => 'Animasjoner for høytidshilsener';

  @override
  String get appSettings_holidayAnimationsSubtitle =>
      'Flaggermus, en kalkun, julenissen eller fyrverkeri når noen sender en høytidshilsen';

  @override
  String get themes_title => 'Temaer';

  @override
  String get themes_default => 'MeshCore';

  @override
  String get themes_defaultSubtitle =>
      'Standardfarger, følger innstillingen Lyst / Mørkt';

  @override
  String get themes_builtIn => 'Innebygde';

  @override
  String get themes_holidays => 'Høytider';

  @override
  String get themes_holidayAutoSwitch => 'Bytt automatisk';

  @override
  String get themes_holidayAutoSwitchSubtitle =>
      'Bruker temaet for hver høytid fra 17 dager før og til selve dagen';

  @override
  String themes_holidayAutoApplied(String holiday) {
    return 'Temaet $holiday er slått på automatisk. Ditt eget tema kommer tilbake etter høytiden.';
  }

  @override
  String get themes_holidayAutoAppliedTag => 'Automatisk på';

  @override
  String get themes_myThemes => 'Mine temaer';

  @override
  String get themes_myThemesEmpty =>
      'Lag ditt eget tema ved å velge bakgrunn og aksentfarge.';

  @override
  String get themes_create => 'Lag tema';

  @override
  String get themes_import => 'Importer tema';

  @override
  String get themes_importHint => 'Lim inn en temakode';

  @override
  String get themes_importInvalid => 'Det er ikke en gyldig temakode';

  @override
  String themes_imported(String name) {
    return 'La til temaet «$name»';
  }

  @override
  String get themes_customize => 'Tilpass en kopi';

  @override
  String get themes_copyCode => 'Kopier temakoden';

  @override
  String get themes_codeCopied => 'Temakoden er kopiert';

  @override
  String themes_deleteConfirm(String name) {
    return 'Slette temaet «$name»?';
  }

  @override
  String themes_copyName(String name) {
    return '$name kopi';
  }

  @override
  String get themes_newTitle => 'Nytt tema';

  @override
  String get themes_editTitle => 'Rediger tema';

  @override
  String get themes_name => 'Navn';

  @override
  String get themes_nameRequired => 'Gi temaet et navn';

  @override
  String get themes_background => 'Bakgrunn';

  @override
  String get themes_backgroundHelp => 'En mørk bakgrunn gir et mørkt tema';

  @override
  String get themes_accent => 'Aksent';

  @override
  String get themes_accentHelp =>
      'Knapper, markeringer og meldingsboblene dine';

  @override
  String get themes_hexColor => 'Farge i heks';

  @override
  String get themes_preview => 'Forhåndsvisning';

  @override
  String get themes_previewIncoming => 'Noen på nettet i kveld?';

  @override
  String get themes_previewOutgoing => 'Høres klart og tydelig!';

  @override
  String get themes_previewSwitch => 'Varsler';

  @override
  String get themes_lowContrast =>
      'Aksenten er vanskelig å se på denne bakgrunnen';

  @override
  String get themes_saveAndUse => 'Lagre og bruk';

  @override
  String get themes_icons => 'Ikoner';

  @override
  String get themes_iconsHelp =>
      'Trykk på et ikon for å bytte det med et annet ikon eller ditt eget bilde';

  @override
  String get themes_iconChanged => 'Endret';

  @override
  String get themes_iconSend => 'Sendeknapp';

  @override
  String get themes_iconRepeater => 'Repeatere';

  @override
  String get themes_iconRoom => 'Rom';

  @override
  String get themes_iconSensor => 'Sensorer';

  @override
  String get themes_mapMarkers => 'Kartmarkører';

  @override
  String get themes_mapMarkersHelp =>
      'Bytt markørene for noder og for deg på kartet';

  @override
  String get themes_iconUsePicture => 'Bruk et bilde';

  @override
  String get themes_iconReset => 'Bruk standardikonet';

  @override
  String get themes_iconPictureFailed => 'Kunne ikke bruke bildet';

  @override
  String get themes_exportFile => 'Eksporter til fil';

  @override
  String get themes_exportAll => 'Eksporter mine temaer';

  @override
  String get themes_importFile => 'Importer fra fil';

  @override
  String get themes_pasteCode => 'Lim inn temakode';

  @override
  String get themes_exportFailed => 'Kunne ikke eksportere temaer';

  @override
  String themes_importFileResult(int count) {
    return 'Importerte $count temaer';
  }

  @override
  String get themes_importFileNone => 'Fant ingen temaer i fila';

  @override
  String get chatBackground_title => 'Bakgrunn i samtalen';

  @override
  String get chatBackground_thisChatOnly => 'Bare for denne samtalen';

  @override
  String chatBackground_themeOverrides(String name) {
    return 'Temaet ditt «$name» setter bakgrunnen i alle samtaler. Slå det av i temaet for å bruke denne.';
  }

  @override
  String get chatBackground_none => 'Ingen';

  @override
  String get chatBackground_picture => 'Bilde';

  @override
  String get chatBackground_choosePicture => 'Velg et bilde';

  @override
  String get chatBackground_pictureFailed => 'Kunne ikke bruke bildet';

  @override
  String get chatBackground_fade => 'Toning';

  @override
  String get themes_chatBackground => 'Bakgrunn i samtaler';

  @override
  String get themes_chatBackgroundHelp =>
      'Vises i samtaler som ikke har egen bakgrunn';

  @override
  String get themes_chatBackgroundEverywhere => 'Bruk i alle samtaler';

  @override
  String get themes_chatBackgroundEverywhereHelp =>
      'Erstatter også bakgrunner satt i enkeltsamtaler';

  @override
  String get appSettings_language => 'Språk';

  @override
  String get appSettings_languageSystem => 'Systemstandard';

  @override
  String get appSettings_languageEn => 'English';

  @override
  String get appSettings_languageFr => 'Français';

  @override
  String get appSettings_languageEs => 'Español';

  @override
  String get appSettings_languageDe => 'Deutsch';

  @override
  String get appSettings_languagePl => 'Polski';

  @override
  String get appSettings_languageSl => 'Slovenščina';

  @override
  String get appSettings_languagePt => 'Português (Brasil)';

  @override
  String get appSettings_languagePtPt => 'Português (Portugal)';

  @override
  String get appSettings_languageIt => 'Italiano';

  @override
  String get appSettings_languageZh => '中文';

  @override
  String get appSettings_languageSv => 'Svenska';

  @override
  String get appSettings_languageNb => 'Norsk bokmål';

  @override
  String get appSettings_languageNl => 'Nederlands';

  @override
  String get appSettings_languageSk => 'Slovenčina';

  @override
  String get appSettings_languageBg => 'Български';

  @override
  String get appSettings_languageRu => 'Русский';

  @override
  String get appSettings_languageUk => 'Українська';

  @override
  String get appSettings_languageCs => 'Čeština';

  @override
  String get repeater_pathHashModeOption0 => '1 byte';

  @override
  String get repeater_pathHashModeOption1 => '2 byte';

  @override
  String get repeater_pathHashModeOption2 => '3 byte';

  @override
  String get repeater_pathHashModeOption3 => '4 byte';

  @override
  String get settings_pathHashModeHelper =>
      'Størrelsen på ID-en til hver node som registreres i ruten til flood-pakker som denne radioen sender:\n\n- 1 byte: 256 unike ID-er, opptil 64 hopp. \"ab\".\n- 2 byte: 65 536 unike ID-er, opptil 32 hopp. \"ab12\".\n- 3 byte: 16,7 millioner unike ID-er, opptil 21 hopp. \"ab12cd\".\n\nStørre ID-er gir færre kollisjoner, men repeatere med firmware eldre enn v1.14 forkaster pakker med ID-er på 2 og 3 byte.';

  @override
  String settings_requiresFirmware(String version) {
    return 'Krever firmware $version eller nyere';
  }

  @override
  String get appSettings_channelMinHops =>
      'Send kanalmeldinger på nytt til de har gått langt nok';

  @override
  String get appSettings_channelMinHopsSubtitle =>
      'Høres ikke meldingen komme tilbake gjennom nok repeatere, sendes den på nytt. Bruker mer sendetid.';

  @override
  String appSettings_channelMinHopsCount(int count) {
    return 'Hopp som kreves: $count';
  }

  @override
  String appSettings_channelMinHopsRetries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ganger',
      one: '1 gang',
    );
    return 'Send på nytt opptil $_temp0';
  }

  @override
  String get appSettings_channelMinHopsCountRepeaters =>
      'Tell også ulike repeatere i nærheten';

  @override
  String appSettings_channelMinHopsCountRepeatersSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ulike repeatere i nærheten',
      one: '1 repeater i nærheten',
    );
    return 'Regn meldingen som sendt når $_temp0 videresender den, selv om du ikke hører den gå lenger.';
  }

  @override
  String get appSettings_enableMessageTracing =>
      'Vis hele ruten gjennom repeatere i meldinger';

  @override
  String get appSettings_enableMessageTracingSubtitle =>
      'Vis også hvor mange ganger den er videresendt og hvor lang tid den brukte. Trykk lenge på en melding og velg Rute for alle detaljer.';

  @override
  String get appSettings_regionOnHopsLine => 'Region ved siden av antall hopp';

  @override
  String get appSettings_regionOnHopsLineSubtitle =>
      'Vis regionen til en kanalmelding på samme linje som antall hopp i stedet for under.';

  @override
  String get channelParticipants_title => 'Deltakere';

  @override
  String channelParticipants_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count deltakere',
      one: '1 deltaker',
    );
    return '$_temp0';
  }

  @override
  String get channelParticipants_description =>
      'Folk som har skrevet i denne kanalen, ut fra meldingene som er lagret på denne enheten. Trykk på et navn for å nevne personen.';

  @override
  String channelParticipants_summary(int count, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meldinger',
      one: '1 melding',
    );
    return '$_temp0 · sist $time';
  }

  @override
  String get channelParticipants_mention => 'Nevn';

  @override
  String get channelParticipants_emptyTitle => 'Ingen har skrevet her ennå';

  @override
  String get channelParticipants_emptySubtitle =>
      'Avsendere vises her etter hvert som meldingene kommer.';

  @override
  String get quickMessages_title => 'Hurtigmeldinger';

  @override
  String quickMessages_titleCount(int count) {
    return 'Hurtigmeldinger ($count)';
  }

  @override
  String get quickMessages_description =>
      'Ferdige tekster du kan sette inn i meldingsfeltet fra +-menyen.';

  @override
  String get quickMessages_action => 'Hurtigmelding';

  @override
  String get quickMessages_add => 'Legg til hurtigmelding';

  @override
  String get quickMessages_edit => 'Rediger hurtigmeldinger';

  @override
  String get quickMessages_hint => 'Meldingstekst';

  @override
  String get quickMessages_remove => 'Fjern';

  @override
  String get quickMessages_removed => 'Hurtigmeldingen er fjernet';

  @override
  String get quickMessages_emptyTitle => 'Ingen hurtigmeldinger ennå';

  @override
  String get quickMessages_emptySubtitle =>
      'Legg til tekster du sender ofte, som «På vei» eller «QRV».';

  @override
  String get appSettings_keepScreenOn => 'Hold skjermen på i samtaler';

  @override
  String get appSettings_keepScreenOnSubtitle =>
      'Skjermen holdes på så lenge en samtale er åpen.';

  @override
  String get windows_section => 'Windows';

  @override
  String get windows_closeToTray => 'Fortsett å kjøre i systemstatusfeltet';

  @override
  String get windows_closeToTraySubtitle =>
      'Lukker du vinduet, holdes radioen tilkoblet. Høyreklikk på ikonet ved klokka for å avslutte.';

  @override
  String get windows_trayOpen => 'Åpne';

  @override
  String get windows_trayQuit => 'Avslutt';

  @override
  String get windows_stillRunningTitle =>
      'MeshCore Open LA8DKA kjører fortsatt';

  @override
  String get windows_stillRunningBody =>
      'Den holdes tilkoblet i systemstatusfeltet. Høyreklikk på ikonet for å avslutte.';

  @override
  String get appSettings_showCompressionIndicator => 'Merke for komprimering';

  @override
  String get appSettings_showCompressionIndicatorSubtitle =>
      'Vis et ikon på meldinger som er komprimert med SMAZ.';

  @override
  String get appSettings_notifications => 'Varsler';

  @override
  String get appSettings_enableNotifications => 'Slå på varsler';

  @override
  String get appSettings_enableNotificationsSubtitle =>
      'Få varsler om meldinger og adverts';

  @override
  String get appSettings_notificationPermissionDenied =>
      'Tillatelse til varsler ble avvist';

  @override
  String get appSettings_notificationsBlockedBrowser =>
      'Blokkert i denne nettleseren. Tillat varsler for dette nettstedet i innstillingene til nettleseren';

  @override
  String get notificationHint_title => 'Få varsel om nye meldinger';

  @override
  String get notificationHint_body =>
      'Nettleseren vil be deg om å tillate varsler';

  @override
  String get notificationHint_turnOn => 'Slå på';

  @override
  String get appSettings_notificationsEnabled => 'Varsler er slått på';

  @override
  String get appSettings_notificationsDisabled => 'Varsler er slått av';

  @override
  String get appSettings_messageNotifications => 'Varsler om meldinger';

  @override
  String get appSettings_messageNotificationsSubtitle =>
      'Vis varsel når det kommer nye meldinger';

  @override
  String get appSettings_batteryOptimization => 'Aktivitet i bakgrunnen';

  @override
  String get appSettings_batteryOptimizationSubtitle =>
      'Sett MeshCore Open til «Ikke optimaliser» i batteriinnstillingene, så fortsetter meldingene å komme i bakgrunnen';

  @override
  String get appSettings_channelMessageNotifications =>
      'Varsler om kanalmeldinger';

  @override
  String get appSettings_channelMessageNotificationsSubtitle =>
      'Vis varsel når det kommer kanalmeldinger';

  @override
  String get appSettings_advertisementNotifications => 'Varsler om adverts';

  @override
  String get appSettings_advertisementNotificationsSubtitle =>
      'Vis varsel når nye noder blir funnet';

  @override
  String get appSettings_messaging => 'Meldinger';

  @override
  String get appSettings_clearPathOnMaxRetry =>
      'Fjern ruten etter siste forsøk';

  @override
  String get appSettings_clearPathOnMaxRetrySubtitle =>
      'Nullstill den lagrede ruten til kontakten når alle sendeforsøk har mislyktes';

  @override
  String get appSettings_pathsWillBeCleared =>
      'Rutene fjernes når alle sendeforsøk har mislyktes';

  @override
  String get appSettings_pathsWillNotBeCleared =>
      'Rutene fjernes ikke automatisk';

  @override
  String get appSettings_autoRouteRotation => 'Bytt rute automatisk';

  @override
  String get appSettings_autoRouteRotationSubtitle =>
      'Prøv en annen kjent rute ved hvert direkte forsøk. Senere forsøk sendes som flood. Av beholder den nåværende ruten til kontakten.';

  @override
  String get appSettings_autoRouteRotationEnabled =>
      'Automatisk rutebytte er på';

  @override
  String get appSettings_autoRouteRotationDisabled =>
      'Automatisk rutebytte er av';

  @override
  String get appSettings_maxMessageRetries => 'Høyeste antall nye forsøk';

  @override
  String get appSettings_maxMessageRetriesSubtitle =>
      'Hvor mange nye forsøk før en melding merkes som mislykket';

  @override
  String appSettings_directRetries(int count) {
    return 'Direkte forsøk: $count';
  }

  @override
  String get appSettings_directRetriesSubtitle =>
      'Hvor mange ganger en kjent rute prøves. Gjelder også når automatisk rutebytte er av.';

  @override
  String appSettings_floodRetries(int count) {
    return 'Flood-forsøk: $count';
  }

  @override
  String get appSettings_floodRetriesSubtitle =>
      'Hvor mange ganger meldingen sendes som flood. Flood bruker mer sendetid. Med rutebytte på kommer disse etter de direkte forsøkene.';

  @override
  String appSettings_loginAttempts(int count) {
    return 'Innloggingsforsøk: $count';
  }

  @override
  String get appSettings_loginAttemptsSubtitle =>
      'Hvor mange ganger appen prøver å logge inn på en repeater eller room server før den gir opp.';

  @override
  String get appSettings_repeatersAndRooms => 'Repeatere og room servere';

  @override
  String get appSettings_clockSyncAfterLogin =>
      'Synkroniser klokka i repeateren ved innlogging';

  @override
  String get appSettings_clockSyncAfterLoginSubtitle =>
      'Send klokkesynkronisering etter vellykket innlogging på en repeater. Hver repeater kan fortsatt settes til Standard, På eller Av.';

  @override
  String get appSettings_loginPasswordAutofocus =>
      'Sett markøren i passordfeltet';

  @override
  String get appSettings_loginPasswordAutofocusSubtitle =>
      'Når innloggingen til en repeater eller room server åpnes, settes markøren i passordfeltet hvis det er tomt. Av lar dialogen være synlig til du trykker i feltet.';

  @override
  String get appSettings_resetRepeaterRoomSettings =>
      'Tilbakestill innstillingene for repeatere og room servere';

  @override
  String get appSettings_resetRepeaterRoomSettingsSubtitle =>
      'Sett innstillingene i denne delen tilbake til standard. Valg som er lagret på enkeltrepeatere, beholdes.';

  @override
  String get appSettings_repeaterRoomSettingsReset =>
      'Innstillingene for repeatere og room servere er tilbakestilt';

  @override
  String get appSettings_ipfsImageLinks => 'Oppsett av IPFS-tjeneste';

  @override
  String get appSettings_ipfsImageLinksSubtitle =>
      'Last opp bilder (eller filer) som lenke via en IPFS-tjeneste, og standard gateway for å ta imot';

  @override
  String get appSettings_loadLinkImages => 'Last inn bilder fra lenker';

  @override
  String get appSettings_loadLinkImagesSubtitle =>
      'Vis bilder fra lenker i meldinger. Når et bilde lastes inn, får nettstedet som har bildet, se IP-adressen din.';

  @override
  String get appSettings_showLinkImagesByDefault =>
      'Vis lenkebilder i alle samtaler som standard';

  @override
  String get appSettings_showLinkImagesByDefaultSubtitle =>
      'Last inn lenkebilder i alle samtaler, unntatt der du har slått dem av. Da får bildetjenestene se IP-adressen din i alle samtaler.';

  @override
  String get appSettings_publicIpfsGateway => 'Offentlig gateway';

  @override
  String get appSettings_ipfsGatewayDeactivated => 'Slått av';

  @override
  String get appSettings_ipfsGatewayCustom => 'Egendefinert (Kubo)';

  @override
  String get appSettings_uploadIpfsProvider => 'Tjeneste for opplasting';

  @override
  String get appSettings_uploadIpfsGateway => 'Gateway for opplasting';

  @override
  String get appSettings_uploadIpfsGatewaySubtitle =>
      'Gateway for å dele bilde eller fil som lenke. La feltet stå tomt for å bruke formatet ipfs:, som andre klienter kanskje ikke kan åpne.';

  @override
  String get appSettings_uploadIpfsEndpoint => 'Adresse for opplasting';

  @override
  String get appSettings_uploadIpfsEndpointSubtitle =>
      'API-adressen som brukes til å laste opp filer';

  @override
  String get appSettings_uploadIpfsApiKey => 'API-nøkkel for opplasting';

  @override
  String get appSettings_ipfsImageLinksDescription =>
      'Den offentlige gatewayen laster ned bilder i formatet ipfs:. Gatewayen for opplasting brukes til å lage delingslenker for opplastede bilder eller filer.';

  @override
  String get appSettings_battery => 'Batteri';

  @override
  String get appSettings_batteryChemistry => 'Batteritype';

  @override
  String appSettings_batteryChemistryPerDevice(String deviceName) {
    return 'Settes per enhet ($deviceName)';
  }

  @override
  String get appSettings_batteryChemistryConnectFirst =>
      'Koble til en enhet for å velge';

  @override
  String get appSettings_batteryNmc => '18650 NMC (3,0–4,2 V)';

  @override
  String get appSettings_batteryLifepo4 => 'LiFePO4 (2,6–3,65 V)';

  @override
  String get appSettings_batteryLipo => 'LiPo (3,0–4,2 V)';

  @override
  String get appSettings_batteryLipoHv => 'LiPo HV (3,0–4,35 V)';

  @override
  String get appSettings_batteryLipoCurve => 'LiPo (utladningskurve)';

  @override
  String get appSettings_batteryFullReference => 'Referanse for fullt batteri';

  @override
  String get appSettings_batteryFullReferenceUnset =>
      'Ikke satt, målingene brukes slik de rapporteres';

  @override
  String appSettings_batteryFullReferenceValue(int millivolts) {
    return '$millivolts mV regnes som 100 %';
  }

  @override
  String get appSettings_batteryFullReferenceSet => 'Bruk nåværende måling';

  @override
  String get appSettings_batteryFullReferenceClearTitle =>
      'Fjern referansen for fullt batteri';

  @override
  String get appSettings_batteryFullReferenceClearConfirm =>
      'Fjerne referansen for fullt batteri? En ny kan bare tas rett etter full lading.';

  @override
  String get appSettings_mapDisplay => 'Visning på kartet';

  @override
  String get appSettings_showRepeaters => 'Vis repeatere';

  @override
  String get appSettings_showRepeatersSubtitle => 'Vis repeaternoder på kartet';

  @override
  String get appSettings_showChatNodes => 'Vis samtalenoder';

  @override
  String get appSettings_showChatNodesSubtitle => 'Vis samtalenoder på kartet';

  @override
  String get appSettings_showOtherNodes => 'Vis andre noder';

  @override
  String get appSettings_showOtherNodesSubtitle =>
      'Vis andre nodetyper på kartet';

  @override
  String get appSettings_showOnlineLinks => 'Vis forbindelser fra nettkartet';

  @override
  String get appSettings_showOnlineLinksSubtitle =>
      'Vis linjer mellom noder fra kartet på nettet';

  @override
  String get appSettings_useOnlineMapForPaths => 'Bruk nettkartet for ruter';

  @override
  String get appSettings_useOnlineMapForPathsSubtitle =>
      'Bruk posisjonene til repeatere fra kartet på nettet når rutene til meldinger tegnes opp';

  @override
  String get appSettings_timeFilter => 'Tidsfilter';

  @override
  String get appSettings_timeFilterShowAll => 'Vis alle noder';

  @override
  String appSettings_timeFilterShowLast(int hours) {
    return 'Vis noder fra de siste $hours timene';
  }

  @override
  String get appSettings_mapTimeFilter => 'Tidsfilter for kartet';

  @override
  String get appSettings_showNodesDiscoveredWithin =>
      'Vis noder funnet innenfor:';

  @override
  String get appSettings_allTime => 'All tid';

  @override
  String get appSettings_lastHour => 'Siste time';

  @override
  String get appSettings_last6Hours => 'Siste 6 timer';

  @override
  String get appSettings_last24Hours => 'Siste 24 timer';

  @override
  String get appSettings_lastWeek => 'Siste uke';

  @override
  String get appSettings_rasterTileSource => 'Kilde for kartfliser';

  @override
  String get appSettings_stadiaEndpoint => 'Stadia-adresse';

  @override
  String get appSettings_stadiaApiKey => 'Stadia API-nøkkel';

  @override
  String get appSettings_stadiaApiKeyRequired =>
      'Kreves for å bruke Stadia Maps';

  @override
  String appSettings_stadiaApiKeyConfigured(String maskedKey) {
    return 'Satt opp: $maskedKey';
  }

  @override
  String get appSettings_stadiaApiKeyDialogDescription =>
      'Skriv inn API-nøkkelen din for Stadia Maps. Appen bruker den når den henter kartfliser.';

  @override
  String get appSettings_offlineMapCache => 'Kart for bruk uten nett';

  @override
  String get appSettings_unitsTitle => 'Enheter';

  @override
  String get appSettings_unitsMetric => 'Metrisk (m / km)';

  @override
  String get appSettings_unitsImperial => 'Imperisk (ft / mi)';

  @override
  String get appSettings_noAreaSelected => 'Ikke noe område valgt';

  @override
  String appSettings_areaSelectedZoom(int minZoom, int maxZoom) {
    return 'Område valgt (zoom $minZoom-$maxZoom)';
  }

  @override
  String get appSettings_debugCard => 'Feilsøking';

  @override
  String get appSettings_appDebugLogging => 'Feilsøkingslogg for appen';

  @override
  String get appSettings_appDebugLoggingSubtitle =>
      'Logg feilsøkingsmeldinger fra appen for å finne feil';

  @override
  String get appSettings_appDebugLoggingEnabled =>
      'Feilsøkingsloggen for appen er på';

  @override
  String get appSettings_appDebugLoggingDisabled =>
      'Feilsøkingsloggen for appen er av';

  @override
  String get contacts_title => 'Kontakter';

  @override
  String get contacts_noContacts => 'Ingen kontakter ennå';

  @override
  String get contacts_contactsWillAppear =>
      'Kontakter dukker opp når enheter sender advert';

  @override
  String get contacts_unread => 'Uleste';

  @override
  String get contacts_searchContactsNoNumber => 'Søk i kontakter...';

  @override
  String contacts_searchContacts(int number, String str) {
    return 'Søk i $number$str kontakter...';
  }

  @override
  String contacts_searchFavorites(int number, String str) {
    return 'Søk i $number$str favoritter...';
  }

  @override
  String contacts_searchUsers(int number, String str) {
    return 'Søk i $number$str brukere...';
  }

  @override
  String contacts_searchRepeaters(int number, String str) {
    return 'Søk i $number$str repeatere...';
  }

  @override
  String contacts_searchRoomServers(int number, String str) {
    return 'Søk i $number$str room servere...';
  }

  @override
  String get contacts_noUnreadContacts =>
      'Ingen kontakter med uleste meldinger';

  @override
  String get contacts_noContactsFound => 'Fant ingen kontakter eller grupper';

  @override
  String get contacts_storageFull =>
      'Kontaktlageret på noden er fullt. Nye noder kan ikke legges til før kontakter er fjernet.';

  @override
  String get contacts_deleteContact => 'Slett kontakt';

  @override
  String contacts_removeConfirm(String contactName) {
    return 'Fjerne $contactName fra kontaktene?';
  }

  @override
  String get contacts_removeFromContacts => 'Fjern fra kontaktene';

  @override
  String contacts_removeFromContactsConfirm(String contactName) {
    return '$contactName flyttes til Oppdagede kontakter. Samtalehistorikken slettes.';
  }

  @override
  String get contacts_keepChatHistory => 'Behold samtalehistorikken';

  @override
  String get contacts_remove => 'Fjern';

  @override
  String get contacts_removeAutoAddNote =>
      'Radioen din legger til denne kontakttypen automatisk, så den kommer tilbake neste gang den sender advert. Slå av automatisk tillegging i Kontaktinnstillinger for at den skal holde seg borte.';

  @override
  String get contacts_removeFailed =>
      'Radioen bekreftet ikke fjerningen. Kontakten ble ikke fjernet.';

  @override
  String contacts_discoveredNearby(int count) {
    return 'Oppdaget i nærheten ($count)';
  }

  @override
  String get contacts_noContactsDiscoveredHint =>
      'Noder som radioen din hører, men ikke har lagt til ennå, står i Oppdagede kontakter';

  @override
  String get contacts_manageRepeater => 'Administrer repeater';

  @override
  String get contacts_manageRoom => 'Administrer room server';

  @override
  String get contacts_roomLogin => 'Innlogging på room server';

  @override
  String get contacts_openChat => 'Åpne samtalen';

  @override
  String get contacts_editGroup => 'Rediger gruppe';

  @override
  String get contacts_deleteGroup => 'Slett gruppe';

  @override
  String contacts_deleteGroupConfirm(String groupName) {
    return 'Fjerne «$groupName»?';
  }

  @override
  String get contacts_newGroup => 'Ny gruppe';

  @override
  String get contacts_moreOptions => 'Flere valg';

  @override
  String get contacts_searchOpen => 'Søk i kontakter';

  @override
  String get contacts_searchClose => 'Lukk søket';

  @override
  String get contacts_groupName => 'Gruppenavn';

  @override
  String get contacts_groupNameRequired => 'Gruppenavnet må fylles inn';

  @override
  String get contacts_groupNameReserved => 'Dette gruppenavnet er reservert';

  @override
  String contacts_groupAlreadyExists(String name) {
    return 'Gruppen «$name» finnes allerede';
  }

  @override
  String get contacts_filterContacts => 'Filtrer kontakter...';

  @override
  String get contacts_noContactsMatchFilter =>
      'Ingen kontakter passer med filteret';

  @override
  String get contacts_noMembers => 'Ingen medlemmer';

  @override
  String contacts_groupCurrentMembers(int count) {
    return 'Nåværende medlemmer ($count)';
  }

  @override
  String get contacts_groupAddContacts => 'Legg til kontakter';

  @override
  String contacts_groupRemoveMember(String name) {
    return 'Fjern $name fra gruppen';
  }

  @override
  String contacts_groupAddMember(String name) {
    return 'Legg $name til i gruppen';
  }

  @override
  String get contacts_lastSeenNow => 'nylig';

  @override
  String get contacts_lastSeenNever => 'ikke hørt ennå';

  @override
  String contacts_lastSeenMinsAgo(int minutes) {
    return '~ $minutes min';
  }

  @override
  String get contacts_lastSeenHourAgo => '~ 1 time';

  @override
  String contacts_lastSeenHoursAgo(int hours) {
    return '~ $hours timer';
  }

  @override
  String get contacts_lastSeenDayAgo => '~ 1 døgn';

  @override
  String contacts_lastSeenDaysAgo(int days) {
    return '~ $days døgn';
  }

  @override
  String get contact_info => 'Kontaktinfo';

  @override
  String get contact_settings => 'Kontaktinnstillinger';

  @override
  String get contact_telemetry => 'Telemetri';

  @override
  String get contact_lastSeen => 'Sist sett';

  @override
  String get contact_clearChat => 'Tøm samtalen';

  @override
  String get contact_teleBase => 'Grunnleggende telemetri';

  @override
  String get contact_teleBaseSubtitle =>
      'Tillat deling av batterinivå og grunnleggende telemetri';

  @override
  String get contact_teleLoc => 'Telemetri for posisjon';

  @override
  String get contact_teleLocSubtitle => 'Tillat deling av posisjonsdata';

  @override
  String get contact_teleEnv => 'Telemetri for miljø';

  @override
  String get contact_teleEnvSubtitle =>
      'Tillat deling av data fra miljøsensorer';

  @override
  String get channels_title => 'Kanaler';

  @override
  String get channels_noChannelsConfigured => 'Ingen kanaler er satt opp';

  @override
  String get channels_addPublicChannel => 'Legg til Public-kanalen';

  @override
  String get channels_searchChannels => 'Søk i kanaler...';

  @override
  String get channels_noChannelsFound => 'Fant ingen kanaler';

  @override
  String channels_channelIndex(int index) {
    return 'Kanal $index';
  }

  @override
  String get channels_public => 'Offentlig';

  @override
  String channels_via(String path) {
    return 'via $path';
  }

  @override
  String get channels_private => 'Privat';

  @override
  String get channels_hashtag => 'Hashtag';

  @override
  String get channels_addSectionJoin => 'Bli med i en som finnes';

  @override
  String get channels_addSectionCreate => 'Lag en ny';

  @override
  String get channels_dragToReorder => 'Dra for å endre rekkefølgen';

  @override
  String get channels_editChannel => 'Rediger kanal';

  @override
  String get channels_notificationSettings => 'Varslingsinnstillinger';

  @override
  String get channels_notifyAll => 'Alle meldinger';

  @override
  String get channels_notifyMentionsOnly => 'Bare når jeg blir nevnt';

  @override
  String get channels_notifyNone => 'Dempet';

  @override
  String channels_notificationModeTooltip(String mode) {
    return 'Varsler: $mode';
  }

  @override
  String get channels_muteChannel => 'Demp kanalen';

  @override
  String get channels_unmuteChannel => 'Opphev demping av kanalen';

  @override
  String get channels_markRead => 'Merk som lest';

  @override
  String get channels_markedRead => 'Kanalen er merket som lest';

  @override
  String get channels_markAllRead => 'Merk alle som lest';

  @override
  String get channels_markAllReadConfirm =>
      'Merke alle kanaler som lest? Dette kan ikke angres.';

  @override
  String get channels_deleteChannel => 'Slett kanal';

  @override
  String channels_deleteChannelConfirm(String name) {
    return 'Slette «$name»? Dette kan ikke angres.';
  }

  @override
  String channels_channelDeleteFailed(String name) {
    return 'Kunne ikke slette kanalen «$name»';
  }

  @override
  String channels_channelDeleted(String name) {
    return 'Kanalen «$name» er slettet';
  }

  @override
  String get channels_addChannel => 'Legg til kanal';

  @override
  String get channels_channelIndexLabel => 'Kanalnummer';

  @override
  String get channels_channelName => 'Kanalnavn';

  @override
  String get channels_usePublicChannel => 'Bruk Public-kanalen';

  @override
  String get channels_standardPublicPsk => 'Standard offentlig PSK';

  @override
  String get channels_pskHex => 'PSK (heks)';

  @override
  String get channels_generateRandomPsk => 'Lag tilfeldig PSK';

  @override
  String get channels_enterChannelName => 'Skriv inn et kanalnavn';

  @override
  String get channels_pskMustBe32Hex => 'PSK må være 32 heksadesimale tegn';

  @override
  String channels_channelAdded(String name) {
    return 'Kanalen «$name» er lagt til';
  }

  @override
  String channels_editChannelTitle(int index) {
    return 'Rediger kanal $index';
  }

  @override
  String get channels_cyr2latSettingsHeading => 'Cyr2Lat-oppsett';

  @override
  String get channels_cyr2latSettingsSubheading => 'Liste over erstatninger';

  @override
  String get channels_cyr2latSettingsDscr =>
      'Rediger JSON-oppsettet for erstatning av tegn';

  @override
  String get channels_cyr2latSettingsDialogHint => 'JSON-tabell for erstatning';

  @override
  String channels_cyr2latSettingsDialogWrongJSON(Object error) {
    return 'Ugyldig JSON: $error';
  }

  @override
  String channels_channelUpdated(String name) {
    return 'Kanalen «$name» er oppdatert';
  }

  @override
  String get settings_cyr2latProfileAdd => 'Legg til Cyr2Lat-profil';

  @override
  String get settings_cyr2latProfileName => 'Profilnavn';

  @override
  String get settings_cyr2latProfileNameEmpty =>
      'Profilnavnet kan ikke være tomt';

  @override
  String get settings_cyr2latProfileAdded => 'Profilen er lagt til';

  @override
  String get settings_cyr2latProfileUpdated => 'Profilen er oppdatert';

  @override
  String get settings_cyr2latProfileEdit => 'Rediger Cyr2Lat-profil';

  @override
  String get settings_cyr2latProfileDelete => 'Slett Cyr2Lat-profil';

  @override
  String get settings_cyr2latProfileDeleted => 'Profilen er slettet';

  @override
  String settings_cyr2latProfileDeleteDscr(String name) {
    return 'Er du sikker på at du vil slette profilen «$name»?';
  }

  @override
  String get channels_publicChannelAdded => 'Public-kanalen er lagt til';

  @override
  String get channels_noFreeSlots => 'Alle kanalplassene er i bruk';

  @override
  String get channels_sortBy => 'Sorter etter';

  @override
  String get channels_sortManual => 'Manuelt';

  @override
  String get channels_sortAZ => 'A–Å';

  @override
  String get channels_sortLatestMessages => 'Siste meldinger';

  @override
  String get channels_sortUnread => 'Uleste';

  @override
  String get channels_createPrivateChannel => 'Lag en privat kanal';

  @override
  String get channels_createPrivateChannelDesc =>
      'Sikret med en hemmelig nøkkel.';

  @override
  String get channels_joinPrivateChannel => 'Bli med i en privat kanal';

  @override
  String get channels_joinPrivateChannelDesc =>
      'Skriv inn en hemmelig nøkkel selv.';

  @override
  String get channels_joinPublicChannel => 'Bli med i Public-kanalen';

  @override
  String get channels_joinPublicChannelDesc =>
      'Alle kan bli med i denne kanalen.';

  @override
  String get channels_joinHashtagChannel => 'Bli med i en hashtag-kanal';

  @override
  String get channels_joinHashtagChannelDesc =>
      'Alle kan bli med i hashtag-kanaler.';

  @override
  String get channels_scanQrCode => 'Skann en QR-kode';

  @override
  String get channels_scanQrCodeComingSoon => 'Kommer snart';

  @override
  String get channels_scanQrCodeDesc =>
      'Bli med i en kanal eller et fellesskap fra QR-koden.';

  @override
  String get channels_scanQrInstructions =>
      'Pek kameraet mot QR-koden til en kanal eller et fellesskap';

  @override
  String get channels_invalidQrCode =>
      'Ikke en QR-kode for en MeshCore-kanal eller et fellesskap';

  @override
  String get channels_qrAddFailed =>
      'Kunne ikke legge til kanalen eller bli med i fellesskapet';

  @override
  String get channels_joinChannelTitle => 'Bli med i kanal';

  @override
  String channels_joinChannelConfirm(String name) {
    return 'Legge til «$name» på radioen din?';
  }

  @override
  String channels_alreadyOnRadio(String name) {
    return '«$name» er allerede på radioen din';
  }

  @override
  String get channels_enterHashtag => 'Skriv inn hashtag';

  @override
  String get channels_hashtagHint => 'f.eks. #turlag';

  @override
  String channels_regionSetTo(String region) {
    return 'Region: $region';
  }

  @override
  String get channels_regionNotSet => 'Region: ingen';

  @override
  String get channels_regionSelect_Title => 'Velg en region';

  @override
  String get channels_clearRegion => 'Fjern region';

  @override
  String get channels_regionDefaultSuffix => '(standard)';

  @override
  String get channels_regionRadioDefaultSuffix => '(radioens standard)';

  @override
  String channels_regionRadioDefaultApplies(String region) {
    return 'Denne radioen sender flood uten region i standardregionen sin: $region.';
  }

  @override
  String get channels_regionSelectExplanation =>
      'Flood-meldinger i denne kanalen sendes bare videre av repeatere i den valgte regionen.';

  @override
  String get channels_regionEmpty => 'Ingen regioner ennå.';

  @override
  String get channels_manageRegions => 'Administrer regioner';

  @override
  String get chat_noMessages => 'Ingen meldinger ennå';

  @override
  String get chatSearch_tooltip => 'Søk i meldinger';

  @override
  String get chatSearch_hint => 'Søk i meldinger';

  @override
  String get chatSearch_close => 'Lukk søket';

  @override
  String chatSearch_resultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count treff',
      one: '1 treff',
    );
    return '$_temp0';
  }

  @override
  String get chatSearch_noResults => 'Ingen meldinger passer';

  @override
  String get chatSearch_noResultsHint =>
      'Prøv et annet ord, eller sjekk stavemåten';

  @override
  String get chatSearch_jumpFailed => 'Fant ikke meldingen i samtalen';

  @override
  String get chat_sendMessage => 'Send melding';

  @override
  String chat_sendMessageTo(String contactName) {
    return 'Send en melding til $contactName';
  }

  @override
  String get chat_sendMessageToStart => 'Send en melding for å komme i gang';

  @override
  String get chat_originalMessageNotFound =>
      'Fant ikke den opprinnelige meldingen';

  @override
  String chat_replyingTo(String name) {
    return 'Svarer $name';
  }

  @override
  String chat_replyTo(String name) {
    return 'Svar $name';
  }

  @override
  String get chat_location => 'Posisjon';

  @override
  String get chat_typeMessage => 'Skriv en melding...';

  @override
  String get chat_futureTimestampWarning =>
      'Tidspunktet for denne meldingen er fram i tid, så klokka til avsenderen kan gå feil. Den vises i rekkefølgen den kom inn.';

  @override
  String chat_messageTooLong(int maxBytes) {
    return 'Meldingen er for lang (maks $maxBytes byte).';
  }

  @override
  String get chat_messageCopied => 'Meldingen er kopiert';

  @override
  String get chat_messageDeleted => 'Meldingen er slettet';

  @override
  String get chat_bookmark => 'Bokmerke';

  @override
  String get chat_removeBookmark => 'Fjern bokmerke';

  @override
  String get chat_showBookmarks => 'Vis bokmerker';

  @override
  String get bookmarks_title => 'Bokmerker';

  @override
  String get bookmarks_empty => 'Ingen meldinger med bokmerke';

  @override
  String get bookmarks_channel => 'Kanal';

  @override
  String get bookmarks_contact => 'Kontakt';

  @override
  String get bookmarks_remove => 'Fjern bokmerke';

  @override
  String get bookmarks_removeConfirmTitle => 'Fjern bokmerke';

  @override
  String get bookmarks_removeConfirmMessage =>
      'Fjerne denne meldingen fra bokmerkene?';

  @override
  String get bookmarks_removeSelectedConfirmTitle => 'Fjern bokmerker';

  @override
  String bookmarks_removeSelectedConfirmMessage(int count) {
    return 'Fjerne $count meldinger fra bokmerkene?';
  }

  @override
  String get chat_selectMessages => 'Velg meldinger';

  @override
  String chat_selectedCount(int count) {
    return '$count valgt';
  }

  @override
  String get chat_selectAll => 'Velg alle';

  @override
  String get chat_clearSelection => 'Fjern valget';

  @override
  String get chat_deleteSelectedTitle => 'Slette meldinger?';

  @override
  String chat_deleteSelectedConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Slette $count meldinger fra denne enheten?',
      one: 'Slette 1 melding fra denne enheten?',
    );
    return '$_temp0';
  }

  @override
  String chat_messagesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meldinger slettet',
      one: '1 melding slettet',
    );
    return '$_temp0';
  }

  @override
  String messageFilter_markedSpamCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meldinger merket som spam',
      one: '1 melding merket som spam',
    );
    return '$_temp0';
  }

  @override
  String messageFilter_markedNotSpamCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meldinger merket som ikke spam',
      one: '1 melding merket som ikke spam',
    );
    return '$_temp0';
  }

  @override
  String get chat_retryingMessage => 'Prøver meldingen på nytt';

  @override
  String chat_retryCount(int current, int max) {
    return 'Forsøk $current/$max';
  }

  @override
  String get chat_selectSendAction => 'Velg hva du vil sende';

  @override
  String get chat_sendGif => 'Send GIF';

  @override
  String get chat_shareMyLocation => 'Del posisjonen min';

  @override
  String get chat_noRadioLocation => 'Radioen din har ingen posisjon';

  @override
  String get chat_removeGif => 'Fjern GIF';

  @override
  String get chat_cancelReply => 'Avbryt svaret';

  @override
  String get chat_sendImageLora => 'Send bilde med lav oppløsning over radio';

  @override
  String get chat_sendImageIpfs => 'Send bilde eller fil via IPFS';

  @override
  String chat_ipfsUploadFailed(String error) {
    return 'Opplasting til IPFS mislyktes: $error';
  }

  @override
  String get chat_ipfsUploadNotConfigured =>
      'Sett opp en IPFS-tjeneste for opplasting i Appinnstillinger først.';

  @override
  String get chat_ipfsSelectedFileEmpty => 'Den valgte fila er tom.';

  @override
  String get chat_ipfsEndpointInvalid =>
      'Adressen for opplasting til IPFS må være en hel http://- eller https://-adresse. Sjekk den i Appinnstillinger.';

  @override
  String get chat_ipfsPinataTokenMissing =>
      'Pinata trenger en API-nøkkel eller JWT. Legg den inn i Appinnstillinger.';

  @override
  String get chat_ipfsFilebaseTokenMissing =>
      'Filebase trenger en API-token. Legg den inn i Appinnstillinger.';

  @override
  String get chat_ipfsKuboPathInvalid =>
      'Adressen for opplasting til Kubo må slutte på /api/v0/add. Sjekk den i Appinnstillinger.';

  @override
  String get chat_ipfsLinkNoRoom =>
      'Det er ikke plass til bildelenken. Gjør meldingen kortere og prøv igjen.';

  @override
  String get chat_ipfsLinkOverLimit =>
      'Bildelenken er lagt til, men meldingen er nå for lang. Gjør den kortere før du sender.';

  @override
  String get chat_imagePickFailed => 'Kunne ikke åpne bildet';

  @override
  String get chat_receivedGif => 'Mottok en GIF';

  @override
  String get chat_reply => 'Svar';

  @override
  String get chat_resend => 'Send på nytt';

  @override
  String get chat_resendSelectedTitle => 'Sende meldingene på nytt?';

  @override
  String chat_resendSelectedConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Sende $count valgte utgående meldinger på nytt til denne kontakten?',
      one: 'Sende 1 valgt utgående melding på nytt til denne kontakten?',
    );
    return '$_temp0';
  }

  @override
  String get chat_addReaction => 'Legg til reaksjon';

  @override
  String get chat_me => 'Meg';

  @override
  String get reaction_report => 'Emoji-reaksjoner';

  @override
  String get emojiCategorySmileys => 'Smilefjes';

  @override
  String get emojiCategoryGestures => 'Gester';

  @override
  String get emojiCategoryHearts => 'Hjerter';

  @override
  String get emojiCategoryObjects => 'Ting';

  @override
  String get gifPicker_title => 'Velg en GIF';

  @override
  String get gifPicker_searchHint => 'Søk etter GIF-er...';

  @override
  String get gifPicker_poweredBy => 'Levert av GIPHY';

  @override
  String get gifPicker_noGifsFound => 'Fant ingen GIF-er';

  @override
  String get gifPicker_failedLoad => 'Kunne ikke laste GIF-er';

  @override
  String get gifPicker_failedSearch => 'Kunne ikke søke etter GIF-er';

  @override
  String get gifPicker_noInternet => 'Ingen internettilkobling';

  @override
  String get debugLog_appTitle => 'Feilsøkingslogg for appen';

  @override
  String get debugLog_bleTitle => 'Feilsøkingslogg for BLE';

  @override
  String get debugLog_copyLog => 'Kopier loggen';

  @override
  String get debugLog_clearLog => 'Tøm loggen';

  @override
  String get debugLog_copied => 'Feilsøkingsloggen er kopiert';

  @override
  String get debugLog_bleCopied => 'BLE-loggen er kopiert';

  @override
  String get debugLog_noEntries => 'Ingen feilsøkingslogger ennå';

  @override
  String get debugLog_enableInSettings =>
      'Slå på feilsøkingslogg for appen i innstillingene';

  @override
  String get debugLog_frames => 'Rammer';

  @override
  String get debugLog_rawLogRx => 'Rå logg RX';

  @override
  String get debugLog_noBleActivity => 'Ingen BLE-aktivitet ennå';

  @override
  String debugFrame_length(int count) {
    return 'Rammelengde: $count byte';
  }

  @override
  String debugFrame_command(String value) {
    return 'Kommando: 0x$value';
  }

  @override
  String get debugFrame_textMessageHeader => 'Ramme for tekstmelding:';

  @override
  String debugFrame_destinationPubKey(String pubKey) {
    return '- Mottakers offentlige nøkkel: $pubKey';
  }

  @override
  String debugFrame_timestamp(int timestamp) {
    return '- Tidsstempel: $timestamp';
  }

  @override
  String debugFrame_flags(String value) {
    return '- Flagg: 0x$value';
  }

  @override
  String debugFrame_textType(int type, String label) {
    return '- Teksttype: $type ($label)';
  }

  @override
  String get debugFrame_textTypeCli => 'CLI';

  @override
  String get debugFrame_textTypePlain => 'Vanlig';

  @override
  String debugFrame_text(String text) {
    return '- Tekst: \"$text\"';
  }

  @override
  String get debugFrame_hexDump => 'Heksdump:';

  @override
  String chat_hopsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hopp',
      one: 'hopp',
    );
    return '$count $_temp0';
  }

  @override
  String get chat_removePath => 'Fjern rute';

  @override
  String get chat_noPathHistoryYet =>
      'Ingen rutehistorikk ennå.\nSend en melding for å finne ruter.';

  @override
  String get chat_pathCleared =>
      'Ruten er fjernet. Neste melding finner ruten på nytt.';

  @override
  String get chat_fullPath => 'Hele ruten';

  @override
  String get routing_title => 'Ruting';

  @override
  String get routing_modeAuto => 'Automatisk';

  @override
  String get routing_modeFlood => 'Flood';

  @override
  String get routing_modeManual => 'Manuell';

  @override
  String get routing_modeDirect => 'Direkte';

  @override
  String get routing_modeAutoHint =>
      'Velger den beste kjente ruten automatisk, og bruker flood når ingen er kjent.';

  @override
  String get routing_modeFloodHint =>
      'Sendes gjennom alle repeatere. Sikrest, men bruker mer sendetid.';

  @override
  String get routing_modeManualHint =>
      'Sender alltid langs nøyaktig den ruten du har satt.';

  @override
  String get routing_modeDirectHint =>
      'Sender alltid rett til denne kontakten uten hopp gjennom repeatere. Bruk det når kontakten er innenfor radiorekkevidde.';

  @override
  String get routing_currentRoute => 'Nåværende rute';

  @override
  String get routing_directNoHops => 'Direkte, uten hopp gjennom repeatere';

  @override
  String get routing_noPathYet =>
      'Ingen rute ennå. Neste melding sendes som flood til en rute er funnet.';

  @override
  String get routing_floodBroadcast => 'Sendes gjennom alle repeatere';

  @override
  String get routing_editPath => 'Rediger ruten';

  @override
  String get routing_forgetPath => 'Glem ruten';

  @override
  String get routing_knownPaths => 'Kjente ruter';

  @override
  String get routing_knownPathsHint => 'Trykk på en rute for å bytte til den.';

  @override
  String get routing_inUse => 'I bruk';

  @override
  String get routing_qualityStrong => 'Sterkt første hopp';

  @override
  String get routing_qualityGood => 'Godt første hopp';

  @override
  String get routing_qualityFair => 'Brukbart første hopp';

  @override
  String get routing_qualityWorked => 'Har levert';

  @override
  String get routing_qualityFlood => 'Hørt via flood';

  @override
  String get routing_qualityUntested => 'Ikke testet';

  @override
  String routing_lastWorked(String when) {
    return 'virket $when';
  }

  @override
  String get routing_neverWorked => 'aldri bekreftet';

  @override
  String routing_deliveryCounts(int successes, int failures) {
    return '$successes levert, $failures mislyktes';
  }

  @override
  String get routing_floodDelivery => 'Levering med flood';

  @override
  String get pathEditor_title => 'Bygg rute';

  @override
  String pathEditor_hopCounter(int count) {
    return '$count av 64 hopp';
  }

  @override
  String get pathEditor_noHops =>
      'Ingen hopp ennå. Trykk på repeatere nedenfor for å legge dem til i rekkefølge, eller lagre uten hopp for å sende direkte.';

  @override
  String get pathEditor_addHops => 'Legg til hopp i rekkefølge';

  @override
  String get pathEditor_searchRepeaters => 'Søk etter navn eller hash';

  @override
  String get pathEditor_advancedHex => 'Avansert: rå rute i heks';

  @override
  String get pathEditor_hexLabel => 'Prefikser i heks';

  @override
  String pathEditor_hexHelper(int count) {
    return '$count heksadesimale tegn per hopp, skilt med komma';
  }

  @override
  String pathEditor_invalidTokens(String tokens) {
    return 'Ugyldig: $tokens';
  }

  @override
  String get pathEditor_tooManyHops => 'Maks 64 hopp';

  @override
  String get pathEditor_usePath => 'Bruk denne ruten';

  @override
  String get pathEditor_removeHop => 'Fjern hopp';

  @override
  String get pathEditor_unknownHop => 'Ukjent repeater';

  @override
  String get chat_pathSavedLocally =>
      'Lagret lokalt. Koble til for å synkronisere.';

  @override
  String get chat_pathDeviceConfirmed => 'Bekreftet av enheten.';

  @override
  String get chat_pathDeviceNotConfirmed => 'Ikke bekreftet av enheten ennå.';

  @override
  String get chat_type => 'Type';

  @override
  String get chat_path => 'Rute';

  @override
  String get chat_viewPathOnMap => 'Vis ruten på kartet';

  @override
  String get chat_publicKey => 'Offentlig nøkkel';

  @override
  String get chat_floodForced => 'Flood (tvunget)';

  @override
  String get chat_directForced => 'Direkte (tvunget)';

  @override
  String chat_hopsForced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hopp',
      one: 'hopp',
    );
    return '$count $_temp0 (tvunget)';
  }

  @override
  String get chat_floodAuto => 'Flood (automatisk)';

  @override
  String get chat_direct => 'Direkte';

  @override
  String get chat_poiShared => 'Interessepunkt delt';

  @override
  String get contactShare_headerOutgoing => 'Du delte en kontakt';

  @override
  String get contactShare_headerIncoming => 'Delte en kontakt';

  @override
  String get contactShare_add => 'Legg til kontakt';

  @override
  String get contactShare_adding => 'Legger til kontakt...';

  @override
  String get contactShare_saved => 'Lagret';

  @override
  String get contactShare_addAgain => 'Legg til igjen';

  @override
  String get contactShare_isYou => 'Dette er deg';

  @override
  String get contactShare_shareAction => 'Del kontakt';

  @override
  String get contactShare_pickerTitle => 'Del en kontakt';

  @override
  String get contactShare_myContact => 'Min kontakt';

  @override
  String get contactShare_searchHint => 'Søk i kontakter';

  @override
  String get contactShare_noContacts => 'Fant ingen kontakter';

  @override
  String contactShare_preview(String name) {
    return 'Delt kontakt: $name';
  }

  @override
  String contactShare_notification(String name) {
    return 'Delte en kontakt: $name';
  }

  @override
  String chat_unread(int count) {
    return 'Uleste: $count';
  }

  @override
  String get chat_markAsUnread => 'Merk som ulest';

  @override
  String get chat_newMessages => 'Nye meldinger';

  @override
  String get chat_today => 'I dag';

  @override
  String get chat_yesterday => 'I går';

  @override
  String get chat_openLink => 'Åpne lenken?';

  @override
  String get chat_openLinkConfirmation => 'Vil du åpne lenken i nettleseren?';

  @override
  String get chat_open => 'Åpne';

  @override
  String chat_couldNotOpenLink(String url) {
    return 'Kunne ikke åpne lenken: $url';
  }

  @override
  String get chat_invalidLink => 'Ugyldig lenke';

  @override
  String get map_title => 'Nodekart';

  @override
  String get map_searchHint => 'Søk etter nodenavn eller ID';

  @override
  String get map_activity => 'Aktivitet';

  @override
  String get map_online => 'Aktiv';

  @override
  String get map_recent => 'Nylig';

  @override
  String get map_stale => 'Gammel';

  @override
  String get map_visible => 'Synlig';

  @override
  String get map_hidden => 'Skjult';

  @override
  String get map_centerOnNode => 'Sentrer på noden';

  @override
  String get map_centerOnMe => 'Sentrer på posisjonen min';

  @override
  String get map_details => 'Detaljer';

  @override
  String map_contactRemoved(String name) {
    return '$name er fjernet fra kontaktene';
  }

  @override
  String get map_noGps => 'Ingen GPS';

  @override
  String get map_noResults => 'Ingen noder passer';

  @override
  String get map_lineOfSight => 'Siktlinje';

  @override
  String get map_losScreenTitle => 'Siktlinje';

  @override
  String get map_noNodesWithLocation => 'Ingen noder med posisjon';

  @override
  String get map_noNodesLocationHint =>
      'Ingen noder med nylig posisjon. Utvid tidsfilteret, eller sett din egen posisjon i Innstillinger.';

  @override
  String get map_nodesNeedGps =>
      'Noder må dele GPS-koordinatene sine\nfor å vises på kartet';

  @override
  String map_nodesCount(int count) {
    return 'Noder: $count';
  }

  @override
  String map_pinsCount(int count) {
    return 'Nåler: $count';
  }

  @override
  String get map_chat => 'Samtale';

  @override
  String get map_repeater => 'Repeater';

  @override
  String get map_room => 'Room';

  @override
  String get map_sensor => 'Sensor';

  @override
  String get map_pinDm => 'Nål (direkte)';

  @override
  String get map_pinPrivate => 'Nål (privat)';

  @override
  String get map_pinPublic => 'Nål (offentlig)';

  @override
  String get map_lastSeen => 'Sist sett';

  @override
  String get map_from => 'Fra';

  @override
  String get map_source => 'Kilde';

  @override
  String get map_flags => 'Flagg';

  @override
  String get map_type => 'Type';

  @override
  String get map_path => 'Rute';

  @override
  String get map_location => 'Posisjon';

  @override
  String get map_estLocation => 'Anslått posisjon';

  @override
  String get map_publicKey => 'Offentlig nøkkel';

  @override
  String get map_publicKeyPrefixHint => 'f.eks. ab12';

  @override
  String get map_shareMarkerHere => 'Del markør her';

  @override
  String get map_setAsMyLocation => 'Sett som posisjonen min';

  @override
  String get map_pinLabel => 'Navn på nål';

  @override
  String get map_label => 'Navn';

  @override
  String get map_labelUpdateHint =>
      'Bruker du samme navn som før, oppdateres markøren for mottakere med MeshCore Open.';

  @override
  String get map_pointOfInterest => 'Interessepunkt';

  @override
  String get map_sendToContact => 'Send til kontakt';

  @override
  String get map_sendToChannel => 'Send til kanal';

  @override
  String get map_noChannelsAvailable => 'Ingen kanaler tilgjengelig';

  @override
  String get map_publicLocationShare => 'Offentlig deling av posisjon';

  @override
  String map_publicLocationShareConfirm(String channelLabel) {
    return 'Du er i ferd med å dele en posisjon i $channelLabel. Kanalen er offentlig, og alle med PSK-en kan se den.';
  }

  @override
  String get map_connectToShareMarkers =>
      'Koble til en enhet for å dele markører';

  @override
  String get map_filterNodes => 'Filtrer noder';

  @override
  String get map_nodeTypes => 'Nodetyper';

  @override
  String get map_chatNodes => 'Samtalenoder';

  @override
  String get map_repeaters => 'Repeatere';

  @override
  String get map_otherNodes => 'Andre noder';

  @override
  String get map_showOnlineLinks => 'Vis forbindelser fra nettkartet';

  @override
  String get map_showOverlaps => 'Overlappende repeaternøkler';

  @override
  String get map_keyPrefix => 'Nøkkelprefiks';

  @override
  String get map_filterByKeyPrefix => 'Filtrer på nøkkelprefiks';

  @override
  String get map_publicKeyPrefix => 'Prefiks av offentlig nøkkel';

  @override
  String get map_markers => 'Markører';

  @override
  String get map_showSharedMarkers => 'Vis delte markører';

  @override
  String get map_showGuessedLocations => 'Vis anslåtte nodeposisjoner';

  @override
  String get map_clusterNodes => 'Grupper noder som er nær hverandre';

  @override
  String get map_groupChip => 'Gruppe';

  @override
  String get map_clusterNodesSubtitle =>
      'Når kartet er zoomet ut, vises noder nær hverandre som én sirkel med tall';

  @override
  String get map_showDiscoveryContacts => 'Vis oppdagede kontakter';

  @override
  String get map_guessedLocation => 'Anslått posisjon';

  @override
  String get map_lastSeenTime => 'Sist sett';

  @override
  String get map_sharedPin => 'Delt nål';

  @override
  String get map_sharedAt => 'Delt';

  @override
  String get map_joinRoom => 'Bli med i rommet';

  @override
  String get map_manageRepeater => 'Administrer repeater';

  @override
  String get map_manageServer => 'Administrer server';

  @override
  String get map_tapToAdd => 'Trykk på noder for å legge dem til i ruten.';

  @override
  String get map_runTrace => 'Kjør rutesporing';

  @override
  String get map_runTraceWithReturnPath => 'Kom tilbake samme vei.';

  @override
  String get map_removeLast => 'Fjern siste';

  @override
  String get map_pathTraceCancelled => 'Rutesporingen er avbrutt.';

  @override
  String get map_pathTraceAddMoreHint =>
      'Trykk på flere noder for å legge til hopp, velg hvordan sporingen skal komme tilbake, og trykk så Kjør rutesporing.';

  @override
  String get map_pathTraceModeRoundTrip => 'Tur-retur';

  @override
  String get map_pathTraceModeRoundTripHint =>
      'Sporingen går ut gjennom disse hoppene og kommer tilbake samme vei.';

  @override
  String get map_pathTraceModeAsEntered => 'Slik den er lagt inn';

  @override
  String get map_pathTraceModeAsEnteredHint =>
      'Sporingen følger nøyaktig disse hoppene. Legg selv til hoppene tilbake til deg.';

  @override
  String get map_pathTraceViewLast => 'Se siste resultat';

  @override
  String get manualTrace_menuItem => 'Rutesporing med hasher';

  @override
  String get manualTrace_inputLabel => 'Hasher for repeatere';

  @override
  String manualTrace_helper(String example) {
    return 'Eksempel: $example. Skill med komma eller mellomrom.';
  }

  @override
  String manualTrace_previewTitle(int count) {
    return 'Hopp ($count)';
  }

  @override
  String get manualTrace_unknownNode => 'Ukjent node';

  @override
  String get manualTrace_enterHashes => 'Skriv inn hasher';

  @override
  String get manualTrace_run => 'Kjør rutesporing';

  @override
  String get manualTrace_notConnected =>
      'Koble til en radio for å kjøre sporing';

  @override
  String get manualTrace_errorInvalidHex =>
      'Bare heksadesimale tegn (0-9, A-F) er tillatt';

  @override
  String get manualTrace_errorOddLength =>
      'Hver hash må ha et partall heksadesimale tegn, som passer med hoppstørrelsen';

  @override
  String get manualTrace_errorMixedWidths => 'Alle hashene må være like lange';

  @override
  String get manualTrace_errorUnsupportedWidth =>
      'Hasher må være 1, 2 eller 3 byte (2, 4 eller 6 heksadesimale tegn)';

  @override
  String manualTrace_errorTooManyHops(int max) {
    return 'Ruten er for lang (maks $max byte)';
  }

  @override
  String get manualTrace_errorTraceTooLong =>
      'For mange hopp til å spore i én forespørsel. Fjern noen hopp, eller velg Slik den er lagt inn.';

  @override
  String get mapCache_title => 'Kart for bruk uten nett';

  @override
  String get mapCache_selectAreaFirst => 'Velg et område å lagre først';

  @override
  String get mapCache_noTilesToDownload =>
      'Ingen kartfliser å laste ned for dette området';

  @override
  String get mapCache_downloadTilesTitle => 'Last ned kartfliser';

  @override
  String mapCache_downloadTilesPrompt(int count) {
    return 'Laste ned $count kartfliser for bruk uten nett?';
  }

  @override
  String get mapCache_downloadAction => 'Last ned';

  @override
  String mapCache_cachedTiles(int count) {
    return 'Lagret $count kartfliser';
  }

  @override
  String mapCache_cachedTilesWithFailed(int downloaded, int failed) {
    return 'Lagret $downloaded kartfliser ($failed mislyktes)';
  }

  @override
  String get mapCache_clearOfflineCacheTitle => 'Tøm lagrede kart';

  @override
  String get mapCache_clearOfflineCachePrompt =>
      'Fjerne alle lagrede kartfliser?';

  @override
  String get mapCache_offlineCacheCleared => 'Lagrede kart er tømt';

  @override
  String get mapCache_noAreaSelected => 'Ikke noe område valgt';

  @override
  String get mapCache_cacheArea => 'Område å lagre';

  @override
  String get mapCache_useCurrentView => 'Bruk visningen nå';

  @override
  String get mapCache_zoomRange => 'Zoomområde';

  @override
  String mapCache_estimatedTiles(int count) {
    return 'Anslått antall fliser: $count';
  }

  @override
  String mapCache_downloadedTiles(int completed, int total) {
    return 'Lastet ned $completed / $total';
  }

  @override
  String get mapCache_downloadTilesButton => 'Last ned fliser';

  @override
  String get mapCache_clearCacheButton => 'Tøm lageret';

  @override
  String mapCache_failedDownloads(int count) {
    return 'Mislykkede nedlastinger: $count';
  }

  @override
  String get mapCache_cachedTilesLabel => 'Lagrede fliser';

  @override
  String get mapCache_cachedTileSummaryLabel => 'Oversikt over lagrede fliser';

  @override
  String mapCache_bulkDownloadDisabledForSource(String source) {
    return 'Massenedlasting for bruk uten nett er slått av for $source.';
  }

  @override
  String mapCache_bulkDownloadDisabledInConfig(String source) {
    return 'Massenedlasting for bruk uten nett er slått av for $source i oppsettet til appen.';
  }

  @override
  String mapCache_summarySource(String source) {
    return 'Kilde: $source';
  }

  @override
  String mapCache_summaryCachedTilesForSource(int count) {
    return 'Lagrede fliser for kilden: $count';
  }

  @override
  String mapCache_summaryCachedInSelection(int count) {
    return 'Lagret i valgt område/zoom: $count';
  }

  @override
  String mapCache_summaryApproxCacheSize(String size) {
    return 'Omtrentlig størrelse: $size';
  }

  @override
  String mapCache_boundsLabel(
    String north,
    String south,
    String east,
    String west,
  ) {
    return 'N $north, S $south, Ø $east, V $west';
  }

  @override
  String get time_justNow => 'Akkurat nå';

  @override
  String time_minutesAgo(int minutes) {
    return 'for $minutes min siden';
  }

  @override
  String time_hoursAgo(int hours) {
    return 'for $hours t siden';
  }

  @override
  String time_daysAgo(int days) {
    return 'for $days d siden';
  }

  @override
  String get time_hour => 'time';

  @override
  String get time_hours => 'timer';

  @override
  String get time_day => 'døgn';

  @override
  String get time_days => 'døgn';

  @override
  String get time_week => 'uke';

  @override
  String get time_weeks => 'uker';

  @override
  String get time_month => 'måned';

  @override
  String get time_months => 'måneder';

  @override
  String get time_minutes => 'minutter';

  @override
  String get time_allTime => 'All tid';

  @override
  String get dialog_disconnect => 'Koble fra';

  @override
  String get dialog_disconnectConfirm =>
      'Er du sikker på at du vil koble fra denne enheten?';

  @override
  String get login_repeaterLogin => 'Innlogging på repeater';

  @override
  String get login_roomLogin => 'Innlogging på room server';

  @override
  String get login_password => 'Passord';

  @override
  String get login_enterPassword => 'Skriv inn passord';

  @override
  String get login_showPassword => 'Vis passordet';

  @override
  String get login_hidePassword => 'Skjul passordet';

  @override
  String get login_savePassword => 'Lagre passordet';

  @override
  String get login_savePasswordSubtitle => 'Passordet lagres på denne enheten';

  @override
  String get login_repeaterDescription =>
      'Adminpassordet låser opp innstillinger og CLI. Et gjestepassord (eller tomt) viser bare status.';

  @override
  String get login_roomDescription =>
      'Skriv inn passordet til rommet for gjeste- eller admintilgang.';

  @override
  String get login_advanced => 'Avansert';

  @override
  String get login_routing => 'Ruting';

  @override
  String get login_routingMode => 'Rutingmodus';

  @override
  String get login_autoUseSavedPath => 'Automatisk (bruk lagret rute)';

  @override
  String get login_forceFloodMode => 'Tving flood';

  @override
  String get login_managePaths => 'Administrer ruter';

  @override
  String get login_login => 'Logg inn';

  @override
  String login_attempt(int current, int max) {
    return 'Forsøk $current/$max';
  }

  @override
  String login_failed(String error) {
    return 'Innloggingen mislyktes: $error';
  }

  @override
  String get login_failedMessage =>
      'Innloggingen mislyktes. Enten er passordet feil, eller så kan repeateren ikke nås.';

  @override
  String get common_reload => 'Last inn på nytt';

  @override
  String get common_clear => 'Tøm';

  @override
  String get common_reset => 'Tilbakestill';

  @override
  String get common_clearSearch => 'Tøm søket';

  @override
  String get path_currentPathLabel => 'Nåværende rute';

  @override
  String get path_noRepeatersFound =>
      'Fant ingen repeatere eller room servere.';

  @override
  String get repeater_management => 'Administrer repeater';

  @override
  String get room_management => 'Administrer room server';

  @override
  String get repeater_guest => 'Informasjon om repeater';

  @override
  String get room_guest => 'Informasjon om room server';

  @override
  String get repeater_managementTools => 'Administrasjonsverktøy';

  @override
  String get repeater_guestTools => 'Gjesteverktøy';

  @override
  String get repeater_roleAdmin => 'ADMIN';

  @override
  String get repeater_roleGuest => 'GJEST';

  @override
  String get repeater_status => 'Status';

  @override
  String get repeater_statusSubtitle =>
      'Se status, statistikk og naboer for repeateren';

  @override
  String get repeater_telemetry => 'Telemetri';

  @override
  String get repeater_telemetrySubtitle =>
      'Se telemetri fra sensorer og systemstatistikk';

  @override
  String get repeater_cli => 'CLI';

  @override
  String get repeater_cliSubtitle => 'Send kommandoer til repeateren';

  @override
  String get repeater_neighbors => 'Naboer';

  @override
  String get repeater_neighborsSubtitle => 'Se naboer med nullhopp.';

  @override
  String get repeater_settings => 'Innstillinger';

  @override
  String get repeater_settingsSubtitle => 'Still inn parametere for repeateren';

  @override
  String get repeater_clockSyncAfterLogin =>
      'Synkroniser klokka etter innlogging';

  @override
  String get repeater_clockSyncAfterLoginSubtitle =>
      'Standard følger Repeatere og room servere i Appinnstillinger. På og Av gjelder bare denne repeateren.';

  @override
  String get repeater_clockSyncDefault => 'Standard';

  @override
  String get repeater_clockSyncOn => 'På';

  @override
  String get repeater_clockSyncOff => 'Av';

  @override
  String get repeater_statusTitle => 'Status for repeater';

  @override
  String get repeater_routingMode => 'Rutingmodus';

  @override
  String get repeater_refresh => 'Oppdater';

  @override
  String get repeater_statusRequestTimeout =>
      'Tidsavbrudd for statusforespørselen.';

  @override
  String repeater_errorLoadingStatus(String error) {
    return 'Feil ved lasting av status: $error';
  }

  @override
  String get repeater_systemInformation => 'Systeminformasjon';

  @override
  String get repeater_battery => 'Batteri';

  @override
  String get repeater_clockAtLogin => 'Klokke (ved innlogging)';

  @override
  String get repeater_uptime => 'Oppetid';

  @override
  String get repeater_queueLength => 'Kølengde';

  @override
  String get repeater_debugFlags => 'Feilsøkingsflagg';

  @override
  String get repeater_radioStatistics => 'Radiostatistikk';

  @override
  String get repeater_lastRssi => 'Siste RSSI';

  @override
  String get repeater_lastSnr => 'Siste SNR';

  @override
  String get repeater_noiseFloor => 'Støygulv';

  @override
  String get repeater_txAirtime => 'Sendetid TX';

  @override
  String get repeater_rxAirtime => 'Mottakstid RX';

  @override
  String get repeater_chanUtil => 'Kanalbruk';

  @override
  String get repeater_packetStatistics => 'Pakkestatistikk';

  @override
  String get repeater_sent => 'Sendt';

  @override
  String get repeater_received => 'Mottatt';

  @override
  String get repeater_duplicates => 'Duplikater';

  @override
  String repeater_daysHoursMinsSecs(
    int days,
    int hours,
    int minutes,
    int seconds,
  ) {
    return '$days døgn $hours t $minutes m $seconds s';
  }

  @override
  String repeater_hoursMinsSecs(int hours, int minutes, int seconds) {
    return '$hours t $minutes m $seconds s';
  }

  @override
  String repeater_packetTxTotal(int total, String flood, String direct) {
    return 'Totalt: $total, flood: $flood, direkte: $direct';
  }

  @override
  String repeater_packetRxTotal(int total, String flood, String direct) {
    return 'Totalt: $total, flood: $flood, direkte: $direct';
  }

  @override
  String repeater_duplicatesFloodDirect(String flood, String direct) {
    return 'Flood: $flood, direkte: $direct';
  }

  @override
  String repeater_duplicatesTotal(int total) {
    return 'Totalt: $total';
  }

  @override
  String get repeater_settingsTitle => 'Innstillinger for repeater';

  @override
  String get repeater_basicSettings => 'Grunnleggende innstillinger';

  @override
  String get repeater_repeaterName => 'Navn på repeater';

  @override
  String get repeater_repeaterNameHelper =>
      'Navnet som vises for denne repeateren';

  @override
  String get repeater_adminPassword => 'Adminpassord';

  @override
  String get repeater_adminPasswordHelper => 'Passord for full tilgang';

  @override
  String get repeater_guestPassword => 'Gjestepassord';

  @override
  String get repeater_guestPasswordHelper => 'Passord for lesetilgang';

  @override
  String get repeater_radioSettings => 'Radioinnstillinger';

  @override
  String get repeater_frequencyMhz => 'Frekvens (MHz)';

  @override
  String get repeater_frequencyHelper => '300-2500 MHz';

  @override
  String get repeater_txPower => 'Sendeeffekt';

  @override
  String get repeater_txPowerHelper => '1-30 dBm';

  @override
  String get repeater_bandwidth => 'Båndbredde';

  @override
  String get repeater_spreadingFactor => 'Spreading factor';

  @override
  String get repeater_codingRate => 'Coding rate';

  @override
  String get repeater_locationSettings => 'Posisjon';

  @override
  String get repeater_latitude => 'Breddegrad';

  @override
  String get repeater_latitudeHelper => 'Desimalgrader (f.eks. 59.2416)';

  @override
  String get repeater_longitude => 'Lengdegrad';

  @override
  String get repeater_longitudeHelper => 'Desimalgrader (f.eks. 6.1650)';

  @override
  String get repeater_features => 'Funksjoner';

  @override
  String get repeater_packetForwarding => 'Videresending av pakker';

  @override
  String get repeater_packetForwardingSubtitle =>
      'La repeateren videresende pakker';

  @override
  String get repeater_guestAccess => 'Gjestetilgang';

  @override
  String get repeater_guestAccessSubtitle =>
      'Tillat gjester med bare lesetilgang';

  @override
  String get repeater_privacyMode => 'Personvernmodus';

  @override
  String get repeater_privacyModeSubtitle => 'Skjul navn og posisjon i adverts';

  @override
  String get repeater_advertisementSettings => 'Innstillinger for advert';

  @override
  String get repeater_localAdvertInterval => 'Intervall for lokal advert';

  @override
  String repeater_localAdvertIntervalMinutes(int minutes) {
    return '$minutes minutter';
  }

  @override
  String get repeater_floodAdvertInterval => 'Intervall for flood-advert';

  @override
  String repeater_floodAdvertIntervalHours(int hours) {
    return '$hours timer';
  }

  @override
  String get repeater_encryptedAdvertInterval =>
      'Intervall for kryptert advert';

  @override
  String get repeater_dangerZone => 'Faresone';

  @override
  String get repeater_rebootRepeater => 'Start repeateren på nytt';

  @override
  String get repeater_rebootRepeaterSubtitle => 'Start repeaterenheten på nytt';

  @override
  String get repeater_rebootRepeaterConfirm =>
      'Er du sikker på at du vil starte denne repeateren på nytt?';

  @override
  String get repeater_regenerateIdentityKey => 'Lag ny identitetsnøkkel';

  @override
  String get repeater_regenerateIdentityKeySubtitle =>
      'Lag et nytt par med offentlig og privat nøkkel';

  @override
  String get repeater_regenerateIdentityKeyConfirm =>
      'Dette gir repeateren en ny identitet. Fortsette?';

  @override
  String get repeater_eraseFileSystem => 'Slett filsystemet';

  @override
  String get repeater_eraseFileSystemSubtitle =>
      'Formater filsystemet på repeateren';

  @override
  String get repeater_eraseFileSystemConfirm =>
      'ADVARSEL: Dette sletter alle data på repeateren. Det kan ikke angres!';

  @override
  String get repeater_eraseSerialOnly =>
      'Sletting er bare mulig over seriell konsoll.';

  @override
  String repeater_commandSent(String command) {
    return 'Kommando sendt: $command';
  }

  @override
  String repeater_errorSendingCommand(String error) {
    return 'Feil ved sending av kommando: $error';
  }

  @override
  String get repeater_confirm => 'Bekreft';

  @override
  String get repeater_settingsSaved => 'Innstillingene er lagret';

  @override
  String get repeater_rxGain => 'Forsterket RX-gain';

  @override
  String get repeater_rxGainHelper =>
      'Høyere følsomhet, mer strømtrekk (bare SX1262/SX1268)';

  @override
  String get repeater_multiAcks => 'Flere ACK-er';

  @override
  String get repeater_multiAcksSubtitle =>
      'Kvitter for meldinger over flere ruter for sikrere levering';

  @override
  String get repeater_networkHealth => 'Nettets helse';

  @override
  String get repeater_loopDetect => 'Sløyfedeteksjon';

  @override
  String get repeater_loopDetectHelper =>
      'Forkast flood-pakker som ser ut som rutingsløyfer';

  @override
  String get repeater_loopDetectOff => 'Av';

  @override
  String get repeater_loopDetectMinimal => 'Minimal';

  @override
  String get repeater_loopDetectModerate => 'Moderat';

  @override
  String get repeater_loopDetectStrict => 'Streng';

  @override
  String get repeater_dutyCycle => 'Duty cycle';

  @override
  String get repeater_dutyCycleHelper => 'Største andel sendetid i prosent';

  @override
  String repeater_dutyCyclePercent(int percent) {
    return '$percent %';
  }

  @override
  String get repeater_ownerInfo => 'Info om operatør';

  @override
  String get repeater_ownerInfoHelper =>
      'Offentlige opplysninger om denne repeateren';

  @override
  String get repeater_floodMax => 'Maks hopp for flood';

  @override
  String get repeater_floodMaxHelper =>
      'Hvor mange hopp en flood-pakke høyst kan gå (0-64)';

  @override
  String get repeater_advancedSettings => 'Avansert';

  @override
  String get repeater_advancedSettingsSubtitle =>
      'Finjustering for erfarne operatører';

  @override
  String get repeater_pathHashMode => 'Størrelse på ID-hash';

  @override
  String get repeater_pathHashModeHelper =>
      'Størrelsen på ID-en til denne repeateren i rutene til advertene den sender: 1 byte (256 ID-er, opptil 64 hopp), 2 byte (65 536 ID-er, opptil 32 hopp), 3 byte (16,7 millioner ID-er, opptil 21 hopp). Påvirker ikke videresending; repeatere med v1.14+ videresender alle størrelser, men eldre firmware forkaster pakker med ID-er på 2 eller 3 byte.';

  @override
  String get repeater_keySettings => 'Bytt identitetsnøkler';

  @override
  String get repeater_keySettingsSubtitle =>
      'Bytt nøkkelparet (offentlig og privat)';

  @override
  String get repeater_prvKey => 'Privat nøkkel';

  @override
  String get repeater_prvKeyHelper =>
      'En ny privat nøkkel for repeateren, 128 heksadesimale tegn.';

  @override
  String get repeater_generatePrvKey => 'Lag et tilfeldig nøkkelpar';

  @override
  String get repeater_stopGeneratingPrvKey => 'Avbryt søket etter nøkkelpar';

  @override
  String get repeater_pubKey => 'Offentlig nøkkel';

  @override
  String get repeater_pubKeyHelper =>
      'Dette er den offentlige nøkkelen som hører til den genererte private nøkkelen. Du kan ikke sette den direkte.';

  @override
  String get repeater_pubKeyPrefix => 'Ønsket prefiks';

  @override
  String repeater_pubKeyPrefixHelper(int tries) {
    return 'Finn en offentlig nøkkel som begynner med disse heksadesimale sifrene. Forventet antall forsøk: $tries.';
  }

  @override
  String get repeater_txDelay => 'Sendeforsinkelse for flood';

  @override
  String get repeater_txDelayHelper =>
      'Avstand mellom videresendinger av flood-trafikk, som en faktor av sendetiden til pakken (0-2, standard 0,5). Høyere gir færre kollisjoner, men tregere levering.';

  @override
  String get repeater_directTxDelay => 'Sendeforsinkelse for direkte';

  @override
  String get repeater_directTxDelayHelper =>
      'Avstand mellom videresendinger av direkte trafikk (ikke flood), som en faktor av sendetiden til pakken (0-2, standard 0,3).';

  @override
  String get repeater_intThresh => 'Terskel for interferens';

  @override
  String get repeater_intThreshHelper =>
      'Terskel som gis til radioens kalibrering av støygulvet, slik at den avviser interferens over dette nivået. 0 slår den av. Øk den bare hvis du ser RX-feil i et støyfullt bånd.';

  @override
  String get repeater_agcResetInterval => 'Intervall for AGC-nullstilling';

  @override
  String get repeater_agcResetIntervalHelper =>
      'Hvor ofte radioens automatiske forsterkningskontroll (AGC) nullstilles, så den kommer seg ut av en fastlåst tilstand. Sekunder, rundet ned til et multiplum av 4. 0 slår av nullstillingen.';

  @override
  String get repeater_actionsTitle => 'Handlinger';

  @override
  String get repeater_sendAdvert => 'Send flood-advert';

  @override
  String get repeater_sendAdvertSubtitle =>
      'Send en flood-advert gjennom nettet';

  @override
  String get repeater_sendAdvertZeroHop => 'Send nullhopp-advert';

  @override
  String get repeater_sendAdvertZeroHopSubtitle =>
      'Send en advert ett hopp ut (ingen videresending)';

  @override
  String get repeater_clockSync => 'Synkroniser klokka nå';

  @override
  String get repeater_clockSyncSubtitle =>
      'Send tiden fra telefonen til repeateren';

  @override
  String repeater_actionSucceeded(String action) {
    return '$action lyktes';
  }

  @override
  String repeater_actionFailed(String action, String error) {
    return '$action mislyktes: $error';
  }

  @override
  String get repeater_settingsSavedRebootNeeded =>
      'Innstillingene er lagret. Start repeateren på nytt for at de skal gjelde';

  @override
  String repeater_settingsPartialFailure(String failures) {
    return 'Noen innstillinger mislyktes: $failures';
  }

  @override
  String repeater_errorSavingSettings(String error) {
    return 'Feil ved lagring av innstillinger: $error';
  }

  @override
  String get repeater_refreshRadioSettings => 'Oppdater radioinnstillinger';

  @override
  String get repeater_refreshPrivacyMode => 'Oppdater personvernmodus';

  @override
  String get repeater_refreshAll => 'Oppdater alle';

  @override
  String get repeater_settingsNotLoaded =>
      'Innstillingene er ikke hentet fra denne repeateren ennå.';

  @override
  String get repeater_settingsLoadIncomplete =>
      'Noen innstillinger kunne ikke hentes. Bruk oppdateringsknappene for å prøve igjen.';

  @override
  String repeater_refreshed(String label) {
    return '$label er oppdatert';
  }

  @override
  String repeater_errorRefreshing(String label) {
    return 'Feil ved oppdatering av $label';
  }

  @override
  String get repeater_cliTitle => 'Repeater-CLI';

  @override
  String get repeater_debugNextCommand => 'Feilsøk neste kommando';

  @override
  String get repeater_commandHelp => 'Hjelp til kommandoer';

  @override
  String get repeater_clearHistory => 'Tøm historikken';

  @override
  String get repeater_noCommandsSent => 'Ingen kommandoer sendt ennå';

  @override
  String get repeater_typeCommandOrUseQuick =>
      'Skriv en kommando nedenfor, eller bruk hurtigkommandoer';

  @override
  String get repeater_enterCommandHint => 'Skriv kommando...';

  @override
  String get repeater_previousCommand => 'Forrige kommando';

  @override
  String get repeater_nextCommand => 'Neste kommando';

  @override
  String get repeater_enterCommandFirst => 'Skriv en kommando først';

  @override
  String get repeater_cliCommandFrameTitle => 'CLI-kommandoramme';

  @override
  String repeater_cliCommandError(String error) {
    return 'Feil: $error';
  }

  @override
  String get repeater_cliQuickGetName => 'Hent navn';

  @override
  String get repeater_cliQuickGetRadio => 'Hent radio';

  @override
  String get repeater_cliQuickGetTx => 'Hent TX';

  @override
  String get repeater_cliQuickNeighbors => 'Naboer';

  @override
  String get repeater_cliQuickVersion => 'Versjon';

  @override
  String get repeater_cliQuickAdvertise => 'Send advert';

  @override
  String get repeater_cliQuickClock => 'Klokke';

  @override
  String get repeater_cliQuickClockSync => 'Synkroniser klokka';

  @override
  String get repeater_cliQuickDiscovery => 'Finn naboer';

  @override
  String get repeater_cliHelpAdvert => 'Sender en advert-pakke';

  @override
  String get repeater_cliHelpReboot =>
      'Starter enheten på nytt. (Du får trolig «Timeout», det er normalt.)';

  @override
  String get repeater_cliHelpClock =>
      'Viser nåværende tid etter klokka i enheten.';

  @override
  String get repeater_cliHelpPassword =>
      'Setter et nytt adminpassord for enheten.';

  @override
  String get repeater_cliHelpVersion =>
      'Viser versjonen og byggedatoen for firmwaren.';

  @override
  String get repeater_cliHelpClearStats =>
      'Nullstiller ulike statistikktellere.';

  @override
  String get repeater_cliHelpSetAf => 'Setter airtime-faktoren (af).';

  @override
  String get repeater_cliHelpSetTx =>
      'Setter sendeeffekten for LoRa i dBm. (Krever omstart.)';

  @override
  String get repeater_cliHelpSetRepeat =>
      'Slår repeaterrollen for denne noden av eller på.';

  @override
  String get repeater_cliHelpSetAllowReadOnly =>
      '(Room server) Med «on» kan man logge inn uten passordet til rommet. Bare lesing, man kan ikke skrive innlegg.';

  @override
  String get repeater_cliHelpSetFloodMax =>
      'Setter høyeste antall hopp for innkommende flood-pakker (er den >= maks, videresendes ikke pakken)';

  @override
  String get repeater_cliHelpSetIntThresh =>
      'Setter terskelen for interferens (i dB). Standard er 14. Sett til 0 for å slå av deteksjon av kanalinterferens.';

  @override
  String get repeater_cliHelpSetAgcResetInterval =>
      'Setter intervallet for nullstilling av den automatiske forsterkningskontrollen (AGC). Sett til 0 for å slå av.';

  @override
  String get repeater_cliHelpSetMultiAcks =>
      'Slår funksjonen «doble ACK-er» av eller på.';

  @override
  String get repeater_cliHelpSetAdvertInterval =>
      'Setter intervallet i minutter for lokal advert (nullhopp). Sett til 0 for å slå av.';

  @override
  String get repeater_cliHelpSetFloodAdvertInterval =>
      'Setter intervallet i timer for flood-advert. Sett til 0 for å slå av.';

  @override
  String get repeater_cliHelpSetGuestPassword =>
      'Setter eller endrer gjestepassordet. (For repeatere kan gjester sende forespørselen \"Get Stats\".)';

  @override
  String get repeater_cliHelpSetName => 'Setter navnet i adverten.';

  @override
  String get repeater_cliHelpSetLat =>
      'Setter breddegraden i adverten. (Desimalgrader.)';

  @override
  String get repeater_cliHelpSetLon =>
      'Setter lengdegraden i adverten. (Desimalgrader.)';

  @override
  String get repeater_cliHelpSetRadio =>
      'Setter helt nye radioparametere og lagrer dem. Krever kommandoen \"reboot\" for å gjelde.';

  @override
  String get repeater_cliHelpSetRxDelay =>
      'Setter (eksperimentelt) grunntallet (må være > 1 for å virke) for en liten forsinkelse av mottatte pakker ut fra signalstyrke. Sett til 0 for å slå av.';

  @override
  String get repeater_cliHelpSetTxDelay =>
      'Setter en faktor som ganges med sendetiden til en flood-pakke og et tilfeldig tidsluke-system, for å forsinke videresendingen. (Gir færre kollisjoner.)';

  @override
  String get repeater_cliHelpSetDirectTxDelay =>
      'Som txdelay, men gir en tilfeldig forsinkelse når direkte pakker videresendes.';

  @override
  String get repeater_cliHelpSetBridgeEnabled => 'Slår broen av eller på.';

  @override
  String get repeater_cliHelpSetBridgeDelay =>
      'Setter forsinkelsen før pakker sendes videre.';

  @override
  String get repeater_cliHelpSetBridgeSource =>
      'Velg om broen skal sende videre mottatte eller sendte pakker.';

  @override
  String get repeater_cliHelpSetBridgeBaud =>
      'Setter baudraten på seriellinken for RS232-broer.';

  @override
  String get repeater_cliHelpSetBridgeSecret =>
      'Setter hemmeligheten for ESP-NOW-broer.';

  @override
  String get repeater_cliHelpSetAdcMultiplier =>
      'Setter en egen faktor for å justere den rapporterte batterispenningen (bare på enkelte kort).';

  @override
  String get repeater_cliHelpTempRadio =>
      'Setter midlertidige radioparametere i det gitte antallet minutter, og går så tilbake til de opprinnelige. (Lagres IKKE.)';

  @override
  String get repeater_cliHelpSetPerm =>
      'Endrer ACL. Fjerner oppføringen som passer (med prefiks av offentlig nøkkel) hvis \"permissions\" er null. Legger til en ny oppføring hvis pubkey-hex er i full lengde og ikke finnes i ACL. Oppdaterer oppføringen som passer med prefikset. Bitene varierer med rollen til firmwaren, men de to laveste er: 0 (gjest), 1 (bare lesing), 2 (lesing og skriving), 3 (admin)';

  @override
  String get repeater_cliHelpGetBridgeType =>
      'Henter brotypen: none, rs232, espnow';

  @override
  String get repeater_cliHelpLogStart =>
      'Starter logging av pakker til filsystemet.';

  @override
  String get repeater_cliHelpLogStop =>
      'Stopper logging av pakker til filsystemet.';

  @override
  String get repeater_cliHelpLogErase =>
      'Sletter pakkeloggene fra filsystemet.';

  @override
  String get repeater_cliHelpNeighbors =>
      'Viser en liste over andre repeatere hørt via nullhopp-adverts. Hver linje er id-prefix-hex:timestamp:snr-times-4';

  @override
  String get repeater_cliHelpNeighborRemove =>
      'Fjerner den første oppføringen som passer (med prefiks av offentlig nøkkel, heks) fra nabolista.';

  @override
  String get repeater_cliHelpRegion =>
      '(Bare seriell) Viser alle definerte regioner og nåværende flood-tillatelser.';

  @override
  String get repeater_cliHelpRegionLoad =>
      'MERK: dette er en egen kommando over flere linjer. Hver påfølgende linje er et regionnavn (rykket inn med mellomrom for å vise foreldre-hierarkiet, minst ett mellomrom). Avsluttes med en tom linje.';

  @override
  String get repeater_cliHelpRegionGet =>
      'Søker etter region med gitt navneprefiks (eller \"*\" for globalt scope). Svarer med \"-> region-name (parent-name) \'F\'\"';

  @override
  String get repeater_cliHelpRegionPut =>
      'Legger til eller oppdaterer en regiondefinisjon med gitt navn.';

  @override
  String get repeater_cliHelpRegionRemove =>
      'Fjerner en regiondefinisjon med gitt navn. (Må passe nøyaktig og ikke ha underregioner.)';

  @override
  String get repeater_cliHelpRegionAllowf =>
      'Setter flood-tillatelsen (\'F\') for gitt region. (\'*\' for globalt/eldre scope.)';

  @override
  String get repeater_cliHelpRegionDenyf =>
      'Fjerner flood-tillatelsen (\'F\') for gitt region. (MERK: det er foreløpig IKKE anbefalt å gjøre dette for globalt/eldre scope!!)';

  @override
  String get repeater_cliHelpRegionHome =>
      'Svarer med nåværende \'home\'-region. (Brukes ikke ennå, reservert for senere.)';

  @override
  String get repeater_cliHelpRegionHomeSet => 'Setter \'home\'-regionen.';

  @override
  String get repeater_cliHelpRegionSave => 'Lagrer regionlista permanent.';

  @override
  String get repeater_cliHelpGps =>
      'Viser GPS-status. Er GPS av, svarer den bare off; er den på, svarer den med on, status, fix og antall satellitter';

  @override
  String get repeater_cliHelpGpsOnOff => 'Slår strømmen til GPS av eller på.';

  @override
  String get repeater_cliHelpGpsSync =>
      'Synkroniserer tiden i noden med GPS-klokka.';

  @override
  String get repeater_cliHelpGpsSetLoc =>
      'Setter posisjonen til noden til GPS-koordinatene og lagrer.';

  @override
  String get repeater_cliHelpGpsAdvert =>
      'Viser hvordan noden tar med posisjon i advert:\n- none: ingen posisjon i adverts\n- share: del GPS-posisjonen (fra SensorManager)\n- prefs: send posisjonen som er lagret i innstillingene';

  @override
  String get repeater_cliHelpGpsAdvertSet =>
      'Setter hvordan posisjon tas med i advert.';

  @override
  String get repeater_commandsListTitle => 'Kommandoliste';

  @override
  String get repeater_commandsListNote =>
      'MERK: til de ulike \"set ...\"-kommandoene finnes det også en \"get ...\"-kommando.';

  @override
  String get repeater_frequencyRangeHelper => '150-2500 MHz';

  @override
  String get repeater_frequencyInvalid => 'Ugyldig frekvens (150-2500 MHz)';

  @override
  String get repeater_txPowerRangeHelper => '-9 til 30 dBm';

  @override
  String get repeater_recvErrors => 'Mottaksfeil';

  @override
  String get room_postsStored => 'Innlegg';

  @override
  String get room_postsPushed => 'Innlegg sendt ut';

  @override
  String get repeater_cliRegionLoadActive =>
      'Modus for innlasting av regioner: send ett regionnavn per linje, rykket inn med mellomrom under forelderen (skriv F etter navnet for å tillate flood). Linjene får ikke svar. Send en tom linje for å avslutte, og så \"region save\" for å beholde resultatet.';

  @override
  String get repeater_cliRegionLoadHint =>
      'Regionlinje, eller tom for å avslutte';

  @override
  String get repeater_cliRegionLoadEnd => '(slutt på innlasting av regioner)';

  @override
  String get repeater_cliHelpRegionDef =>
      'Definerer en kjede av regioner i én kommando: hvert navn legges under det forrige; \"navn,forelder\" legger til navnet og fortsetter under den gitte forelderen. Svarer med regionlista.';

  @override
  String get repeater_cliHelpSetFloodMaxUnscoped =>
      'Setter høyeste antall hopp for videresending av flood-pakker uten region-scope (0-64).';

  @override
  String get repeater_cliHelpSetFloodMaxAdvert =>
      'Setter høyeste antall hopp for videresending av flood-adverts (0-64).';

  @override
  String get repeater_cliHelpGetFloodMaxUnscoped =>
      'Viser høyeste antall hopp for flood-pakker uten scope.';

  @override
  String get repeater_cliHelpGetFloodMaxAdvert =>
      'Viser høyeste antall hopp for flood-adverts.';

  @override
  String get repeater_cliHelpSetRadioFemRxGain =>
      'Slår RX-forsterkningen (LNA) i LoRa-frontmodulen av eller på. Kort uten slik modul svarer \"Error: unsupported\".';

  @override
  String get repeater_cliHelpSetRadioFemTxGain =>
      'Slår TX-forsterkningen (PA) i LoRa-frontmodulen av eller på. Kort uten slik modul svarer \"Error: unsupported\".';

  @override
  String get repeater_cliHelpGetRadioFemRxGain =>
      'Viser om RX-forsterkningen i LoRa-frontmodulen er på.';

  @override
  String get repeater_cliHelpGetRadioFemTxGain =>
      'Viser om TX-forsterkningen i LoRa-frontmodulen er på.';

  @override
  String get repeater_bridgeNote =>
      'Bare tilgjengelig på firmware bygd med bro (RS232 eller ESP-NOW).';

  @override
  String get repeater_general => 'Generelt';

  @override
  String get repeater_settingsCategory => 'Innstillinger';

  @override
  String get repeater_bridge => 'Bro';

  @override
  String get repeater_logging => 'Logging';

  @override
  String get repeater_neighborsRepeaterOnly => 'Naboer (bare repeater)';

  @override
  String get repeater_regionManagementRepeaterOnly =>
      'Regionadministrasjon (bare repeater)';

  @override
  String get repeater_regionNote =>
      'Regionkommandoene er laget for å administrere regiondefinisjoner og tillatelser.';

  @override
  String get repeater_gpsManagement => 'GPS-administrasjon';

  @override
  String get repeater_gpsNote =>
      'Kommandoen gps er laget for å håndtere det som har med posisjon å gjøre.';

  @override
  String get repeater_getCategory => 'Hent verdier';

  @override
  String get repeater_powerMgmt => 'Strømstyring';

  @override
  String get repeater_sensors => 'Sensorer';

  @override
  String get repeater_cliHelpPowerOff => 'Slår av enheten. (Ventes ikke svar.)';

  @override
  String get repeater_cliHelpClkReboot =>
      'Setter klokka til et kjent tidspunkt og starter enheten på nytt.';

  @override
  String get repeater_cliHelpAdvertZeroHop =>
      'Sender en nullhopp-advert (bare nærmeste naboer).';

  @override
  String get repeater_cliHelpStartOta =>
      'Starter oppdatering av firmware over lufta (OTA) på kort som støtter det.';

  @override
  String get repeater_cliHelpTime =>
      'Setter klokka i enheten til gitt Unix-tid i sekunder. Klokka kan ikke gå bakover.';

  @override
  String get repeater_cliHelpBoard =>
      'Viser produsent / maskinvare-ID for kortet.';

  @override
  String get repeater_cliHelpDiscoverNeighbors =>
      'Sender en forespørsel om nodeoppdagelse til naboer i nærheten. (Bare repeater.)';

  @override
  String get repeater_cliHelpPowersaving =>
      'Viser om strømsparing er på eller av.';

  @override
  String get repeater_cliHelpPowersavingOnOff =>
      'Slår strømsparing av eller på (der det støttes).';

  @override
  String get repeater_cliHelpErase =>
      '(Bare seriell) Formaterer filsystemet i enheten. Sletter alle innstillinger og kontakter.';

  @override
  String get repeater_cliHelpSetDutyCycle =>
      'Setter høyeste tillatte duty cycle for sending i prosent (1-100). Justerer airtime-faktoren internt.';

  @override
  String get repeater_cliHelpSetPrvKey =>
      'Bytter den private identitetsnøkkelen. Krever omstart. Gir en ny offentlig nøkkel.';

  @override
  String get repeater_cliHelpSetRadioRxGain =>
      '(Bare SX126x) Slår forsterket RX-gain av eller på for bedre følsomhet mot høyere strømtrekk.';

  @override
  String get repeater_cliHelpSetOwnerInfo =>
      'Setter kontaktinfoen til eieren som tas med i adverts. Bruk \'|\' for linjeskift.';

  @override
  String get repeater_cliHelpSetPathHashMode =>
      'Setter størrelsen på node-ID i advertene til denne repeateren: 0 = 1 byte (opptil 64 hopp), 1 = 2 byte (opptil 32 hopp), 2 = 3 byte (opptil 21 hopp). 3 er reservert. Påvirker ikke hvilke størrelser som videresendes. Krever firmware v1.14+.';

  @override
  String get repeater_cliHelpSetLoopDetect =>
      'Setter følsomheten for deteksjon av rutingsløyfer: off, minimal, moderate eller strict.';

  @override
  String get repeater_cliHelpSetFreq =>
      '(Bare seriell) Setter bare frekvensen raskt. Krever omstart. Bruk heller \"set radio\" for alle radioparametere.';

  @override
  String get repeater_cliHelpSetBridgeChannel =>
      '(Bare ESP-NOW-bro) Setter WiFi-kanalen (1-14) broen bruker.';

  @override
  String get repeater_cliHelpGetName => 'Viser nodenavnet.';

  @override
  String get repeater_cliHelpGetRole =>
      'Viser rollen til firmwaren (repeater, room server osv.).';

  @override
  String get repeater_cliHelpGetPublicKey =>
      'Viser den offentlige nøkkelen til enheten.';

  @override
  String get repeater_cliHelpGetPrvKey =>
      '(Bare seriell) Viser den private nøkkelen til enheten. Hold den hemmelig.';

  @override
  String get repeater_cliHelpGetRepeat =>
      'Viser om videresending av pakker (repeaterrollen) er på eller av.';

  @override
  String get repeater_cliHelpGetTx => 'Viser nåværende sendeeffekt i dBm.';

  @override
  String get repeater_cliHelpGetFreq => 'Viser radiofrekvensen i MHz.';

  @override
  String get repeater_cliHelpGetRadio =>
      'Viser alle radioparametere: frekvens, båndbredde, spreading factor, coding rate.';

  @override
  String get repeater_cliHelpGetRadioRxGain =>
      '(Bare SX126x) Viser om forsterket RX-gain er på.';

  @override
  String get repeater_cliHelpGetAf => 'Viser nåværende airtime-faktor.';

  @override
  String get repeater_cliHelpGetDutyCycle =>
      'Viser nåværende tillatte duty cycle i prosent.';

  @override
  String get repeater_cliHelpGetIntThresh =>
      'Viser terskelen for kanalinterferens i dB.';

  @override
  String get repeater_cliHelpGetAgcResetInterval =>
      'Viser intervallet for AGC-nullstilling i sekunder.';

  @override
  String get repeater_cliHelpGetMultiAcks =>
      'Viser om dobbel-ACK er på (1) eller av (0).';

  @override
  String get repeater_cliHelpGetAllowReadOnly =>
      'Viser om gjester med bare lesetilgang er tillatt.';

  @override
  String get repeater_cliHelpGetAdvertInterval =>
      'Viser intervallet for lokal advert i minutter.';

  @override
  String get repeater_cliHelpGetFloodAdvertInterval =>
      'Viser intervallet for flood-advert i timer.';

  @override
  String get repeater_cliHelpGetGuestPassword => 'Viser gjestepassordet.';

  @override
  String get repeater_cliHelpGetLat => 'Viser breddegraden.';

  @override
  String get repeater_cliHelpGetLon => 'Viser lengdegraden.';

  @override
  String get repeater_cliHelpGetRxDelay => 'Viser grunnverdien for rxdelay.';

  @override
  String get repeater_cliHelpGetTxDelay => 'Viser txdelay-faktoren for flood.';

  @override
  String get repeater_cliHelpGetDirectTxDelay =>
      'Viser txdelay-faktoren for direkte.';

  @override
  String get repeater_cliHelpGetFloodMax =>
      'Viser høyeste antall hopp for flood.';

  @override
  String get repeater_cliHelpGetOwnerInfo => 'Viser kontaktinfoen til eieren.';

  @override
  String get repeater_cliHelpGetPathHashMode =>
      'Viser modus for størrelse på node-ID i adverts (0 = 1 byte, 1 = 2 byte, 2 = 3 byte).';

  @override
  String get repeater_cliHelpGetLoopDetect =>
      'Viser følsomheten for sløyfedeteksjon.';

  @override
  String get repeater_cliHelpGetAcl =>
      '(Bare seriell) Viser oppføringene i tilgangslista på en repeater.';

  @override
  String get repeater_cliHelpGetBridgeEnabled => 'Viser om broen er slått på.';

  @override
  String get repeater_cliHelpGetBridgeDelay => 'Viser broforsinkelsen i ms.';

  @override
  String get repeater_cliHelpGetBridgeSource =>
      'Viser om broen logger RX- eller TX-pakker.';

  @override
  String get repeater_cliHelpGetBridgeBaud =>
      '(Bare RS232-bro) Viser baudraten til broen.';

  @override
  String get repeater_cliHelpGetBridgeChannel =>
      '(Bare ESP-NOW-bro) Viser WiFi-kanalen til broen.';

  @override
  String get repeater_cliHelpGetBridgeSecret =>
      '(Bare ESP-NOW-bro) Viser den delte hemmeligheten til broen.';

  @override
  String get repeater_cliHelpGetBootloaderVer =>
      '(Bare NRF52) Viser versjonen av bootloaderen.';

  @override
  String get repeater_cliHelpGetAdcMultiplier =>
      'Viser ADC-multiplikatoren (skalering av batterispenning).';

  @override
  String get repeater_cliHelpGetPwrMgtSupport =>
      'Viser om kortet støtter strømstyring.';

  @override
  String get repeater_cliHelpGetPwrMgtSource =>
      'Viser nåværende strømkilde: ekstern eller batteri.';

  @override
  String get repeater_cliHelpGetPwrMgtBootReason =>
      'Viser siste årsak til omstart og avslåing.';

  @override
  String get repeater_cliHelpGetPwrMgtBootMv =>
      'Viser batterispenningen ved oppstart i mV.';

  @override
  String get repeater_cliHelpSensorGet =>
      'Leser en egen sensorinnstilling med nøkkel.';

  @override
  String get repeater_cliHelpSensorSet => 'Skriver en egen sensorinnstilling.';

  @override
  String get repeater_cliHelpSensorList =>
      'Viser alle egne sensorinnstillinger, sidevis fra en valgfri startindeks.';

  @override
  String get repeater_cliHelpRegionDefault =>
      'Viser nåværende standard region-scope.';

  @override
  String get repeater_cliHelpRegionDefaultSet =>
      'Setter standard region-scope. Bruk \"<null>\" for å fjerne.';

  @override
  String get repeater_cliHelpRegionListAllowed =>
      'Viser regioner som tillater flood-trafikk.';

  @override
  String get repeater_cliHelpRegionListDenied =>
      'Viser regioner som avviser flood-trafikk.';

  @override
  String get repeater_cliHelpStatsPackets =>
      '(Bare seriell) Viser statistikk for pakker.';

  @override
  String get repeater_cliHelpStatsRadio =>
      '(Bare seriell) Viser radiostatistikk.';

  @override
  String get repeater_cliHelpStatsCore =>
      '(Bare seriell) Viser statistikk for kjernen i firmwaren.';

  @override
  String get telemetry_receivedData => 'Mottatte telemetridata';

  @override
  String get telemetry_requestTimeout =>
      'Tidsavbrudd for telemetriforespørselen.';

  @override
  String telemetry_errorLoading(String error) {
    return 'Feil ved henting av telemetri: $error';
  }

  @override
  String get telemetry_noData => 'Ingen telemetridata tilgjengelig.';

  @override
  String get telemetryProfile_title => 'Navn på telemetri';

  @override
  String telemetryProfile_activeLabel(String name) {
    return 'Navn: $name';
  }

  @override
  String telemetryProfile_firmware(String version) {
    return 'Firmware: $version';
  }

  @override
  String get telemetryProfile_firmwareUnknown =>
      'Firmwaren er ikke lest ennå. Den leses etter innlogging som admin.';

  @override
  String get telemetryProfile_automatic => 'Automatisk';

  @override
  String telemetryProfile_automaticMatched(String name) {
    return 'Passer med denne firmwaren: $name';
  }

  @override
  String get telemetryProfile_automaticNoMatch =>
      'Ingen profil passer med denne firmwaren';

  @override
  String get telemetryProfile_none => 'Ingen';

  @override
  String get telemetryProfile_noneSubtitle => 'Vanlige kanalnavn';

  @override
  String get telemetryProfile_empty =>
      'Ingen navneprofiler ennå: Åpne fil eller Lim inn JSON';

  @override
  String get telemetryProfile_importFile => 'Åpne fil';

  @override
  String telemetryProfile_importFailed(String error) {
    return 'Kunne ikke importere: $error';
  }

  @override
  String get telemetryProfile_exportFile => 'Lagre fil';

  @override
  String telemetryProfile_saved(String file) {
    return 'Lagret $file';
  }

  @override
  String telemetryProfile_saveFailed(String error) {
    return 'Kunne ikke lagre: $error';
  }

  @override
  String get telemetryProfile_import => 'Lim inn JSON';

  @override
  String get telemetryProfile_importHint =>
      'Lim inn en navneprofil for telemetri (JSON)';

  @override
  String telemetryProfile_imported(String name) {
    return 'Importerte $name';
  }

  @override
  String get telemetryProfile_export => 'Kopier JSON';

  @override
  String telemetryProfile_exported(String name) {
    return '$name er kopiert som JSON';
  }

  @override
  String get telemetryProfile_importedTag => 'Importert';

  @override
  String get telemetryProfile_remove => 'Fjern importert profil';

  @override
  String telemetry_powerReportedDiffers(String power, String reported) {
    return '$power (sensoren sendte $reported W)';
  }

  @override
  String telemetry_channelTitle(int channel) {
    return 'Kanal $channel';
  }

  @override
  String get telemetry_batteryLabel => 'Batteri';

  @override
  String get telemetry_voltageLabel => 'Spenning';

  @override
  String get telemetry_mcuTemperatureLabel => 'MCU-temperatur';

  @override
  String get telemetry_temperatureLabel => 'Temperatur';

  @override
  String get telemetry_currentLabel => 'Strøm';

  @override
  String telemetry_batteryValue(int percent, String volts) {
    return '$percent % / $volts V';
  }

  @override
  String telemetry_voltageValue(String volts) {
    return '$volts V';
  }

  @override
  String telemetry_currentValue(String amps) {
    return '$amps A';
  }

  @override
  String telemetry_temperatureValue(String celsius, String fahrenheit) {
    return '$celsius °C / $fahrenheit °F';
  }

  @override
  String get telemetry_digitalInputLabel => 'Digital inngang';

  @override
  String get telemetry_digitalOutputLabel => 'Digital utgang';

  @override
  String get telemetry_analogInputLabel => 'Analog inngang';

  @override
  String get telemetry_analogOutputLabel => 'Analog utgang';

  @override
  String get telemetry_genericLabel => 'Generell sensor';

  @override
  String get telemetry_luminosityLabel => 'Lysstyrke';

  @override
  String get telemetry_presenceLabel => 'Tilstedeværelse';

  @override
  String get telemetry_humidityLabel => 'Luftfuktighet';

  @override
  String get telemetry_accelerometerLabel => 'Akselerometer';

  @override
  String get telemetry_pressureLabel => 'Trykk';

  @override
  String get telemetry_altitudeLabel => 'Høyde';

  @override
  String get telemetry_frequencyLabel => 'Frekvens';

  @override
  String get telemetry_percentageLabel => 'Prosent';

  @override
  String get telemetry_concentrationLabel => 'Konsentrasjon';

  @override
  String get telemetry_powerLabel => 'Effekt';

  @override
  String get telemetry_distanceLabel => 'Avstand';

  @override
  String get telemetry_energyLabel => 'Energi';

  @override
  String get telemetry_directionLabel => 'Retning';

  @override
  String get telemetry_timeLabel => 'Tid';

  @override
  String get telemetry_gyrometerLabel => 'Gyrometer';

  @override
  String get telemetry_colourLabel => 'Farge';

  @override
  String get telemetry_gpsLabel => 'GPS';

  @override
  String get telemetry_switchLabel => 'Bryter';

  @override
  String get telemetry_polylineLabel => 'Polylinje';

  @override
  String telemetry_altitudeValue(String meters) {
    return '$meters m';
  }

  @override
  String telemetry_frequencyValue(String hertz) {
    return '$hertz Hz';
  }

  @override
  String telemetry_pressureValue(String hpa) {
    return '$hpa hPa';
  }

  @override
  String telemetry_luminosityValue(String lux) {
    return '$lux lx';
  }

  @override
  String telemetry_powerValue(String watts) {
    return '$watts W';
  }

  @override
  String telemetry_distanceValue(String meters) {
    return '$meters m';
  }

  @override
  String telemetry_energyValue(String kilowattHours) {
    return '$kilowattHours kWh';
  }

  @override
  String telemetry_directionValue(String degrees) {
    return '$degrees°';
  }

  @override
  String telemetry_concentrationValue(String ppm) {
    return '$ppm ppm';
  }

  @override
  String telemetry_percentageValue(String percent) {
    return '$percent %';
  }

  @override
  String telemetry_analogValue(String value) {
    return '$value';
  }

  @override
  String get telemetry_autoFetchQuantity => 'Antall forespørsler';

  @override
  String get telemetry_error => 'Kunne ikke hente data';

  @override
  String get neighbors_receivedData => 'Mottatte nabodata';

  @override
  String get neighbors_requestTimedOut => 'Tidsavbrudd for naboforespørselen.';

  @override
  String neighbors_errorLoading(String error) {
    return 'Feil ved henting av naboer: $error';
  }

  @override
  String get neighbors_repeatersNeighbors => 'Naboer til repeateren';

  @override
  String get neighbors_noData => 'Ingen nabodata tilgjengelig.';

  @override
  String neighbors_unknownContact(String pubkey) {
    return 'Ukjent $pubkey';
  }

  @override
  String neighbors_heardAgo(String time) {
    return 'Hørt: for $time siden';
  }

  @override
  String get neighbors_tabList => 'Liste';

  @override
  String get neighbors_tabMap => 'Kart';

  @override
  String get neighbors_discoverTooltip => 'Send forespørsel om å finne naboer';

  @override
  String get neighbors_discoverySent =>
      'Forespørselen er sendt til repeateren.';

  @override
  String neighbors_discoveryFailed(String error) {
    return 'Søket etter naboer mislyktes: $error';
  }

  @override
  String get neighbors_eraseTooltip => 'Slett alle naboer';

  @override
  String get neighbors_eraseConfirm =>
      'Dette fjerner alle naboene fra repeateren. De dukker opp igjen når adverts høres.';

  @override
  String get neighbors_erased => 'Alle naboene er slettet.';

  @override
  String neighbors_eraseFailed(String error) {
    return 'Kunne ikke slette naboer: $error';
  }

  @override
  String neighbors_fetchedOfTotal(int fetched, int total) {
    return '$fetched av $total hentet';
  }

  @override
  String get neighbors_retryRemaining => 'Prøv resten på nytt';

  @override
  String get neighbors_mapNoNeighborLocations =>
      'Ingen naboer har posisjon som kan vises på kartet.';

  @override
  String neighbors_mapHiddenWithoutLocation(int count) {
    return '$count naboer uten posisjon er skjult.';
  }

  @override
  String get channelPath_title => 'Pakkerute';

  @override
  String get channelPath_viewMap => 'Se kart';

  @override
  String get channelPath_copyReversePath => 'Kopier returruten';

  @override
  String channelPath_reversePathCopied(String path) {
    return 'Returruten er kopiert: $path';
  }

  @override
  String get channelPath_otherObservedPaths => 'Andre observerte ruter';

  @override
  String get channelPath_repeaterHops => 'Hopp gjennom repeatere';

  @override
  String get channelPath_noHopDetails =>
      'Denne pakken har ingen detaljer om hopp.';

  @override
  String get channelPath_loadingOnlineMap =>
      'Henter posisjoner til repeatere fra nettkartet...';

  @override
  String get channelPath_messageDetails => 'Meldingsdetaljer';

  @override
  String get channelPath_senderLabel => 'Avsender';

  @override
  String get channelPath_timeLabel => 'Tid';

  @override
  String get channelPath_repeatsLabel => 'Videresendinger';

  @override
  String channelPath_pathLabel(int index) {
    return 'Rute $index';
  }

  @override
  String get channelPath_observedLabel => 'Observert';

  @override
  String channelPath_observedPathTitle(int index, String hops) {
    return 'Observert rute $index • $hops';
  }

  @override
  String get channelPath_noLocationData => 'Ingen posisjonsdata';

  @override
  String channelPath_timeWithDate(int day, int month, String time) {
    return '$day.$month $time';
  }

  @override
  String channelPath_timeOnly(String time) {
    return '$time';
  }

  @override
  String get channelPath_unknownPath => 'Ukjent';

  @override
  String get channelPath_floodPath => 'Flood';

  @override
  String get channelPath_directPath => 'Direkte';

  @override
  String channelPath_observedZeroOf(int total) {
    return '0 av $total hopp';
  }

  @override
  String channelPath_observedSomeOf(int observed, int total) {
    return '$observed av $total hopp';
  }

  @override
  String get channelPath_mapTitle => 'Rutekart';

  @override
  String get channelPath_noRepeaterLocations =>
      'Ingen posisjoner til repeatere for denne ruten.';

  @override
  String channelPath_primaryPath(int index) {
    return 'Rute $index (hovedrute)';
  }

  @override
  String get channelPath_pathLabelTitle => 'Rute';

  @override
  String get channelPath_observedPathHeader => 'Observert rute';

  @override
  String channelPath_selectedPathLabel(String label, String prefixes) {
    return '$label • $prefixes';
  }

  @override
  String get channelPath_noHopDetailsAvailable =>
      'Ingen detaljer om hopp for denne pakken.';

  @override
  String get channelPath_unknownRepeater => 'Ukjent repeater';

  @override
  String get community_title => 'Fellesskap';

  @override
  String get community_create => 'Lag fellesskap';

  @override
  String get community_createDesc =>
      'Lag et nytt fellesskap og del det med QR-kode.';

  @override
  String get community_join => 'Bli med';

  @override
  String get community_joinTitle => 'Bli med i fellesskap';

  @override
  String community_joinConfirmation(String name) {
    return 'Vil du bli med i fellesskapet «$name»?';
  }

  @override
  String get community_scanQr => 'Skann QR for fellesskap';

  @override
  String get community_scanInstructions =>
      'Pek kameraet mot QR-koden til et fellesskap';

  @override
  String get community_showQr => 'Vis QR-kode';

  @override
  String get community_publicChannel => 'Offentlig kanal for fellesskapet';

  @override
  String get community_hashtagChannel => 'Hashtag for fellesskapet';

  @override
  String get community_name => 'Navn på fellesskap';

  @override
  String get community_enterName => 'Skriv inn navn på fellesskapet';

  @override
  String community_created(String name) {
    return 'Fellesskapet «$name» er laget';
  }

  @override
  String community_joined(String name) {
    return 'Ble med i fellesskapet «$name»';
  }

  @override
  String get community_qrTitle => 'Del fellesskap';

  @override
  String community_qrInstructions(String name) {
    return 'Skann denne QR-koden for å bli med i «$name»';
  }

  @override
  String get community_hashtagPrivacyHint =>
      'Bare medlemmer av fellesskapet kan bli med i hashtag-kanalene til fellesskapet';

  @override
  String get community_invalidQrCode => 'Ugyldig QR-kode for fellesskap';

  @override
  String get community_alreadyMember => 'Allerede medlem';

  @override
  String community_alreadyMemberMessage(String name) {
    return 'Du er allerede medlem av «$name».';
  }

  @override
  String get community_addPublicChannel =>
      'Legg til offentlig kanal for fellesskapet';

  @override
  String get community_addPublicChannelHint =>
      'Legg automatisk til den offentlige kanalen for dette fellesskapet';

  @override
  String get community_noCommunities => 'Ikke med i noe fellesskap ennå';

  @override
  String get community_scanOrCreate =>
      'Skann en QR-kode eller lag et fellesskap for å komme i gang';

  @override
  String get community_manageCommunities => 'Administrer fellesskap';

  @override
  String get community_delete => 'Forlat fellesskapet';

  @override
  String community_deleteConfirm(String name) {
    return 'Forlate «$name»?';
  }

  @override
  String community_deleteChannelsWarning(int count) {
    return 'Dette sletter også $count kanal(er) og meldingene i dem.';
  }

  @override
  String community_deleted(String name) {
    return 'Forlot fellesskapet «$name»';
  }

  @override
  String get community_regenerateSecret => 'Lag ny hemmelighet';

  @override
  String community_regenerateSecretConfirm(String name) {
    return 'Lage ny hemmelig nøkkel for «$name»? Alle medlemmene må skanne den nye QR-koden for å fortsette å kommunisere.';
  }

  @override
  String get community_regenerate => 'Lag ny';

  @override
  String community_secretRegenerated(String name) {
    return 'Ny hemmelighet er laget for «$name»';
  }

  @override
  String get community_updateSecret => 'Oppdater hemmelighet';

  @override
  String community_secretUpdated(String name) {
    return 'Hemmeligheten er oppdatert for «$name»';
  }

  @override
  String community_scanToUpdateSecret(String name) {
    return 'Skann den nye QR-koden for å oppdatere hemmeligheten for «$name»';
  }

  @override
  String get community_addHashtagChannel => 'Legg til hashtag for fellesskapet';

  @override
  String get community_addHashtagChannelDesc =>
      'Legg til en hashtag-kanal for dette fellesskapet';

  @override
  String get community_selectCommunity => 'Velg fellesskap';

  @override
  String get community_regularHashtag => 'Vanlig hashtag';

  @override
  String get community_regularHashtagDesc =>
      'Offentlig hashtag (alle kan bli med)';

  @override
  String get community_communityHashtag => 'Hashtag for fellesskapet';

  @override
  String get community_communityHashtagDesc =>
      'Privat for medlemmer av fellesskapet';

  @override
  String community_forCommunity(String name) {
    return 'For $name';
  }

  @override
  String get listFilter_tooltip => 'Filtrer og sorter';

  @override
  String get listFilter_sortBy => 'Sorter etter';

  @override
  String get listFilter_latestMessages => 'Siste meldinger';

  @override
  String get listFilter_heardRecently => 'Hørt nylig';

  @override
  String get listFilter_az => 'A–Å';

  @override
  String get listFilter_filters => 'Filtre';

  @override
  String get listFilter_all => 'Alle';

  @override
  String get listFilter_favorites => 'Favoritter';

  @override
  String get listFilter_addToFavorites => 'Legg til i favoritter';

  @override
  String get listFilter_removeFromFavorites => 'Fjern fra favoritter';

  @override
  String get listFilter_users => 'Brukere';

  @override
  String get listFilter_repeaters => 'Repeatere';

  @override
  String get listFilter_roomServers => 'Room servere';

  @override
  String get listFilter_unreadOnly => 'Bare uleste';

  @override
  String get listFilter_newGroup => 'Ny gruppe';

  @override
  String get pathTrace_you => 'Du';

  @override
  String get pathTrace_failed => 'Rutesporingen mislyktes.';

  @override
  String get pathTrace_notAvailable => 'Rutesporing er ikke tilgjengelig.';

  @override
  String get pathTrace_refreshTooltip => 'Oppdater rutesporingen.';

  @override
  String get pathTrace_someHopsNoLocation =>
      'Ett eller flere av hoppene mangler posisjon!';

  @override
  String get pathTrace_clearTooltip => 'Fjern ruten.';

  @override
  String get losSelectStartEnd => 'Velg start- og sluttnode for siktlinjen.';

  @override
  String losRunFailed(String error) {
    return 'Sjekken av siktlinje mislyktes: $error';
  }

  @override
  String get losClearAllPoints => 'Fjern alle punkter';

  @override
  String get losRunToViewElevationProfile =>
      'Kjør siktlinje for å se høydeprofilen';

  @override
  String get losMenuTitle => 'Siktlinjemeny';

  @override
  String get losMenuSubtitle =>
      'Trykk på noder, eller trykk lenge på kartet for egne punkter';

  @override
  String get losShowDisplayNodes => 'Vis noder';

  @override
  String get losCustomPoints => 'Egne punkter';

  @override
  String losCustomPointLabel(int index) {
    return 'Eget $index';
  }

  @override
  String get losPointA => 'Punkt A';

  @override
  String get losPointB => 'Punkt B';

  @override
  String losAntennaA(String value, String unit) {
    return 'Antenne A: $value $unit';
  }

  @override
  String losAntennaB(String value, String unit) {
    return 'Antenne B: $value $unit';
  }

  @override
  String get losRun => 'Kjør siktlinje';

  @override
  String get losNoElevationData => 'Ingen høydedata';

  @override
  String losProfileClear(
    String distance,
    String distanceUnit,
    String clearance,
    String heightUnit,
  ) {
    return '$distance $distanceUnit, fri sikt, minste klaring $clearance $heightUnit';
  }

  @override
  String losProfileBlocked(
    String distance,
    String distanceUnit,
    String obstruction,
    String heightUnit,
  ) {
    return '$distance $distanceUnit, blokkert med $obstruction $heightUnit';
  }

  @override
  String get losStatusChecking => 'Siktlinje: sjekker...';

  @override
  String get losStatusNoData => 'Siktlinje: ingen data';

  @override
  String losStatusSummary(int clear, int total, int blocked, int unknown) {
    return 'Siktlinje: $clear/$total fri, $blocked blokkert, $unknown ukjent';
  }

  @override
  String get losErrorElevationUnavailable =>
      'Høydedata mangler for ett eller flere punkter.';

  @override
  String get losErrorInvalidInput =>
      'Ugyldige punkter eller høydedata for beregning av siktlinje.';

  @override
  String get losRenameCustomPoint => 'Gi punktet nytt navn';

  @override
  String get losPointName => 'Punktnavn';

  @override
  String get losShowPanelTooltip => 'Vis siktlinjepanelet';

  @override
  String get losHidePanelTooltip => 'Skjul siktlinjepanelet';

  @override
  String get losElevationAttribution => 'Høydedata: Open-Meteo (CC BY 4.0)';

  @override
  String get losLegendRadioHorizon => 'Radiohorisont';

  @override
  String get losLegendLosBeam => 'Siktlinje';

  @override
  String get losLegendTerrain => 'Terreng';

  @override
  String get losBlockedSpotsTitle => 'Blokkerte steder';

  @override
  String get losBlockedSpotsHint =>
      'Trykk på et blokkert sted for å markere det på kartet.';

  @override
  String losBlockedSpotChip(
    String distance,
    String distanceUnit,
    String obstruction,
    String heightUnit,
  ) {
    return '$distance $distanceUnit • $obstruction $heightUnit';
  }

  @override
  String get losSelectedObstructionTitle => 'Valgt hindring';

  @override
  String losSelectedObstructionDetails(
    String obstruction,
    String heightUnit,
    String distanceFromA,
    String distanceUnit,
    String distanceFromB,
  ) {
    return 'Blokkert med $obstruction $heightUnit, $distanceFromA fra A og $distanceFromB fra B ($distanceUnit).';
  }

  @override
  String get losFrequencyLabel => 'Frekvens';

  @override
  String get losFrequencyInfoTooltip => 'Se detaljer om beregningen';

  @override
  String get losFrequencyDialogTitle => 'Beregning av radiohorisont';

  @override
  String losFrequencyDialogDescription(
    double baselineK,
    double baselineFreq,
    double frequencyMHz,
    double kFactor,
  ) {
    return 'Med utgangspunkt i k=$baselineK ved $baselineFreq MHz justerer beregningen k-faktoren for båndet på $frequencyMHz MHz, og det gir den krumme radiohorisonten.';
  }

  @override
  String get contacts_pathTrace => 'Rutesporing';

  @override
  String get contacts_ping => 'Ping';

  @override
  String get contacts_repeaterPathTrace => 'Rutesporing til repeater';

  @override
  String get contacts_repeaterPing => 'Ping repeater';

  @override
  String get contacts_roomPathTrace => 'Rutesporing til room server';

  @override
  String get contacts_roomPing => 'Ping room server';

  @override
  String get contacts_chatTraceRoute => 'Rutesporing';

  @override
  String contacts_pathTraceTo(String name) {
    return 'Spor ruten til $name';
  }

  @override
  String get contacts_clipboardEmpty => 'Utklippstavla er tom.';

  @override
  String get contacts_clipboardReadFailed =>
      'Kunne ikke lese utklippstavla. Gi nettleseren tilgang til utklippstavla og prøv igjen.';

  @override
  String get contacts_invalidAdvertFormat => 'Ugyldige kontaktdata';

  @override
  String get contacts_contactImported => 'Kontakten er importert.';

  @override
  String get contacts_contactImportFailed => 'Kunne ikke importere kontakten.';

  @override
  String get discoveredContacts_export => 'Eksporter oppdagede kontakter';

  @override
  String get discoveredContacts_import => 'Importer oppdagede kontakter';

  @override
  String discoveredContacts_exported(String path) {
    return 'Oppdagede kontakter er eksportert til $path.';
  }

  @override
  String discoveredContacts_exportFailed(String error) {
    return 'Kunne ikke eksportere oppdagede kontakter: $error';
  }

  @override
  String discoveredContacts_imported(int count) {
    return 'Importerte $count oppdagede kontakter.';
  }

  @override
  String get discoveredContacts_importNoContacts =>
      'Fant ingen kontakter i importfila.';

  @override
  String discoveredContacts_importSummary(
    int imported,
    int skipped,
    int invalid,
  ) {
    return 'Importerte $imported oppdagede kontakter. Hoppet over $skipped som var kjent fra før, og $invalid som ikke kunne leses.';
  }

  @override
  String get discoveredContacts_importInvalidFile =>
      'Fila er ikke en eksport av oppdagede kontakter.';

  @override
  String discoveredContacts_importTooLarge(int maxMb) {
    return 'Importfila er for stor (maks $maxMb MB).';
  }

  @override
  String discoveredContacts_importFailed(String error) {
    return 'Kunne ikke importere oppdagede kontakter: $error';
  }

  @override
  String get contacts_zeroHopAdvert => 'Nullhopp-advert';

  @override
  String get contacts_floodAdvert => 'Flood-advert';

  @override
  String get contacts_copyAdvertToClipboard =>
      'Kopier advert til utklippstavla';

  @override
  String get contacts_addContactFromClipboard =>
      'Legg til kontakt fra utklippstavla';

  @override
  String get contacts_scanQrCode => 'Skann QR-kode';

  @override
  String get contacts_scanQrInstructions =>
      'Pek kameraet mot QR-koden til en MeshCore-kontakt';

  @override
  String get contacts_qrFromGallery => 'Skann QR fra galleriet';

  @override
  String get contacts_noQrCodeFound =>
      'Fant ingen QR-kode i det valgte bildet.';

  @override
  String get contacts_qrGalleryFailed => 'Kunne ikke åpne galleriet.';

  @override
  String get contacts_ShareContact => 'Kopier kontakten til utklippstavla';

  @override
  String get contacts_ShareContactZeroHop => 'Del kontakten med advert';

  @override
  String get contacts_zeroHopContactAdvertSent =>
      'Kontakten er sendt med advert.';

  @override
  String get contacts_zeroHopContactAdvertFailed =>
      'Kunne ikke sende kontakten.';

  @override
  String get contacts_contactAdvertCopied =>
      'Adverten er kopiert til utklippstavla.';

  @override
  String get contacts_contactAdvertCopyFailed =>
      'Kunne ikke kopiere adverten til utklippstavla.';

  @override
  String get notification_activityTitle => 'MeshCore-aktivitet';

  @override
  String get notification_lowBatteryTitle => 'Lavt batteri';

  @override
  String notification_lowBatteryBody(String deviceName, int percent) {
    return 'Batteriet i $deviceName er på $percent %';
  }

  @override
  String notification_messagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'meldinger',
      one: 'melding',
    );
    return '$count $_temp0';
  }

  @override
  String notification_channelMessagesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kanalmeldinger',
      one: 'kanalmelding',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newNodesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nye noder',
      one: 'ny node',
    );
    return '$count $_temp0';
  }

  @override
  String notification_newTypeDiscovered(String contactType) {
    return 'Ny $contactType oppdaget';
  }

  @override
  String get notification_receivedNewMessage => 'Mottok ny melding';

  @override
  String get notification_sharedLocation => 'Delte en posisjon';

  @override
  String notification_sharedLocationNamed(String label) {
    return 'Delte en posisjon: $label';
  }

  @override
  String notification_reacted(String emoji) {
    return 'Reagerte med $emoji';
  }

  @override
  String get notification_sentGif => 'Sendte en GIF';

  @override
  String get notification_sentImage => 'Sendte et bilde';

  @override
  String get notification_actionReply => 'Svar';

  @override
  String get notification_actionMarkRead => 'Merk som lest';

  @override
  String get notification_actionMuteChannel => 'Demp kanalen';

  @override
  String get notification_replyHint => 'Melding';

  @override
  String get notification_you => 'Du';

  @override
  String get notification_replyFailedTitle => 'Svaret ble ikke sendt';

  @override
  String get notification_replyNotConnected =>
      'Ikke koblet til en radio. Koble til igjen i MeshCore Open og send svaret på nytt.';

  @override
  String get notification_replyTooLong =>
      'Svaret er for langt til å sendes fra et varsel. Send det fra MeshCore Open i stedet.';

  @override
  String get notification_replyUnavailable =>
      'Denne samtalen finnes ikke lenger på den tilkoblede radioen.';

  @override
  String get notification_replySendFailed =>
      'Svaret ble kanskje ikke sendt. Sjekk i MeshCore Open og prøv igjen.';

  @override
  String get notification_replyAppNotRunning =>
      'MeshCore Open kjører ikke. Åpne appen og send svaret på nytt.';

  @override
  String get export_messagesTitle => 'Meldinger';

  @override
  String get export_messagesDescription =>
      'Meldinger med bokmerke, lagret som Markdown-fil.';

  @override
  String get export_locationsTitle => 'Posisjoner til kontakter';

  @override
  String get export_locationsDescription =>
      'Kontakter med kjent posisjon, lagret som GPX-fil for kartapper.';

  @override
  String get settings_exportBookmarks => 'Bokmerker';

  @override
  String get settings_exportBookmarksSuccess => 'Bokmerkene er eksportert.';

  @override
  String get settings_exportBookmarksNoBookmarks =>
      'Ingen bokmerker å eksportere.';

  @override
  String get settings_gpxExportRepeaters => 'Repeatere og room servere';

  @override
  String get settings_gpxExportContacts => 'Brukere / companions';

  @override
  String get settings_gpxExportAll => 'Alle kontakter';

  @override
  String get settings_gpxExportSuccess => 'GPX-fila er eksportert.';

  @override
  String get settings_gpxExportNoContacts => 'Ingen kontakter å eksportere.';

  @override
  String get settings_gpxExportError => 'Det oppstod en feil under eksporten.';

  @override
  String get settings_gpxExportRepeatersRoom =>
      'Posisjoner til repeatere og room servere';

  @override
  String get settings_gpxExportChat => 'Posisjoner til companions';

  @override
  String get settings_gpxExportAllContacts => 'Posisjoner til alle kontakter';

  @override
  String get settings_gpxExportShareText =>
      'Kartdata eksportert fra meshcore-open';

  @override
  String get settings_gpxExportShareSubject =>
      'Eksport av GPX-kartdata fra meshcore-open';

  @override
  String get snrIndicator_nearByRepeaters => 'Repeatere i nærheten';

  @override
  String get snrIndicator_lastSeen => 'Sist sett';

  @override
  String get snrIndicator_nearByRepeatersDescription =>
      'Repeatere radioen din hørte direkte, sist hørt først.';

  @override
  String get snrIndicator_unknownRepeater => 'Ukjent repeater';

  @override
  String get snrIndicator_unknownRepeaterHint =>
      'Denne repeateren er ikke i kontaktene dine ennå. Navn, posisjon og valg dukker opp når radioen din tar imot adverten den sender.';

  @override
  String get contactsSettings_title => 'Kontaktinnstillinger';

  @override
  String get contactsSettings_autoAddTitle => 'Legg til kontakter automatisk';

  @override
  String get contactsSettings_autoAddDescription =>
      'Legg til nye noder av disse typene i kontaktene på radioen når de høres. Andre kan legges til senere fra Oppdagede kontakter.';

  @override
  String get contactsSettings_otherTitle => 'Grenser for kontaktlista';

  @override
  String get contactsSettings_autoAddUsersTitle => 'Brukere';

  @override
  String get contactsSettings_autoAddRepeatersTitle => 'Repeatere';

  @override
  String get contactsSettings_autoAddRoomServersTitle => 'Room servere';

  @override
  String get contactsSettings_autoAddSensorsTitle => 'Sensorer';

  @override
  String get contactsSettings_overwriteOldestTitle => 'Erstatt den eldste';

  @override
  String get contactsSettings_overwriteOldestSubtitle =>
      'Erstatt den eldste kontakten som ikke er favoritt, når kontaktlista på radioen er full.';

  @override
  String get contactsSettings_hopLimit => 'Grense for hopp';

  @override
  String contactsSettings_hopLimitOption(int hops) {
    String _temp0 = intl.Intl.pluralLogic(
      hops,
      locale: localeName,
      other: '$hops',
      one: '1 (bare direkte)',
      zero: 'Ingen grense',
    );
    return '$_temp0';
  }

  @override
  String get contactsSettings_hopLimitSubtitle =>
      'Radioen legger bare til kontakter automatisk når de er færre hopp unna enn dette. Oppdagede kontakter lagrer likevel alle.';

  @override
  String get contactsSettings_evictDiscoveredContactsTitle =>
      'Begrens oppdagede kontakter';

  @override
  String contactsSettings_evictDiscoveredContactsSubtitle(int limit) {
    return 'Appen setter en grense på $limit oppføringer for lista over oppdagede kontakter, og eldre kontakter fjernes når grensen er nådd. Slå av for å ikke ha noen grense.';
  }

  @override
  String get discoveredContacts_Title => 'Oppdagede kontakter';

  @override
  String get discoveredContacts_noMatching => 'Ingen kontakter passer';

  @override
  String get discoveredContacts_searchHint => 'Søk i oppdagede kontakter';

  @override
  String get discoveredContacts_contactAdded => 'Kontakten er lagt til';

  @override
  String get discoveredContacts_addContact => 'Legg til kontakt';

  @override
  String get discoveredContacts_copyContact =>
      'Kopier kontakten til utklippstavla';

  @override
  String get discoveredContacts_deleteContact => 'Slett oppdaget kontakt';

  @override
  String get discoveredContacts_deleteContactAll =>
      'Slett alle oppdagede kontakter';

  @override
  String get discoveredContacts_deleteContactAllContent =>
      'Er du sikker på at du vil slette alle oppdagede kontakter?';

  @override
  String get discoveredContacts_scan => 'Søk etter noder i nærheten';

  @override
  String get discoveredContacts_scanTitle => 'Noder i nærheten';

  @override
  String get discoveredContacts_scanExplanation =>
      'Ber noder innenfor direkte radiorekkevidde om å si fra hvem de er. Repeatere og sensorer svarer. Room servere og companions gjør det vanligvis ikke.';

  @override
  String get discoveredContacts_scanning => 'Søker…';

  @override
  String discoveredContacts_scanFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count noder funnet',
      one: '1 node funnet',
    );
    return '$_temp0';
  }

  @override
  String get discoveredContacts_scanNoResults =>
      'Ingen noder svarte. Repeatere begrenser hvor ofte de svarer, så prøv igjen om et minutt.';

  @override
  String get discoveredContacts_scanAgain => 'Søk igjen';

  @override
  String get discoveredContacts_scanFailed => 'Kunne ikke sende søket.';

  @override
  String discoveredContacts_scanSignal(String snr, String remoteSnr) {
    return 'Signal $snr dB · de hørte oss med $remoteSnr dB';
  }

  @override
  String get discoveredContacts_scanInContacts => 'Allerede i kontaktene';

  @override
  String get discoveredContacts_scanNameLater =>
      'Navnet vises etter neste advert';

  @override
  String get chat_sendCooldown => 'Vent litt før du sender igjen.';

  @override
  String get appSettings_jumpToOldestUnread => 'Hopp til eldste uleste';

  @override
  String get appSettings_jumpToOldestUnreadSubtitle =>
      'Når du åpner en samtale med uleste meldinger, rulles det til den første uleste i stedet for den nyeste.';

  @override
  String get appSettings_autoFetchRepeaterSettings =>
      'Hent innstillingene til repeateren automatisk';

  @override
  String get appSettings_autoFetchRepeaterSettingsSubtitle =>
      'Be om alle innstillingene når innstillingene til en repeater åpnes. Hver av dem er en egen forespørsel over LoRa, så dette går sakte og bruker sendetid. Når den er av, trykker du Oppdater alle eller oppdaterer delene hver for seg.';

  @override
  String get appSettings_languageHu => 'Ungarsk';

  @override
  String get appSettings_languageJa => 'Japansk';

  @override
  String get appSettings_languageKo => 'Koreansk';

  @override
  String get radioStats_tooltip => 'Statistikk for radio og nett';

  @override
  String get radioStats_screenTitle => 'Radiostatistikk';

  @override
  String get radioStats_sectionSignal => 'Signal';

  @override
  String get radioStats_sectionAirtime => 'Sendetid';

  @override
  String get radioStats_notConnected =>
      'Koble til en enhet for å se radiostatistikk.';

  @override
  String get radioStats_firmwareTooOld =>
      'Radiostatistikk krever companion-firmware v8 eller nyere.';

  @override
  String get radioStats_waiting => 'Venter på data…';

  @override
  String radioStats_noiseFloor(int noiseDbm) {
    return 'Støygulv: $noiseDbm dBm';
  }

  @override
  String radioStats_lastRssi(int rssiDbm) {
    return 'Siste RSSI: $rssiDbm dBm';
  }

  @override
  String radioStats_lastSnr(String snr) {
    return 'Siste SNR: $snr dB';
  }

  @override
  String radioStats_txAir(int seconds) {
    return 'Sendetid TX (totalt): $seconds s';
  }

  @override
  String radioStats_rxAir(int seconds) {
    return 'Mottakstid RX (totalt): $seconds s';
  }

  @override
  String get radioStats_chartCaption =>
      'Støygulv (dBm) over de siste målingene.';

  @override
  String radioStats_stripNoise(int noiseDbm) {
    return 'Støygulv: $noiseDbm dBm';
  }

  @override
  String get radioStats_stripWaiting => 'Henter radiostatistikk…';

  @override
  String get radioStats_settingsTile => 'Radiostatistikk';

  @override
  String get radioStats_settingsSubtitle => 'Støygulv, RSSI, SNR og sendetid';

  @override
  String get translation_title => 'Oversettelse';

  @override
  String get imageMessages_enableTitle => 'Slå på bildemeldinger';

  @override
  String get imageMessages_enableSubtitle =>
      'Send bilder over nettet. Krever at en bildemodell lastes ned én gang.';

  @override
  String get imageMessages_modelSectionTitle => 'Bildemodell';

  @override
  String get imageMessages_downloadModel => 'Last ned';

  @override
  String get imageMessages_cancelDownload => 'Avbryt';

  @override
  String get imageMessages_removeModel => 'Fjern modellen';

  @override
  String get imageMessages_modelReady => 'Klar';

  @override
  String get imageMessages_modelNotPublished =>
      'Ikke publisert ennå. Denne versjonen kan ikke laste den ned.';

  @override
  String get imageMessages_downloadFailed =>
      'Bildemodellen kunne ikke lastes ned.';

  @override
  String get imageMessages_autoProcessTitle => 'Behandle bilder automatisk';

  @override
  String get imageMessages_autoProcessSubtitle =>
      'Gjenskap hvert bilde med en gang det kommer. Bruker omtrent 2 GB minne i ett sekund hver gang; la det være av for å gjenskape med et trykk i stedet.';

  @override
  String get translation_enableTitle => 'Slå på oversettelse';

  @override
  String get translation_enableSubtitle =>
      'Oversett innkommende meldinger og tillat oversettelse før sending.';

  @override
  String get translation_composerTitle => 'Oversett før sending';

  @override
  String get translation_composerSubtitle =>
      'Styrer om oversettelsesikonet i skrivefeltet er på som standard.';

  @override
  String get translation_autoIncomingTitle =>
      'Oversett innkommende meldinger automatisk';

  @override
  String get translation_autoIncomingSubtitle =>
      'Oversetter meldinger automatisk i varsler og i samtaler og kanaler.';

  @override
  String get translation_translateMessage => 'Oversett meldingen';

  @override
  String get translation_targetLanguage => 'Målspråk';

  @override
  String get translation_useAppLanguage => 'Bruk språket i appen';

  @override
  String get translation_downloadedModelLabel => 'Nedlastet modell';

  @override
  String get translation_presetModelLabel =>
      'Forhåndsvalgt Hugging Face-modell';

  @override
  String get translation_manualUrlLabel => 'Modell-URL skrevet inn selv';

  @override
  String get translation_downloadModel => 'Last ned modell';

  @override
  String get translation_downloading => 'Laster ned...';

  @override
  String get translation_working => 'Arbeider...';

  @override
  String get translation_stop => 'Stopp';

  @override
  String get translation_mergingChunks =>
      'Slår sammen nedlastede deler til den endelige fila...';

  @override
  String get translation_downloadedModels => 'Nedlastede modeller';

  @override
  String get translation_deleteModel => 'Slett modellen';

  @override
  String get translation_modelDownloaded =>
      'Oversettelsesmodellen er lastet ned.';

  @override
  String get translation_downloadStopped => 'Nedlastingen er stoppet.';

  @override
  String translation_downloadFailed(String error) {
    return 'Nedlastingen mislyktes: $error';
  }

  @override
  String get translation_enterUrlFirst => 'Skriv inn en modell-URL først.';

  @override
  String get scanner_linuxPairingShowPin => 'Vis PIN';

  @override
  String get scanner_linuxPairingHidePin => 'Skjul PIN';

  @override
  String get scanner_linuxPairingPinTitle => 'PIN for Bluetooth-paring';

  @override
  String scanner_linuxPairingPinPrompt(String deviceName) {
    return 'Skriv inn PIN for $deviceName (la feltet stå tomt hvis den ikke har noen).';
  }

  @override
  String get translation_messageTranslation => 'Oversettelse av meldinger';

  @override
  String get translation_translateBeforeSending => 'Oversett før sending';

  @override
  String get translation_composerEnabledHint =>
      'Meldinger oversettes før de sendes.';

  @override
  String get translation_composerDisabledHint =>
      'Send meldinger på språket du skrev dem på.';

  @override
  String translation_translateTo(String language) {
    return 'Oversett til $language';
  }

  @override
  String get translation_translationOptions => 'Valg for oversettelse';

  @override
  String get translation_systemLanguage => 'Systemspråk';

  @override
  String get background_serviceTitle => 'MeshCore kjører';

  @override
  String get background_serviceText => 'Holder radioen tilkoblet';

  @override
  String appSettings_translationModelDeleted(String name) {
    return 'Slettet $name';
  }

  @override
  String appSettings_translationModelDeleteFailed(String error) {
    return 'Kunne ikke slette: $error';
  }

  @override
  String channels_channelUpdateFailed(String error) {
    return 'Kunne ikke oppdatere kanalen: $error';
  }

  @override
  String get contact_typeChat => 'Samtale';

  @override
  String get contact_typeRepeater => 'Repeater';

  @override
  String get contact_typeRoom => 'Room';

  @override
  String get contact_typeSensor => 'Sensor';

  @override
  String get contact_typeUnknown => 'Ukjent';

  @override
  String get map_zoomIn => 'Zoom inn';

  @override
  String get map_zoomOut => 'Zoom ut';

  @override
  String get map_centerMap => 'Sentrer kartet';

  @override
  String channels_communityShortId(String id) {
    return 'ID: $id...';
  }

  @override
  String get pathTrace_legendGpsConfirmed => 'Bekreftet med GPS';

  @override
  String get pathTrace_legendInferred => 'Anslått posisjon';

  @override
  String get pathMap_viewSingle => 'Enkel';

  @override
  String get pathMap_viewCombined => 'Samlet';

  @override
  String get pathMap_play => 'Spill av';

  @override
  String get pathMap_pause => 'Pause';

  @override
  String get pathMap_replay => 'Spill av igjen';

  @override
  String get pathMap_stepBack => 'Forrige hopp';

  @override
  String get pathMap_stepForward => 'Neste hopp';

  @override
  String get pathMap_animationOn => 'Vis animasjon av pakken';

  @override
  String get pathMap_animationOff => 'Skjul animasjon av pakken';

  @override
  String pathMap_hopOf(int current, int total) {
    return 'Hopp $current av $total';
  }

  @override
  String pathMap_observedPaths(int count) {
    return 'Observerte ruter: $count';
  }

  @override
  String get pathMap_primary => 'Hoved';

  @override
  String pathMap_alternate(int index) {
    return 'Alt. $index';
  }

  @override
  String pathMap_hopCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hopp',
      one: '1 hopp',
    );
    return '$_temp0';
  }

  @override
  String pathMap_gpsCount(int confirmed, int total) {
    return '$confirmed/$total GPS';
  }

  @override
  String get pathMap_legendShared => 'Felles strekning';

  @override
  String get pathMap_legendEstimated => 'Anslått strekning';

  @override
  String pathMap_sharedNodeCount(int count) {
    return 'Brukt av $count ruter';
  }

  @override
  String pathMap_partialAnimation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hopp mangler posisjon, så ruten som vises, er ikke hel',
      one: '1 hopp mangler posisjon, så ruten som vises, er ikke hel',
    );
    return '$_temp0';
  }

  @override
  String get pathMap_showAllPaths => 'Vis alle';

  @override
  String get pathMap_hidePath => 'Skjul ruten';

  @override
  String get pathMap_showPath => 'Vis ruten';

  @override
  String get pathMap_collapsePanel => 'Slå sammen panelet';

  @override
  String get pathMap_expandPanel => 'Utvid panelet';

  @override
  String get pathMap_expandHopList => 'Utvid lista over hopp';

  @override
  String get pathMap_showMap => 'Vis kartet';

  @override
  String get pathMap_noLocation => 'Ingen posisjon';

  @override
  String get pathMap_followPacket => 'Lås visningen til pakken';

  @override
  String get pathMap_unfollowPacket => 'Lås opp visningen fra pakken';

  @override
  String get imageSend_title => 'Send bilde';

  @override
  String get imageSend_cropNote =>
      'Endret til 512 × 512 · sideforholdet beholdes ikke';

  @override
  String imageSend_lossyNote(int bytes) {
    return 'Komprimert til omtrent $bytes byte. Modellen hos mottakeren gjenskaper bildet, så detaljene blir annerledes.';
  }

  @override
  String get imageSend_viewOriginal => 'Original';

  @override
  String get imageSend_viewReconstruction => 'Det mottakerne ser';

  @override
  String get imageSend_reconstructionUnavailable =>
      'Denne enheten kan ikke forhåndsvise gjenskapingen.';

  @override
  String receivedImage_packetEchoes(int number, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'videresendt $count ganger',
      one: 'videresendt én gang',
      zero: 'ingen repeater hørt',
    );
    return 'Pakke $number: $_temp0';
  }

  @override
  String receivedImage_recoveryPacketEchoes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'videresendt $count ganger',
      one: 'videresendt én gang',
      zero: 'ingen repeater hørt',
    );
    return 'Gjenopprettingspakke: $_temp0';
  }

  @override
  String get imageSend_preparingPreview => 'Lager forhåndsvisning…';

  @override
  String get imageSend_tryAnother => 'Prøv en annen versjon';

  @override
  String get imageSend_versionsHint =>
      'Hver versjon gjenskapes litt forskjellig. Velg den som ligner mest på bildet ditt.';

  @override
  String imageSend_versionLabel(int number) {
    return 'Versjon $number';
  }

  @override
  String imageSend_versionPackets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pakker',
      one: '1 pakke',
    );
    return '$_temp0';
  }

  @override
  String get imageSend_modelNotDownloaded =>
      'Bildemodellen er ikke lastet ned ennå. Last den ned i Innstillinger for å sende bilder.';

  @override
  String get imageSend_originalSize => 'Original';

  @override
  String get imageSend_onAirSize => 'På lufta';

  @override
  String get imageSend_quality => 'Kvalitet';

  @override
  String get imageSend_qualityStandard => 'Standard';

  @override
  String get imageSend_qualityHigh => 'Høy';

  @override
  String get imageSend_packetsLabel => 'Pakker';

  @override
  String get imageSend_airtimeLabel => 'Sendetid';

  @override
  String get imageSend_sizeLabel => 'Nyttelast';

  @override
  String imageSend_packetsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pakker',
      one: 'pakke',
    );
    return '$count $_temp0';
  }

  @override
  String imageSend_range(String min, String max) {
    return '$min–$max';
  }

  @override
  String get imageSend_unknownValue => '—';

  @override
  String get imageSend_radioUnknownTitle => 'Ukjente radioinnstillinger';

  @override
  String get imageSend_radioUnknownBody =>
      'Koble til en enhet så sendetiden kan beregnes.';

  @override
  String get imageSend_longSendTitle => 'Lang sending';

  @override
  String imageSend_longSendBody(String duration) {
    return 'Dette holder kanalen opptatt i omtrent $duration.';
  }

  @override
  String get imageSend_floodNote =>
      'Flood-ruting: hver repeater innenfor rekkevidde sender hver pakke videre, så kanalen er opptatt lenger enn dette.';

  @override
  String get imageSend_parityTitle => 'Legg til gjenopprettingspakke';

  @override
  String get imageSend_paritySubtitle =>
      'Én ekstra pakke. Gruppemeldinger kvitteres ikke, så dette lar mottakeren bygge opp bildet igjen hvis én pakke går tapt.';

  @override
  String get imageSend_send => 'Send';

  @override
  String get imageSend_cancel => 'Avbryt';

  @override
  String get imageSend_encodeFailed => 'Bildet kunne ikke kodes.';

  @override
  String get imageSend_codecDownloading => 'Bildemodellen lastes fortsatt ned.';

  @override
  String get imageSend_codecUnavailable =>
      'Sending av bilder er ikke tilgjengelig på denne enheten.';

  @override
  String get imageSend_codecDisabled =>
      'Bildemeldinger er slått av i innstillingene.';

  @override
  String get imageSend_deviceUnsupported =>
      'Denne radioen kan ikke sende bildepakker. Koble til en enhet med companion-firmware 13 eller nyere.';

  @override
  String get imageSend_directMessagesUnsupported =>
      'Bilder sendes som gruppedata, så de kan bare sendes til en kanal, ikke i en direktemelding.';

  @override
  String get imageSend_tooLarge =>
      'Bildet ble kodet til flere pakker enn formatet tillater.';

  @override
  String imageSend_sentConfirmation(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pakker',
      one: 'pakke',
    );
    return 'Bildet er sendt som $count $_temp0.';
  }

  @override
  String imageSend_sendFailed(String error) {
    return 'Bildet kunne ikke sendes: $error';
  }

  @override
  String imageSend_sendingProgress(int sent, int total) {
    return 'Sender bilde, pakke $sent av $total';
  }

  @override
  String receivedImage_senderPrefix(String prefix) {
    return 'Node $prefix';
  }

  @override
  String receivedImage_incoming(int received, int total) {
    return '$received av $total pakker';
  }

  @override
  String get receivedImage_queued => 'Venter på dekoding';

  @override
  String get receivedImage_tapToDecode => 'Trykk for å dekode';

  @override
  String get receivedImage_decoding => 'Gjenskaper… omtrent 1 s';

  @override
  String receivedImage_incomplete(int received, int total) {
    return 'Bildet er ufullstendig: $received av $total pakker kom fram';
  }

  @override
  String get receivedImage_corrupt => 'Bildet kunne ikke gjenskapes';

  @override
  String get receivedImage_decoderMissing =>
      'Bilde mottatt, men dekoding av bilder er av';

  @override
  String get receivedImage_evicted => 'Bildet er ikke lenger lagret';

  @override
  String get receivedImage_retry => 'Prøv igjen';

  @override
  String get receivedImage_decodeAgain => 'Dekod på nytt';

  @override
  String get receivedImage_openSettings => 'Sett opp';

  @override
  String get receivedImage_tapToProcess => 'Trykk for å behandle';

  @override
  String get receivedImage_save => 'Lagre bildet';

  @override
  String receivedImage_shareCaption(int bytes) {
    return 'Gjenskapt med KI fra $bytes byte; fine detaljer er laget, ikke sendt.';
  }

  @override
  String get receivedImage_syntheticBadge => 'Gjenskapt med KI';

  @override
  String get receivedImage_packetInfo => 'Pakkeinfo';

  @override
  String get receivedImage_parityRecovered =>
      'Én pakke ble bygd opp igjen fra gjenopprettingspakken.';

  @override
  String receivedImage_decodeTime(int ms) {
    return 'Gjenskapt på $ms ms';
  }

  @override
  String get receivedImage_saveFailed => 'Kunne ikke lagre bildet';

  @override
  String receivedImage_awaiting(int bytes, int packets) {
    String _temp0 = intl.Intl.pluralLogic(
      packets,
      locale: localeName,
      other: 'pakker',
      one: 'pakke',
    );
    return '$bytes byte · $packets $_temp0';
  }

  @override
  String imageSend_secondsValue(String seconds) {
    return '$seconds s';
  }

  @override
  String imageSend_minutesSecondsValue(String minutes, String seconds) {
    return '$minutes m $seconds s';
  }

  @override
  String chat_longMessageRetryNote(int count) {
    return 'Over 158 byte: sendes høyst $count ganger';
  }

  @override
  String get reviewMode_dialogTitle => 'Starte gjennomgangsmodus?';

  @override
  String get reviewMode_dialogBody =>
      'Gjennomgangsmodus kobler til en simulert radio med eksempelkontakter, kanaler og meldinger. Ingen ekte radio trengs.';

  @override
  String get reviewMode_confirm => 'Start';

  @override
  String get reviewMode_cancel => 'Avbryt';

  @override
  String get reviewMode_banner => 'Gjennomgangsmodus, simulerte data';

  @override
  String get reviewMode_sendTest => 'Send testmelding';

  @override
  String get reviewMode_testSent => 'En testmelding kommer om litt.';

  @override
  String get reviewMode_exit => 'Avslutt';

  @override
  String reviewMode_connectFailed(String error) {
    return 'Kunne ikke starte gjennomgangsmodus: $error';
  }

  @override
  String get channels_waitForSync =>
      'Kanalene lastes fortsatt fra radioen. Prøv igjen når synkroniseringen er ferdig.';

  @override
  String channels_nameTooLong(int maxBytes) {
    return 'Navnet er for langt (maks $maxBytes byte).';
  }

  @override
  String repeater_valueRequired(String field) {
    return '$field: skriv inn en verdi';
  }

  @override
  String get repeater_floodMaxAdvert => 'Maks hopp for flood-advert';

  @override
  String get repeater_floodMaxAdvertHelper =>
      'Hvor mange hopp en flood-advert høyst kan gå (0-64, standard 8)';

  @override
  String get repeater_floodMaxUnscoped => 'Maks hopp for flood uten scope';

  @override
  String get repeater_floodMaxUnscopedHelper =>
      'Høyeste antall hopp for flood uten region-scope (0-64, standard 64). En lav verdi som 3 holder trafikk uten scope lokal.';

  @override
  String get repeater_floodMaxUnscopedUnset => 'Samme som maks hopp for flood';

  @override
  String get repeater_rxDelay => 'Mottaksforsinkelse';

  @override
  String get repeater_rxDelayHelper =>
      'Holder igjen flood-pakker som høres med svakt signal før de videresendes, så ruter med sterkt signal går først og færre duplikater sendes (0-20, 0 slår den av).';

  @override
  String get repeater_cad => 'Deteksjon av kanalaktivitet';

  @override
  String get repeater_cadHelper =>
      'Lytt etter aktivitet før sending, og vent mens kanalen er opptatt. Virker sammen med terskelen for interferens.';

  @override
  String get repeater_adcMultiplier => 'Kalibrering av batterispenning';

  @override
  String get repeater_adcMultiplierHelper =>
      'Multiplikator for målt batterispenning (0-10). 0 bruker standarden for kortet.';

  @override
  String get repeater_boardSupportNote =>
      'Ikke alle kort støtter dette. Kort uten støtte avviser endringen.';

  @override
  String get repeater_extraSf => 'Ekstra spreading factors';

  @override
  String get repeater_extraSfHelper =>
      'Opptil 3 spreading factors til å lytte på samtidig, skilt med komma (for eksempel 9,10). La feltet stå tomt for å slå av.';

  @override
  String get repeater_lr2021Only =>
      'Bare for repeatere med LR2021-radio. Andre repeatere har ikke denne innstillingen og avviser den.';

  @override
  String get losMapDetailTooltip => 'Kartdetaljer';

  @override
  String get losUnitsTooltip => 'Enheter';

  @override
  String get losDistance => 'Avstand';

  @override
  String get losClearance => 'Klaring';

  @override
  String get losBlockedBy => 'Blokkert med';

  @override
  String get losObstruction => 'Hindring';

  @override
  String losDistanceFromA(String distance) {
    return '$distance fra A';
  }

  @override
  String get losWorstBadge => 'VERST';

  @override
  String losBlockedAmount(String amount) {
    return 'Blokkert $amount';
  }

  @override
  String get losFromA => 'Fra A';

  @override
  String get losFromB => 'Fra B';

  @override
  String get losElevation => 'Høyde';

  @override
  String get losCenterOnMap => 'Sentrer på kartet';

  @override
  String get losStatusClear => 'Fri';

  @override
  String get losStatusMarginal => 'Marginal';

  @override
  String get losStatusBlocked => 'Blokkert';

  @override
  String get losStatusCheckingShort => 'Sjekker';

  @override
  String get losStatusNoResult => 'Ingen resultat';

  @override
  String get losSelectedPill => 'Valgt';

  @override
  String get gif_tapToLoad => 'Trykk for å laste GIF';

  @override
  String get gif_loadFailedRetry =>
      'Kan ikke laste GIF\nTrykk for å prøve igjen';

  @override
  String get qr_cameraPermissionDenied =>
      'Tilgang til kameraet ble avvist.\nGi tilgang til kameraet i innstillingene.';

  @override
  String get qr_cameraUnsupported => 'Kamera støttes ikke på denne enheten.';

  @override
  String get qr_cameraUnavailableTitle => 'Kameraet er ikke tilgjengelig';

  @override
  String get qr_cameraUnavailableDesktop =>
      'Appen kan ikke bruke kameraet på Windows og Linux. Skann QR-koden fra et bilde i stedet.';

  @override
  String qr_cameraStartFailed(String details) {
    return 'Kunne ikke starte kameraet.\n$details';
  }

  @override
  String get qr_flash => 'Lommelykt';

  @override
  String get qr_switchCamera => 'Bytt kamera';

  @override
  String imageMessages_downloadFailedWithError(String error) {
    return 'Bildemodellen kunne ikke lastes ned: $error';
  }

  @override
  String get map_nodeId => 'ID';

  @override
  String get map_markerHideHint => 'Skjul: skjult til du forlater kartet.';

  @override
  String get map_markerRemoveHint =>
      'Fjern: holdes skjult til du henter den tilbake fra filtermenyen.';

  @override
  String get map_markerRemoved => 'Markøren er fjernet';

  @override
  String get map_restoreRemovedMarkers => 'Hent tilbake fjernede markører';

  @override
  String map_restoreRemovedMarkersSubtitle(int count) {
    return '$count fjernet';
  }

  @override
  String map_markersRestored(int count) {
    return 'Hentet tilbake $count markører';
  }

  @override
  String get map_setLocationConfirmTitle => 'Sette som posisjonen din?';

  @override
  String map_setLocationConfirmBody(String lat, String lon) {
    return 'Noden din sender denne posisjonen i adverts:\n$lat, $lon';
  }

  @override
  String get map_setLocationAction => 'Sett posisjon';

  @override
  String get map_locationSetSuccess => 'Posisjonen til noden er oppdatert';

  @override
  String get map_locationSetFailed =>
      'Enheten bekreftet ikke den nye posisjonen. Prøv igjen.';

  @override
  String map_poiClusterTitle(int count) {
    return '$count markører her';
  }

  @override
  String map_poiClusterSemantics(int count) {
    return '$count delte markører. Trykk for å se dem.';
  }

  @override
  String map_youWithMarkers(int count) {
    return 'Du og $count markører';
  }

  @override
  String map_sharedMarkerSemantics(String label) {
    return 'Delt markør: $label';
  }

  @override
  String map_nodeMarkerSemantics(String name, String type, String status) {
    return '$name, $type, $status';
  }

  @override
  String get map_requestLocation => 'Oppdater posisjon';

  @override
  String get map_locationUpdated => 'Posisjonen er oppdatert';

  @override
  String map_locationNotShared(String name) {
    return '$name svarte uten posisjon';
  }

  @override
  String map_locationRequestFailed(String name) {
    return 'Ikke noe svar fra $name';
  }

  @override
  String mapCache_zoomLevel(int zoom) {
    return 'Zoom $zoom';
  }

  @override
  String mapCache_sizeBytes(String size) {
    return '$size B';
  }

  @override
  String mapCache_sizeKilobytes(String size) {
    return '$size kB';
  }

  @override
  String mapCache_sizeMegabytes(String size) {
    return '$size MB';
  }

  @override
  String mapCache_sizeGigabytes(String size) {
    return '$size GB';
  }

  @override
  String mapCache_downloadCancelled(int count) {
    return 'Nedlastingen er avbrutt. Lagret $count kartfliser.';
  }

  @override
  String get mapCache_tooManyTilesTitle => 'For stort område';

  @override
  String mapCache_tooManyTiles(int count, int max) {
    return 'Området trenger $count kartfliser, mer enn grensen på $max. Velg et mindre område eller lavere høyeste zoom.';
  }

  @override
  String get chat_clearChatConfirm =>
      'Dette sletter alle meldingene i denne samtalen fra denne enheten. Det kan ikke angres.';

  @override
  String get channels_clearChatConfirm =>
      'Dette sletter alle meldingene i denne kanalen fra denne enheten, også mottatte bilder. Det kan ikke angres.';

  @override
  String get channels_timeNow => 'nå';

  @override
  String channels_timeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String channels_timeHours(int hours) {
    return '$hours t';
  }

  @override
  String channels_timeDays(int days) {
    return '$days d';
  }

  @override
  String channels_indexChip(int index) {
    return 'K $index';
  }

  @override
  String get channels_hideFromList => 'Skjul fra kanallista';

  @override
  String get channels_hideFromListHint =>
      'Er fortsatt aktiv og varsler. Vises igjen når det kommer en melding.';

  @override
  String get channels_showInList => 'Vis i kanallista';

  @override
  String channels_hiddenSnack(String name) {
    return '$name er skjult. Den vises igjen når det kommer en melding.';
  }

  @override
  String channels_hiddenCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skjulte kanaler',
      one: '1 skjult kanal',
    );
    return '$_temp0';
  }

  @override
  String get channels_hiddenLabel => 'Skjult fra kanallista';

  @override
  String get reaction_unknownSender => 'Ukjent';

  @override
  String get pathMap_noSelfGpsFix => 'Den lokale noden har ikke GPS-fix';

  @override
  String pathTrace_sendFailed(String error) {
    return 'Kunne ikke sende rutesporingen: $error';
  }

  @override
  String get losErrorNoInternet => 'Høydedata krever internettilkobling';

  @override
  String get losResultStale => 'Utdatert: antennehøyden er endret';

  @override
  String losSnrValue(String snr) {
    return '$snr dB';
  }

  @override
  String losFrequencyValue(String frequency) {
    return '$frequency MHz';
  }

  @override
  String losKFactorValue(String kFactor) {
    return 'k=$kFactor';
  }

  @override
  String get losEndpointA => 'A';

  @override
  String get losEndpointB => 'B';

  @override
  String get units_km => 'km';

  @override
  String get units_mi => 'mi';

  @override
  String get units_m => 'm';

  @override
  String get units_ft => 'ft';

  @override
  String get telemetry_loading => 'Henter telemetri…';

  @override
  String telemetry_axisValue(String x, String y, String z) {
    return 'X: $x, Y: $y, Z: $z';
  }

  @override
  String telemetry_colourValue(String red, String green, String blue) {
    return 'R: $red, G: $green, B: $blue';
  }

  @override
  String telemetry_altitudeValueFeet(String feet) {
    return '$feet ft';
  }

  @override
  String telemetry_distanceValueFeet(String feet) {
    return '$feet ft';
  }

  @override
  String get settings_notConnectedError =>
      'Ikke koblet til en radio. Koble til og prøv igjen.';

  @override
  String get settings_requiresConnection =>
      'Koble til en radio for å bruke dette';

  @override
  String settings_txPowerInvalidRange(int min, int max) {
    return 'Ugyldig sendeeffekt ($min til $max dBm)';
  }

  @override
  String get settings_contactSettingsSaved => 'Kontaktinnstillingene er lagret';

  @override
  String get settings_locationClearHelper =>
      'La begge feltene stå tomme for å fjerne posisjonen din.';

  @override
  String get settings_locationCleared => 'Posisjonen er fjernet';

  @override
  String get settings_regionFetchDiscovering =>
      'Ser etter repeatere i nærheten…';

  @override
  String settings_regionFetchProgress(int current, int total) {
    return 'Spør repeater $current av $total…';
  }

  @override
  String get settings_regionFetchNoRepeaters =>
      'Ingen repeatere er kjent ennå. Legg til en repeater som kontakt, eller vent til en sender advert, og prøv igjen.';

  @override
  String get settings_regionFetchNoneResponded =>
      'Ingen repeatere i nærheten svarte. Gå nærmere en repeater og prøv igjen.';

  @override
  String appSettings_sourceSummary(String label, String description) {
    return '$label - $description';
  }

  @override
  String get appSettings_routingSection => 'Ruting';

  @override
  String get appSettings_resetRoutingToDefault =>
      'Tilbakestill rutinginnstillingene';

  @override
  String get appSettings_resetRoutingToDefaultSubtitle =>
      'Sett rutinginnstillingene i denne delen tilbake til standard';

  @override
  String get appSettings_routingResetToDefault =>
      'Rutinginnstillingene er tilbakestilt';

  @override
  String get appSettings_imageMessagesSection => 'Bildemeldinger';

  @override
  String get appSettings_showApiKey => 'Vis API-nøkkelen';

  @override
  String get appSettings_hideApiKey => 'Skjul API-nøkkelen';

  @override
  String get translation_defaultModelName => 'Modell';

  @override
  String translation_downloadProgressBytes(String fileName, String current) {
    return '$fileName: $current MB';
  }

  @override
  String translation_downloadProgressTotal(
    String fileName,
    String current,
    String total,
    String percent,
  ) {
    return '$fileName: $current / $total MB ($percent %)';
  }

  @override
  String translation_downloadedModelDetails(String size, String source) {
    return '$size MB • $source';
  }

  @override
  String get repeater_radioDisconnected => 'Radioen er frakoblet';

  @override
  String get repeater_radioDisconnectedHint =>
      'Koble til radioen igjen for å sende kommandoer, oppdatere eller lagre endringer.';

  @override
  String get repeater_cliSend => 'Send kommando';

  @override
  String get repeater_cliCopyTranscript => 'Kopier utskriften';

  @override
  String get repeater_cliShareTranscript => 'Del utskriften';

  @override
  String get repeater_cliTranscriptCopied => 'Utskriften er kopiert';

  @override
  String get repeater_cliClearHistoryConfirm =>
      'Tømme kommandohistorikken? Dette kan ikke angres.';

  @override
  String get repeater_cliSearchCommands => 'Søk i kommandoer';

  @override
  String get repeater_cliNoMatchingCommands => 'Ingen kommandoer passer';

  @override
  String get debugLog_clearConfirm =>
      'Tømme alle oppføringene i loggen? Dette kan ikke angres.';

  @override
  String get repeater_unsavedChangesTitle => 'Ulagrede endringer';

  @override
  String get repeater_unsavedChangesMessage =>
      'Du har endringer som ikke er lagret på repeateren.';

  @override
  String get repeater_discardChanges => 'Forkast';

  @override
  String repeater_actionSentNoReply(String action) {
    return '$action: kommandoen er sendt. Repeateren svarer ikke på denne kommandoen.';
  }

  @override
  String repeater_invalidSettingValue(String setting, String value) {
    return '$setting: $value er ikke gyldig';
  }

  @override
  String repeater_prvKeyLengthError(int length) {
    return 'Den private nøkkelen må være nøyaktig $length heksadesimale tegn';
  }

  @override
  String get contacts_advertFailed => 'Kunne ikke sende advert';

  @override
  String get contacts_manageGroups => 'Administrer grupper';

  @override
  String contacts_keyPrefixSemantics(String prefix) {
    return 'Nøkkelprefiks $prefix';
  }

  @override
  String community_shortId(String id) {
    return 'ID: $id…';
  }

  @override
  String get tcpConnectedToHeader => 'Koblet til';

  @override
  String get usbChooseSerialPort => 'Velg seriell port';

  @override
  String neighbors_durationSeconds(String seconds) {
    return '$seconds s';
  }

  @override
  String neighbors_durationMinutes(int minutes, String seconds) {
    return '$minutes m $seconds s';
  }

  @override
  String neighbors_durationHours(int hours, int minutes) {
    return '$hours t $minutes m';
  }

  @override
  String neighbors_durationDays(int days, int hours) {
    return '$days d $hours t';
  }

  @override
  String get networkMap_settingsSection => 'Nettkart';

  @override
  String get networkMap_uploadTitle => 'Del det radioen min hører';

  @override
  String get networkMap_uploadExplanation =>
      'Når dette er på og radioen er tilkoblet, sender appen et kort sammendrag av pakkene radioen din hører til nettkartet til MeshCore Open, så alle kan se hvilke repeatere som finnes og hvordan de henger sammen. Den sender type, rute, hopp, signalstyrke og størrelse for hver pakke, pluss navn og omtrentlig posisjon til repeatere fra deres egne adverts. Den sender aldri meldingstekst, hvem som snakker med hvem, kanalnavn, kontaktene dine eller den nøyaktige posisjonen din: posisjoner rundes av til omtrent 2 km, og appen din får en ny tilfeldig ID hver dag.';

  @override
  String get networkMap_whatWeCollect => 'Hva vi samler inn';

  @override
  String get networkMap_promptTitle => 'Vil du hjelpe til med nettkartet?';

  @override
  String get networkMap_promptBody =>
      'MeshCore Open kan dele det radioen din hører med det offentlige nettkartet på map.meshcoreopen.org, så alle kan se hvilke repeatere som finnes og hvordan de henger sammen.\n\nDen sender aldri meldingstekst, hvem som snakker med hvem, kanalnavn, kontaktene dine eller den nøyaktige posisjonen din. Posisjoner rundes av til omtrent 2 km.';

  @override
  String get networkMap_promptSettingsHint =>
      'Du kan endre dette når som helst i Innstillinger → Appinnstillinger → Nettkart.';

  @override
  String get networkMap_promptAccept => 'Del';

  @override
  String get networkMap_promptDecline => 'Nei takk';

  @override
  String get networkMap_statusOff => 'Av. Ingenting sendes.';

  @override
  String get networkMap_statusWaiting => 'På. Venter på tilkobling til radio.';

  @override
  String get networkMap_statusNothingSent => 'På. Ingenting sendt ennå.';

  @override
  String networkMap_statusLastSent(String time, int count) {
    return 'Sist sendt $time. $count pakker i dag.';
  }

  @override
  String get networkMap_sourceLocal => 'Radio (RF)';

  @override
  String get networkMap_sourceOnline => 'Internett';

  @override
  String get networkMap_sourceBoth => 'Begge';

  @override
  String get networkMap_sourceLocalHint => 'Noder radioen din har hørt';

  @override
  String get networkMap_sourceOnlineHint =>
      'Repeatere andres radioer har hørt, fra nettkartet';

  @override
  String get networkMap_sourceBothHint =>
      'Nodene radioen din har hørt, pluss nettkartet';

  @override
  String get networkMap_zoomInHint => 'Zoom inn for å se nettkartet';

  @override
  String get networkMap_loadFailed => 'Kunne ikke hente nettkartet';

  @override
  String get networkMap_inYourContacts => 'I kontaktene dine';

  @override
  String get networkMap_status => 'Status';

  @override
  String get networkMap_statusActive => 'Aktiv den siste timen';

  @override
  String get networkMap_statusRecent => 'Hørt det siste døgnet';

  @override
  String get networkMap_statusStale => 'Ikke hørt på en stund';

  @override
  String get networkMap_confirmed => 'Bekreftet';

  @override
  String get networkMap_singleSource => 'Én kilde, ikke bekreftet ennå';

  @override
  String get networkMap_reports => 'Rapporter';

  @override
  String get networkMap_locationEstimated =>
      'Omtrentlig posisjon, anslått ut fra hvem som hørte den';

  @override
  String get networkMap_locationAdvertised =>
      'Omtrentlig posisjon, fra dens egen advert';

  @override
  String get networkMap_heardByRadio => 'Hørt på radio (RF)';

  @override
  String get networkMap_internetOnly => 'Bare sett på internett';

  @override
  String get networkMap_internetOnlyHint =>
      'Hørt av andres radioer, ikke av din.';

  @override
  String get networkMap_savedNotHeard => 'Lagret kontakt, ikke hørt på radio';

  @override
  String get map_livePackets => 'Live-pakker';

  @override
  String get map_liveRadio => 'Live: radioen din';

  @override
  String get map_liveNoRadio => 'Live: koble til en radio';

  @override
  String get map_liveInternet => 'Live: MeshView, Rogaland';

  @override
  String get map_liveBoth => 'Live: radioen din og MeshView';

  @override
  String get map_liveInternetFailed => 'Live: ingen kontakt med MeshView';

  @override
  String get networkMap_inYourArea => 'I området ditt';

  @override
  String get networkMap_farAway => 'Langt unna. Administrasjon når ikke fram.';

  @override
  String get networkMap_addToContacts => 'Legg til i kontaktene';

  @override
  String get networkMap_manage => 'Administrer';

  @override
  String get networkMap_addedToContacts => 'Lagt til i kontaktene';

  @override
  String get networkMap_addFailed => 'Kunne ikke legge til i kontaktene';

  @override
  String get networkMap_unnamed => 'Repeater uten navn';

  @override
  String get holidayGreeting_halloween =>
      'God halloween|Glad halloween|Happy Halloween|Knask eller knep';

  @override
  String get holidayGreeting_thanksgiving =>
      'God thanksgiving|Happy Thanksgiving|God takkefest';

  @override
  String get holidayGreeting_christmas =>
      'God jul|Gledelig jul|Riktig god jul|Merry Christmas|God jul og godt nytt år';

  @override
  String get holidayGreeting_newYear =>
      'Godt nytt år|Godt nyttår|Happy New Year|Riktig godt nytt år';

  @override
  String get chat_loadOlderMessages => 'Last inn eldre meldinger';

  @override
  String get messageFilter_title => 'Meldingsfilter';

  @override
  String get messageFilter_settingsSubtitle =>
      'Skjul spam og gjentatte meldinger';

  @override
  String get messageFilter_enabled => 'Filtrer meldinger';

  @override
  String get messageFilter_filteringSection => 'Filtrering';

  @override
  String get messageFilter_enabledSubtitle =>
      'Gjelder alle kanaler, unntatt der det er slått av i menyen til kanalen';

  @override
  String get messageFilter_info =>
      'Skjuler spam og gjentatte meldinger i kanaler. Det kjører bare i appen og påvirker ikke companion-radioen din.';

  @override
  String get messageFilter_displayTitle => 'Filtrerte meldinger';

  @override
  String get messageFilter_displayHide => 'Skjul helt';

  @override
  String get messageFilter_displayHideSubtitle =>
      'Skjul filtrerte meldinger i stedet for å vise en plassholder';

  @override
  String get messageFilter_rulesSection => 'Dine regler';

  @override
  String messageFilter_rulesCount(int count) {
    return 'Regler ($count)';
  }

  @override
  String get messageFilter_rulesTitle => 'Regler';

  @override
  String get messageFilter_rulesHint =>
      'Skjul meldinger etter ord, uttrykk eller navn på avsender';

  @override
  String get messageFilter_rulesEmptyTitle => 'Ingen regler ennå';

  @override
  String get messageFilter_rulesEmpty =>
      'Legg til et ord, et uttrykk eller et navn på avsender for å skjule meldinger som passer';

  @override
  String get messageFilter_addRule => 'Legg til regel';

  @override
  String get messageFilter_editRule => 'Rediger regel';

  @override
  String get messageFilter_rulePattern => 'Ord, uttrykk eller navn';

  @override
  String get messageFilter_rulePatternHint => 'f.eks. meshos';

  @override
  String get messageFilter_ruleWhere => 'Se i';

  @override
  String get messageFilter_ruleFieldText => 'Meldingstekst';

  @override
  String get messageFilter_ruleFieldSender => 'Navn på avsender';

  @override
  String get messageFilter_ruleFieldBoth => 'Begge';

  @override
  String get messageFilter_ruleMatch => 'Treff';

  @override
  String get messageFilter_ruleMatchContains => 'Inneholder';

  @override
  String get messageFilter_ruleMatchWholeWord => 'Helt ord';

  @override
  String get messageFilter_ruleMatchExact => 'Nøyaktig';

  @override
  String get messageFilter_ruleDeleted => 'Regelen er slettet';

  @override
  String get messageFilter_ruleSaved => 'Regelen er lagret';

  @override
  String messageFilter_rulesDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regler slettet',
      one: '1 regel slettet',
    );
    return '$_temp0';
  }

  @override
  String get messageFilter_deleteRulesTitle => 'Slette regler?';

  @override
  String messageFilter_deleteRulesConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Slette $count regler fra meldingsfilteret?',
      one: 'Slette 1 regel fra meldingsfilteret?',
    );
    return '$_temp0';
  }

  @override
  String messageFilter_rulesTurnedOn(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regler slått på',
      one: '1 regel slått på',
    );
    return '$_temp0';
  }

  @override
  String messageFilter_rulesTurnedOff(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regler slått av',
      one: '1 regel slått av',
    );
    return '$_temp0';
  }

  @override
  String get messageFilter_searchRules => 'Søk i regler';

  @override
  String get messageFilter_rulesNoResults => 'Ingen regler passer';

  @override
  String get messageFilter_selectRules => 'Velg regler';

  @override
  String get messageFilter_turnOn => 'Slå på';

  @override
  String get messageFilter_turnOff => 'Slå av';

  @override
  String get messageFilter_automaticSection => 'Automatisk';

  @override
  String get messageFilter_duplicates => 'Gjentatte meldinger';

  @override
  String get messageFilter_duplicatesSubtitle =>
      'Sendt på nytt av én person, eller av 3 eller flere';

  @override
  String messageFilter_repeatSendsCount(int count) {
    return 'Sendinger før det regnes som gjentakelse: $count';
  }

  @override
  String get messageFilter_repeatSendsHint =>
      'Én person, hver sending innen 10 minutter etter forrige';

  @override
  String get messageFilter_repeatedCharacters => 'Gjentatte tegn';

  @override
  String get messageFilter_repeatedCharactersSubtitle =>
      'Lange rekker av ett tegn, som \"aaaaaaaaaaaaaaaaaaaa\"';

  @override
  String get messageFilter_learning => 'Lær av spamrapporter';

  @override
  String messageFilter_learningSubtitle(int spam, int notSpam) {
    return '$spam merket som spam, $notSpam som ikke spam';
  }

  @override
  String get messageFilter_resetLearning => 'Nullstill læringen';

  @override
  String get messageFilter_resetLearningSubtitle =>
      'Glem alt som er lært fra meldinger merket som spam og fra nylige meldinger';

  @override
  String get messageFilter_resetLearningNothing => 'Ingenting er lært ennå';

  @override
  String get messageFilter_resetLearningConfirm =>
      'Glemme alt filteret har lært? Reglene dine beholdes.';

  @override
  String messageFilter_filteredMessages(int count) {
    return 'Filtrerte meldinger ($count)';
  }

  @override
  String get messageFilter_filteredMessagesSubtitle =>
      'Liste med opptil 200 nylig filtrerte meldinger fra alle kanaler';

  @override
  String get messageFilter_filteredMessagesEmpty => 'Ingen filtrerte meldinger';

  @override
  String get messageFilter_ghostSingle => 'Skjult melding · Trykk for å se';

  @override
  String messageFilter_ghostMany(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count skjulte meldinger · Trykk for å se',
      one: '$count skjult melding · Trykk for å se',
    );
    return '$_temp0';
  }

  @override
  String get messageFilter_ghostSingleExpanded =>
      'Viser skjult melding · Trykk for å skjule';

  @override
  String messageFilter_ghostManyExpanded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Viser $count skjulte meldinger · Trykk for å skjule',
      one: 'Viser 1 skjult melding · Trykk for å skjule',
    );
    return '$_temp0';
  }

  @override
  String messageFilter_reasonTextRule(String pattern) {
    return 'Filtrert: passer med «$pattern»';
  }

  @override
  String messageFilter_reasonSenderRule(String pattern) {
    return 'Filtrert: avsender «$pattern»';
  }

  @override
  String get messageFilter_reasonRepeatedCharacters =>
      'Filtrert: gjentatte tegn';

  @override
  String get messageFilter_reasonDuplicate => 'Filtrert: gjentatt melding';

  @override
  String get messageFilter_reasonCrossSenderDuplicate =>
      'Filtrert: samme melding fra flere avsendere';

  @override
  String get messageFilter_reasonLearned =>
      'Filtrert: ligner på meldinger du har merket som spam';

  @override
  String get messageFilter_reasonManual => 'Filtrert: du merket denne som spam';

  @override
  String get messageFilter_notSpam => 'Ikke spam';

  @override
  String get messageFilter_hideAgain => 'Skjul';

  @override
  String get messageFilter_markSpam => 'Merk som spam';

  @override
  String get messageFilter_markedSpam => 'Merket som spam';

  @override
  String get messageFilter_markedNotSpam => 'Merket som ikke spam';

  @override
  String get messageFilter_filterSender => 'Filtrer denne avsenderen';

  @override
  String messageFilter_filterSenderConfirm(String name) {
    return 'Skjule alle meldinger fra «$name»?';
  }

  @override
  String get messageFilter_filterLikeThis => 'Filtrer meldinger som denne…';

  @override
  String get messageFilter_channelToggle => 'Filtrer meldinger i denne kanalen';

  @override
  String get messageFilter_ghostIconTooltip =>
      'Skjult av meldingsfilteret ditt';

  @override
  String appBar_offlineSubtitle(String name) {
    return 'Frakoblet · $name';
  }

  @override
  String get appBar_offline => 'Frakoblet';

  @override
  String get appBar_reconnecting => 'Kobler til igjen…';

  @override
  String get connectSheet_title => 'Koble til en radio';

  @override
  String connectSheet_reconnect(String name) {
    return 'Koble til $name igjen';
  }

  @override
  String get connectSheet_chooseRadio => 'Velg en radio';

  @override
  String get connectSheet_chooseRadioSubtitle => 'Bluetooth, USB eller TCP';

  @override
  String get connectSheet_stopReconnecting => 'Slutt å prøve å koble til igjen';

  @override
  String connectSheet_reconnectFailed(String name) {
    return 'Fikk ikke kontakt med $name. Sjekk at den er på og i nærheten.';
  }

  @override
  String get chat_composerOffline => 'Koble til en radio for å sende meldinger';

  @override
  String get modelDownload_notDownloaded => 'Ikke lastet ned';

  @override
  String get modelDownload_downloading => 'Laster ned';

  @override
  String get modelDownload_active => 'Aktiv';

  @override
  String get modelDownload_failed => 'Kunne ikke laste ned';

  @override
  String get modelDownload_incomplete => 'Ufullstendig';

  @override
  String get modelDownload_verifying => 'Kontrollerer nedlastingen';

  @override
  String get modelDownload_useModel => 'Bruk denne modellen';

  @override
  String modelDownload_removeFailed(String error) {
    return 'Kunne ikke fjerne modellen: $error';
  }

  @override
  String modelDownload_progress(String current, String total, String percent) {
    return '$current / $total MB ($percent %)';
  }

  @override
  String get chatCompression_title => 'Komprimering';

  @override
  String chatCompression_label(String mode) {
    return 'Komprimering: $mode';
  }

  @override
  String get chatCompression_off => 'Av';

  @override
  String get chatCompression_smaz => 'SMAZ';

  @override
  String get chatCompression_cyr2lat => 'Cyr2Lat';

  @override
  String get chatCompression_sheetSubtitle =>
      'Gjelder meldinger du sender i denne samtalen. Lagret på denne telefonen.';

  @override
  String get chatCompression_offDescription =>
      'Sender teksten slik du skrev den. Alle apper kan lese den.';

  @override
  String get chatCompression_smazDescription =>
      'Krymper engelsk tekst. Brukes bare når meldingen blir kortere. Apper uten SMAZ viser \"s:…\" i stedet for teksten din.';

  @override
  String get chatCompression_cyr2latDescription =>
      'Bytter kyrilliske bokstaver med lignende latinske (А→A). Alle apper kan lese den, men tegnene endres. Ikke tapsfritt.';

  @override
  String get chatCompression_profile => 'Cyr2Lat-profil';

  @override
  String get chatCompression_noStorageId =>
      'Kan ikke endre komprimering før denne kanalen er synkronisert fra radioen.';

  @override
  String get chatCompression_saveFailed =>
      'Kunne ikke lagre komprimeringsinnstillingen. Viser den lagrede.';

  @override
  String get messageMeta_smazCompressed => 'Komprimert med SMAZ';

  @override
  String get addContact_title => 'Legg til kontakt';

  @override
  String get addContact_infoBanner =>
      'Kjenner du den offentlige nøkkelen til noen du vil kontakte, kan du legge dem til selv uten å vente på at de sender advert.';

  @override
  String get addContact_contactType => 'Kontakttype';

  @override
  String get addContact_name => 'Navn';

  @override
  String get addContact_nameRequired => 'Skriv inn et navn';

  @override
  String get addContact_publicKeyHex => 'Offentlig nøkkel (heks)';

  @override
  String get addContact_publicKeyRequired => 'Skriv inn en offentlig nøkkel';

  @override
  String get addContact_publicKeyInvalid =>
      'Den offentlige nøkkelen må være 64 heksadesimale tegn (32 byte)';

  @override
  String get addContact_clipboardKeyLoaded =>
      'Den offentlige nøkkelen er fylt inn. Velg kontakttype, skriv inn et navn og trykk Lagre.';

  @override
  String get addContact_fromDiscovered => 'Legg til fra Oppdagede kontakter';

  @override
  String get addContact_saveFailed => 'Kunne ikke legge til kontakten.';

  @override
  String get coordinateMap_title => 'Posisjon';

  @override
  String get coordinate_copyLocation => 'Kopier posisjonen';

  @override
  String get coordinate_openInMaps => 'Åpne i kart';

  @override
  String get coordinate_copied => 'Posisjonen er kopiert';

  @override
  String get chess_menuGames => 'Sjakkpartier';

  @override
  String chess_menuGamesCount(int count) {
    return 'Sjakkpartier ($count)';
  }

  @override
  String get chess_sheetTitle => 'Sjakk';

  @override
  String get chess_sectionNewGame => 'Nytt parti';

  @override
  String get chess_sectionYourGames => 'Dine partier';

  @override
  String get chess_sectionInvites => 'Åpne invitasjoner';

  @override
  String get chess_sectionLive => 'Pågående partier';

  @override
  String get chess_sectionFinished => 'Ferdige';

  @override
  String get chess_newChallenge => 'Utfordre noen';

  @override
  String get chess_newChallengeSubtitle =>
      'Velg noen som er hørt nylig i denne kanalen';

  @override
  String get chess_newOpenInvite => 'Legg ut en åpen invitasjon';

  @override
  String get chess_newOpenInviteSubtitle => 'Alle i denne kanalen kan godta';

  @override
  String get chess_emptyTitle => 'Ingen partier ennå';

  @override
  String get chess_emptySubtitle =>
      'Utfordre noen eller legg ut en åpen invitasjon. Alle i kanalen kan se på.';

  @override
  String chess_vs(String white, String black) {
    return '$white mot $black';
  }

  @override
  String get chess_unknownPlayer => 'Ukjent';

  @override
  String chess_rowChallenge(String inviter, String target) {
    return '$inviter utfordret $target';
  }

  @override
  String get chess_rowYourOpenInvite => 'Din åpne invitasjon';

  @override
  String chess_rowYourChallenge(String name) {
    return 'Du utfordret $name';
  }

  @override
  String chess_rowInviteFrom(String name) {
    return 'Parti med $name';
  }

  @override
  String get chess_rowStarting => 'Venter på at partiet skal starte';

  @override
  String chess_rowMoveTurn(int number, String turn) {
    return 'Trekk $number · $turn';
  }

  @override
  String chess_rowOpenInvite(String name) {
    return '$name ser etter et parti';
  }

  @override
  String chess_rowChallengedYou(String name) {
    return '$name utfordret deg';
  }

  @override
  String chess_rowInviteDetails(String deadline) {
    return 'Tid per trekk: $deadline';
  }

  @override
  String get chess_accept => 'Godta';

  @override
  String get chess_decline => 'Avslå';

  @override
  String get chess_remove => 'Fjern';

  @override
  String get chess_cancelInvite => 'Trekk tilbake invitasjonen';

  @override
  String get chess_cancelInviteTitle => 'Trekke tilbake denne invitasjonen?';

  @override
  String get chess_sendFailed =>
      'Kunne ikke sende. Sjekk tilkoblingen til radioen.';

  @override
  String chess_challengeSent(String name) {
    return 'Utfordringen er sendt til $name';
  }

  @override
  String get chess_inviteSent => 'Den åpne invitasjonen er lagt ut';

  @override
  String get chess_pickOpponent => 'Hvem vil du utfordre';

  @override
  String get chess_noRecentSenders =>
      'Ingen har skrevet i denne kanalen nylig.';

  @override
  String get chess_deadlineLabel => 'Tid per trekk';

  @override
  String get chess_deadlineNone => 'Ingen grense';

  @override
  String get chess_deadline15m => '15 minutter';

  @override
  String get chess_deadline1h => '1 time';

  @override
  String get chess_deadline6h => '6 timer';

  @override
  String get chess_deadline1d => '1 døgn';

  @override
  String get chess_deadline3d => '3 døgn';

  @override
  String get chess_colourLabel => 'Din farge';

  @override
  String get chess_colourRandom => 'Tilfeldig';

  @override
  String get chess_colourWhite => 'Hvit';

  @override
  String get chess_colourBlack => 'Svart';

  @override
  String get chess_sendChallenge => 'Send utfordring';

  @override
  String get chess_postInvite => 'Legg ut invitasjon';

  @override
  String get chess_gameGone => 'Dette partiet er ikke lenger tilgjengelig.';

  @override
  String chess_playerYou(String name) {
    return '$name (deg)';
  }

  @override
  String get chess_toMoveChip => 'I trekket';

  @override
  String get chess_statusYourMove => 'Ditt trekk';

  @override
  String chess_statusWaiting(String name) {
    return 'Venter på $name';
  }

  @override
  String chess_statusToMove(String name) {
    return '$name er i trekket';
  }

  @override
  String chess_statusTimeLeft(String time) {
    return '$time igjen på dette trekket';
  }

  @override
  String get chess_statusOverdue => 'Tiden for dette trekket er ute';

  @override
  String chess_statusDrawOffered(String name) {
    return '$name tilbyr remis';
  }

  @override
  String get chess_statusUnknownPosition => 'Brettet vises med neste trekk.';

  @override
  String get chess_statusUnverified =>
      'Spillerne er ikke bekreftet ennå. Be om oppdatering for å sjekke dem.';

  @override
  String get chess_statusPlayersUnchecked =>
      'Spillerne er ikke bekreftet: denne telefonen hørte ikke invitasjonen.';

  @override
  String get chess_statusMoveUnconfirmed =>
      'Trekket ditt gikk kanskje ikke ut. Trykk Be om oppdatering for å sende det på nytt.';

  @override
  String get chess_actionResign => 'Gi opp';

  @override
  String get chess_actionOfferDraw => 'Tilby remis';

  @override
  String get chess_actionAcceptDraw => 'Godta remis';

  @override
  String get chess_actionClaimTimeout => 'Krev seier på tid';

  @override
  String get chess_actionNudge => 'Be om oppdatering';

  @override
  String get chess_actionNudgeTooltip =>
      'Be spillerne sende siste trekk på nytt';

  @override
  String get chess_resignConfirmTitle => 'Gi opp dette partiet?';

  @override
  String get chess_resignConfirmBody => 'Motstanderen din vinner.';

  @override
  String get chess_movesTitle => 'Trekk';

  @override
  String get chess_noMovesYet => 'Ingen trekk ennå';

  @override
  String get chess_movesMissed => '(gikk tapt)';

  @override
  String get chess_promoteTitle => 'Forfrem til';

  @override
  String get chess_pieceQueen => 'Dronning';

  @override
  String get chess_pieceRook => 'Tårn';

  @override
  String get chess_pieceBishop => 'Løper';

  @override
  String get chess_pieceKnight => 'Springer';

  @override
  String get chess_pieceKing => 'Konge';

  @override
  String get chess_piecePawn => 'Bonde';

  @override
  String chess_squareWhitePiece(String square, String piece) {
    return '$square: $piece, hvit';
  }

  @override
  String chess_squareBlackPiece(String square, String piece) {
    return '$square: $piece, svart';
  }

  @override
  String get chess_resultDraw => 'Remis';

  @override
  String chess_resultWon(String name) {
    return '$name vant';
  }

  @override
  String chess_resultWithReason(String result, String reason) {
    return '$result · $reason';
  }

  @override
  String get chess_endCheckmate => 'Sjakkmatt';

  @override
  String get chess_endResignation => 'Oppgitt';

  @override
  String get chess_endTimeout => 'På tid';

  @override
  String get chess_endDrawAgreed => 'Remis etter avtale';

  @override
  String get chess_endStalemate => 'Patt';

  @override
  String get chess_endInsufficient => 'For lite materiell til matt';

  @override
  String get chess_endFiftyMoves => '50-trekksregelen';

  @override
  String get chess_endRepetition => 'Gjentakelse';

  @override
  String get chess_endCancelled => 'Invitasjonen er trukket tilbake';

  @override
  String get chess_endDeclined => 'Utfordringen er avslått';

  @override
  String get chess_endExpired => 'Invitasjonen er utløpt';

  @override
  String get chess_endTaken => 'Noen andre godtok først';

  @override
  String chess_timeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String chess_timeHours(int hours, int minutes) {
    return '$hours t $minutes min';
  }

  @override
  String chess_timeDays(int days, int hours) {
    return '$days d $hours t';
  }

  @override
  String get chess_notificationSender => 'Sjakk';

  @override
  String chess_notifyChallenge(String name) {
    return '$name utfordret deg til et parti';
  }

  @override
  String chess_notifyAccepted(String name) {
    return '$name godtok partiet ditt';
  }

  @override
  String chess_notifyAcceptedYourMove(String name) {
    return '$name godtok partiet ditt. Du spiller hvit, ditt trekk.';
  }

  @override
  String chess_notifyDeclined(String name) {
    return '$name avslo utfordringen din';
  }

  @override
  String get chess_notifyTaken => 'Noen andre godtok det partiet først';

  @override
  String get chess_notifyGameStartedYourMove =>
      'Partiet ditt har startet. Du spiller hvit, ditt trekk.';

  @override
  String chess_notifyYourMove(String name, String move) {
    return '$name spilte $move. Ditt trekk.';
  }

  @override
  String chess_notifyGameOver(String name) {
    return 'Partiet ditt med $name er over';
  }

  @override
  String chess_notifyResigned(String name) {
    return '$name ga opp. Du vinner.';
  }

  @override
  String chess_notifyDrawOffered(String name) {
    return '$name tilbyr remis';
  }

  @override
  String chess_notifyDrawAccepted(String name) {
    return '$name godtok remis';
  }

  @override
  String chess_notifyTimeout(String name) {
    return '$name krevde seier på tid';
  }

  @override
  String get messageUrlImageLoadFailed => 'Kunne ikke laste bildet';

  @override
  String get map_antennaCoverage => 'Antennedekning';

  @override
  String get coverage_title => 'Antennedekning';

  @override
  String get coverage_emptyTitle => 'Ingen antennesteder ennå';

  @override
  String get coverage_emptyHint =>
      'Trykk lenge på kartet eller trykk på en node for å legge til et sted';

  @override
  String coverage_siteName(int number) {
    return 'Sted $number';
  }

  @override
  String get coverage_layersHeader => 'Lag';

  @override
  String coverage_layerSummary(
    String radius,
    String radiusUnit,
    String siteHeight,
    String receiverHeight,
    String heightUnit,
  ) {
    return '$radius $radiusUnit · sted $siteHeight $heightUnit · mottaker $receiverHeight $heightUnit';
  }

  @override
  String coverage_inSight(String percent, String elevation, String unit) {
    return '$percent % i siktlinje · bakken $elevation $unit';
  }

  @override
  String coverage_loadingTerrain(int loaded, int total) {
    return 'Henter terreng $loaded av $total';
  }

  @override
  String get coverage_calculating => 'Beregner siktlinje';

  @override
  String get coverage_notCalculated => 'Vises når laget er synlig';

  @override
  String get coverage_failed =>
      'Terrengdata er ikke tilgjengelig. Sjekk tilkoblingen og prøv igjen.';

  @override
  String get coverage_showLayer => 'Vis laget';

  @override
  String get coverage_hideLayer => 'Skjul laget';

  @override
  String get coverage_layerActions => 'Handlinger for laget';

  @override
  String get coverage_menuTooltip => 'Flere valg';

  @override
  String get coverage_layerSettings => 'Innstillinger for laget';

  @override
  String get coverage_rename => 'Gi nytt navn';

  @override
  String get coverage_renameTitle => 'Gi stedet nytt navn';

  @override
  String get coverage_siteNameLabel => 'Navn på sted';

  @override
  String get coverage_goToSite => 'Gå til stedet';

  @override
  String get coverage_removeTitle => 'Fjerne laget?';

  @override
  String coverage_removeBody(String name) {
    return '$name fjernes fra kartet.';
  }

  @override
  String get coverage_removeAll => 'Fjern alle lag';

  @override
  String get coverage_removeAllTitle => 'Fjerne alle lag?';

  @override
  String get coverage_removeAllBody => 'Alle antennesteder fjernes fra kartet.';

  @override
  String get coverage_radius => 'Radius';

  @override
  String coverage_radiusValue(String value, String unit) {
    return '$value $unit';
  }

  @override
  String coverage_siteHeight(String value, String unit) {
    return 'Antennehøyde på stedet: $value $unit';
  }

  @override
  String coverage_receiverHeight(String value, String unit) {
    return 'Høyde på mottakerantenne: $value $unit';
  }

  @override
  String get coverage_heightHint => 'Høyde over bakken';

  @override
  String get coverage_color => 'Farge';

  @override
  String coverage_colorOption(int number) {
    return 'Farge $number';
  }

  @override
  String get coverage_attribution =>
      'Terreng: Mapzen terrain tiles, Kartverket (Norge). Bare terreng: trær og bygninger er ikke med.';

  @override
  String get map_mapType => 'Karttype';

  @override
  String get channelCheck_title => 'Kanalsjekk';

  @override
  String get channelCheck_settingsSubtitle =>
      'Kanaler og regioner for området ditt, etter MeshNO-standarden';

  @override
  String get channelCheck_place => 'Sted';

  @override
  String get channelCheck_noPlace =>
      'Velg et sted for å se hvilke kanaler det skal ha';

  @override
  String channelCheck_placeLabel(String post, String name) {
    return '$post $name';
  }

  @override
  String channelCheck_nearest(String km) {
    return 'Nærmeste postnummerpunkt, $km km unna';
  }

  @override
  String get channelCheck_useNodePosition => 'Nodens posisjon';

  @override
  String get channelCheck_noNodePosition => 'Noden har ingen posisjon';

  @override
  String get channelCheck_postcode => 'Postnummer';

  @override
  String get channelCheck_postcodeHint => 'Fire sifre';

  @override
  String channelCheck_postcodeUnknown(String post) {
    return 'Fant ingen kanaler for postnummer $post';
  }

  @override
  String get channelCheck_pickOnMap => 'Kart';

  @override
  String get channelCheck_tooFar =>
      'Ingen postnummerpunkt innenfor 50 km. Reglene dekker fastlands-Norge.';

  @override
  String get channelCheck_channelsForPlace => 'Kanaler for dette stedet';

  @override
  String get channelCheck_otherChannels => 'Andre kanaler på radioen';

  @override
  String get channelCheck_unchanged => 'Ikke dekket av reglene, endres ikke';

  @override
  String get channelCheck_stateOk => 'OK';

  @override
  String get channelCheck_stateMissing => 'Mangler';

  @override
  String get channelCheck_stateWrongRegion => 'Feil region';

  @override
  String get channelCheck_stateWrongKey => 'Feil nøkkel';

  @override
  String channelCheck_region(String region) {
    return 'Region: $region';
  }

  @override
  String channelCheck_regionNow(String region) {
    return 'Nå: $region';
  }

  @override
  String get channelCheck_regionNone => 'ingen';

  @override
  String get channelCheck_neighbour => 'Naboområde';

  @override
  String get channelCheck_regionNotFetched =>
      'Ikke blant regionene hentet fra repeatere';

  @override
  String get channelCheck_fetchRegions => 'Hent regioner fra repeatere';

  @override
  String channelCheck_fixSelected(int count) {
    return 'Rett valgte ($count)';
  }

  @override
  String get channelCheck_allGood => 'Alt som er valgt, følger reglene';

  @override
  String get channelCheck_fixing => 'Retter kanaler';

  @override
  String channelCheck_fixed(int count) {
    return 'Rettet $count kanaler';
  }

  @override
  String get channelCheck_loadFailed =>
      'Kunne ikke lese scope-reglene som er bygd inn i appen. Detaljene står i appens logg.';

  @override
  String get channelCheck_fixFailed =>
      'Ikke alle kanalene ble endret. Sjekk tilkoblingen til radioen og prøv igjen. Detaljene står i appens logg.';

  @override
  String channelCheck_rulesInfo(String standard, String built) {
    return 'Regler: $standard, bygd $built';
  }

  @override
  String get repeater_accessRegionsTitle => 'Tilgang og regioner';

  @override
  String get repeater_aclAdd => 'Legg til companion';

  @override
  String get repeater_aclAddAction => 'Legg til companion';

  @override
  String get repeater_aclEmpty => 'Ingen companions i ACL';

  @override
  String get repeater_aclInvalidPubkey =>
      'Skriv inn hele den offentlige nøkkelen (64 heksadesimale tegn)';

  @override
  String repeater_aclLoadFailed(String error) {
    return 'Kunne ikke hente ACL: $error';
  }

  @override
  String get repeater_aclLoadHint =>
      'Trykk oppdater for å hente ACL fra repeateren';

  @override
  String get repeater_aclManualAdd => 'Legg til';

  @override
  String get repeater_aclManualEntry => 'Offentlig nøkkel';

  @override
  String get repeater_aclManualEntryHelper =>
      'Hele den offentlige nøkkelen i heks (64 tegn)';

  @override
  String get repeater_aclNoCompanionsFound => 'Fant ingen companions';

  @override
  String get repeater_aclRefresh => 'Oppdater ACL';

  @override
  String repeater_aclRemoveAction(String name) {
    return 'Fjern $name';
  }

  @override
  String repeater_aclRemoveConfirmMessage(String name) {
    return 'Fjerne $name fra ACL?';
  }

  @override
  String get repeater_aclRemoveConfirmTitle => 'Fjern fra ACL';

  @override
  String get repeater_aclRemoveTooltip => 'Fjern fra ACL';

  @override
  String get repeater_aclRole => 'Rolle';

  @override
  String get repeater_aclRoleAdmin => 'Admin';

  @override
  String get repeater_aclRoleGuest => 'Gjest';

  @override
  String get repeater_aclRoleReadOnly => 'Bare lesing';

  @override
  String get repeater_aclRoleReadWrite => 'Lesing og skriving';

  @override
  String get repeater_aclScreenTitle => 'Tilgangsliste (ACL)';

  @override
  String get repeater_aclSearch => 'Søk i companions';

  @override
  String get repeater_aclTileSubtitle =>
      'Companions som kan logge inn på denne repeateren';

  @override
  String get repeater_aclTitle => 'Tilgangskontroll';

  @override
  String get repeater_aclUnknownNode => 'Ukjent node';

  @override
  String get repeater_cliCommandCopied => 'Kommandoen er kopiert';

  @override
  String get repeater_cliResendCommand => 'Send kommandoen på nytt';

  @override
  String get repeater_regionsAdd => 'Legg til region';

  @override
  String get repeater_regionsAddAction => 'Legg til region';

  @override
  String get repeater_regionsDefault => 'Standardregion';

  @override
  String get repeater_regionsDefaultHelper =>
      'Scope for repeaterens egen trafikk';

  @override
  String get repeater_regionsDefaultNone => 'Ingen';

  @override
  String get repeater_regionsEmpty => 'Ingen regioner definert';

  @override
  String get repeater_regionsFloodAllowed => 'Flood tillatt';

  @override
  String get repeater_regionsFloodAllowTooltip => 'Tillat flood';

  @override
  String get repeater_regionsFloodDenied => 'Flood avvist';

  @override
  String get repeater_regionsFloodDenyTooltip => 'Avvis flood';

  @override
  String get repeater_regionsHome => 'Hjemregion';

  @override
  String get repeater_regionsHomeHelper =>
      'Hvor i regiontreet denne repeateren hører hjemme';

  @override
  String repeater_regionsLoadFailed(String error) {
    return 'Kunne ikke hente regioner: $error';
  }

  @override
  String get repeater_regionsLoadHint =>
      'Trykk oppdater for å hente regioner fra repeateren';

  @override
  String get repeater_regionsRefresh => 'Oppdater regioner';

  @override
  String repeater_regionsRemoveAction(String name) {
    return 'Fjern $name';
  }

  @override
  String repeater_regionsRemoveConfirmMessage(String name) {
    return 'Fjerne $name fra repeateren?';
  }

  @override
  String get repeater_regionsRemoveConfirmTitle => 'Fjern region';

  @override
  String get repeater_regionsRemoveTooltip => 'Fjern region';

  @override
  String get repeater_regionsScreenTitle => 'Regioner på repeateren';

  @override
  String get repeater_regionsTileSubtitle =>
      'Flood-regioner og hjemregion for denne repeateren';

  @override
  String get repeater_regionsTitle => 'Regioner';

  @override
  String get repeater_regionsWildcard => 'Uten scope (*)';

  @override
  String get repeater_startOta => 'Start OTA';

  @override
  String get repeater_startOtaConfirm =>
      'Dette setter repeateren i OTA-modus. Fortsette?';

  @override
  String get repeater_startOtaSubtitle => 'Setter repeateren i OTA-modus';

  @override
  String deviceInfo_lastConnectedAgo(String time) {
    return 'Sist tilkoblet $time';
  }

  @override
  String get deviceInfo_lastConnectedJustNow => 'Sist tilkoblet akkurat nå';

  @override
  String get deviceInfo_storage => 'Lagring';

  @override
  String deviceInfo_storageOf(String total) {
    return '/ $total kB';
  }

  @override
  String deviceInfo_ofMax(String max) {
    return '/ $max';
  }

  @override
  String deviceInfo_volts(String volts) {
    return '$volts V';
  }

  @override
  String get deviceInfo_device => 'Enhet';

  @override
  String get deviceInfo_model => 'Modell';

  @override
  String get deviceInfo_buildDate => 'Byggedato';

  @override
  String get deviceInfo_runningSince => 'Kjørt siden';

  @override
  String get deviceInfo_radioClock => 'Radioklokke';

  @override
  String deviceInfo_clockBehind(String duration) {
    return '$duration bak';
  }

  @override
  String deviceInfo_clockAhead(String duration) {
    return '$duration foran';
  }

  @override
  String get deviceInfo_clockInSync => 'Synkronisert';

  @override
  String get deviceInfo_connection => 'Tilkobling';

  @override
  String get deviceInfo_link => 'Kobling';

  @override
  String get deviceInfo_connectedSince => 'Tilkoblet siden';

  @override
  String get deviceInfo_lastConnected => 'Sist tilkoblet';

  @override
  String get deviceInfo_signal => 'Signal';

  @override
  String get deviceInfo_signalUpdated => 'Oppdateres hvert 10. sekund';

  @override
  String deviceInfo_dbm(int dbm) {
    return '$dbm dBm';
  }

  @override
  String get deviceInfo_blePin => 'Bluetooth-PIN';

  @override
  String get deviceInfo_pinFixed => 'Fast';

  @override
  String get deviceInfo_pinNotFixed => 'Ikke fast';

  @override
  String get deviceInfo_pinNotFixedHint => 'Tilfeldig eller 123456';

  @override
  String get deviceInfo_reportPinNotFixed =>
      'Ikke fast (tilfeldig eller standard)';

  @override
  String get deviceInfo_locationSet => 'Satt';

  @override
  String get deviceInfo_locationNotSet => 'Ikke satt';

  @override
  String get deviceInfo_showPin => 'Vis PIN';

  @override
  String get deviceInfo_hidePin => 'Skjul PIN';

  @override
  String get deviceInfo_frequency => 'Frekvens';

  @override
  String deviceInfo_khz(String khz) {
    return '$khz kHz';
  }

  @override
  String get deviceInfo_txPower => 'Sendeeffekt';

  @override
  String get deviceInfo_hashSize => 'Hash-størrelse';

  @override
  String get deviceInfo_repeat => 'Videresending';

  @override
  String get deviceInfo_on => 'På';

  @override
  String get deviceInfo_off => 'Av';

  @override
  String get deviceInfo_airtimeDescription => 'Totalt siden radioen startet';

  @override
  String get deviceInfo_privacy => 'Personvern';

  @override
  String get deviceInfo_transmit => 'Sending';

  @override
  String get deviceInfo_receive => 'Mottak';

  @override
  String get deviceInfo_telemetryDescription =>
      'Fra radioen din, oppdatert når siden åpnes eller oppdateres';

  @override
  String get deviceInfo_asText => 'Som tekst';

  @override
  String get deviceInfo_viewAsText => 'Vis som tekst';

  @override
  String get deviceInfo_copied => 'Enhetsinfo er kopiert';

  @override
  String get deviceInfo_saved => 'Enhetsinfo er lagret';

  @override
  String get deviceInfo_reportGenerated => 'Laget';

  @override
  String get deviceInfo_protocolVersion => 'Protokollversjon';

  @override
  String get deviceInfo_customVars => 'Egne variabler';

  @override
  String get deviceInfo_maxTxPower => 'Maks sendeeffekt';

  @override
  String get deviceInfo_noiseFloor => 'Støygulv';

  @override
  String get deviceInfo_lastRssi => 'Siste RSSI';

  @override
  String get deviceInfo_lastSnr => 'Siste SNR';

  @override
  String deviceInfo_db(String db) {
    return '$db dB';
  }

  @override
  String deviceInfo_durationDays(int days, int hours) {
    return '$days d $hours t';
  }

  @override
  String deviceInfo_durationHours(int hours, int minutes) {
    return '$hours t $minutes m';
  }

  @override
  String deviceInfo_durationMinutes(int minutes, int seconds) {
    return '$minutes m $seconds s';
  }

  @override
  String deviceInfo_durationSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String deviceInfo_forDays(int days, int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days døgn',
      one: '1 døgn',
    );
    String _temp1 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours timer',
      one: '1 time',
    );
    return '$_temp0 $_temp1';
  }

  @override
  String deviceInfo_forDaysOnly(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days døgn',
      one: '1 døgn',
    );
    return '$_temp0';
  }

  @override
  String deviceInfo_forHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: '$hours timer',
      one: '1 time',
    );
    return '$_temp0';
  }

  @override
  String deviceInfo_forMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String deviceInfo_forSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String deviceInfo_dayTime(String day, String time) {
    return '$day, $time';
  }

  @override
  String deviceInfo_valueWithDetail(String value, String detail) {
    return '$value ($detail)';
  }

  @override
  String get deviceInfo_app => 'App';

  @override
  String get shareContact_title => 'Del kontakt';

  @override
  String get shareContact_scanHint => 'Skann for å legge til denne kontakten';

  @override
  String get shareContact_copyKey => 'Kopier nøkkel';

  @override
  String get shareContact_shareFailed => 'Kunne ikke dele kontakten';

  @override
  String get shareContact_info =>
      'For å skrive direkte med noen må de ha deg i kontaktene sine, og du må ha dem i dine.';

  @override
  String get simpleMode_connected => 'Radioen er tilkoblet';

  @override
  String get simpleMode_connecting => 'Kobler til radioen…';

  @override
  String simpleMode_hello(String name) {
    return 'Hei, $name!';
  }

  @override
  String get simpleMode_messages => 'Meldinger';

  @override
  String get simpleMode_write => 'Skriv';

  @override
  String simpleMode_newCount(int count) {
    return '$count nye';
  }

  @override
  String get simpleMode_back => 'Tilbake';

  @override
  String get simpleMode_disconnectedTitle => 'Radioen er ikke tilkoblet';

  @override
  String get simpleMode_disconnectedText =>
      'Sjekk at radioen er slått på og ligger nær telefonen.';

  @override
  String get simpleMode_noRadioText =>
      'Ingen radio er satt opp ennå. Be en voksen koble til en i Avansert modus.';

  @override
  String get simpleMode_reconnect => 'Koble til igjen';

  @override
  String get simpleMode_reconnectFailed =>
      'Kunne ikke koble til. Prøv igjen om litt.';

  @override
  String get simpleMode_autoReconnectNote =>
      'Appen prøver også å koble til igjen av seg selv.';

  @override
  String get simpleMode_inboxEmptyTitle => 'Ingen meldinger ennå';

  @override
  String get simpleMode_inboxEmptySubtitle => 'Nye meldinger kommer her.';

  @override
  String get simpleMode_reply => 'Svar';

  @override
  String simpleMode_groupLabel(String name) {
    return '$name (gruppe)';
  }

  @override
  String get simpleMode_yesterday => 'I går';

  @override
  String simpleMode_stepOf(int step, int total) {
    return 'Steg $step av $total';
  }

  @override
  String get simpleMode_pickTitle => 'Hvem vil du skrive til?';

  @override
  String get simpleMode_groupChats => 'Gruppesamtaler';

  @override
  String get simpleMode_findOther => 'Finn noen andre';

  @override
  String get simpleMode_pickEmpty =>
      'Ingen å skrive til ennå. Be en voksen velge folk i Avansert modus.';

  @override
  String get simpleMode_searchTitle => 'Finn en person';

  @override
  String get simpleMode_searchHint => 'Navn';

  @override
  String get simpleMode_searchEmpty => 'Fant ingen';

  @override
  String simpleMode_writeTo(String name) {
    return 'Skriv til $name';
  }

  @override
  String get simpleMode_yourMessage => 'Meldingen din';

  @override
  String get simpleMode_tooLong => 'Meldingen er for lang';

  @override
  String get simpleMode_shortHint => 'Korte meldinger kommer best fram.';

  @override
  String get simpleMode_send => 'Send';

  @override
  String get simpleMode_cannotSend =>
      'Radioen er ikke tilkoblet, så meldingen kan ikke sendes nå.';

  @override
  String get simpleMode_statusSending => 'Sender';

  @override
  String get simpleMode_statusSent => 'Sendt';

  @override
  String get simpleMode_statusDelivered => 'Levert';

  @override
  String get simpleMode_statusFailed => 'Kom ikke fram';

  @override
  String get simpleMode_tryAgain => 'Prøv igjen';

  @override
  String get simpleMode_legendTitle => 'Hva ordene betyr';

  @override
  String get simpleMode_legendSending => 'Sender: vent litt';

  @override
  String get simpleMode_legendSent => 'Sendt: den har gått fra radioen din';

  @override
  String get simpleMode_legendDelivered => 'Levert: personen har fått den';

  @override
  String get simpleMode_legendFailed => 'Kom ikke fram: trykk Prøv igjen';

  @override
  String get simpleMode_legendGroup =>
      'I gruppesamtaler står det bare Sendt. Der kan ikke appen vite hvem som fikk meldingen.';

  @override
  String get simpleMode_textSize => 'Tekststørrelse';

  @override
  String get simpleMode_textSizeLarge => 'Stor';

  @override
  String get simpleMode_textSizeLarger => 'Større';

  @override
  String get simpleMode_textSizeLargest => 'Størst';

  @override
  String get simpleMode_textPreviewLabel => 'Slik ser meldingene ut:';

  @override
  String get simpleMode_textPreview => 'Middag klokka fem.';

  @override
  String get simpleMode_advanced => 'Avansert';

  @override
  String get simpleMode_advancedSubtitle => 'For voksne, krever PIN-koden';

  @override
  String get simpleMode_pinTitle => 'Avansert modus';

  @override
  String get simpleMode_pinText =>
      'Skriv inn PIN-koden. Bare en voksen skal kunne den.';

  @override
  String get simpleMode_pinWrong => 'Feil kode. Prøv igjen.';

  @override
  String simpleMode_pinDigits(int count) {
    return '$count av 6 sifre skrevet inn';
  }

  @override
  String get simpleMode_pinDelete => 'Slett';

  @override
  String get simpleMode_forgotPin => 'Glemt koden?';

  @override
  String get simpleMode_forgotText =>
      'En voksen kan sette PIN-koden tilbake til 123456.';

  @override
  String get simpleMode_forgotHold =>
      'Hold knappen nedenfor inne i 10 sekunder, til ringen er full.';

  @override
  String get simpleMode_holdButton => 'Hold';

  @override
  String simpleMode_holdSeconds(int seconds) {
    return '$seconds av 10 s';
  }

  @override
  String get simpleMode_forgotNote =>
      'Meldinger, kontakter og radioen endres ikke. Bare koden tilbakestilles.';

  @override
  String get simpleMode_pinReset => 'PIN-koden er 123456 igjen';

  @override
  String get simpleMode_title => 'Enkel modus';

  @override
  String get simpleMode_settingsRowSubtitle =>
      'Skjermbilder for barn og nye brukere';

  @override
  String simpleMode_summaryLists(int contacts, int groups) {
    return 'Vises i Enkel modus: $contacts kontakter og $groups gruppesamtaler. Alt annet er skjult.';
  }

  @override
  String get simpleMode_summarySearchOn =>
      'Brukeren kan søke etter andre folk.';

  @override
  String get simpleMode_summarySearchOff =>
      'Brukeren kan ikke søke etter andre folk.';

  @override
  String get simpleMode_summaryUnknownOn =>
      'Brukeren ser meldinger fra folk som ikke står på lista.';

  @override
  String get simpleMode_summaryUnknownOff =>
      'Brukeren ser ikke meldinger fra folk som ikke står på lista.';

  @override
  String get simpleMode_summaryEmpty =>
      'Ingen er valgt, så brukeren kan ikke skrive til noen.';

  @override
  String get simpleMode_switchToSimple => 'Bytt til Enkel modus';

  @override
  String get simpleMode_switchToSimpleSubtitle =>
      'Viser bare skjermbildene og folkene som er valgt her';

  @override
  String get simpleMode_switchConfirmTitle => 'Bytte til Enkel modus?';

  @override
  String get simpleMode_switchBackNote =>
      'For å komme tilbake: Innstillinger, Avansert og så PIN-koden.';

  @override
  String get simpleMode_switch => 'Bytt';

  @override
  String get simpleMode_whoSection => 'Hvem som kan brukes';

  @override
  String simpleMode_contactsRow(int count) {
    return 'Kontakter ($count)';
  }

  @override
  String get simpleMode_contactsRowSubtitle =>
      'Folk brukeren kan skrive til og få meldinger fra';

  @override
  String simpleMode_channelsRow(int count) {
    return 'Gruppesamtaler ($count)';
  }

  @override
  String get simpleMode_channelsRowSubtitle =>
      'Gruppesamtaler brukeren kan lese og skrive i';

  @override
  String get simpleMode_optionsSection => 'Valg';

  @override
  String get simpleMode_freeSearch => 'Fritt søk etter folk';

  @override
  String get simpleMode_freeSearchSubtitle =>
      'Lar brukeren finne folk som ikke står på lista. Viser bare folk, ikke repeatere eller room servere';

  @override
  String get simpleMode_showUnknown => 'Meldinger fra ukjente';

  @override
  String get simpleMode_showUnknownSubtitle =>
      'Viser direktemeldinger fra folk som ikke står på lista. Av: de kan bare leses i Avansert modus';

  @override
  String get simpleMode_pinSection => 'PIN-kode';

  @override
  String get simpleMode_changePin => 'Endre PIN-koden';

  @override
  String get simpleMode_changePinSubtitleDefault =>
      'Fortsatt standardkoden 123456';

  @override
  String get simpleMode_changePinSubtitle => 'En egen kode er satt';

  @override
  String get simpleMode_noRadio =>
      'Koble til en radio først. Listene lagres for hver radio.';

  @override
  String get simpleMode_contactsTitle => 'Kontakter';

  @override
  String get simpleMode_channelsTitle => 'Gruppesamtaler';

  @override
  String get simpleMode_contactsInfo =>
      'Folk med hake vises i Enkel modus. Bare folk står på lista, ikke repeatere eller room servere.';

  @override
  String get simpleMode_channelsInfo =>
      'Gruppesamtaler med hake vises i Enkel modus.';

  @override
  String get simpleMode_allowedContact => 'Kan skrive til og få meldinger fra';

  @override
  String get simpleMode_allowedChannel => 'Kan lese og skrive i gruppen';

  @override
  String get simpleMode_hiddenItem => 'Skjult i Enkel modus';

  @override
  String get simpleMode_contactsEmpty => 'Ingen folk i kontaktlista ennå';

  @override
  String get simpleMode_channelsEmpty => 'Ingen gruppesamtaler på radioen ennå';

  @override
  String get simpleMode_searchContacts => 'Søk';

  @override
  String get simpleMode_newPin => 'Ny PIN-kode';

  @override
  String get simpleMode_repeatPin => 'Gjenta PIN-koden';

  @override
  String get simpleMode_pinRule =>
      'Seks sifre. Koden beskytter bare mot uhell, den er ikke ekte sikkerhet.';

  @override
  String get simpleMode_pinMismatch => 'Kodene er ikke like';

  @override
  String get simpleMode_pinInvalid => 'Bruk seks sifre';

  @override
  String get simpleMode_pinSaved => 'PIN-koden er endret';

  @override
  String get simpleMode_welcomeTitle => 'Velkommen';

  @override
  String get simpleMode_welcomeText =>
      'Appen kan være helt enkel: to store knapper, Meldinger og Skriv. En voksen velger hvem brukeren kan skrive til.';

  @override
  String get simpleMode_welcomeText2 =>
      'Hele appen finnes i Avansert modus, bak en PIN-kode.';

  @override
  String get simpleMode_setupStart => 'Sett opp Enkel modus';

  @override
  String get simpleMode_useAdvanced => 'Bruk Avansert modus';

  @override
  String get simpleMode_setupConnectTitle => 'Koble til radioen';

  @override
  String get simpleMode_setupConnectText =>
      'Slå på radioen og koble til den. Senere kobler appen seg til den av seg selv.';

  @override
  String get simpleMode_setupConnect => 'Koble til en radio';

  @override
  String simpleMode_setupConnected(String name) {
    return 'Koblet til $name';
  }

  @override
  String get simpleMode_setupChooseTitle => 'Velg hvem som kan brukes';

  @override
  String get simpleMode_setupChooseText =>
      'Huk av for folkene og gruppesamtalene brukeren skal se. Du kan endre dette senere i Avansert modus.';

  @override
  String get simpleMode_setupDoneTitle => 'Klar';

  @override
  String get simpleMode_setupPinNote =>
      'PIN-koden for Avansert modus er 123456. Du kan endre den i Avansert modus under Innstillinger, Enkel modus.';

  @override
  String get simpleMode_setupFinish => 'Start Enkel modus';

  @override
  String simpleMode_youWrote(String text) {
    return 'Du: $text';
  }

  @override
  String get chat_imageSourceTitle => 'Send et bilde';

  @override
  String get chat_imageSourceCamera => 'Ta bilde';

  @override
  String get chat_imageSourceGallery => 'Velg fra galleriet';

  @override
  String get timingTune_title => 'Finjuster ventetider';

  @override
  String get timingTune_hubSubtitle =>
      'Sett ventetidene ut fra naboene den hører';

  @override
  String get timingTune_intro =>
      'Sjekker hvilke repeatere denne hører, og setter ventetidene etter det. Ingenting endres før du bekrefter.';

  @override
  String get timingTune_start => 'Start';

  @override
  String get timingTune_stop => 'Stopp';

  @override
  String get timingTune_close => 'Lukk';

  @override
  String get timingTune_apply => 'Bruk';

  @override
  String get timingTune_tryAgain => 'Prøv igjen';

  @override
  String get timingTune_stepConnect => 'Snakker med repeateren';

  @override
  String get timingTune_stepDiscover => 'Ber naboene svare';

  @override
  String get timingTune_stepTable => 'Leser hvilke naboer den hører';

  @override
  String get timingTune_stepCurrent => 'Leser ventetidene den har nå';

  @override
  String get timingTune_stepApply => 'Sender de nye ventetidene';

  @override
  String get timingTune_waitNote =>
      'Dette kan ta noen minutter når repeateren er flere hopp unna.';

  @override
  String timingTune_left(String time) {
    return 'Omtrent $time igjen';
  }

  @override
  String timingTune_seconds(String seconds) {
    return '$seconds s';
  }

  @override
  String timingTune_minutes(String minutes, String seconds) {
    return '$minutes min $seconds s';
  }

  @override
  String get timingTune_okTitle => 'Alt OK';

  @override
  String timingTune_okBody(String count) {
    return 'Ventetidene passer allerede med de $count sterke naboene den hører. Ingenting å endre.';
  }

  @override
  String get timingTune_changeTitle => 'Nye ventetider anbefales';

  @override
  String timingTune_changeBody(String count) {
    return 'Den hører $count sterke naboer. Disse ventetidene passer bedre til det.';
  }

  @override
  String get timingTune_now => 'Nå';

  @override
  String get timingTune_new => 'Ny';

  @override
  String get timingTune_unknownValue => '?';

  @override
  String get timingTune_doneTitle => 'Ferdig';

  @override
  String get timingTune_doneBody => 'Repeateren har fått de nye ventetidene.';

  @override
  String get timingTune_mismatchTitle => 'Ikke bekreftet';

  @override
  String timingTune_mismatchBody(String values) {
    return 'Ventetidene ble sendt, men repeateren leser tilbake $values. Prøv igjen.';
  }

  @override
  String get timingTune_failedTitle => 'Kunne ikke fullføre';

  @override
  String get timingTune_noReply =>
      'Repeateren svarte ikke. Den kan være utenfor rekkevidde nå, eller innloggingen kan ha gått ut. Logg inn igjen og prøv en gang til.';

  @override
  String timingTune_rejected(String reply) {
    return 'Repeateren avviste: $reply';
  }

  @override
  String get timingTune_stopped => 'Stoppet. Ingenting ble endret.';

  @override
  String get timingTune_failed =>
      'Stoppet på grunn av en feil. Detaljene står i appens logg.';

  @override
  String timingTune_neighboursCount(String strong, String count) {
    return 'Naboer: $strong sterke av $count';
  }

  @override
  String get timingTune_strongRule =>
      'Sterk: hørt de siste 4 dagene med SNR over 0 dB';

  @override
  String timingTune_neighbourLine(String snr, String heard) {
    return 'SNR $snr dB, hørt for $heard siden';
  }

  @override
  String get timingTune_verdictOld => 'for over 4 dager siden';

  @override
  String get timingTune_verdictWeak => 'for svak';

  @override
  String get timingTune_verdictOldWeak => 'gammel og svak';

  @override
  String get map_moreMaps => 'Flere kart';

  @override
  String get losChooseA =>
      'Velg punkt A: trykk på en node, eller trykk lenge på kartet for et hvilket som helst sted.';

  @override
  String get losChooseB => 'Velg nå punkt B.';

  @override
  String get losUseMyPosition => 'Bruk posisjonen min';

  @override
  String get losClearPoints => 'Fjern A og B';

  @override
  String get connStatus_open => 'Tilkobling og signal';

  @override
  String get connStatus_link => 'Koblet til med';

  @override
  String get connStatus_bluetooth => 'Bluetooth';

  @override
  String get connStatus_usb => 'USB-kabel';

  @override
  String get connStatus_tcp => 'WiFi / nettverk';

  @override
  String connStatus_tcpTo(String endpoint) {
    return 'WiFi / nettverk til $endpoint';
  }

  @override
  String get connStatus_review => 'Frakoblet (lagrede data)';

  @override
  String get connStatus_battery => 'Radioens batteri';

  @override
  String get connStatus_repeatersTitle => 'Repeatere hørt direkte';

  @override
  String get connStatus_repeatersHelp =>
      'Signalstrekene viser den beste av disse: hvor godt radioen din hører den nærmeste repeateren.';

  @override
  String get connStatus_noRepeaters => 'Ingen hørt de siste 30 minuttene.';

  @override
  String connStatus_secondsAgo(String seconds) {
    return 'for $seconds s siden';
  }

  @override
  String connStatus_minutesAgo(String minutes) {
    return 'for $minutes min siden';
  }

  @override
  String get connStatus_activityTitle => 'Radioaktivitet';

  @override
  String get connStatus_activityHelp =>
      'Prikken blinker når radioen din sender eller tar imot. Åpne for radiostatistikk.';

  @override
  String get connStatus_wifiNote =>
      'Radioen oppgir ikke WiFi-signalet sitt, så det kan ikke vises her.';

  @override
  String get channels_hiddenChannels => 'Skjulte kanaler';

  @override
  String get channels_hiddenChannelsHelp =>
      'Kanaler med hake holdes utenfor lista. En skjult kanal kommer tilbake når det kommer en melding i den.';

  @override
  String get channels_chooseHidden => 'Velg';

  @override
  String get channels_apply => 'Bruk';

  @override
  String get update_title => 'Se etter oppdateringer';

  @override
  String get update_subtitle => 'Sammenlign med det nyeste publiserte bygget';

  @override
  String get update_checking => 'Sjekker…';

  @override
  String get update_failedTitle => 'Kunne ikke sjekke';

  @override
  String get update_failedBody =>
      'Ikke noe svar fra GitHub. Sjekk internettilkoblingen og prøv igjen.';

  @override
  String get update_tryAgain => 'Prøv igjen';

  @override
  String get update_upToDateTitle => 'Oppdatert';

  @override
  String update_upToDateBody(String build) {
    return 'Du har bygg $build, det nyeste.';
  }

  @override
  String get update_newerTitle => 'Ny versjon tilgjengelig';

  @override
  String update_newerBody(String latest, String published, String installed) {
    return 'Bygg $latest ble publisert $published. Du har bygg $installed.';
  }

  @override
  String get update_download => 'Last ned';

  @override
  String get update_localTitle => 'Ikke et publisert bygg';

  @override
  String update_localBody(String latest, String published) {
    return 'Denne appen er bygd utenfor utgivelsen. Det nyeste publiserte bygget er $latest ($published).';
  }

  @override
  String contacts_groupFilter(String name) {
    return 'Gruppe: $name';
  }

  @override
  String get channels_keepHidden => 'Hold skjult';

  @override
  String get channels_keepHiddenHint =>
      'Er fortsatt aktiv og varsler, men holdes utenfor lista til du viser den igjen.';

  @override
  String channels_keptHiddenSnack(String name) {
    return '$name holdes skjult. Den holdes utenfor lista til du viser den igjen.';
  }

  @override
  String get channels_keptHiddenLabel => 'Holdes skjult fra kanallista';

  @override
  String chat_tooLongForOneMessage(int count) {
    return 'For lang for én melding, $count i alt. Send sender første del.';
  }

  @override
  String get chat_sendFirstPart => 'Send første del, behold resten';

  @override
  String chat_joinHashtagTitle(String tag) {
    return 'Bli med i #$tag?';
  }

  @override
  String get chat_joinHashtagPublicBody =>
      'Dette legger til en offentlig hashtag-kanal. Alle kan bli med.';

  @override
  String chat_joinHashtagCommunityBody(String community) {
    return 'Dette legger til en hashtag-kanal for fellesskapet $community. Bare medlemmer av fellesskapet kan bli med.';
  }

  @override
  String get chat_joinHashtagAction => 'Bli med';

  @override
  String chat_joinHashtagFailed(String tag) {
    return 'Kunne ikke bli med i #$tag';
  }

  @override
  String get mention_suggestions => 'Forslag til nevning';

  @override
  String get mention_recent => 'Nylig';

  @override
  String get repeater_deviceInfoSubtitle => 'Firmware og info om operatør';

  @override
  String get repeaterInfo_operatorInfo => 'Info om operatør';

  @override
  String get repeaterInfo_firmwareCopied => 'Firmwareversjonen er kopiert';

  @override
  String repeaterInfo_basedOn(String version) {
    return 'Basert på MeshCore $version';
  }

  @override
  String repeaterInfo_buildId(String id) {
    return 'Bygg $id';
  }

  @override
  String get repeaterInfo_operatorInfoCopied => 'Info om operatør er kopiert';

  @override
  String get repeaterInfo_ownerInfoFailed => 'Ikke noe svar fra repeateren';

  @override
  String get repeaterInfo_needsFirmware =>
      'Firmwaren til denne repeateren deler ikke versjon eller info om operatør. Den trenger v1.12 eller nyere.';

  @override
  String get repeaterInfo_adminDetails => 'Admindetaljer';

  @override
  String get repeaterInfo_adminDetailsDescription =>
      'Hentes bare når du trykker på en';

  @override
  String get repeaterInfo_tapToLoad => 'Trykk for å hente';

  @override
  String get repeaterInfo_lastReset => 'Siste omstart';

  @override
  String repeaterInfo_shutdownReason(String reason) {
    return 'Avslåing: $reason';
  }

  @override
  String get repeaterInfo_notOnFirmware => 'Finnes ikke på denne firmwaren';

  @override
  String get repeaterInfo_notOnBoard => 'Ikke tilgjengelig på dette kortet';

  @override
  String get repeaterInfo_power => 'Strøm';

  @override
  String repeaterInfo_powerUsb(String state) {
    return 'USB: $state';
  }

  @override
  String repeaterInfo_powerSolar(String state) {
    return 'Sol: $state';
  }

  @override
  String repeaterInfo_powerExternal(String state) {
    return 'Ekstern: $state';
  }

  @override
  String repeaterInfo_powerCharger(String state) {
    return 'Lading: $state';
  }

  @override
  String repeaterInfo_noReply(String item) {
    return '$item: ikke noe svar';
  }

  @override
  String get common_yes => 'Ja';

  @override
  String get common_no => 'Nei';

  @override
  String get repeaterInfo_operatorInfoNotSet => 'Ikke satt';

  @override
  String get mcoimg_drawAction => 'Tegn bilde (MCOimg)';

  @override
  String get mcoimg_received => 'Bilde mottatt';

  @override
  String get mcoimg_cannotSend => 'MCOimg får ikke plass i én pakke';

  @override
  String get mcoimg_saved => 'Bildet er lagret';

  @override
  String get mcoimg_startTitle => 'Send en tegning';

  @override
  String get mcoimg_drawNew => 'Tegn et nytt MCOimg';

  @override
  String get mcoimg_drawShapes => 'Tegn med former og tekst';

  @override
  String get mcoimg_importPicture => 'Importer et bilde';

  @override
  String get mcoimg_couldNotReadImage => 'Kunne ikke lese bildet';

  @override
  String mcoimg_versionSizeChoice(String version, int bytes) {
    return '$version ($bytes B)';
  }

  @override
  String get mcoimg_importTitle => 'Importer bilde';

  @override
  String get mcoimg_size => 'Størrelse';

  @override
  String get mcoimg_palette => 'Palett';

  @override
  String get mcoimg_paletteMonochrome => 'Svart-hvitt';

  @override
  String mcoimg_paletteMaster(int colors) {
    return 'Hoved $colors';
  }

  @override
  String get mcoimg_dither => 'Dithering';

  @override
  String mcoimg_dimensions(int width, int height) {
    return '$width × $height';
  }

  @override
  String mcoimg_usingProfileToFit(String profile, int width, int height) {
    return 'Bruker $profile, $width × $height for å få plass i én pakke';
  }

  @override
  String mcoimg_encodingSummary(
    String version,
    String transport,
    int bytes,
    int budget,
  ) {
    return '$version · $transport\n$bytes / $budget byte · 1 pakke';
  }

  @override
  String mcoimg_encodingSummaryDoesNotFit(
    String version,
    String transport,
    int bytes,
    int budget,
  ) {
    return '$version · $transport\n$bytes / $budget byte · 1 pakke · FÅR IKKE PLASS';
  }

  @override
  String get mcoimg_useInEditor => 'Bruk i redigeringen';

  @override
  String get mcoimg_transportChannelData => 'Kanaldata';

  @override
  String get mcoimg_transportChannelText => 'Kanaltekst';

  @override
  String get mcoimg_transportDirectMessage => 'Direktemelding';

  @override
  String get mcoimg_sendTitle => 'Send MCOimg';

  @override
  String mcoimg_formatLabel(String version) {
    return 'MCOimg $version';
  }

  @override
  String mcoimg_bytesUsed(int bytes, int budget) {
    return '$bytes / $budget byte';
  }

  @override
  String get mcoimg_airtime => 'Sendetid';

  @override
  String get mcoimg_airtimeUnknown => 'ukjent';

  @override
  String get mcoimg_conversionWarning =>
      'Denne kodingen gjør om tegningen; farger eller muligheten til å redigere kan endres.';

  @override
  String get mcoimg_doesNotFit => 'Får ikke plass';

  @override
  String get mcoimg_saveAsPng => 'Lagre som PNG';

  @override
  String get mcoimg_copyPayload => 'Kopier nyttelasten';

  @override
  String get mcoimg_payloadCopied => 'Nyttelasten til bildet er kopiert';

  @override
  String get mcoimg_unsupportedFormat => 'Bildeformatet støttes ikke';

  @override
  String get mcoimg_decodeFailed => 'Kunne ikke vise bildet';

  @override
  String get mcoimg_editorTitle => 'Tegn MCOimg';

  @override
  String get mcoimg_textTitle => 'Tekst';

  @override
  String get mcoimg_textHint => 'Tekst som skal tegnes';

  @override
  String get mcoimg_canvasSize => 'Lerretsstørrelse';

  @override
  String get mcoimg_previewAndSend => 'Forhåndsvis og send';

  @override
  String get mcoimg_toolPencil => 'Blyant';

  @override
  String get mcoimg_toolEraser => 'Viskelær';

  @override
  String get mcoimg_toolFill => 'Fyll';

  @override
  String get mcoimg_toolPickColor => 'Hent farge';

  @override
  String get mcoimg_toolDot => 'Prikk';

  @override
  String get mcoimg_toolLine => 'Linje';

  @override
  String get mcoimg_toolRectangle => 'Rektangel';

  @override
  String get mcoimg_toolEllipse => 'Ellipse';

  @override
  String get mcoimg_redo => 'Gjør om';

  @override
  String mcoimg_bytesOver(int bytes) {
    return '$bytes byte for mye';
  }

  @override
  String get mcoimg_airtimeOnePacket =>
      'Anslått sendetid (1 pakke, denne radioen)';

  @override
  String get mcoimg_encoding => 'Koder…';

  @override
  String get mcoimg_compressingFurther =>
      'Ser etter en mindre koding. Du kan sende nå.';

  @override
  String get mcoimg_senderNameUnknown =>
      'Sending blir mulig når navnet til radioen er kjent.';

  @override
  String get mcoimg_radioDisconnected =>
      'Koble til en radio for å sende dette bildet.';

  @override
  String get mcoimg_previewFailed =>
      'Denne kodingen ble ikke dekodet riktig tilbake, så den kan ikke sendes.';

  @override
  String get mcoimg_encodeFailed =>
      'Tegningen kan ikke kodes. Prøv færre farger eller mindre tekst.';

  @override
  String get mcoimg_flattenToV3 =>
      'Gjør flat til v3 (kan ikke redigeres, tekst blir piksler)';

  @override
  String get mcoimg_flattenWarning =>
      'Linjer, former og tekst blir piksler. Mottakerne kan ikke redigere dem.';

  @override
  String get mcoimg_keepEditing => 'Fortsett å redigere';

  @override
  String get mcoimg_sendFailed =>
      'Bildet ble ikke sendt. Tegningen din er tatt vare på.';

  @override
  String get mcoimg_sendUnconfirmed =>
      'Radioen bekreftet ikke bildet, så det er kanskje ikke sendt. Tegningen din er tatt vare på.';

  @override
  String get mcoimg_sendNoLongerFits =>
      'Bildet får ikke lenger plass i én pakke. Tegningen din er tatt vare på.';

  @override
  String get mcoimg_sendConnectionChanged =>
      'Tilkoblingen er endret. Sjekk forhåndsvisningen og send på nytt.';

  @override
  String get mcoimg_imagePreview => 'Bilde';

  @override
  String mcoimg_snr(String snr) {
    return 'SNR $snr dB';
  }

  @override
  String get mcoimg_unsupportedTokenText => 'Opprinnelig tekst';

  @override
  String get mcoimg_sendFailedRow => 'Ikke sendt';

  @override
  String get mcoimg_sendUnconfirmedRow => 'Ikke bekreftet';

  @override
  String get mcoimg_toolSelect => 'Velg og flytt';

  @override
  String get mcoimg_toolPan => 'Flytt visningen';

  @override
  String get mcoimg_toolPath => 'Bane';

  @override
  String get mcoimg_toolWave => 'Kurve';

  @override
  String get mcoimg_strokeColor => 'Linjefarge';

  @override
  String get mcoimg_fillColor => 'Fyllfarge';

  @override
  String get mcoimg_noFill => 'Ingen fyll';

  @override
  String mcoimg_strokeWidthValue(int width) {
    return 'Linjebredde $width';
  }

  @override
  String get mcoimg_thinner => 'Tynnere linje';

  @override
  String get mcoimg_thicker => 'Tykkere linje';

  @override
  String get mcoimg_closedShape => 'Lukket form';

  @override
  String get mcoimg_finishPath => 'Avslutt banen';

  @override
  String get mcoimg_layers => 'Lag';

  @override
  String get mcoimg_pixelLayer => 'Pikselag';

  @override
  String mcoimg_layerText(String text) {
    return 'Tekst: $text';
  }

  @override
  String get mcoimg_layerGroup => 'Gruppe';

  @override
  String get mcoimg_bringForward => 'Flytt fram';

  @override
  String get mcoimg_sendBackward => 'Flytt bak';

  @override
  String get mcoimg_showLayer => 'Vis laget';

  @override
  String get mcoimg_hideLayer => 'Skjul laget';

  @override
  String get mcoimg_hiddenNotSent => 'Skjulte lag blir her, men sendes ikke.';

  @override
  String get mcoimg_applyStyle => 'Bruk nåværende farger og bredde';

  @override
  String get mcoimg_editText => 'Rediger tekst';

  @override
  String get mcoimg_deeperCurve => 'Dypere kurve';

  @override
  String get mcoimg_shallowerCurve => 'Grunnere kurve';

  @override
  String get mcoimg_flipCurve => 'Snu kurven';

  @override
  String get mcoimg_zoomIn => 'Zoom inn';

  @override
  String get mcoimg_zoomOut => 'Zoom ut';

  @override
  String get mcoimg_fitToView => 'Tilpass til visningen';

  @override
  String get mcoimg_pixelGrid => 'Pikselrutenett';

  @override
  String get mcoimg_customSize => 'Egen størrelse';

  @override
  String get mcoimg_width => 'Bredde';

  @override
  String get mcoimg_height => 'Høyde';

  @override
  String get mcoimg_sizeRange => '1 til 256';

  @override
  String get mcoimg_apply => 'Bruk';

  @override
  String get mcoimg_pixelPresets => 'Pikseltegning';

  @override
  String get mcoimg_vectorPresets => 'Former og tekst';

  @override
  String mcoimg_paletteGrayscale(int colors) {
    return 'Gråtoner $colors';
  }

  @override
  String mcoimg_paletteDynamic(int colors) {
    return 'Bredt utvalg $colors';
  }

  @override
  String get mcoimg_paletteCurrent => 'Nåværende palett';

  @override
  String get mcoimg_paletteRemapNote =>
      'Farger som allerede er tegnet, endres til nærmeste farge i den nye paletten.';

  @override
  String get mcoimg_customColor => 'Egen farge';

  @override
  String get mcoimg_customColorRequested => 'Ønsket';

  @override
  String get mcoimg_customColorNearest => 'Nærmeste i paletten';

  @override
  String get mcoimg_red => 'Rød';

  @override
  String get mcoimg_green => 'Grønn';

  @override
  String get mcoimg_blue => 'Blå';

  @override
  String get mcoimg_useColor => 'Bruk fargen';

  @override
  String mcoimg_colorSwatch(String hex) {
    return 'Farge $hex';
  }

  @override
  String get mcoimg_transparent => 'Gjennomsiktig';

  @override
  String get mcoimg_clearTitle => 'Tømme lerretet?';

  @override
  String get mcoimg_clearMessage => 'Alt du har tegnet, blir fjernet.';

  @override
  String get mcoimg_discardTitle => 'Forkaste denne tegningen?';

  @override
  String get mcoimg_discardMessage => 'Endringene dine i tegningen går tapt.';

  @override
  String get mcoimg_discard => 'Forkast';

  @override
  String get mcoimg_tooManyColors =>
      'Tegningen bruker allerede 64 farger. Velg en farge den allerede bruker.';

  @override
  String get mcoimg_noTransparentColor =>
      'Alle fargene i paletten er i bildet, så ingen er ledig til å markere som gjennomsiktig.';

  @override
  String get mcoimg_transparencyDropped =>
      'Paletten har ingen ledig farge til gjennomsiktighet, så de gjennomsiktige delene er nå hvite.';

  @override
  String get mcoimg_textUnsupported => 'Teksten har tegn som ikke kan sendes.';

  @override
  String mcoimg_fontSize(int size) {
    return 'Tekststørrelse $size';
  }

  @override
  String get mcoimg_textBoxFullWidth => 'Boksen går til høyre kant';

  @override
  String mcoimg_textBoxWidth(int width) {
    return 'Boksbredde $width';
  }

  @override
  String get mcoimg_alignLeft => 'Venstre';

  @override
  String get mcoimg_alignCenter => 'Midtstilt';

  @override
  String get mcoimg_alignRight => 'Høyre';

  @override
  String get mcoimg_sizePending => 'Måler størrelsen…';

  @override
  String mcoimg_sizeFits(String version, int bytes, int budget) {
    return 'MCOimg $version · $bytes / $budget byte · får plass';
  }

  @override
  String mcoimg_sizeOver(String version, int bytes, int budget, int over) {
    return 'MCOimg $version · $bytes / $budget byte · $over for mye';
  }

  @override
  String mcoimg_canvasLabel(int width, int height) {
    return 'Tegnelerret, $width × $height';
  }

  @override
  String get mcoimg_moreOptions => 'Flere valg';

  @override
  String get mcoimg_textSheetTitle => 'Tekst';

  @override
  String get mcoimg_importTooLarge => 'Bildet er for stort til å importeres';

  @override
  String get mcoimg_importCrop => 'Beskjær';

  @override
  String get mcoimg_cropAspectOriginal => 'Original';

  @override
  String get mcoimg_cropAspectSquare => 'Kvadrat';

  @override
  String get mcoimg_cropAspectFree => 'Fritt';

  @override
  String get mcoimg_cropReset => 'Tilbakestill beskjæringen';

  @override
  String get mcoimg_cropAreaLabel =>
      'Beskjæringsområde. Dra for å flytte det, eller dra i et hjørne for å endre størrelsen.';

  @override
  String get mcoimg_importPreview => 'Forhåndsvisning';

  @override
  String get mcoimg_importOriginal => 'Original';

  @override
  String get mcoimg_importResult => 'Slik det sendes';

  @override
  String get mcoimg_importQuality => 'Størrelse og farger';

  @override
  String get mcoimg_scaling => 'Skalering';

  @override
  String get mcoimg_scalingPixelArt => 'Pikselkunst';

  @override
  String get mcoimg_scalingPhoto => 'Foto';

  @override
  String get mcoimg_scalingHelp =>
      'Pikselkunst beholder skarpe kanter og nøyaktige farger. Foto blander nabopiksler for jevnere skygger.';

  @override
  String mcoimg_paletteColors(int count) {
    return '$count farger';
  }

  @override
  String mcoimg_paletteGrays(int count) {
    return '$count gråtoner';
  }

  @override
  String mcoimg_paletteExtended(int count) {
    return '$count farger, utvidet sett';
  }

  @override
  String get mcoimg_paletteExact => 'Paletten har alle fargene i bildet.';

  @override
  String get mcoimg_transparency => 'Gjennomsiktighet';

  @override
  String get mcoimg_transparencyHelp =>
      'Piksler i MCOimg er enten helt gjennomsiktige eller helt dekkende. Delvis gjennomsiktige piksler blir gjennomsiktige eller blandes med en bakgrunnsfarge.';

  @override
  String get mcoimg_transparencyKeep => 'Behold gjennomsiktig';

  @override
  String get mcoimg_transparencyFill => 'Fyll bakgrunnen';

  @override
  String mcoimg_transparencyThreshold(int percent) {
    return 'Gjennomsiktig under $percent % dekkevne';
  }

  @override
  String get mcoimg_backgroundColor => 'Bakgrunnsfarge';

  @override
  String get mcoimg_colorWhite => 'Hvit';

  @override
  String get mcoimg_colorLightGray => 'Lysegrå';

  @override
  String get mcoimg_colorDarkGray => 'Mørkegrå';

  @override
  String get mcoimg_colorBlack => 'Svart';

  @override
  String get mcoimg_colorRed => 'Rød';

  @override
  String get mcoimg_colorGreen => 'Grønn';

  @override
  String get mcoimg_colorBlue => 'Blå';

  @override
  String get mcoimg_colorYellow => 'Gul';

  @override
  String get mcoimg_bytesLabel => 'Byte';

  @override
  String get mcoimg_format => 'Format';

  @override
  String mcoimg_formatValue(String version, String transport) {
    return 'MCOimg $version · $transport';
  }

  @override
  String get mcoimg_updatingPreview => 'Oppdaterer forhåndsvisningen…';

  @override
  String get mcoimg_tryHarder => 'Prøv hardere';

  @override
  String get mcoimg_tryHarderHelp =>
      'Søker lenger etter en mindre koding. Det kan ta litt tid.';

  @override
  String get mcoimg_tryingHarder => 'Prøver hardere…';

  @override
  String get mcoimg_tooBigTitle => 'For stort til å sendes som det er';

  @override
  String mcoimg_tooBigBody(int over) {
    return 'Det er $over byte over grensen for én pakke. Du kan fortsatt åpne det i redigeringen og forenkle det, eller velge en mindre størrelse eller palett.';
  }

  @override
  String get mcoimg_sendAsPhoto => 'Send som foto i stedet';

  @override
  String get mcoimg_optimizeToFit => 'Optimaliser for å få plass';

  @override
  String get mcoimg_optimizeToFitHelp =>
      'Tegningen får ikke plass i én pakke. Velg en versjon som gjør det. Ingenting endres før du velger.';

  @override
  String get mcoimg_optimizeToFitCurrent => 'Nå';

  @override
  String get mcoimg_fitExactPalette => 'Samme farger, mindre palett';

  @override
  String mcoimg_fitPalette(String palette) {
    return 'Færre farger: $palette';
  }

  @override
  String mcoimg_fitSize(int width, int height) {
    return 'Mindre: $width × $height';
  }

  @override
  String mcoimg_fitSizeAndPalette(int width, int height, String palette) {
    return '$width × $height, $palette';
  }

  @override
  String get mcoimg_fitNone =>
      'Ingen mindre versjon får plass. Forenkle tegningen eller bruk færre farger.';

  @override
  String get mcoimg_fitSearching => 'Ser etter versjoner som får plass…';

  @override
  String get mcoimg_useThisVersion => 'Bruk denne versjonen';

  @override
  String mcoimg_sizeBody(String version, int bytes) {
    return 'MCOimg $version · $bytes byte';
  }

  @override
  String chess_noticeStarted(String name, String opponent) {
    return '$name startet et sjakkparti med $opponent';
  }

  @override
  String chess_noticePlayed(String name, String move) {
    return '$name spilte $move';
  }

  @override
  String chess_noticeResigned(String name) {
    return '$name ga opp';
  }

  @override
  String get chess_noticeWatch => 'Se på';

  @override
  String get appSettings_gameNotices => 'Spillvarsler i kanaler';

  @override
  String get appSettings_gameNoticesSubtitle =>
      'Vis sjakkpartier i kanalsamtalen. Skjul dem for én kanal fra menyen til kanalen. Partiet stopper ikke om du skjuler dem.';

  @override
  String get channels_gameNotices => 'Spillvarsler';

  @override
  String get channels_gameNoticesShown => 'Vises i denne kanalen';

  @override
  String get channels_gameNoticesHidden => 'Skjules i denne kanalen';

  @override
  String get channels_gameNoticesDefault => 'Følger appens standard';

  @override
  String get chess_moveConfirmTitle => 'Spille dette trekket?';

  @override
  String chess_moveConfirmBody(String move) {
    return 'Er du sikker på at du vil spille $move?';
  }

  @override
  String get chess_moveConfirmPlay => 'Spill trekket';

  @override
  String get companionCli_title => 'Companion-CLI';

  @override
  String get companionCli_noReply => 'Ikke noe svar mottatt.';

  @override
  String get companionCli_requiresFirmware =>
      'Krever firmware v1.18+ (ver-kode 14+)';

  @override
  String get settings_companionCliSubtitle =>
      'Kjør kommandoer på denne companion-radioen';

  @override
  String repeaterCli_confirmCommandTitle(String command) {
    return 'Sende $command?';
  }

  @override
  String get repeaterCli_denyUnscopedWarning =>
      'Flood uten region slipper ikke lenger gjennom denne repeateren før den startes på nytt, eller for godt hvis du også sender region save. Angre med region allowf *.';

  @override
  String get repeaterCli_sendCommand => 'Send';

  @override
  String channelCheck_replaceKeysTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bytte $count kanalnøkler?',
      one: 'Bytte 1 kanalnøkkel?',
    );
    return '$_temp0';
  }

  @override
  String channelCheck_replaceKeysBody(String channels) {
    return '$channels får den offentlige nøkkelen for navnet sitt. Er en av dem en privat kanal med egen nøkkel, går den nøkkelen tapt, og de gamle meldingene i kanalen kan ikke lenger leses med den.';
  }

  @override
  String get channelCheck_replaceKeys => 'Bytt nøkler';

  @override
  String get remoteRadio_title => 'Radio hjemme';

  @override
  String get remoteRadio_subtitle => 'Bruk en radio hjemme, uansett hvor du er';

  @override
  String get remoteRadio_scan => 'Skann kode';

  @override
  String get remoteRadio_paste => 'Lim inn kode';

  @override
  String get remoteRadio_scanHint => 'Pek kameraet mot koden på datamaskinen';

  @override
  String get remoteRadio_invalidCode =>
      'Dette er ikke en kode fra MeshCore Fjernradio';

  @override
  String get remoteRadio_removeBody =>
      'Du må skanne en ny kode for å bruke radioene der igjen.';

  @override
  String get remoteRadio_errorNotApproved =>
      'Koden virker ikke lenger. Lag en ny på datamaskinen.';

  @override
  String get remoteRadio_errorBlocked =>
      'Denne mobilen er sperret på datamaskinen.';

  @override
  String get remoteRadio_errorBusy => 'For mange mobiler bruker radioen nå.';

  @override
  String get shareRadio_title => 'Del denne radioen';

  @override
  String get shareRadio_subtitle =>
      'Bruk radioen på denne PC-en fra mobilen, uansett hvor du er';

  @override
  String get shareRadio_switch => 'Del radioen';

  @override
  String get shareRadio_switchHint =>
      'PC-en må være på og ikke i dvale, og programmet må være åpent. Radioen kan ikke brukes her mens den deles.';

  @override
  String get shareRadio_statusOff => 'Deles ikke';

  @override
  String get shareRadio_statusStarting => 'Kobler til internett …';

  @override
  String get shareRadio_statusReady => 'Klar, ingen mobil tilkoblet';

  @override
  String shareRadio_statusInUse(String name) {
    return '$name bruker radioen';
  }

  @override
  String get shareRadio_radioFailed =>
      'Radioen svarte ikke sist en mobil ba om den. Sjekk at den er tilkoblet og ikke brukes av et annet program.';

  @override
  String get shareRadio_radio => 'Radio';

  @override
  String get shareRadio_radioNetwork => 'Radio på nettverket';

  @override
  String get shareRadio_noPort =>
      'Koble til radioen med USB-kabel, og oppdater';

  @override
  String get shareRadio_refresh => 'Oppdater';

  @override
  String get shareRadio_phones => 'Mobiler';

  @override
  String get shareRadio_noPhones => 'Ingen mobiler lagt til ennå';

  @override
  String get shareRadio_addPhone => 'Legg til mobil';

  @override
  String get shareRadio_phoneLabel => 'Mobil';

  @override
  String get shareRadio_codeHint =>
      'På mobilen: Legg til radio, Ny datamaskin. Koden virker én gang, i 10 minutter.';

  @override
  String get shareRadio_copyCode => 'Kopier kode';

  @override
  String get shareRadio_codeExpired => 'Koden har gått ut';

  @override
  String get shareRadio_newCode => 'Ny kode';

  @override
  String shareRadio_phoneAdded(String name) {
    return '$name er lagt til';
  }

  @override
  String get shareRadio_connectedNow => 'Tilkoblet nå';

  @override
  String get shareRadio_blocked => 'Sperret';

  @override
  String shareRadio_lastSeen(String time) {
    return 'Sist brukt $time';
  }

  @override
  String get shareRadio_rename => 'Gi nytt navn';

  @override
  String get shareRadio_block => 'Sperr';

  @override
  String get shareRadio_unblock => 'Opphev sperring';

  @override
  String get shareRadio_startWithWindows => 'Start med Windows';

  @override
  String get shareRadio_startWithWindowsHint =>
      'Starter skjult ved klokka og fortsetter å dele';

  @override
  String get startChoice_titlePc => 'Hva skal du bruke PC-en til?';

  @override
  String get startChoice_titlePhone => 'Hvor er radioen?';

  @override
  String get startChoice_localPc => 'Bruk radioen på denne PC-en';

  @override
  String get startChoice_localPcText =>
      'Samtaler, kart og innstillinger her. Radioen kobles til med Bluetooth, USB eller nettverk.';

  @override
  String get startChoice_share => 'Del radioen med mobilen';

  @override
  String get startChoice_shareText =>
      'Radioen står ved PC-en, og du bruker den fra mobilen uansett hvor du er.';

  @override
  String get startChoice_localPhone => 'Her hos meg';

  @override
  String get startChoice_localPhoneText =>
      'Koble til med Bluetooth, USB-kabel eller WiFi.';

  @override
  String get startChoice_remote => 'Hjemme';

  @override
  String get startChoice_remoteText =>
      'En datamaskin hjemme holder radioen, og du når den fra hvor som helst. Du skanner en kode på den én gang.';

  @override
  String get startChoice_changeLater => 'Du kan endre dette senere.';

  @override
  String get shareRadio_background => 'Når PC-en er på';

  @override
  String get shareRadio_closeToTrayHint =>
      'Når du lukker vinduet, ligger programmet ved klokka og fortsetter å dele';

  @override
  String get shareRadio_hideNow => 'Legg ved klokka nå';

  @override
  String get shareRadio_useHere => 'Bruk radioen på denne PC-en i stedet';

  @override
  String get shareRadio_internet => 'Internett';

  @override
  String get shareRadio_internetOn => 'Tilkoblet, mobiler kan nå denne PC-en';

  @override
  String get shareRadio_internetOff => 'Ikke tilkoblet';

  @override
  String get shareRadio_phoneNone => 'Ingen tilkoblet';

  @override
  String shareRadio_phoneSince(String name, String time) {
    return '$name, tilkoblet siden $time';
  }

  @override
  String get shareRadio_route => 'Forbindelse';

  @override
  String shareRadio_routeDirect(String address, int ms) {
    return 'Direkte, $address, $ms ms';
  }

  @override
  String shareRadio_routeRelay(int ms) {
    return 'Via relé, $ms ms';
  }

  @override
  String get shareRadio_radioIdle => 'Åpnes når en mobil kobler til';

  @override
  String get shareRadio_radioNoAnswer => 'Svarte ikke';

  @override
  String get shareRadio_radioSilent => 'Åpen, ingenting mottatt ennå';

  @override
  String shareRadio_radioHeard(String time) {
    return 'Siste data $time';
  }

  @override
  String get shareRadio_events => 'Siste hendelser';

  @override
  String get shareRadio_unknownPhone => 'Ukjent mobil';

  @override
  String get shareRadio_eventOnline => 'PC-en er på nett';

  @override
  String get shareRadio_eventOffline => 'PC-en mistet internett';

  @override
  String shareRadio_eventConnected(String name) {
    return '$name koblet til';
  }

  @override
  String shareRadio_eventDisconnected(String name) {
    return '$name koblet fra';
  }

  @override
  String get shareRadio_eventNotPaired =>
      'En mobil som ikke er lagt til her, prøvde å koble til. Velg Legg til mobil og skann koden på den.';

  @override
  String shareRadio_eventBlocked(String name) {
    return '$name er sperret og ble avvist';
  }

  @override
  String shareRadio_eventBusy(String name) {
    return '$name ble avvist, en annen mobil bruker radioen';
  }

  @override
  String get shareRadio_eventRadioFailed => 'Radioen svarte ikke';

  @override
  String get shareRadio_eventRadioLost => 'Mistet kontakten med radioen';

  @override
  String get radios_title => 'Radioer';

  @override
  String get radios_none => 'Ingen radioer ennå';

  @override
  String get radios_add => 'Legg til radio';

  @override
  String get radios_helpTooltip => 'Hjelp';

  @override
  String get radios_help =>
      'Trykk på en radio for å bytte til den. De tre prikkene gir nytt navn eller fjerner den.\n\nHus: radioen står hjemme, og du når den over internett.\nBluetooth: radioen er her hos deg.';

  @override
  String get radios_connected => 'Tilkoblet';

  @override
  String get radios_noAnswer => 'Radioen svarer ikke';

  @override
  String radios_computerNoAnswer(String name) {
    return '$name svarer ikke';
  }

  @override
  String radios_computerEmpty(String name) {
    return 'Ingen radioer på $name ennå';
  }

  @override
  String get radios_gone => 'Radioen er fjernet';

  @override
  String get radios_exists => 'Radioen står alt på listen';

  @override
  String get radios_full => 'Det er plass til 8 radioer';

  @override
  String radios_oldProgram(String name) {
    return 'Oppdater MeshCore Fjernradio på $name for å gjøre dette';
  }

  @override
  String radios_removeFrom(String name) {
    return 'Fjern fra $name';
  }

  @override
  String radios_removeBody(String name) {
    return 'Den blir borte for alle mobiler som bruker $name.';
  }

  @override
  String radios_forget(String name) {
    return 'Glem $name';
  }

  @override
  String get radios_searching => 'Leter hjemme…';

  @override
  String get radios_noneFound => 'Fant ingen nye radioer';

  @override
  String get radios_searchAgain => 'Let på nytt';

  @override
  String get radios_address => 'Skriv inn adresse';

  @override
  String get radios_addressInvalid => 'Skriv adresse og port';

  @override
  String get radios_newComputer => 'Ny datamaskin';

  @override
  String get radios_newComputerHint => 'Skann koden den viser';

  @override
  String get radios_nearby => 'Radio her hos meg';

  @override
  String get radios_pin => 'PIN-kode';

  @override
  String get radios_pinInvalid => 'Skriv 6 sifre';

  @override
  String get radios_pinWrong => 'Feil PIN-kode';

  @override
  String radios_adding(String name) {
    return 'Kobler til $name…';
  }

  @override
  String get radios_addingHint => 'Det kan ta opptil ett minutt';

  @override
  String get radios_addFailed =>
      'Radioen svarer ikke. Er den på, og koblet fra mobilen?';

  @override
  String radios_manage(String name) {
    return 'Mer om $name';
  }
}
