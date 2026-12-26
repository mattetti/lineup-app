#!/bin/bash
# Builds the sound decoders of FFmpeg that devices often lack, as app/src/main/jniLibs/*/libffmpegJNI.so. The results are in the repository, so this is
# only needed to change them. Usage: ffmpeg/build.sh NDK_FOLDER FFMPEG_SOURCE_FOLDER
# Made with NDK r26d and https://ffmpeg.org/releases/ffmpeg-6.0.1.tar.xz
# (sha256 9b16b8731d78e596b4be0d720428ca42df642bb2d78342881ff7f5bc29fc9623). FFmpeg is used under the LGPL 2.1 or later: never add --enable-gpl or --enable-nonfree.
set -euo pipefail
NDK=$1; SRC=$(cd "$2" && pwd); HERE=$(cd "$(dirname "$0")" && pwd); API=25; JOBS=$(( $(sysctl -n hw.ncpu 2>/dev/null || nproc) / 2 ))
BIN=$(ls -d "$NDK"/toolchains/llvm/prebuilt/*/bin); WORK=$(mktemp -d)
one() { # ABI, what FFmpeg calls the processor, prefix of the compiler, more options
  local abi=$1 arch=$2 pre=$3; shift 3; local out=$HERE/../app/src/main/jniLibs/$abi; mkdir -p "$WORK/$abi" "$out"; cd "$WORK/$abi"
  "$SRC/configure" --target-os=android --arch=$arch --enable-cross-compile --cc="$BIN/$pre$API-clang" --cxx="$BIN/$pre$API-clang++" --nm="$BIN/llvm-nm" --ar="$BIN/llvm-ar" --ranlib="$BIN/llvm-ranlib" --strip="$BIN/llvm-strip" \
    --enable-pic --disable-shared --enable-static --disable-doc --disable-programs --disable-everything --disable-avdevice --disable-avformat --disable-avfilter --disable-swscale --disable-postproc --disable-network --disable-symver \
    --disable-v4l2-m2m --disable-vulkan --enable-swresample --enable-decoder=dca,truehd,mlp,mp1,mp2,mp3,ac3,eac3,alac "$@"
  grep -q 'define CONFIG_GPL 0' config.h && grep -q 'define CONFIG_NONFREE 0' config.h
  make -j$JOBS
  "$BIN/$pre$API-clang++" -std=c++11 -O2 -fPIC -shared -static-libstdc++ -I. -idirafter "$SRC" "$HERE/ffmpeg_jni.cc" libavcodec/libavcodec.a libswresample/libswresample.a libavutil/libavutil.a -lm -llog -landroid \
    -Wl,-Bsymbolic,--gc-sections,--exclude-libs,ALL,-z,max-page-size=16384,-soname,libffmpegJNI.so -o libffmpegJNI.so
  "$BIN/llvm-strip" --strip-unneeded libffmpegJNI.so -o "$out/libffmpegJNI.so"
}
one armeabi-v7a arm armv7a-linux-androideabi --cpu=armv7-a --extra-cflags="-march=armv7-a -mfloat-abi=softfp -mfpu=neon" > "$WORK/arm.log" 2>&1 & a=$!
one arm64-v8a aarch64 aarch64-linux-android --cpu=armv8-a > "$WORK/arm64.log" 2>&1 & b=$!
wait $a || { tail -30 "$WORK/arm.log"; exit 1; }; wait $b || { tail -30 "$WORK/arm64.log"; exit 1; }
rm -rf "$WORK"; ls -l "$HERE"/../app/src/main/jniLibs/*/
