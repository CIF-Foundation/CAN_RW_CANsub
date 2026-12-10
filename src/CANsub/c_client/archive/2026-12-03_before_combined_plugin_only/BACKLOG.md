# CANsub CIF backlog

**Updated 2026-12-03.** New structure: one table with all open items, one detail section for each
open item, one table with the done items at the end.

## How to read this file

- **Section 1** is the list of all open items. **Section 2** has one detail section for each of
  them, in the same sequence, with the same fields: Status, Why, Known, To do, Done when.
- **Section 3** is a reference map of the device API calls. **Section 4** is the list of done
  items.
- The first number of an ID is the priority: **1** = needed to close the plugin task,
  **2** = robustness, **3** = next tasks, **4** = later or optional, **5** = device functions
  that the client does not use.
- IDs do not change. A new item gets the next free number. A done item moves to section 4.
- Status values: **Open**, **In work**, **Decision** (a decision is necessary before work can
  start).
- The times are estimates for one engineer, not measured values. No item has a detailed design.
  "Create" is design and build. "Test" includes the bench run and the record of the result.
  Times are in hours (h) or working days (d, 8 h). A change in the class adds about 1 h for a
  new VI package build, install and plugin build; this is not in the numbers.
- Types: **Test** = bench test or measurement, no code change. **LV** = LabVIEW change.
  **C** = new C code in `libcansub_codec`. **Build** = C build and installers. **Python** =
  script. **None** = no engineering work.
- Basis of a statement: "measured", "read from the VIs" or "observed" are facts. "Derived" and
  "probable" are conclusions. "Not known" must be tested.

## Where things are

