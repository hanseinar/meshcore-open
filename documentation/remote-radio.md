# Remote radio (LA8DKA fork)

A computer at home shares its radios, and approved phones use them from anywhere. No VPN, port forwarding or account.

The computer runs [MeshCore Fjernradio](https://github.com/hanseinar/meshcore-fjernradio), which can share several radios. This app on a PC can also share one radio, from before that program.

## On the phone

Tap the radio's name at the top of Channels, Contacts or Map to open **Radios**. It lists the radios at home (a house) and the ones this phone has used directly (Bluetooth or an address).

- One tap changes radio. The computer is asked first whether the new radio answers. If it does not, the one in use stays connected.
- **Add radio** shows radios the computer has found. Bluetooth radios ask for the PIN. **New computer** scans the code from **Add phone** on the computer, once.
- The three dots rename or remove a radio, or forget a computer.

A change of network is found out within seconds, and the app connects again by itself. A short break on the same network does not cut the connection: the app gives up only when iroh does, after 30 seconds of silence.

At the top it says whether the computer or its radio is the one that does not answer.

## Sharing from this app on a PC

⋮ → **Share this radio**, choose the USB port or a radio on the network, turn on **Share the radio**, then **Add phone**. One phone at a time, one radio, and the PC can't use it meanwhile.

## How it works

- `lib/services/remote_radio/`. Only `remote_endpoint_native.dart` uses [iroh](https://www.iroh.computer/), through the package `iroh_flutter`.
- The phone's side sits below the TCP transport: the host is `fjernradio:<computer>/<radio>`, so reconnecting and the background service are those of a TCP radio.
- `remote_links.dart` keeps one connection to each computer. The radio in use and every question (`list`, `find`, `check`, `add`, `rename`, `remove`) are streams on it. The other side is `src/protocol.rs` and `src/remote.rs` in MeshCore Fjernradio.
- `radio_switch.dart` changes radio, and goes back when it fails.
- Each side has a secret key; its public key is its ID. iroh proves both IDs and encrypts end to end. Traffic goes directly when it can, otherwise through iroh's public relays, which see addresses and times but no content.
- Keys and pairings are stored under `remote_radio_` in the preferences and are left out of backups.

## Tests

`flutter test` covers access rules, connections and the pages, against a computer in memory (`test/helpers/fake_remote_pc.dart`). `flutter test test_net` goes through the real relays; it needs `dart run iroh_quic:setup` first.
