# Simple Mode

LA8DKA fork. Simple Mode is a small set of screens for children and new users: large text, large buttons, and only the people and group chats an adult picked. The rest of the app is **Advanced Mode**, behind a PIN. The Norwegian user guide is [nb/enkel-modus.md](nb/enkel-modus.md).

Simple Mode uses the same radio connection as the rest of the app. It does not hide controls in the existing screens; it has screens of its own.

## Screens

| Screen | Source | Shows |
|---|---|---|
| Start | `simple_mode/simple_home_screen.dart` | Connection line, **Messages** (with "N new"), **Write**, **Settings**. Offline with no reconnect under way: one message and **Connect again** |
| Messages | `simple_inbox_screen.dart` | One row per conversation Simple Mode shows (`SimpleModeService.conversations`), newest message first: the latest message, sent or received, and "N new". A tap opens the conversation |
| Write, step 1 | `simple_pick_recipient_screen.dart` | Allowed people and group chats as tiles; **Find someone else** with free search on |
| Find someone else | `simple_search_screen.dart` | People only (`advTypeChat`), ranked with `compareContactQueryRank` |
| Write, step 2, and Reply | `simple_write_screen.dart` | Large text field with the byte limit of the target, **Send** pinned at the bottom, right above the keyboard when it is open. From Reply it returns to the conversation; from Write it opens the conversation over the start screen |
| Conversation | `simple_conversation_screen.dart` | The last 40 messages in order, scrolled to the newest, status in words, a folded legend, **Reply** and **Done**. Opening it marks the conversation read |
| Settings | `simple_settings_screen.dart` | Text size (1.0, 1.2, 1.4 × the system scale) and **Advanced** |
| PIN | `simple_pin_screen.dart` | Six-digit keypad; the right code switches to Advanced Mode and opens the Simple Mode page |
| Forgot the code? | `simple_forgot_pin_screen.dart` | Hold a button for 10 seconds to set the PIN back to 123456 |

Advanced Mode screens: **Settings → Simple Mode** (`simple_mode_setup_screen.dart`) with the summary, **Switch to Simple Mode**, **Contacts (N)** and **Group Chats (N)** (`simple_mode_pick_screens.dart`), the two options and **Change PIN Code** (`simple_mode_change_pin_screen.dart`). First-time setup is `simple_mode/simple_mode_onboarding_screen.dart`.

## Status words

| Direct message (`MessageStatus`) | Group chat (`ChannelMessageStatus`) | Shown |
|---|---|---|
| `pending` | `pending` | Sending |
| `sent` | `sent` | Sent |
| `delivered` | (none) | Delivered |
| `failed` | `failed` | Did not arrive, with **Try again** (sends the text again) |

Group chats have no delivery receipt, so they stop at Sent, and the legend says so.

## What is shown

- **Contacts**: people (`advTypeChat`) whose public key is on the list. Repeaters, room servers and sensors are never shown, even if their key is on the list.
- **Group chats**: channels whose `Channel.storageId` is on the list, so the choice follows a channel to another slot.
- **Free Search for People** (off by default): adds **Find someone else**, over all people in the contact list.
- **Messages from Unknown People** (off by default): direct messages from people not on the list appear in the inbox and can be answered. Channels not on the list never appear.

## Notifications

In Simple Mode, `NotificationService` checks `contactNotificationFilter` and `channelNotificationFilter` (set in `main.dart` from `SimpleModeService`) and drops notifications for what Simple Mode does not show; advert notifications are off. A tapped notification opens that conversation in Simple Mode, or the inbox when Simple Mode does not show it (`NotificationNavigator`). In Advanced Mode every filter lets everything through.

## Start-up and modes

`MainHome` (`screens/main_home.dart`) is the first route, and `navigateToMainAfterConnect` and `showMainHome` put it back as the only route. It shows first-time setup, the Simple Mode start screen, or the main screens (Channels, or Connect without saved radio data).

- A new install starts in first-time setup: welcome, connect a radio, pick contacts and group chats, summary, **Start Simple Mode**. **Use Advanced Mode** skips it. The step is kept in `SimpleModeService.setupStep` because connecting replaces every route.
- An install that already knew a radio (`lastRadio` or saved radio data) stays in Advanced Mode and skips setup.
- In Simple Mode the start screen connects to the last radio over BLE or TCP by itself (`reconnectToLastRadio`). A radio last connected over USB, or on web, needs Advanced Mode.

## Storage

`SimpleModeStore` (`storage/simple_mode_store.dart`), in shared preferences:

| Key | Value |
|---|---|
| `simple_mode_enabled` | Simple Mode on |
| `simple_mode_setup_done` | First-time setup finished or skipped |
| `simple_mode_pin` | The PIN; missing or invalid means 123456 |
| `simple_mode_text_size` | 0, 1 or 2 |
| `simple_mode_radio_<first 10 hex of the radio key>` | JSON: `contacts`, `channels`, `freeSearch`, `showUnknown` |

The keys belong to the App Settings group of Backup and Restore.

## Limits

- The PIN only guards against mistakes: anyone can reset it with the 10-second hold.
- Simple Mode changes nothing on the radio.
- Simple Mode texts are English until the app has a Norwegian locale.
