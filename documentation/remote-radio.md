# Remote radio (LA8DKA fork)

A PC shares its radio, and approved phones use it from anywhere. No VPN, port forwarding or account.

## Use

A new install asks what it is for: on a PC **Use the radio on this PC** or **Share the radio with my phone**, on a phone **Here with me** or **At home, by a PC**. It can be changed later, and existing installs are not asked.

1. **PC (Windows or Linux):** ⋮ → **Share this radio**, unless chosen at first start. Choose the USB port, or a radio on the network, and turn on **Share the radio**.
2. Choose **Add phone**. The code works once, for 10 minutes.
3. **Phone:** Radio at home (chosen at first start, or under Connect a radio) → **Scan the code on the PC**. Later, tap the PC in the list.

Phones can be renamed, blocked or removed on the PC. Blocking cuts the connection at once.

A PC that shares opens on the sharing page. It shows whether the PC is online, which phone is connected and since when, whether the way is direct (with the phone's address) or through a relay, when the radio last sent data, and the latest events, refused phones included. There, **Start with Windows** starts the program hidden by the clock (`--tray`), closing the window can leave it there, and **Hide by the clock now** does it at once.

## Limits

- The PC must be on, awake and signed in, with the program running (it may be in the notification area).
- One phone at a time, and the PC can't use the radio meanwhile.
- A radio on USB needs the USB companion firmware. T1000-E has separate USB and Bluetooth firmware.

## How it works

- `lib/services/remote_radio/`. Only `remote_endpoint_native.dart` uses [iroh](https://www.iroh.computer/), through the package `iroh_flutter`.
- The phone's side sits below the TCP transport: the host is `fjernradio:<PC id>`, so reconnecting and the background service are those of a TCP radio.
- Each side has a secret key; its public key is its ID. iroh proves both IDs and encrypts end to end. Traffic goes directly when it can, otherwise through iroh's public relays, which see addresses and times but no content.
- A phone greets with an optional one-time token from the code. The PC checks its own list, opens the radio, and then passes the serial framing through unchanged.
- Keys and pairings are stored under `remote_radio_` in the preferences and are left out of backups.

## Tests

`flutter test` covers access rules and sessions. `flutter test test_net` runs phone and PC through the real relays; it needs `dart run iroh_quic:setup` first.
