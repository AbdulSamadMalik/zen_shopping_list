#!/usr/bin/env nu

let build_time = (date now | format date "%Y-%m-%dT%H:%M:%S")     

flutter build apk --release --target-platform "android-arm64" $"--dart-define=BUILD_TIME=($build_time)"