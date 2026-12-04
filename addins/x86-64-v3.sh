#!/bin/bash
V3_CFLAGS="-march=x86-64-v3"
if [[ $TARGET == win* ]]; then
    # Mitigate GCC PR54412 (32-byte AVX2 vector spills vs 16-byte Win64 SEH stack alignment)
    V3_CFLAGS="$V3_CFLAGS -Wa,-muse-unaligned-vector-move"
fi

FF_CFLAGS="${FF_CFLAGS:+$FF_CFLAGS }$V3_CFLAGS"
FF_CXXFLAGS="${FF_CXXFLAGS:+$FF_CXXFLAGS }$V3_CFLAGS"

ffbuild_dockeraddin() {
    local addin_cflags="-march=x86-64-v3"
    if [[ $TARGET == win* ]]; then
        addin_cflags="$addin_cflags -Wa,-muse-unaligned-vector-move"
    fi

    to_df "ENV CFLAGS=\"\$CFLAGS $addin_cflags\""
    to_df "ENV CXXFLAGS=\"\$CXXFLAGS $addin_cflags\""
    if [[ $TARGET == win64 ]]; then
        to_df 'ENV CARGO_TARGET_X86_64_PC_WINDOWS_GNU_RUSTFLAGS="-C target-cpu=x86-64-v3"'
    elif [[ $TARGET == linux64 ]]; then
        to_df 'ENV CARGO_TARGET_X86_64_UNKNOWN_LINUX_GNU_RUSTFLAGS="-C target-cpu=x86-64-v3"'
    fi
}
