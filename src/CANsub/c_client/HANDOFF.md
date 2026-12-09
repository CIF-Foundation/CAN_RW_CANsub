# CANsub work: status checkpoint

**Updated 2026-12-07.** **Decision 2026-12-03:** the combined plugin `Plugin_CAN_ReaderWriter_CANsub` is the one CANsub plugin. The reader plugin and the writer plugin are deprecated; no more work is planned on them. What happens to their repos and open pull requests is not decided (`BACKLOG.md`, item 3.15). The copy of this file from before the decision is in `archive\2026-12-03_before_combined_plugin_only\`.

Read this file first if the work moves to a different person or PC. It
tells you the state, where each thing is, and how to continue. The step list with the status is
in `README.md`, "Where you are", and in `CIF_BUILD.md`, section 6.

## 1. State

| Area | State |
|---|---|
| C codec library `libcansub_codec` 1.3.0 | done, 2221 unit checks pass on desktop Linux and on the PXIe |
| LabVIEW wrappers, shared REST/TLS/WebSocket VIs | done and tested |
| LabVIEW API `CANsub_API.lvlib` (Direct ownership, Poll mode) | done; 1 h proof run passed (`API_BUILD.md`) |
| Loopback example | done (`examples\CANsub_API_Loopback_Example.vi`) |
| Connection-loss detection (TCP keepalive, error 5203 with cause) | done and tested |
| Class `CAN RW CANsub.lvclass` (child of `CAN_RW_CORE`) | done and tested on the PXIe: open/close, streaming, CAN status |
| Save version | all libraries, classes, VIs and controls are in LabVIEW 2021 format |
| VI package | `VIPM\CAN RW CANsub.vipb`, builds with LabVIEW 2021 (64-bit). Installed package: 0.1.0.4 (with the same-channel mode) |
| Reader and writer plugins (separate repos) | **deprecated 2026-12-03.** Last state: tested on the target: from source (stage 1, stage 2) and as packed libraries with the CIF Manager, 1 h, no lost frame (stage 3). Results and latency: `PLUGIN_TEST.md` |
| Same-channel mode of the class (branch `feature/cansub-rw-same-channel`) | done and tested on the PXIe (2026-12-01): `Start Reader Writer.vi`, `Reads In Loop`, `Tests\Test Same Channel.vi`. Results: `PLUGIN_TEST.md`, "Same-channel test of the class". In VI package 0.1.0.4 |
| Combined plugin, repo `CIF-Foundation/Plugin_CAN_ReaderWriter_CANsub` (the former writer repo, renamed 2026-12-04) | **the one CANsub plugin. In pull request 3 since 2026-12-04** (https://github.com/CIF-Foundation/Plugin_CAN_ReaderWriter_CANsub/pull/3), branch `feature/cansub-rw-same-channel`, 21 commits. Built and tested (2026-12-03): from source, and as packed library 1.0.0 with the CIF Manager, 1 h, 360,000 sent frames, all echoes received, no drop, no error; full loop median 680 us, 99.9 % 943 us. Results: `PLUGIN_TEST.md`, "Combined plugin". 8 h run and frame rate test: 2026-12-04. Open: review and merge |

## 2. Next steps (in order)

1. Class repo: one pull request, number 2 (https://github.com/CIF-Foundation/CAN_RW_CANsub/pull/2), `feature/cansub-rw-same-channel` to `main`, 39 commits on 2026-12-07. It contains the class, the client libraries, the C library and the same-channel mode. Pull request 1 (`feature/cansub-rw-class`) was closed with no merge on 2026-12-07, as the reviewer suggested; its review is answered in pull request 2, and all corrections from the review are made on `feature/cansub-rw-same-channel`. Keep the branch `feature/cansub-rw-class` until the merge. State 2026-12-08: the review corrections are in the pull request (7 commits to `8477901`): `Write.vi` in several encode passes with `Test Write Burst.vi`, receive state made in `Init` and reset in `Open` (`C_RX_State_Create.vi`, `C_RX_State_Reset.vi`), DLL version check 1.3.0 in `Init`, class errors with `Add Error CANsub.vi` (`Errors_CIF_U` pattern), documentation in the VIs. `pending` is not changed (backlog, with the C library change). Open: the reviewer's answers to five questions, then one release (VI package 0.1.0.5, plugin build 1.0.0.4, 1 h run).
1a. Review and merge of pull request 3 of the plugin repo, after the class package that it needs is built from `main` (`BACKLOG.md`, item 3.5).
2. The other priority 1 items of `BACKLOG.md`: the gaps of the combined plugin against the two deprecated plugins (items 3.6, 3.7, 3.8, 4.4), the status call out of the send and read loop (3.18: the cause of the stalls, found 2026-12-04), the test of the gRPC calls (3.16), loader and manager memory (1.4).
3. Decision about the reader plugin repo and its pull request, and the README notes (`BACKLOG.md`, item 3.15). The writer repo is done: it was renamed and holds the combined plugin.
4. Packaging of the native library: name, install path, installers (`CIF_BUILD.md`, R10).

## 3. Open items that can block

| Item |
|---|
| Native library name and install path (`libcansub_codec.so` in `/usr/local/lib` today; the repo skeleton expects `libcansub_lv_wrapper.so` in `/usr/lib/cif/`) |
| Answered 2026-11-23: all plugins that are loaded with an empty loader process name run in one LabVIEW process (the default plugin loader of the CIF Manager) |
| Reader plugin repo and its pull request: not decided (`BACKLOG.md`, item 3.15) |

## 4. Where each thing is

| What | Where |
|---|---|
| Step list and status | `README.md` (this folder), "Where you are" |
| CIF plan, class design, design points, steps | `CIF_BUILD.md` |
| Plugin test plan | `PLUGIN_TEST.md` |
| Open items with type of work and time estimates, map of the device API calls | `BACKLOG.md` |
| API plan, proof results, backlog B1 to B16 | `API_BUILD.md` |
| Layers, rules, error codes | `ARCHITECTURE.md` |
| Shared VIs C1 to C7, LabVIEW style rules | `..\common\COMMON_BUILD.md` |
| C library, wrappers, tests | `c_functions\README.md`, `c_functions\LABVIEW_C_TEST.md`, `c_functions\WIZARD.md` |

## 5. Bench used for the tests

| Item | Value |
|---|---|
| Device | CANsub.4, firmware 02.05.00, API 05.00, CH1 and CH2 connected with a loopback cable |
| Target | NI PXIe-8862, NI Linux RT, LabVIEW 2025 |
| Certificate and library on the target (since 2026-12-07, standard CIF places) | `/usr/lib/cif/cansub_root_cert.crt` and `/usr/lib/cif/libcansub_codec.so`. On Windows: `C:\Program Files\CIF_Foundation\Libraries\`. The installed plugin 1.0.0 and package 0.1.0.4 still use the old places (`/home/lvuser/`, `/usr/local/lib/`): keep the old files until the next package and plugin build |
| PTP client on the target (manual start, hardware mode) | `ptp4l -i eno0 -s -m` and `phc2sys -s eno0 -c CLOCK_REALTIME -w -m` |
| PTP master | a PC with `ptp4l -H` and `phc2sys -s CLOCK_REALTIME -c <interface>`. For a latency test: no NTP on this PC during the session (`BACKLOG.md`, item 2.6) |
| Bit rates used | 500 kbit/s nominal, 2 Mbit/s data, sample points 80 % |

## 6. Decisions that stay valid

- API: caller-owned frame buffers (`CANsub_Frames`), abstract `CANsub_Channel` + `CANsub_DirectChannel`, `Write_Frame` + `Write_Echo`.
- No packed library for the API; applications and plugins use the source libraries (installed by the VI package).
- CIF: one class `CAN RW CANsub.lvclass` (child of `CAN_RW_CORE`); a plugin only replaces the class. Interface string `<host>/<channel>`. One plugin instance for each channel.
- Phase 2 (decided 2026-11-24): read and write on the same channel with one combined plugin and one class object (`Start Reader Writer.vi`), not with a shared connection between two plugins. Loop rule: write has priority; read the socket with a 1 ms limit only when the next send time is more than 1.5 ms away. A read limit of 0 gave worse values in the test.
- One plugin (decided 2026-12-03): the combined plugin is the one CANsub plugin, for read only, write only, and the two together. The reader plugin and the writer plugin are deprecated. Reasons: the three plugins were copies of the same code, and a reader and a writer on the same channel cannot work (one WebSocket for each channel). The gaps of the combined plugin against the two plugins are priority 1 in `BACKLOG.md` (items 3.6, 3.7, 3.8, 4.4).
- Edit the class in this repo only, not in the installed `vi.lib` copy. A fix needs a new package build and install.

## 7. Device rules found by test

- One WebSocket client per channel.
- Do not use `frame_count` of `GET /api/can/{ch}` after the stop as a reference count (measured: 27, 108 and 51 frames less than the frames that were received, in three runs). Use the counters of the test helper.
- The device sends one WebSocket message per channel every 0.5 ms (fixed in firmware 02.05.00).
- Never `PUT /api/time` (it stops PTP). `t_dev` is UTC.
- A channel that sends must also be read (one transmit acknowledgement per frame).
- `DELETE /api/can/{ch}/ws` while a WebSocket is connected returns 200 but has no effect.
- After a cable pull, the device frees the channel itself; no DELETE is necessary.
- REST calls need "verify server" off (the certificate name does not match the IP address).
- The device has no static IP address in Ethernet mode; the address comes from DHCP (answer from CSS Electronics, 2026-10-08: "Static IP is not planned. Reservation is recommended."; not a test result). Use a DHCP reservation on the MAC address. A changed lease or a swapped device can connect a rig to the wrong device with no error: the device ID check is `BACKLOG.md`, item 2.7.
- The device keeps the CAN error counters when a channel is closed and opened again (measured 2026-11-17: TX counter 128 after a frame with no acknowledgement, still 135 / Error Passive in the next session with no frame sent). The counter goes down by 1 for each frame sent with an acknowledgement.
- **No fast REST polling (measured 2026-11-19).** REST calls with no pause on one open HTTPS connection stopped the HTTP server of the device after 185 calls: the open connection got no answer for more than 5 s, and new clients failed (TLS handshake not completed, or header received and no body). Ping stayed good. The server answered again by itself in a few minutes, but it then stopped again at random times in later tests (also with slow requests) until the device was restarted; after the restart, 9000 requests, 3000 new TLS connections and 20 minutes with two plugins gave no fault. Restart the device after each stop of the REST server. At 2 calls in each second on an open connection, a second client got its answers in 77 ms. The reader plugin caused the same stop, because the plugin `Logic.vi` calls `Update CAN Status` in each cycle; so the class limits the REST status call to one in each second.
- **A status call must not be able to stop the data path (found in `cif_error.log`, 2026-11-20).** In 7 failed plugin runs the first error was the REST status call (`GET`, error 56 after its 5 s time limit), in the reader and the writer in the same second. The CIF core then took the plugins out of the Execute state, so the frame counts stopped; no entry showed a lost WebSocket. Since package 0.1.0.3: a failed status call gives no error (the last status stays, next try after 5 s, time limit 500 ms); error 5303 after 60 s with no status; error 5304 if the device reports the channel as stopped. The channel open has a pause of 20 ms after each REST call. The failure path of the complete class is tested only as a pure function (`Status Policy.vi`); a test with a REST server that stops is open.
- A TLS handshake with the device takes about 80 ms. A request on an open HTTPS connection takes about 0.6 ms. The connection is closed when idle for a time between 5 s and 30 s.

## 8. Conventions

- Technical text in ASD-STE100 simplified English.
- LabVIEW style rules: `..\common\COMMON_BUILD.md`.
- **File format rule (found by test, 2026-11-19).** All LabVIEW files of this repo are in LabVIEW 2021 format (save version `21.0`). A save from under a real-time target in a project writes the editor format (2025) and ignores the save version, although the toolbar shows `21.0`. A save from the main context (the file opened with no project) or from My Computer writes the 2021 format. So: edit and run under the target, then open each changed file with no project, make it dirty and save it, before a commit and before a package build. A package build with LabVIEW 2021 cannot load a file in 2025 format.
- Limits of a file-based VI review (no LabVIEW open): the pass modes of a Call Library Function Node, the wire to a For Loop N terminal, control defaults, and the wires inside a Conditional or Diagram Disable Structure cannot be read from the VI file. Check these on the diagram.
