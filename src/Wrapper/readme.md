# CANsub LabVIEW wrapper

This CMake project builds a placeholder library (`cansub_lv_wrapper`). LabVIEW and the installers use `libcansub_codec` from `src/CANsub/c_client/c_functions`.

Run CMake from this directory (`src/Wrapper`).

## Prerequisites

### Windows (64-bit DLL)

- Visual Studio 2022 with the **Desktop development with C++** workload.
- CMake 3.16 or later on `PATH`.
- Open **x64 Native Tools Command Prompt for VS 2022**.

### Linux (shared object)

```bash
sudo apt update
sudo apt install build-essential cmake
```

## Build (Windows)

```bat
cd /d <repo>\src\Wrapper
cmake -S . -B build -A x64
cmake --build build --config Release
```

The version comes from `VERSION` in this directory (`major.minor.patch.build`). The DLL name includes that version.

Output:

```text
build\bin\cansub_lv_wrapper-1.0.0.0.dll
```

This placeholder is not what the installers ship. Those packages install `libcansub_codec` from `src/CANsub/c_client/c_functions`. See [`Installers/readme.md`](../../Installers/readme.md). The DLL is gitignored.

A debug build (`cmake --build build --config Debug`) writes to the same `build\bin\` folder and should not be installed on a target.

## Build (Linux / WSL)

```bash
cd src/Wrapper
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
```

The version comes from `VERSION` in this directory. The shared object name includes that version.

Output:

```text
build/bin/libcansub_lv_wrapper.so.1.0.0.0
```

That `.so` is for the OS and architecture you built on (typically `x86_64` glibc Linux). The `.deb` and `.ipk` packages do not use it. They install `libcansub_codec.so` built by `make` in `src/CANsub/c_client/c_functions`. See [`Installers/readme.md`](../../Installers/readme.md).

### LabVIEW RT (IPK)

The RT package architecture is `core2-64`. The `.so` inside the IPK must be built for NI Linux RT.

The RT package is built from `libcansub_codec.so`, not from this library. See [`Installers/readme.md`](../../Installers/readme.md). A desktop Linux build of this C++ wrapper will not load on RT unless you have confirmed the ABIs match.

## Verify

Windows:

```bat
build\bin\cansub_lv_smoke.exe
```

Linux:

```bash
./build/bin/cansub_lv_smoke
file build/bin/libcansub_lv_wrapper.so.1.0.0.0
```

`cansub_lv_smoke` prints `cansub_lv_wrapper` and the four numbers from `VERSION`. `file` should report a 64-bit shared object. On Linux, `file` the versioned `.so` (`libcansub_lv_wrapper.so.1.0.0.0`).
