# Changes from blood-stt

This is [blood-stt](https://github.com/forktheseguys/blood-stt) at commit 25a6f152675a8f81dbf08d1eb8f6ea7e64e66122, changed for Red Button since 29 December 2026 and under the same license.

- `ears/session.blood`, `ears/voice.blood`: a voice for push-to-talk (`Voice.held`). Letting go of the key is the end of the sentence, so that is never guessed at a pause. `guess`, `hurry` and `at_rest` have the words ready sooner. `Voice.streaming` is the same with the words shown on the way, all of them at a pause, and its first pass stops once the key is up. The number of readings and the silence after the sound can be set.
- `ears/model.blood`: the search remembers the decoder's state for each text, so that readings with the same text compute it once.
- `ears/linear.blood`: 4-bit weights are widened to 8 bits a row when the model loads, and multiplied four rows at a time with the ARM dot product. This takes about 30 MB more memory.
- `ears/cpu.blood`: set for ARM processors with the dot product.
- `ears/par.blood`: smaller steps go to several threads.
- `bench/`: `beam`, `dict`, `enc`, `search` and `tail`, which measured the above.

Some files of the original that the app does not need, such as its Mac program's build script and pictures, are left out. The README here is the original's and describes the original.
