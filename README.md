# Red Button

Hold it. Say it. Let go.

Website: [red-button.vinspee.me](https://red-button.vinspee.me)

Red Button turns a key of your Android phone into a talk button: the red key on the side of a Unihertz Titan 2, or any other key that you choose. Hold it in any text field, say something, and let go: the words are typed there, and your own keyboard stays. Press it anywhere else and your assistant opens over the screen; press it again and it closes.

The words are recognized on the phone. The app does not have Android's internet permission, so it has no way to send your voice anywhere.

It is written in [Blood](https://github.com/anomalyco/blood). The only Java is four three-line classes with the names that Android looks for, and glue that the build generates.

## What it needs

- An Android phone with a key to spare. That can be a side key, a volume key, the button on a wired headset, or a key on a keyboard or clicker. The only phone it has been tried on is a **Unihertz Titan 2 Elite**; other keys have been tried on Android's emulator.
- Android 13 or later, and a 64-bit ARM processor with the ARMv8.2 dot product and half-precision instructions. It crashes without them.
- A computer with [adb](https://developer.android.com/tools/releases/platform-tools), once, for the setup.
- English. The model also knows Russian and Ukrainian, but the app asks it for English.

## Install

1. On the phone, turn on Developer options and USB debugging, and connect it to the computer.
2. Download [red-button.apk](https://github.com/VinSpee/red-button/releases/latest/download/red-button.apk) and [setup.sh](https://github.com/VinSpee/red-button/releases/latest/download/setup.sh).
3. In the folder with both files, run:

```sh
adb install red-button.apk
adb shell < setup.sh
```

On Windows, run the second line in Command Prompt; PowerShell has no `<`.

`setup.sh` allows the microphone and turns on the app's accessibility service. On a Unihertz phone it also changes two settings, which let the red key through. It is short; read it first.

4. On a Titan 2, hold the red key in a text field and talk. On any other phone, open Red Button, press **Set the talk key**, and press the key you want to use. Then hold that key in a text field and talk.

To update a copy that you have, download the new `red-button.apk` and run `adb install -r red-button.apk`. Your settings stay, the talk key among them.

To undo all of it, run `adb shell < remove.sh` with [remove.sh](remove.sh).

## The talk key

Until you set another one, the talk key is the red key of the Titan 2, which has key code 401. Red Button's own screen says which key it is. To set another one, press **Set the talk key** there and then, within ten seconds, the key you want. That press does nothing else. **Use the red key** goes back to the red key.

| Where you are | Tap | Hold |
| --- | --- | --- |
| In a text field | nothing | dictates until you let go |
| Anywhere else | opens your default assistant over the screen, or closes it | the same as a tap |
| With the screen off | nothing | nothing |

The assistant is the one chosen under Default apps. It has been tried with Gemini.

While the screen is on, the talk key does nothing else any more. A volume key no longer changes the volume, and the button on a wired headset no longer plays or pauses, in a text field or anywhere else. With the screen off, Red Button does not get the key, and it does what it did before. All other keys work as before.

If the screen goes off while you hold the key, that press ends: the microphone closes at once, and nothing you say after that is typed. What you said before that can be lost too, as the lock screen takes the text field away.

A key is known by the code that Android gives it, so the same key on another keyboard is the talk key too. A key that Android has no code for is known by its scan code, such as "scan 250".

Whatever the talk key is, the broadcasts `android.intent.action.PTT.down` and `.up`, which some phones send for a push-to-talk key, work like it.

## Casual or professional

In messaging apps such as WhatsApp, Messages, Telegram, Signal and Discord, Red Button writes casually: no commas after words, no full stop at the end, and no capital letters, not even in names. Only "I" and words all in capitals, such as NASA, keep theirs. Everywhere else it writes professionally, with all of them. Question marks, and the stops between sentences, stay in both.

To change the app you are in, hold the talk key in one of its text fields and say **"casual mode"** or **"formal mode"**, and nothing else. A message on the screen says that it worked, and the app remembers. To change all apps at once, say "friendly mode everywhere" or "formal mode everywhere". Red Button's own screen lists what you chose.

## Streaming

Red Button can type while you talk, instead of when you let go. This is off at first. Open Red Button and, under Streaming, turn on **Type while I talk**, for all apps. To change only the app you are in, hold the talk key in one of its text fields and say **"streaming mode"** or **"streaming mode off"**, and nothing else. With "everywhere" after it, that changes all apps.

Words appear once two hearings agree on them, or when you pause. Some are still corrected until you let go. The mark at the end of a sentence comes with the next word, or when you let go.

It only ever takes back words of the same press, unless you select or delete text at the very instant at which it corrects or types a word: then a little of your own text can go too, as Android cannot select and remove in one step. If you or the app moves the cursor while you hold the key, the words that are there stay as they are, and the next ones go in at the cursor. So you can talk on in an app that takes each phrase out of its text field to speak or send it. If you type while you talk, your letters and the words can mix. While text is selected, the words wait until it no longer is, or until you let go.

Some fields get their words when you let go, as without streaming: terminals, passwords, fields that do not say where the cursor is, and any field in which text is selected when you press the key. All fields do so when Red Button's screen says that the microphone needs the keyboard switch.

## Red Button's own screen

Open Red Button to try it: the screen starts with a text field. The line under the field says whether all is well, and names the first thing that is not. Under **Checks**, the screen lists each of these things, and how fast the last press was.

The screen is light or dark, as the phone is. **Black look** at the top makes it black, whatever the phone does.

## How fast it is

Measured on one Titan 2 Elite, with recorded sentences played into the app's own recognizer at the speed of speech.

| | |
| --- | --- |
| Press until the microphone hears | about 125 to 160 ms |
| Let go until the words are ready, 2 s of speech | 150 to 230 ms |
| 7 s of speech | 125 to 295 ms |
| 23 s of speech | 115 to 400 ms |
| Streaming: a word shows after you said it | about 0.8 s, nine in ten within 1.5 s |
| Streaming: let go until the last words are right | up to 350 ms |
| Loading the model, once | 0.3 s |
| Size of the app, model included | 36 MB |

Of that wait, 120 ms is on purpose: it keeps listening for the end of the last word. Most of the time before the microphone hears is the phone switching it on.

On 90 clips of synthetic speech, two thirds of them with noise added, it got about 3.8% of 942 words wrong. Real voices will differ.

## How it works

- `app/src/service.blood` gets the keys through an accessibility service, which can also type into a text field without being the keyboard (Android 13).
- `app/src/key.blood` knows which key is the talk key, sets another one, and decides who gets a key press.
- `app/src/mic.blood` records on a thread of its own, from the instant of the press. It stops when the screen goes off, as Android does not report the release then.
- `app/src/listen.blood` feeds the recognizer while you speak, so that little is left to do when you let go. When the key comes up in a silence, it starts on the end at once and does not wait for the 120 ms.
- `app/src/brain.blood` decides where the words go, and what a press of the talk key means.
- `app/src/stream.blood` turns the words that streaming has typed into the newest ones, and knows when to leave the field alone.
- `app/src/order.blood` has what can be said to Red Button itself, and `app/src/style.blood` the rules for casual and professional writing.
- `app/src/screen.blood` is the app's own screen. `app/src/parts.blood` draws Android's own views in the app's look, `app/src/look.blood` has the colors, and `app/src/checks.blood` has what the screen says about whether all is well.
- `app/src/overlay.blood` is an activity with nothing to see. Android lets only the app in front call up the assistant's overlay, so this one is in front for half a second.
- `packages/blood-stt` is a changed copy of [blood-stt](https://github.com/forktheseguys/blood-stt), which runs the [TinyASR](https://github.com/dkaraush/tinyasr) model. [CHANGES.md](packages/blood-stt/CHANGES.md) lists the changes.

**The half second.** The Titan 2 can send its red key to an app as a push-to-talk broadcast. Android delivers those 500 ms late to an app that is not on the screen, both for the press and for the release. `setup.sh` switches the phone to letting the key itself through, which has no such delay.

## What the accessibility service can see

Android warns that an accessibility service can read the screen and watch keys. This one gets every key press while the screen is on, as Android has no way to ask for a single key. It compares the key's number with the talk key's, passes every other key on, and keeps none of them. Only after **Set the talk key** does it take the next press, for at most ten seconds, and it keeps that key's number. It also asks for the name of the app whose window comes to the front, and for the kinds of windows that are open, to know whether the assistant is on the screen and whether a keyboard is. In a text field, it also asks which app and what kind of field it is, and Android tells it where the cursor is, as a number; streaming needs that to leave your own text alone. It does not read what is on the screen, and not what is in the text field either. It keeps the names of the apps that you gave a style or a streaming choice, and saves one line about the last dictation, with how long it took and not what was said. If there is no text field to type into, the words appear in a message on the screen and in the phone's own log.

## Limits

- An app that hides its text fields from accessibility services gets the assistant where it should get dictation.
- A tap shorter than about a quarter of a second types nothing.
- If the talk key does nothing at all, check that Red Button is still on under Accessibility settings.
- There is one talk key at a time. Home, Back and App switch cannot be it, as there is no way around the phone without them.
- Some keys never reach an app, so they cannot be the talk key. Android keeps the power key to itself and hands the buttons of a Bluetooth headset straight to the app that plays, and some makers keep a side key for their own push-to-talk app.
- The app is not on Google Play and not registered with Google's developer verification.

## Build it yourself

On Linux; the packages it needs are listed at the top of the script. Everything else is downloaded and checked against a SHA-256 or a commit.

```sh
tools/build.sh
```

It writes `out/red-button-unsigned.apk`. Sign it with a key of your own. Android will not install it over a copy signed with another key.

`tools/build.sh --check` runs the tests that need no phone. Among them, [key_tests.blood](tools/rules/key_tests.blood) puts four keys through every order of presses and releases, while the talk key is set anew and the screen goes off, to check that the other keys keep working. [hub_tests.blood](tools/rules/hub_tests.blood) checks that a press that the screen ends leaves the next one alone. [field_tests.blood](tools/rules/field_tests.blood) puts streaming's typing through every order of a few drafts, key presses and cursor moves, to check that it never removes a character that it did not type, apart from the instants listed at the top of that file, and that no word waits while the field can take it. [look_tests.blood](tools/rules/look_tests.blood) measures the contrast of the words and the controls on the app's screen, and [checks_tests.blood](tools/rules/checks_tests.blood) checks what the screen says in every state of the app.

`tools/build.sh --hearing` checks with a recorded voice that streaming shows all your words when you pause. It needs an ARM processor, as the recognizer here is built for one.

`tools/build.sh --tests` makes a build that runs the recognizer and the service on a phone without installing anything; [tools/phone-tests](tools/phone-tests/README.md) says how.

## Thanks and license

It started from `voiceptt` in [bones7456/titan2e](https://github.com/bones7456/titan2e), which worked out how to hear the red button and type through accessibility.

Red Button is under the [GNU General Public License, version 3](LICENSE) or later, because the recognizer is. [THIRD-PARTY.md](THIRD-PARTY.md) names everything it is made from.
