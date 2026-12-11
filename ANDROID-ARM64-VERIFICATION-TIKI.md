# Tiki Android ARM64 verification report

## Source facts

- Engine version in `engine/core/src/version.h`: 0.0.9.
- NNUE format version in `engine/core/src/nnue/nnue.h`: 9.
- The uploaded source archive contains no `models/*.nnue` file.
- The workflow first prefers a valid, complete version-9 network in `models/`. If none is present, it downloads the official v0.0.9 Linux release archive, checks its published SHA-256, extracts its network, and validates the file header, dimensions, and exact version-9 file size before using it.

## Checks completed in this environment

- Clean CMake configure and host scalar Release build (`TIKI_ARCH=general-64`, `TIKI_BUILD_TESTS=OFF`, `TIKI_BUILD_BENCHMARKS=OFF`) completed successfully.
- Incremental host rebuild completed successfully.
- Android baseline NEON intrinsic smoke source compiled with Clang 17 for `aarch64-linux-gnu -march=armv8-a+simd`.
- DotProd intrinsic smoke source compiled with Clang 17 for `aarch64-linux-gnu -march=armv8.2-a+dotprod`.
- Baseline AArch64 object disassembly contains `sqrdmulh` and `smull`; the DotProd object additionally contains `sdot`.
- Randomized arithmetic-equivalence checks passed: 10,000 activation input vectors, 50,000 baseline four-output int8 dot-product groups, and 50,000 int16 output-layer pair reductions.
- Android workflow YAML parsed; network script passed `bash -n`.

## Not yet verified

- A full AArch64 compile of the complete engine with Android NDK r27c was not run here because the NDK toolchain is not installed in this environment.
- The host scalar build above is not evidence of an Android build or runtime test.
- No DroidFish load, UCI session, tournament, or Galaxy A16 performance test has been performed.

The GitHub Actions workflow performs the full cross-build and checks the resulting AArch64 PIE interpreter, 16 KiB PT_LOAD alignment, NEON instructions, and the presence or absence of SDOT for each artifact.
