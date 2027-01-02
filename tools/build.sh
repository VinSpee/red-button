#!/usr/bin/env bash
# Builds Red Button from source on Linux (x86-64 or arm64) into out/red-button-unsigned.apk.
#   tools/build.sh            the app
#   tools/build.sh --check    only the tests that need no Android; for these a C compiler, curl and git are enough
#   tools/build.sh --hearing  only the recognizer's check with a recorded voice; the same tools, on an ARM processor with the dot product
#   tools/build.sh --tests    a build with tools/phone-tests inside, in out/tests, to run without installing
#
# On Ubuntu 24.04 it needs:
#   sudo apt install aapt apksigner clang curl dalvik-exchange git gcc-aarch64-linux-gnu libandroid-23-java \
#     libasm-java lld llvm openjdk-21-jdk-headless python3 unzip zip zipalign
# Everything else is downloaded into out/deps once, and refused unless its SHA-256 or commit matches.
set -euo pipefail
cd "$(dirname "$0")/.."; ROOT=$PWD; OUT=$ROOT/out; DEPS=$OUT/deps; W=$OUT/work
tests=; [ "${1:-}" != --tests ] || tests=1
export JAVA_TOOL_OPTIONS= _JAVA_OPTIONS=
SDK=/usr/lib/android-sdk/platforms/android-23/android.jar; ASM=/usr/share/java/asm.jar
mkdir -p "$DEPS"

fetch() { # url sha256 file
    [ -f "$DEPS/$3" ] || { curl -fL --retry 3 -sS -o "$DEPS/$3.new" "$1"; mv "$DEPS/$3.new" "$DEPS/$3"; }
    echo "$2  $DEPS/$3" | sha256sum -c --quiet - || { rm -f "$DEPS/$3"; echo "$3 does not match its SHA-256" >&2; exit 1; }
}

models() { # the speech model and the voice detector
    local tiny=https://raw.githubusercontent.com/dkaraush/tinyasr/c2e03f26442ab2e4b9e14c3919a85eede2f86d84/models
    fetch $tiny/en-ru-uk.tzf.gz 5215d4e6c90b9c119f1267862d83833ba5b6ea9c28c5df4ebefe4265e26f2f53 en-ru-uk.tzf.gz
    fetch $tiny/silero_vad.onnx.gz 4f4fd094f7d05a852d037c5c190c91fd2c0b87047f4f788da63ad7322e7fbc13 silero_vad.onnx.gz
}

# ---- what the build needs

case "$(uname -sm)" in
    "Linux x86_64") host=linux-x86_64 sha=22bc7b4896607dfc0d69dab91db54416b94367b81646e77d12054f682866ec9a ;;
    "Linux aarch64") host=linux-arm64 sha=d91624e00ac7560d213b17b6e0e44bd147710971a15a4fbd6985bf6efb506d7e ;;
    *) echo "This builds on Linux only. On a Mac, run it in Docker with ubuntu:24.04." >&2; exit 1 ;;
esac
fetch "https://github.com/anomalyco/blood/releases/download/v0.0.23/blood-0.0.23-$host.tar.gz" $sha blood-$host.tar.gz
if [ -z "${BLOOD:-}" ]; then
    [ -d "$DEPS/blood" ] || { mkdir -p "$DEPS/blood.new"; tar xzf "$DEPS/blood-$host.tar.gz" -C "$DEPS/blood.new"; mv "$DEPS/blood.new" "$DEPS/blood"; }
    BLOOD=$(find "$DEPS/blood" -type f -name blood -perm -u+x | head -1)
fi