| Short name | Where |
|---|---|
| class repo | this repo (`CAN_RW_CANsub`) |
| reader repo, writer repo | `Plugin_CAN_Reader_CANsub`, `Plugin_CAN_Writer_CANsub` |
| combined plugin repo | `Plugin_CAN_ReaderWriter_CANsub` (not pushed yet) |
| CIF core source | repo `CIF-Core-LabVIEW`, `src\CIFCore\Class\` |
| docs | this folder: `HANDOFF.md` (state, device rules), `PLUGIN_TEST.md` (test steps and results), `API_BUILD.md` (API plan, items B1 to B16), `CIF_BUILD.md` (class design), `ARCHITECTURE.md` (layers, error codes) |
| bench projects | reader repo, `Tests\CANsub Plugins Bench Test.lvproj`; combined plugin repo, `Tests\CANsub ReaderWriter Bench Test.lvproj` |
| latency helpers | `Tests\Test Helpers\` of each plugin repo: `Latency Reader.vi`, `Latency Writer.vi`, `Latency ReaderWriter.vi` |
| bench | CANsub.4 (firmware 02.05.00), CH1 connected to CH2; NI PXIe-8862 (NI Linux RT); CIF error log `/var/local/cif/logs/cif_error.log` on the target |

**Rules to remember before any work**

- Save LabVIEW files from **My Computer**, not from under the real-time target (the save writes
  2025 format; the repos are in 2021 format). `HANDOFF.md`, section 8.
- A change in the class needs a new VI package build and install before a plugin test
  (`VIPM\CAN RW CANsub.vipb`, now at 0.1.0.5; installed package 0.1.0.4).
- Do not send REST requests with no pause to the device. Restart the device after a stop of its
  REST server. `HANDOFF.md`, section 7.
- For a latency test: no NTP on the PTP master during the session (item 2.6).

---

## 1. Open items

| ID | Item | Status | Type | Create | Test | Total |
|---|---|---|---|---|---|---|
| 1.1 | `Latency Writer.vi` counts FIFO time-outs | Open | LV (small) | 0.5 h | 0.5 h | 1 h |
| 1.2 | 1 h run of reader + writer at a real 100 frames/s | Open | Test | – | 1.5 h | 1.5 h |
| 1.3 | Depth of the writer FIFO | Open | Test (read the source) | – | 0.5 h | 0.5 h |
| 1.4 | Memory of the plugin loader process | Open | Test | – | 0.5 d | 0.5 d |
| 1.5 | Cause of the stalls (7, 17 and 31 ms) | Open | LV (small) + Test | 1 h | 1 to 3 h | 2 to 4 h |
| 1.6 | Device `frame_count` low after the stop | Open | None (document) | 0.5 h | – | 0.5 h |
| 2.1 | Class test with a REST server that stops | Open | LV (small) + Test | 1 h | 3 h | 4 h |
| 2.2 | Four plugins start at the same moment | Open | Test | 1 h (cable, setup) | 3 h | 4 h |
| 2.3 | Report to CSS Electronics | Open | None | 0.5 h | – | 0.5 h |
| 2.4 | Automatic reconnect | Decision | LV | 1.5 d (0.5 d design) | 1 d | 2.5 d |
| 2.5 | Bus Off test | Open | Test | – | 4 h | 4 h |
| 2.6 | Device clock offset | Open | Python + Test | 1 h | 2 h | 3 h |
| 2.7 | Device ID check at the channel open | Decision | LV (small) + Test | 0.5 d | 2 h | 0.75 d |
| 3.1 | Packaging of the native library | Decision | Build + LV (small) | 1.5 d | 0.5 d | 2 d |
| 3.2 | Combined plugin: documents, push, pull request | In work | None | 1 to 2 d | – | 1 to 2 d |
| 3.3 | Remove the remaining XNET items and old names | Open | LV | 0.5 d | 0.5 d | 1 d |
| 3.4 | Clock pair, `Publish Clock` | Decision | LV | 1 d (0.5 d design) | 0.5 d | 1.5 d |
| 3.5 | VI package from `main` after the merge | Open | None | – | – | – |
| 3.6 | Combined plugin: two loops on one connection | Open | LV | not estimated (several days) | – | – |
| 3.7 | Combined plugin: U8 monitor | Open | LV | – | – | 0.5 to 1 d |
| 3.8 | Combined plugin: external clock in the guard check | Open | LV (small) | not estimated | – | – |
| 3.9 | Combined plugin: depth of the output FIFO | Open | Test (question to the CIF owner) | not estimated | – | – |
| 3.10 | Combined plugin: test with an external CAN node | Open | Test | not estimated | – | – |
| 3.11 | Combined plugin: rates above 243 frames/s | Open | Test | not estimated | – | – |
| 3.12 | Combined plugin: echoes not counted (seen two times) | Open | Test | – | with the next 1 h run | – |
| 3.13 | Combined plugin: `FIFO Write Timeouts` counter | Decision | LV (small) | not estimated | – | – |
| 3.14 | One CANsub plugin in place of three | Decision | None | – | – | – |
| 4.1 | Writer transport time | Open | Test | – | 0.5 h | 0.5 h |
| 4.2 | Neutral default interface address | Open | LV (small) | 0.5 h | 0.5 h | 1 h |
| 4.3 | `Last Error` in the CAN status | Open | C + LV | with 5.3 | with 5.3 | – |
| 4.4 | `One Shot`, `ACK Errors` | Open | Test (investigation) | – | 2 h | 2 h |
| 4.5 | Socket options on Windows | Open | LV | 0.5 d | 0.5 d (needs a Windows test) | 1 d |
| 5.1 | Hardware filter lists | Open | LV | 1 d | 0.5 d | 1.5 d |
| 5.2 | `phy` options and read-back | Open | LV | 0.5 d | 0.5 d | 1 d |
| 5.3 | Error frame type | Open | C (0.5 d) + LV (0.5 d) | 1 d | 0.5 d | 1.5 d |
| 5.4 | Device transmit sequences | Open | LV | 1.5 d | 1 d | 2.5 d |
| 5.5 | Device info, time and PTP status | Open | LV (small) | 0.5 d | 2 h | 0.75 d |
| 5.6 | Channel discovery | Open | LV (small) | 2 h | 1 h | 3 h |
| 5.7 | REST certificate check and mTLS | Open | LV + device setup | 0.5 d | 0.5 d | 1 d |
| 5.8 | Device reboot tool | Open | Python | 0.5 h | 0.5 h | 1 h |
| 5.9 | TX back-pressure | Open | Test (design later) | – | 0.5 d | 0.5 d |
| 5.10a | Single-channel monitor example | Open | LV | 1 d | 0.5 d | 1.5 d |
| 5.10b | Signal decode from a DBC file | Open | C (2 d) + Python (0.5 d) + LV (1 d) | 3.5 d | 1 d | 4.5 d |

**Total of the items that have an estimate:** about 31 d. Priority 1: about 1.5 d. Priority 2:
about 5 d. Priority 3: about 6 to 7.5 d, and six items with no estimate (3.6, 3.8 to 3.11, 3.13). Priority 4: about
1.5 d. Priority 5: about 16 d. C code is about 2.5 d of the total (5.3 and 5.10b).

---

## 2. Details of the open items

### 1.1 `Latency Writer.vi` counts FIFO time-outs (1 h)

- **Status:** Open.
- **Why:** the 1 h run of the reader and writer plugins was at 64 frames/s, not 100. `sent` was
  362,265; 231,289 frames reached the bus.
- **Known:** read from the VIs: `Latency Writer.vi` calls `Write CAN FIFO.vi` with
  `Timeout (ms)` not wired (0) and `timed out?` not wired. `sent` = loop count + 1. A write to a
  full FIFO is dropped with no error. The plugin monitor **FIFO Drops** stays 0.
  `Latency ReaderWriter.vi` of the combined plugin already has this change (`sent`, `dropped`).
- **To do:** in the loop of `Latency Writer.vi`, wire `timed out?`. Add 1 to `sent` only when it
  is False. Add 1 to a new indicator `dropped` when it is True. Keep both in the loop shift
  register.
- **Done when:** a run with `Offset (ns)` = 1E9 and `period (ms)` = 10 shows `dropped` > 0, and
  `sent` = reader `frames`.

### 1.2 1 h run of reader + writer at a real 100 frames/s (1.5 h)

- **Status:** Open. The combined plugin had its 1 h run at a real 100 frames/s (section 4).
- **Why:** the 1 h run of the two plugins had 64 frames/s (item 1.1).
- **Known:** a short run with `period (ms)` = 10 and `Offset (ns)` = 1E8 gave 100 frames/s on
  the bus. Values to compare with (run at 64/s): full loop median 640 us, 99.9 % 1,010 us,
  maximum 17,074 us.
- **To do:** `PLUGIN_TEST.md`, stage 3, with `period (ms)` = 10, `Offset (ns)` = 1E8, writer
  `Wake Offset (us)` = 100. Read the two device counters, the loader RSS and
  `GET /api/time/ptp` each 10 minutes; read the counters again after the stop.
- **Done when:** `sent` = reader `frames`; the latency table is in `PLUGIN_TEST.md`.

### 1.3 Depth of the writer FIFO (0.5 h)

- **Status:** Open.
- **Why:** the rule "rate x offset must be below the depth" needs the real depth.
- **Known:** 64 frames/s with a 1 s offset points to 64 elements. Not confirmed.
- **To do:** read `Create Test Channels.vi` and `Link Test Channels.vi` in the writer repo
  (`Tests\Test Helpers\SubVIs\`), then the FIFO create VIs in the CIF core source.
- **Done when:** the depth and where it is set are in `PLUGIN_TEST.md`, with the rule.

### 1.4 Memory of the plugin loader process (0.5 d)

- **Status:** Open.
- **Why:** a memory increase that does not stop is a fault in a long deployment.
- **Known:** all observed, not examined.
  - Across loads (2026-11-23): RSS of the loader 212 MB with no plugin, 774 MB after the first
    load of the reader and writer plugins, 1,165 MB before the 1 h run. During that run: flat
    for 40 minutes, then one step of 12 MB.
  - Combined plugin, 1 h (2026-12-03): 1,270,932 kB at 6 min, then about +2 MB each 10 min
    (1,279,892 kB at 50 min), and 1,269,660 kB after the unload. So this increase is in the
    loaded plugin and is released at the unload.
  - Manager process (2026-12-03): 3,237,956 kB, +14 MB in the hour.
- **To do:**
  1. Restart the CIF Manager. Then 5 times: load the plugins, run 1 minute, stop them, read
     `ps aux | grep -E "lvrt|cif" | grep -v grep`.
  2. One run of 4 h with the combined plugin, RSS each 10 min.
  3. One hour with the combined plugin loaded and not started.
  4. If the RSS goes up at each load, repeat with a stock CIF plugin.
- **Done when:** a table of RSS against load count and against run time exists, and the
  increase is assigned: the CIF loader (also with a stock plugin), our class (first suspects:
  the frame and pcap buffers in the class private data, about 166 kB for each object, and the
  TLS connection), or the Execute state of the combined plugin.

### 1.5 Cause of the stalls (2 to 4 h)

- **Status:** Open.
- **Why:** three slow events in two runs of 1 h. All other values are below 2 ms.
- **Known:**
  - Reader and writer plugins (2026-11-23): two frames in 231,289 took about 7 ms and 17 ms from
    the bus to the reader FIFO. The writer was on time for them. The time of the two frames in
    the run is not known: the helper keeps only histogram bins.
  - Combined plugin (2026-12-03): one stall of 31 ms. The plugin loop woke late (`Wake Error`
    max 31,277 us, `Period` max 41,073 us), so sent and received frames were late together.
    Derived: the cause is in the loader process or the system, not in the device.
- **To do:** add to the latency helpers a small log of the frames above 5 ms (frame index, `T0`,
  `t_bus`). Compare the times with the 1 s status call of `Update CAN Status` (a call on a
  closed HTTPS connection needs a new TLS handshake, about 80 ms, in the same loop) and with
  other load on the PXIe.
- **Done when:** the cause is named, or 3 runs of 1 h show no relation and the item is closed
  as "not reproduced".

### 1.6 Device `frame_count` low after the stop (0.5 h)

- **Status:** Open. Seen again, so only the document step remains.
- **Why:** the counter was used as the reference for "no frame lost".
- **Known:** measured: after the stop, `frame_count` of the channel was lower than the frames
  that were received: 27 (2026-11-23), 108 and 51 (2026-12-02 and 2026-12-03). Readings during
  a run were equal in 2026-11-23. Probable: the device updates the counter at an interval, and
  the close comes first.
- **To do:** add the rule to the device rules in `HANDOFF.md`, section 7: do not use
  `frame_count` after the stop as a reference count.
- **Done when:** the rule is in `HANDOFF.md`.

### 2.1 Class test with a REST server that stops (0.5 d)

- **Status:** Open.
- **Why:** a status call that fails must not stop the data path.
- **Known:** `Status Policy.vi` (class repo, `src\Utilities\`) passed its table test as a pure
  function. Errors 5303 (no status for 60 s) and 5304 (device reports the channel as stopped)
  were not seen on the bench.
- **To do:** block only the REST path while the WebSocket stays open. Both use port 443 on the
  device, so a firewall rule cannot split them. Options: (a) a test input in
  `Update CAN Status.vi` that forces the call error; (b) stop the device REST server on purpose
  with fast calls from a REST test script (restart the device afterwards).
- **Done when:** frames continue while the status call fails, the CAN status keeps its last
  value, and error 5303 comes after 60 s.

### 2.2 Four plugins start at the same moment (0.5 d)

- **Status:** Open.
- **Why:** many REST calls at the same time can stop the REST server of the device.
- **Known:** one channel open makes about 9 REST calls with a 20 ms pause after each
  (`REST_Call_Paced.vi`, used in `CANsub_REST_Setup.vi`). Two plugins at the same time gave no
  fault. Four were not tested; the bench has two channels in loopback.
- **To do:** connect channels 3 and 4 (a second loopback cable). Start 2 readers and 2 writers
  together, 10 times.
- **Done when:** 10 starts of four plugins give no REST fault and no entry in `cif_error.log`.

### 2.3 Report to CSS Electronics (0.5 h)

- **Status:** Open. The report is drafted, not sent.
- **Why:** the REST server fault is a device fault.
- **Known:** REST calls with no pause on one HTTPS connection stopped the HTTP server after
  185 calls; ping stayed good; open channels were closed. Details: `HANDOFF.md`, section 7.
- **To do:** send the report.
- **Done when:** sent; the answer is recorded in `HANDOFF.md`.

### 2.4 Automatic reconnect after a lost connection (2.5 d, design first)

- **Status:** Decision.
- **Why:** today a person must stop and load the plugin again after a lost connection.
- **Known:** a lost connection gives error 5203 (found in 3 s to 5.5 s by TCP keepalive); the
  CIF core then takes the plugin out of Execute.
- **To do:** decide: reconnect in the class (`Read`/`Write` open the channel again) or in the
  plugin (state machine). `ARCHITECTURE.md`, section 2.2, has the planned API method `Reopen`.
  Then design, build, test.
- **Done when:** a plugin sends and receives again after a cable pull of 10 s, with no manual
  step.

### 2.5 Bus Off test of `Update CAN Status` (0.5 d)

- **Status:** Open.
- **Why:** the Bus Off mapping is not tested.
- **Known:** the mapping `bus_off` to Bus Off is in `Convert Device Status.vi` and is checked by
  review only. Error Active and Error Passive are tested.
- **To do:** `API_BUILD.md`, section 6.3 (connect CAN-H to CAN-L while a frame is sent; check
  the connector pins first). Same as item B14 there.
- **Done when:** the CIF CAN status shows Bus Off in the test.

### 2.6 Device clock offset (3 h)

- **Status:** Open. A probable cause is found.
- **Why:** the offset moves time between the reader path and the writer path values. The full
  loop value is not affected.
- **Known:**
  - Observed: `offset_ns` of `GET /api/time/ptp` is usually below 4,000, with excursions of
    40,000 to 240,000 that recover in minutes (92,689 on 2026-11-23; about 240,000 on
    2026-12-02; 40,463 on 2026-12-03). The PXIe stays within about 0.3 us of the same master.
  - Measured: the PTP master of the bench is a PC with `ptp4l -H` and
    `phc2sys -s CLOCK_REALTIME -c <interface>`, and NTP was active on it.
  - Probable cause (derived): NTP corrections of the system time go into the PTP time. The PXIe
    follows in seconds; the device needs minutes.
  - With NTP off on the master: six readings in 1 h between -1,750 and +758.
- **To do:** log `offset_ns` each 10 s for 1 h with NTP off, and for 1 h with NTP on (one call
  each 10 s is safe for the device). Then decide the permanent setup of the master.
- **Done when:** the cause is confirmed or rejected by the two logs, and the rule for the master
  is in `HANDOFF.md`. Add to report 2.3 only if excursions occur with a steady master.

### 2.7 Device ID check at the channel open (0.75 d)

- **Status:** Decision.
- **Why:** the device has no static IP address. CSS Electronics (2026-10-08): "Static IP is not
  planned. Reservation is recommended." The address comes from DHCP. After a changed lease or a
  swapped device, a rig can connect to the wrong CANsub with no error.
- **Known:** from the device documents, firmware 02.05.00; not tested on the bench: each device
  has an 8-digit hexadecimal ID. `GET /api/info` returns it in the field `id`. The device also
  announces the mDNS names `[ID]-eth.local` and `[ID]-usb.local`, and the TLS certificate
  contains these names.
- **To do:**
  1. Decide where the expected ID comes from. The CIF `CAN Port Configuration` has no field for
     it. Option: an optional third part in the interface string, `host/channel/ID`
     (`Parse Interface.vi`).
  2. At the channel open, call `GET /api/info` one time (through `REST_Call_Paced.vi`) and
     compare `id` with the expected ID. If they are different, do not open the channel and give
     a new error in the class range (5300 to 5399) with the two IDs in the message. With no
     expected ID, the behaviour is as today.
  3. Keep the DHCP reservation for the device. The ID check does not find the device; it
     confirms that the address is the right device.
  4. Optional second step (0.5 h test first): connect by the mDNS name in place of the IP
     address. Not known: if NI Linux RT resolves `.local` names. Test: `ping [ID]-eth.local` on
     the PXIe. mDNS operates only in one network segment.
  5. Build together with item 5.5 (same REST call).
- **Done when:** a channel open with the correct ID passes; with a wrong ID it gives the new
  error and the channel state on the device stays `stopped`; with no ID it passes as today.

### 3.1 Packaging of the native library (2 d)

- **Status:** Decision.
- **Why:** the library is copied by hand today.
- **Known:** `libcansub_codec.so` 1.3.0 is built and copied by hand to `/usr/local/lib` on the
  PXIe; the device root certificate is at `/home/lvuser/cansub_root_cert.crt`. Build steps:
  `c_functions\README.md`.
- **To do:** agree the name and path with the owner of the repo skeleton (it expects
  `libcansub_lv_wrapper.so` in `/usr/lib/cif/`). Replace the placeholder C++ wrapper in
  `src\Wrapper` with the C source and its CMake build; installers `.ipk` (NI Linux RT), NSIS
  (Windows), `.deb` (Ubuntu); dependency in the VI package. `CIF_BUILD.md`, step R10.
- **Done when:** a clean target gets the library and the certificate from an installer.

### 3.2 Combined plugin: documents, push, pull request (1 to 2 d)

- **Status:** In work. The build and the tests are done (section 4).
- **Why:** the device permits one WebSocket for each channel. The combined plugin
  `Plugin_CAN_ReaderWriter_CANsub` reads and writes on one channel with one class object.
- **Known:** design: one loop waits on the CAN channel (1 ms read limit) and polls the input
  FIFO with timeout 0; guard time 1.5 ms. Two CIF channels: `CAN_Frames_TX` (input) and
  `CAN_Frames_RX` (output, 46 frames for each message). Measured lead time limit: between 1 ms
  and 2 ms. With a lead time of 1 ms no frame is lost; frames are up to 0.36 ms late.
- **To do:** README of the plugin repo; a section for the combined plugin in `PLUGIN_TEST.md`;
  push of the plugin repo (needs an empty repo in CIF-Foundation); pull request; Jira update.
- **Done when:** the pull request is open and the test record is in `PLUGIN_TEST.md`.

### 3.3 Remove the remaining XNET items and old names from the plugins (1 d)

- **Status:** Open.
- **Why:** the plugins are renamed copies of XNET plugins and still need the XNET package.
- **Known:**
  - Disabled code in `gRPC Server` (all plugins) and in `Update External Clock` (reader).
  - The `XNET Devices` element in the plugin data.
  - Test helpers `XNET CAN Write.vi` (reader) and `Read CAN.vi` (writer).
  - The latency helpers and `Channel Read Write.vi` use the XNET frame typedef and
    `Flatten XNET CAN to pcap CAN.vi`.
  - Combined plugin: the folder `Grpc\CAN_Writer_CANsub_wrapper` and the event case labels
    `CanWriterNixnet ...` in the gRPC server.
- **To do:** remove the items; replace the XNET frame VIs with the CANsub frame VIs of the class
  repo; rename the folder and the labels.
- **Done when:** the plugins and their tests load with no `CIF XNET CAN RW` package installed.

### 3.4 Clock pair for the CIF external clock, `Publish Clock` (1.5 d, design first)

- **Status:** Decision.
- **Why:** `Publish Clock` = True is ignored with no message.
- **Known:** the True case of `Update External Clock.vi` is empty.
- **To do:** select an option of `API_BUILD.md`, item B16 (pair from the last received frame, or
  system time two times when the target is PTP-synchronised to the device). Then build and test.
- **Done when:** `Publish Clock` = True gives a clock pair, or gives a clear error.

### 3.5 VI package from `main` after the merge

- **Status:** Open. Waits for the merge of the pull requests.
- **Why:** the plugins must name a published package version.
- **Known:** the installed package 0.1.0.4 is built from the branch.
- **To do:** build and publish the VI package from `main`, then set the package version in the
  plugin requirements.
- **Done when:** the plugin requirements name the published version.

### 3.6 Combined plugin: two loops on one connection (not estimated, several days)

- **Status:** Open.
- **Why:** removes the lead time limit (1 to 2 ms) and the guard window of the read path.
- **Known:** concurrent read and write on one TLS connection is not tested.
- **To do:** first Test V1 of `ARCHITECTURE.md`, section 9 (TCP Read and TCP Write on one TLS
  connection from two loops). Then a reader loop that waits on the socket and a writer loop
  that waits on the input FIFO; divide the class object between the two loops.
- **Done when:** a message with `T_Out` = now is sent as fast as by the writer plugin, and the
  1 h test passes.

### 3.7 Combined plugin: U8 monitor (0.5 to 1 d)

- **Status:** Open.
- **Why:** the UI of the combined plugin does not show the received frames. The reader plugin
  does.
- **Known:** the parts are in the reader plugin: the subVI `Update U8 Monitor DVR.vi`, 3 class
  data elements, the monitor gRPC service, the UI display VI.
- **To do:** add the parts to the combined plugin.
- **Done when:** the UI shows the last received frames when `Enable U8 Array` is True.

### 3.8 Combined plugin: external clock in the guard check (not estimated)

- **Status:** Open.
- **Why:** with clock conversion on, version 1 does no read while a message waits for its send
  time.
- **Known:** the guard check uses `T_Out` of the FIFO header as system time.
- **To do:** convert `T_Out` with `External Clock to System Clock.vi` before the guard check.
- **Done when:** with clock conversion on, frames are read while a message waits.

### 3.9 Combined plugin: depth of the output FIFO (not estimated)

- **Status:** Open.
- **Why:** 63 messages are full after 63 ms if the consumer does not read.
- **Known:** `Max Msg/FIFO` = 63 in the first build. The limit of a CIF FIFO is not known.
- **To do:** ask the CIF owner for the limit, or test it. Then make the depth larger.
- **Done when:** the limit is known and the depth is set.

### 3.10 Combined plugin: test with an external CAN node (not estimated)

- **Status:** Open.
- **Why:** in all tests the second sender was on the same device, so its frames can be in phase
  with the 0.5 ms WebSocket interval.
- **Known:** not tested.
- **To do:** a latency run with a sender that is not a CANsub channel.
- **Done when:** the latency table of that run is in `PLUGIN_TEST.md`.

### 3.11 Combined plugin: rates above 243 frames/s (not estimated)

- **Status:** Open.
- **Why:** the tests had 100 sent and 143 received frames in each second.
- **Known:** not tested.
- **To do:** runs at higher rates in the two directions; find where frames are late or lost.
- **Done when:** the rate limit is stated in `PLUGIN_TEST.md`.

### 3.12 Combined plugin: echoes not counted (with the next 1 h run)

- **Status:** Open. Not reproduced in the last runs.
- **Why:** a lost echo is a lost acknowledgement of a sent frame.
- **Known:** measured: class test with a read limit of 0: 3 of 6000 echoes not read. Plugin
  from source, one run: 311 of 6000 echoes not in the echo count (the test helper had no
  identifier count then). After that: 0 missing in six runs from source and in the 1 h run
  (360,000 of 360,000). The cause is not known.
- **To do:** read `echo count` and `id match count` in each later run.
- **Done when:** seen again and explained, or not seen in two more runs of 1 h (then closed as
  "not reproduced").

### 3.13 Combined plugin: `FIFO Write Timeouts` counter (not estimated)

- **Status:** Decision.
- **Why:** the counter stays 0 and can mislead.
- **Known:** derived, not proven: the output FIFO has no back-pressure, so a write does not
  time out; the consumer sees lost messages as FIFO drops. In a test with no consumer the
  counter stayed 0.
- **To do:** decide: remove the counter (proto field 9), or give the output FIFO back-pressure.
- **Done when:** the decision is made and the proto agrees with it.

### 3.14 One CANsub plugin in place of three

- **Status:** Decision (idea of 2026-12-03, to discuss with the CIF owner).
- **Why:** the three plugins are renamed copies of the same code, so each correction is made
  three times. A reader and a writer on the same channel cannot work, and the configuration
  does not show that.
- **Known:** the combined plugin can read only or write only. Gaps against the two plugins:
  lead time limit (3.6), U8 monitor (3.7), external clock (3.8), acknowledgement count (4.4).
  CIF convention for XNET is a reader plugin and a writer plugin.
- **To do:** close the gaps, then propose to the CIF owner that the reader and writer plugins
  become deprecated.
- **Done when:** the decision is recorded.

### 4.1 Writer transport time (0.5 h)

- **Status:** Open.
- **Why:** the real time from the wake to the bus is not known.
- **Known:** with `Wake Offset (us)` = 100 the value "bus time - planned time" is the error
  against the plan: mean -0.8 us.
- **To do:** one run with writer `Wake Offset (us)` = 0.
- **Done when:** the value is in `PLUGIN_TEST.md`.

### 4.2 Neutral default interface address (1 h)

- **Status:** Open.
- **Why:** the repos are public and the defaults are bench addresses.
- **Known:** the plugin controls have the defaults `192.168.0.49/1` (writer, combined) and `/2`
  (reader).
- **To do:** change the control defaults in the configuration typedefs.
- **Done when:** no bench address is a default.

### 4.3 `Last Error` in the CIF `CAN Status` (with 5.3)

- **Status:** Open.
- **Why:** `Last Error` is always None today.
- **Known:** the device gives the error type only in error frames on the WebSocket (flag bits 8
  to 12). `API_BUILD.md`, item B13.
- **To do:** `Read` keeps the type of the last error frame (needs 5.3).
- **Done when:** a bus error shows its type in the CAN status.

### 4.4 `One Shot`, `ACK Errors` (2 h)

- **Status:** Open.
- **Why:** two items of the plugin interface are not confirmed.
- **Known:** writer plugin: `One Shot` has no effect (no such device option found). The
  statistic `ACK Errors` is not confirmed by a test. Combined plugin (derived): the same-channel
  mode does not read the transmit acknowledgements, so `ACK Errors` stays 0.
- **To do:** test `ACK Errors` with no second node; decide what the two items do in each plugin.
- **Done when:** the behaviour is tested and written in the VI descriptions.

### 4.5 Socket options on Windows (1 d)

- **Status:** Open.
- **Why:** on Windows more latency is possible and a lost connection is found later.
- **Known:** `CANsub_TLS_Connect.vi` and `CANsub_Set_Keepalive.vi` set TCP_NODELAY and keepalive
  only on Linux. `API_BUILD.md`, item B15.
- **To do:** add `setsockopt` from `ws2_32.dll`.
- **Done when:** a Windows test shows the options are set.

### 5.1 Hardware filter lists (1.5 d, low)

- **Status:** Open.
- **Why:** the CIF class filters in software in the C library today.
- **Known:** the device has mask filters (`(id & f2) == (f1 & f2)`) and range filters, standard
  and extended. The filter table size is not documented (503 when full). The API config has the
  field; `Init` returns error 5207 for it.
- **To do:** send the filter list to the device at the channel open.
- **Done when:** a filtered frame does not arrive on the WebSocket.

### 5.2 `phy` options in the config and read-back (1 d, medium)

- **Status:** Open.
- **Why:** to see Bus Off for a longer time, `auto_reset` must be false. No transmit
  acknowledgements halves the WebSocket traffic of a writer.
- **Known:** `auto_reset`, `error_frames`, `tx_ack_frames` are fixed to true and `listen_only`
  to false. `listen_only` must be false when the device is the only other node. `API_BUILD.md`,
  item B3.
- **To do:** make the four options config items. Read back with `GET .../phy` to check what the
  device accepted.
- **Done when:** each option is set from the config and confirmed by the read-back.

### 5.3 Error frame type (1.5 d, medium)

- **Status:** Open.
- **Why:** needed for fault-injection tests.
- **Known:** error frames are received; the type (bit, ack, form, stuff, CRC) is not reported.
- **To do:** report the type in the API frame (B2) and as `Last Error` in the CIF status (B13,
  item 4.3).
- **Done when:** an injected error shows its type.

### 5.4 Device transmit sequences (2.5 d, medium)

- **Status:** Open.
- **Why:** periodic frames sent by the device itself (rest-bus) have no network jitter.
- **Known:** timing within about 3 us. Limits: 64 sequences for each channel, 32 frames each,
  1 ms resolution. A sequence stops when the WebSocket closes. Planned in `ARCHITECTURE.md`,
  section 2.2.
- **To do:** API methods and class methods for the sequences.
- **Done when:** a cyclic frame from a sequence is measured on the bus.

### 5.5 Device info, time and PTP status (0.75 d, medium)

- **Status:** Open.
- **Why:** reports need the firmware version, and the frame times need a PTP check.
- **Known:** `GET /api/info` and `GET /api/time/ptp` are not used by the client. Items B5 and B6
  of `API_BUILD.md`. See items 2.6 and 2.7.
- **To do:** `GET /api/info` at the open: record the firmware and refuse an unsupported one.
  `GET /api/time/ptp` as a setup-only method.
- **Done when:** the firmware version and the PTP state are available to the plugin.

### 5.6 Channel discovery (3 h, low)

- **Status:** Open.
- **Why:** convenience for tools and for the plugin `GetDevices` call, which returns an empty
  list today (B9).
- **Known:** `GET /api/can` gives `[1,2,3,4]`.
- **To do:** call it from `GetDevices`.
- **Done when:** `GetDevices` returns the channels of the device.

### 5.7 REST certificate check and mTLS (1 d, low)

- **Status:** Open.
- **Why:** REST calls run with "verify server" off.
- **Known:** the certificate is for the device name, and we connect by IP address. A client
  certificate is erased by a firmware update (B8).
- **To do:** connect by name (B7, see item 2.7, step 4). Client certificate only if the device
  is set to require one.
- **Done when:** REST calls pass with "verify server" on.

### 5.8 Device reboot tool (1 h)

- **Status:** Open.
- **Why:** a possible recovery for a stopped REST server.
- **Known:** `POST /api/reboot` is not tested on firmware 02.05.00. A reboot resets the clock
  and the PTP state (B10). Tool only, not in the API.
- **To do:** a script; test it first with a good device.
- **Done when:** the script restarts the device and the result is in `HANDOFF.md`.

### 5.9 TX back-pressure (0.5 d, medium)

- **Status:** Open.
- **Why:** what happens when the client writes faster than the bus can send (Bus Off, 100 %
  load) is not known.
- **Known:** not tested (B4).
- **To do:** measure first, then design.
- **Done when:** the behaviour is measured and written in `HANDOFF.md`.

### 5.10a Single-channel monitor example (1.5 d, low)

- **Status:** Open.
- **Why:** an example for users of the API with no CIF (B11).
- **Known:** not started.
- **To do:** build the example VI.
- **Done when:** the example shows frames of one channel.

### 5.10b Signal decode from a DBC file (4.5 d, low)

- **Status:** Open.
- **Why:** signal decode and encode for standalone use, not for the CIF plugins (B12).
- **Known:** three options in `API_BUILD.md`, item B12.
- **To do:** select an option, then build.
- **Done when:** a signal value is decoded from a received frame with a DBC file.

---

## 3. Reference: device API calls (used, planned, not planned)

This is a map, not a list of work. The column "Item" gives the backlog item for each call.
Source: the device documents (REST and WebSocket API, API version 05.00) and the notes in
`COMMON_BUILD.md`.

| Device call | Purpose | State in the client | Item |
|---|---|---|---|
| `GET /api/version` | API version | **used** at the channel open | – |
| `GET /api/can/{ch}` | channel state, error counters, frame count, frame rate, bus load | **used**: busy check at the open; CAN status once each second | 2.5 |
| `GET /api/can/{ch}/filter` | list of filter IDs | **used** at the open | – |
| `DELETE /api/can/{ch}/filter/{id}` | remove a filter | **used** at the open (removes old filters) | – |
| `POST /api/can/{ch}/filter` | add a filter | **used**: two accept-all filters (standard and extended) | 5.1 |
| `PUT /api/can/{ch}/phy` | bit timing and options (channel stopped) | **used**: bit rates and sample points; `auto_reset`, `error_frames`, `tx_ack_frames` are fixed to true; `listen_only` false | 5.2 |
| `GET /api/can/{ch}/ws` (WebSocket upgrade) | frame stream, both directions | **used** | – |
| `DELETE /api/can/{ch}/ws` | free the channel | **used** at the close and as a fallback | – |
| WebSocket: data frames, transmit acknowledgements | – | **used** | – |
| WebSocket: error frames with the error type | bit, ack, form, stuff, CRC | received, the type is **not reported** | 5.3 |
| `GET /api/can/{ch}/phy` | read the settings back | not used | 5.2 |
| `GET /api/can` | list of channels | not used | 5.6 |
| `POST /api/can/{ch}/transmit`, `GET .../transmit`, `DELETE .../transmit/{id}`, `GET/PUT .../transmit/{id}/count` | periodic transmit sequences in the device | not used | 5.4 |
| `GET /api/info` | device ID, hardware and firmware version, MAC | not used (not tested on firmware 02.05.00) | 2.7, 5.5 |
| `GET /api/time/ptp` | PTP master, state, offset | not used by the client; used by hand with `curl` | 2.6, 5.5 |
| `GET /api/time` | device time | not used | 5.5 |
| `PUT /api/time` | set the device time | **never**: it stops PTP until a power cycle | – |
| `GET/PUT/DELETE /api/client-cert` | client certificate (mTLS) | not used | 5.7 |
| `POST /api/reboot` | restart the device | not used (not tested on firmware 02.05.00) | 5.8 |

Not a device call, but related: TX back-pressure (5.9), verification of the server certificate
for REST (5.7), signal decode from a CAN database (5.10b).

---

## 4. Done

| ID | Item | Done | Result | Record |
|---|---|---|---|---|
| 3.2 (class) | Same-channel mode of the class: `Reads In Loop`, `Core\Start Reader Writer.vi`, `Write.vi`, `Initialize.vi`; test `Tests\Test Same Channel.vi` | 2026-12-01 | Pass with a 1 ms read limit: no frame lost in 7,000 sent and 9,999 received | `PLUGIN_TEST.md`, "Same-channel test of the class" |
| 3.2 (package) | VI package 0.1.0.4 with the class change | 2026-12-02 | Built and installed | `VIPM\` |
| 3.2 (plugin) | Combined plugin built: new proto and gRPC code, combined `Logic.vi`, `Service RX.vi`, two channels, 9 statistics, test helper `Latency ReaderWriter.vi` | 2026-12-02 | Tests from source pass; lead time limit between 1 ms and 2 ms | combined plugin repo (record in `PLUGIN_TEST.md` is part of open item 3.2) |
| 3.2 (stage 3) | Combined plugin, packed library 1.0.0, 1 h with the CIF Manager at 100 sent and 141 received frames/s | 2026-12-03 | Pass: 360,000 sent = 360,000 echoes, 510,477 other frames, no drop, no error; full loop median 680 us, 99.9 % 943 us; one stall of 31 ms (item 1.5) | same |
| 3.2 (question) | Mean send time error +46 us in the class test against -0.8 us of the writer plugin | 2026-12-03 | Not seen in the plugin: writer path median -6.7 us in the 1 h run | same |
