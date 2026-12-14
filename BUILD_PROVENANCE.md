# Build provenance — installer release v1.0.31

This installer release rebuilds the existing application versions; the release tag is not a new application version.

## Paraspara Service (C#)

- Version: 1.2.8.0
- Source: `PS tool/PS_Tools.sdk.csproj` at `vinaynayak2007/paraspara-service` commit `2462f3cfcade4de5368217f81f5f6d2b135ed31e`.
- Clean Release rebuild completed with 0 errors and 20 compiler warnings.
- Rebuilt `ParasparaService.exe` SHA-256: `d35f09ab50d5e61f5c7b34759bee5312ac565eebd20e0145b2cbdaacf25c4ae5`
- Input `ParasparaService_Portable.zip` SHA-256: `b21d4232876e7b0dba759bb9f4ef2255556031248857190103172104d077f929`

## Paraspara Security (C++)

- Version: 1.0.30.0
- Source: locally modified Security source derived from `vinaynayak2007/paraspara-software` commit `f69904f6e11b9bb4d825086d31c910bb0556ae8f`. The modifications were not yet pushed to that repository at build time.
- Local source snapshot ZIP SHA-256: `086d22f2b5853342eab03fc1d519dd5e0ac14af79f6418833afb23695870b8da` (snapshot not published in this repository).
- Clean Release cross-build completed successfully using LLVM-MinGW.
- Rebuilt `ParasparaSecurity.exe` SHA-256: `e829b5560d0c347398cf05bf84ff695ac2294276da179ce241b99718894ec52d`
- Rebuilt `analyze_cli.exe` SHA-256: `47836283bac039f6ebe54f9920039b5f2c0937fb14fa72109ed03e961e4c7342`
- Input `ParasparaSecurity_Portable.zip` SHA-256: `378488ea35eb6d2eb44d2161706ba8d2f28430b6556a20458ee9eb25e97eecdc`

## Packaging and verification

The installer workflow packages the two portable inputs separately and downloads hash-verified SumatraPDF 3.6.1 for the Service print engine. See the release `SHA256SUMS.txt` for final installer hashes. Builds and ZIP integrity were checked; installation, side-by-side login, real-time protection, and an end-to-end Cloud Printer job still require testing on Windows.
