# Tiki Android ARM64 port changelog

Engine version: 0.0.9  
Target: Android Bionic, arm64-v8a, API 24, NDK r27c

## Modified files

- `.github/workflows/android.yml` — host validation plus separate Android ARM64 NEON and NEON+DotProd builds; ELF, 16 KiB segment alignment, linker, and instruction checks; upload artifacts.
- `scripts/ensure-tiki-network-v9.sh` — reuse a complete version-9 network from the checkout or fetch and checksum-verify the official v0.0.9 release package as a fallback.
- `engine/CMakeLists.txt` — add `arm64-neon` and `arm64-dotprod` architecture levels and prevent x86 CPUID probes or target execution during Android cross-compilation.
- `engine/core/src/nnue/nnue.c` — add AArch64 NEON accumulator updates, NNUE activations, dense-layer dot products, output-layer int16 dot products, and optional SDOT; preserve the x86 implementations and scalar reference.
- `engine/core/src/nnue/nnue.h` — document the reported NEON SIMD variants.
- `README.md` — document x86 and ARM64 SIMD support.
- `docs/building.md` — document the two ARM64 variants, Android build configuration, embedded network handling, and compatibility requirements.

## Implementation notes

- `arm64-neon` targets ARMv8-A Advanced SIMD and does not require DotProd.
- `arm64-dotprod` targets ARMv8.2-A DotProd and uses SDOT for the signed-int8 NNUE dot products. It is a separate binary.
- The NEON baseline uses widening multiply and non-saturating pairwise additions so int32 sums match the scalar reference.
- The NNUE version, weights, search, move generation, UCI protocol, time management, and thread behavior are unchanged.
- No thread-stack-size change was made.
- Tiki remains a C-only executable; no `libc++_shared.so` dependency is introduced.
