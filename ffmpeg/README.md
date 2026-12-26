# Sound decoders from FFmpeg

Lineup uses code of [FFmpeg](https://ffmpeg.org) 6.0.1, licensed under the [LGPL version 2.1 or later](COPYING.LGPLv2.1), to play DTS, TrueHD, MP2 and other sound on devices that can't. FFmpeg isn't changed. Its source is at https://ffmpeg.org/releases/ffmpeg-6.0.1.tar.xz.

It is a library of its own in the app, `libffmpegJNI.so`, so it can be replaced by another build. `build.sh` makes it from FFmpeg's source and `ffmpeg_jni.cc`, which comes from Google's [Media3](https://github.com/androidx/media) 1.4.1 (Apache License 2.0).