if [ "${1:-}" = --check ]; then
    rm -rf "$W"; mkdir -p "$W/src"; cp tools/rules/package.* "$W/"
    cp app/src/{checks,hub,key,look,order,stream,style}.blood tools/rules/*_tests.blood "$W/src/"
    cd "$W"; "$BLOOD" pkg fetch; exec "$BLOOD" test
fi

if [ "${1:-}" = --hearing ]; then
    models
    fetch https://raw.githubusercontent.com/ggml-org/whisper.cpp/b0a11594aec50892a02cd8d129eee2dfe93a8bb8/samples/jfk.wav \
        59dfb9a4acb36fe2a2affc14bacbee2920ff435cb13cc314a08c13f66ba7860e jfk.wav
    rm -rf "$W"; mkdir -p "$W"; cp -r packages/blood-stt/{package.blood,ears} "$W/"; cp tools/hearing/*_tests.blood "$W/ears/"
    cp "$DEPS"/{en-ru-uk.tzf.gz,silero_vad.onnx.gz,jfk.wav} "$W/"
    cd "$W"; exec "$BLOOD" test --release --timeout 120 -k ears.hold_tests
fi

# Blood for Android: the JNI runtime, and the tool that writes bindings and Java shims
NSB=$DEPS/nativescript-android-blood; nsb=0a2fa64a20a83b5d65a56b7a63456dff9c00d338
[ -d "$NSB" ] || git clone -q https://github.com/herefishyfish/nativescript-android-blood.git "$NSB"
git -C "$NSB" -c advice.detachedHead=false checkout -q $nsb

fetch https://registry.npmjs.org/@nativescript/android/-/android-9.1.3.tgz 3cb5723969d01a2caeb9a508fe7b891bead2795bdc8b791077194a2d8f2acb4b nativescript-android.tgz
[ -f "$DEPS/metadata-generator.jar" ] || tar xzf "$DEPS/nativescript-android.tgz" -O package/framework/build-tools/android-metadata-generator.jar > "$DEPS/metadata-generator.jar"

models

# ---- Android's classes: API 23, plus the newer methods that the app calls (tools/Patch.java)

rm -rf "$W"; mkdir -p "$W"/{tools,patch,metadata,generator,java,classes,dex,res} "$W"/apk/{lib/arm64-v8a,assets}
javac -nowarn -cp $ASM -d "$W/tools" tools/Patch.java tools/Facts.java
java -cp "$W/tools:$ASM" Patch $SDK "$W/patch"
cp $SDK "$W/sdk.jar"; (cd "$W/patch"; zip -qr ../sdk.jar .)
(cd "$W/generator"; printf %s "$W/metadata" > mdg-output-dir.txt; : > mdg-java-out.txt; printf %s "$W/sdk.jar" > mdg-java-dependencies.txt
 java -Xmx2g -cp "$DEPS/metadata-generator.jar" com.telerik.metadata.Generator > log 2>&1 || { tail log >&2; exit 1; })
java -cp "$W/tools:$ASM" Facts "$W/sdk.jar" "$W/metadata/nsClassFacts.tsv"

# ---- a workspace: the app, the engine, the runtime, and the bindings written for them

WS=$OUT/workspace; mkdir -p "$WS/packages"; rm -rf "$WS/redbutton" "$WS"/packages/*
cp -r packages/blood-stt "$WS/packages/ears"; rm -rf "$WS"/packages/ears/{bench,tests,examples}
cp -r "$NSB/packages/ns-android-runtime" "$WS/packages/"
mkdir -p "$WS/redbutton/src/gen"; cp app/package.blood "$WS/redbutton/"; cp app/src/*.blood "$WS/redbutton/src/"
[ -z "$tests" ] || cp tools/phone-tests/bench.blood "$WS/redbutton/src/"
printf 'Workspace {\n    members: ["packages/ns-android-runtime", "packages/ears", "redbutton"]\n}\n' > "$WS/workspace.blood"
[ -x "$DEPS/ns-blood-gen" ] || (cd "$NSB"; "$BLOOD" build ns.blood.gen.main --release -o "$DEPS/ns-blood-gen")
"$DEPS/ns-blood-gen" --metadata-dir "$W/metadata" --src-dir "$WS/redbutton/src" --out-blood-dir "$WS/redbutton/src/gen" \
    --out-java-dir "$W/java" --out-keep-rules "$W/keep.pro" --min-sdk 33
# only the exported functions may hand out services, so they hand the callbacks all that these need
sed -i 's/provide { ns.android.runtime.JniCall }/provide { ns.android.runtime.JniCall, ptt.machine.C, std.sys.Host, std.tasks.PoolTasks, ears.par.Few(4) }/' "$WS/redbutton/src/gen/dispatch.blood"

# ---- the native library, linked against stubs of Android's C library instead of the NDK

L=$W/link; mkdir -p "$L"; T="--target=aarch64-linux-android28 -march=armv8.2-a -O2 -fPIC -ffreestanding -nostdlibinc"
{ awk '{print ".globl "$1"\n.type "$1",%function\n"$1":"}' tools/android-link/symbols.txt; echo ret; } > "$L/stub.s"
clang $T -c "$L/stub.s" -o "$L/stub.o"
for l in c m dl; do ld.lld -shared -soname lib$l.so -o "$L/lib$l.so" "$L/stub.o"; done
cp "$(aarch64-linux-gnu-gcc -print-libgcc-file-name)" "$L/libgcc.a"
for f in emutls hooks; do clang $T -c tools/android-link/$f.c -o "$L/$f.o"; done; llvm-ar r "$L/libgcc.a" "$L/emutls.o" "$L/hooks.o" 2>/dev/null
clang $T -c tools/android-link/so.c -o "$L/crtbegin_so.o"; clang $T -c tools/android-link/exe.c -o "$L/crtbegin_dynamic.o"
clang $T -x c -c /dev/null -o "$L/crtend_so.o"; cp "$L/crtend_so.o" "$L/crtend_android.o"
cat > "$L/cc" <<X
#!/bin/bash
for a in "\$@"; do case "\$a" in -c|--version) exec clang "\$@";; esac; done
exec clang -B$L -L$L -fuse-ld=lld "\$@"
X
chmod +x "$L/cc"
# cortex-a78 stands for ARMv8.2 with the dot product and half-precision instructions
(cd "$WS"; BLOOD_CC=$L/cc BLOOD_CPU=cortex-a78 "$BLOOD" build redbutton --target android-arm64 --emit cdylib --release --opt 3 -o "$W/apk/lib/arm64-v8a/libredbutton.so")
# The Titan 2 stops at instructions newer than ARMv8.2 and 8.3's ldapr.
if llvm-objdump -d --mattr=+all "$W/apk/lib/arm64-v8a/libredbutton.so" | grep -m3 -wE 'ldapur[bh]?|ldapurs[bhw]|stlur[bh]?|retaa|retab|blraa|braa|smmla|bfmmla|cfinv|rmif|setf8'; then
    echo "the library has instructions that the phone does not have" >&2; exit 1
fi

# ---- the Java that Android insists on: three-line classes for the names in the manifest, and generated glue

python3 - "$NSB/android-host/gradle/blood.gradle" "$W/java/com/tns" <<'P'
import os, re, sys
java = re.search(r'file\.text = """\\\n(.*?)"""', open(sys.argv[1]).read(), re.S).group(1).replace('${name}', 'redbutton')
lambda_, class_ = 'new Thread(BloodRuntime::drainQueue, "BloodRuntime-Cleaner")', 'new Thread(new Runnable() { @Override public void run() { drainQueue(); } }, "BloodRuntime-Cleaner")'
assert lambda_ in java  # dalvik-exchange cannot turn lambdas into something Android runs
os.makedirs(sys.argv[2], exist_ok=True)
open(sys.argv[2] + '/BloodRuntime.java', 'w').write(java.replace(lambda_, class_))
P
find "$W/java" app/java ${tests:+tools/phone-tests} -name '*.java' > "$W/sources"
javac --release 8 -nowarn -Xlint:-options -encoding UTF-8 -cp "$W/sdk.jar" -d "$W/classes" @"$W/sources"
(cd "$W/classes"; dalvik-exchange --dex --min-sdk-version=26 --output="$W/dex/classes.dex" .)

# ---- the APK

version=$(cat VERSION); code=$(echo "$version" | awk -F. '{print $1 * 10000 + $2 * 100 + $3}')
aapt2 compile --dir app/res -o "$W/res"
aapt2 link -I $SDK --manifest app/AndroidManifest.xml --min-sdk-version 33 --target-sdk-version 34 --version-code "$code" --version-name "$version" -o "$W/base.apk" "$W"/res/*.flat
(cd "$W"; zip -qj base.apk dex/classes.dex)
# API 23 has no name for the flag that lets an accessibility service write text (0x8000), so it goes in by number
python3 -I - "$W/base.apk" "$W/app.apk" <<'P'
import struct, sys, zipfile
flags = lambda v: struct.pack('<HBBI', 8, 0, 0x11, v)
with zipfile.ZipFile(sys.argv[1]) as a, zipfile.ZipFile(sys.argv[2], 'w') as b:
    for i in a.infolist():
        data = a.read(i)
        if i.filename == 'res/xml/service_config.xml':
            assert data.count(flags(0x60)) == 1
            data = data.replace(flags(0x60), flags(0x8060))
        b.writestr(i, data)
P
cp "$DEPS"/{en-ru-uk.tzf.gz,silero_vad.onnx.gz} "$W/apk/assets/"
mkdir -p "$W"/apk/assets/{fonts,licenses}; cp app/fonts/*.ttf "$W/apk/assets/fonts/"; cp packages/blood-stt/THIRD-PARTY.md "$W/apk/assets/licenses/blood-stt.md"; cp LICENSE THIRD-PARTY.md licenses/* "$W/apk/assets/licenses/"
# the app reads its model straight from the APK, so it is stored, not compressed
(cd "$W/apk"; zip -qr ../app.apk lib assets/fonts assets/licenses; zip -q0 ../app.apk assets/*.gz)
if [ -n "$tests" ]; then
    mkdir -p "$OUT/tests"; cp "$W/dex/classes.dex" "$W/apk/lib/arm64-v8a/libredbutton.so" "$OUT/tests/"; cp "$W/app.apk" "$OUT/tests/models.apk"; ls -l "$OUT/tests"
else
    zipalign -f 4 "$W/app.apk" "$OUT/red-button-unsigned.apk"; ls -l "$OUT/red-button-unsigned.apk"
    echo "Sign it with your own key: apksigner sign --ks KEYSTORE --out red-button.apk out/red-button-unsigned.apk"
fi
