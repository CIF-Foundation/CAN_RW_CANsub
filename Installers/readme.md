Instructions to build installers for RT (ipk), Windows (NSIS), and Ubuntu (deb).

The library is `libcansub_codec`. Its version comes from `CSB_VERSION` in `src/CANsub/c_client/c_functions/cansub_codec.h` (now 1.3.0). Each package stores a versioned file and, on install, links the name LabVIEW opens to that file. Each installer also copies `src/CANsub/common/cansub_root_cert.crt`.

| Platform | Versioned file | Link | Certificate |
|---|---|---|---|
| NI Linux RT | `/usr/lib/cif/libcansub_codec.so.1.3.0` | `/usr/lib/cif/libcansub_codec.so` | `/usr/lib/cif/cansub_root_cert.crt` |
| Windows | `C:\Program Files\CIF_Foundation\Libraries\libcansub_codec-1.3.0.dll` | `libcansub_codec.dll` in that folder | `C:\Program Files\CIF_Foundation\Libraries\cansub_root_cert.crt` |
| Ubuntu | `/usr/lib/cif/libcansub_codec.so.1.3.0` | `/usr/lib/cif/libcansub_codec.so` | `/usr/lib/cif/cansub_root_cert.crt` |

On Linux the package also links `/usr/lib/libcansub_codec.so` to the unversioned name in `/usr/lib/cif/`.

Build the library before the package. On Linux, `make` in `src/CANsub/c_client/c_functions` writes `libcansub_codec.so`. A desktop x86-64 build loads on NI Linux RT. On Windows, `make wizard` in that folder writes `wizard/libcansub_codec.dll`.

## lv_cansub_ipk (LabVIEW RT)

1. Build `libcansub_codec.so` as above. The script uses that file unless `SO_SOURCE` is set.
2. The build host needs `binutils`, `tar`, `gzip`, and `python3` (for example `sudo apt install binutils tar gzip python3`). The build uses the bundled `Installers/opkg-utils/opkg-build` script. Ubuntu/WSL does not provide an `opkg-utils` apt package.
3. From Windows, run:

   `Installers\build_lv_cansub_ipk.bat`

   Or from WSL/Linux:

   `bash Installers/build_lv_cansub_ipk.sh`

The build stages `Installers/lv_cansub_ipk/`, copies the library as `libcansub_codec.so.<version>` and the certificate, sets the package version from `CSB_VERSION`, normalizes text files to LF line endings, packages with `opkg-build`, and writes `lv-cansub_<version>_<arch>.ipk` to `Installers/output/`.

`postinst` creates the symlinks. `prerm` removes them. The package removes the versioned library and the certificate. The REST calls use `LabVIEWHTTPClient.lvlib`, which loads `libni_httpClient.so`. The package depends on `ni-labview-http-client` (HTTP Client with SSL Support) for that library. Without it, those calls fail with error 7.

## lv_cansub Windows (NSIS)

1. Build `wizard/libcansub_codec.dll` (`make wizard`).
2. Run:

   `Installers\Windows\build_nsis.bat`

The script copies the DLL as `libcansub_codec-<version>.dll` and `cansub_root_cert.crt` into `Installers/Windows/resource/`, then runs NSIS. The installer writes both files under `C:\Program Files\CIF_Foundation\Libraries\` and creates `libcansub_codec.dll` as a symlink to the versioned DLL. Creating that link requires the installer to run as administrator.

## lv_cansub_deb (Ubuntu)

Build `libcansub_codec.so`, then from WSL/Linux:

`bash Installers/build_deb.sh`

The script copies the versioned library and the certificate into the package, then moves the finished `.deb` to `Installers/output/`. `postinst` creates the same symlinks as the RT package.
