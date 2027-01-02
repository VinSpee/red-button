# What comes from others

Red Button as a whole is under the GNU General Public License, version 3 or later (`LICENSE`). These are its parts.

| Part | From | License |
| --- | --- | --- |
| `packages/blood-stt`, changed | [forktheseguys/blood-stt](https://github.com/forktheseguys/blood-stt), commit 25a6f15 | GPL-3.0-or-later; its own `THIRD-PARTY.md` names what it is made from |
| The speech model `en-ru-uk.tzf.gz`, in the APK | [dkaraush/tinyasr](https://github.com/dkaraush/tinyasr), commit c2e03f2 | Apache-2.0. Trained mainly on [YODAS v3](https://huggingface.co/datasets/espnet/yodas3), CC BY 3.0 |
| The voice detector `silero_vad.onnx.gz`, in the APK | [snakers4/silero-vad](https://github.com/snakers4/silero-vad), as packed by tinyasr | MIT |
| The typeface iA Writer Quattro S, Regular and Bold, unchanged, in the APK | [iaolo/iA-Fonts](https://github.com/iaolo/iA-Fonts) | SIL Open Font License 1.1, in `licenses/iAWriterQuattro.md` and in the APK |
| The Android runtime and the binding generator, downloaded by the build | [herefishyfish/nativescript-android-blood](https://github.com/herefishyfish/nativescript-android-blood), commit 0a2fa64 | Apache-2.0 |
| How the button is heard and words are typed, the keyboard fallback and the setup | rewritten in Blood from `voiceptt` in [bones7456/titan2e](https://github.com/bones7456/titan2e), commit f1f2182 | MIT, below |
| Blood's standard library, in the compiled app | [Blood](https://github.com/anomalyco/blood) 0.0.23 | see the `THIRD-PARTY-NOTICES.md` that comes with Blood |

The page's fonts have their licenses beside them in `site/fonts`.

## titan2e

```
MIT License

Copyright (c) 2026 Bones

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

## Silero VAD

MIT License. Copyright (c) 2020-present Silero Team. The text is the one above.

## Apache License 2.0

The text is at <https://www.apache.org/licenses/LICENSE-2.0> and in `licenses/Apache-2.0.txt`.
