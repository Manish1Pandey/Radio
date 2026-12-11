#!/bin/sh
# Builds out/fmhelper.jar. Stubs are compile-time only; the real classes come from the phone.
set -e
cd "$(dirname "$0")"
SDK="$HOME/Library/Android/sdk"
JAR="$SDK/platforms/android-36/android.jar"
D8="$(ls "$SDK"/build-tools/*/d8 | tail -1)"
rm -rf out && mkdir -p out/stubs out/classes
javac -nowarn --release 11 -cp "$JAR" -d out/stubs stubs/qcom/fmradio/*.java
javac -nowarn --release 11 -cp "$JAR:out/stubs" -d out/classes src/in/radio/FmHelper.java
"$D8" --min-api 29 --lib "$JAR" --classpath out/stubs --output out/fmhelper.jar out/classes/in/radio/*.class
