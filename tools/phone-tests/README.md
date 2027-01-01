# Tests on a phone, without installing

`tools/build.sh --tests` puts three files in `out/tests`. Copy them and some WAV files (one channel, 16 bits, 16,000 samples a second) to the phone, and run them there:

```sh
P=/data/local/tmp/redbutton; adb shell mkdir -p $P; adb push out/tests/. speech.wav $P/; adb shell chmod 444 $P/classes.dex
R="CLASSPATH=$P/classes.dex app_process -Djava.library.path=$P /"
adb shell "$R com.tns.BenchMain $P/models.apk 4 $P/speech.wav"
adb shell "$R com.tns.BenchService $P/models.apk $P/speech.wav"; adb logcat -d -s REDBUTTON
adb shell rm -r $P
```

- **BenchMain** plays each file to the recognizer thread at the speed of speech, lets go at four places, and prints how long the words took. With `--stream` before the other words it streams, and also prints when each draft came.
- **BenchService** starts the real accessibility service with stand-ins for the settings, the microphone and the text field, so it changes nothing on the phone. It presses the button several times, once too short and twice in quick succession, and restarts the service in between. "No settings in a test" in the log is expected.
- **BenchCheck** reads lines of `M|F`, class, name and signature, and says which of those methods and fields the phone does not have.
