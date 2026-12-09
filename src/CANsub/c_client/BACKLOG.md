# CANsub CIF backlog

**Updated 2026-12-07.** Decision of 2026-12-03: the combined plugin
`Plugin_CAN_ReaderWriter_CANsub` is the one CANsub plugin. The reader plugin and the writer
plugin are deprecated; no more work is planned on them (item 3.15). The copy of this file from
before the decision is in `archive\2026-12-03_before_combined_plugin_only\`.

## How to read this file

- **Section 1** is the list of all open items, in priority sequence. **Section 2** has one
  detail section for each of them, in the same sequence, with the same fields: Status, Why,
  Known, To do, Done when.
- **Section 3** is a reference map of the device API calls. **Section 4** is the list of done
  and closed items.
- Priority (column "Pri"): **1** = needed to close the plugin task, **2** = robustness,
  **3** = next tasks, **4** = later or optional, **5** = device functions that the client does
  not use.
- IDs do not change, so the first number of an ID is not always the priority. A new item gets
  the next free number. A done or closed item moves to section 4.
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
| plugin repo | `CIF-Foundation/Plugin_CAN_ReaderWriter_CANsub` (the combined plugin). This is the former writer plugin repo, renamed on 2026-12-04. Pull request 3: `feature/cansub-rw-same-channel` to `main` |
| deprecated plugin repo | `Plugin_CAN_Reader_CANsub`. The writer plugin has no repo of its own now: its history is in the plugin repo |
| CIF core source | repo `CIF-Core-LabVIEW`, `src\CIFCore\Class\` |
| docs | this folder: `HANDOFF.md` (state, device rules), `PLUGIN_TEST.md` (test steps and results), `API_BUILD.md` (API plan, items B1 to B16), `CIF_BUILD.md` (class design), `ARCHITECTURE.md` (layers, error codes) |
| bench project | plugin repo, `Tests\CANsub ReaderWriter Bench Test.lvproj` |
| latency helper | plugin repo, `Tests\Test Helpers\Latency ReaderWriter.vi` |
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

| Pri | ID | Item | Status | Type | Create | Test | Total |
|---|---|---|---|---|---|---|---|
| 1 | 1.4 | Memory of the plugin loader process and of the manager process | Open | Test | – | 0.5 d | 0.5 d |
| 1 | 3.6 | Two loops on one connection (removes the lead time limit) | Open | LV | not estimated (several days) | – | – |
| 1 | 3.7 | U8 monitor | Open | LV | – | – | 0.5 to 1 d |
| 1 | 3.8 | External clock in the guard check | Open | LV (small) | not estimated | – | – |
| 1 | 3.16 | Test of the plugin gRPC calls | Open | Test | 1 h | 3 h | 0.5 d |
| 1 | 3.18 | Status call out of the send and read loop | Open | LV | 0.5 d (design) + 0.5 to 1 d | 0.5 d | 1.5 to 2 d |
| 1 | 4.4 | `One Shot`, `ACK Errors` | Open | LV (small) + Test | – | 2 h | 2 h |
| 2 | 2.1 | Class test with a REST server that stops | Open | LV (small) + Test | 1 h | 3 h | 4 h |
| 2 | 2.2 | Four plugin instances start at the same moment | Open | Test | 1 h (cable, setup) | 3 h | 4 h |
| 2 | 2.3 | Report to CSS Electronics | Open | None | 0.5 h | – | 0.5 h |
| 2 | 2.4 | Automatic reconnect | Decision | LV | 1.5 d (0.5 d design) | 1 d | 2.5 d |
| 2 | 2.5 | Bus Off test | Open | Test | – | 4 h | 4 h |
| 2 | 2.6 | Device clock offset (setup of the PTP master) | Open | None (decision) + Test | – | 2 h | 2 h |
| 2 | 2.7 | Device ID check at the channel open | Decision | LV (small) + Test | 0.5 d | 2 h | 0.75 d |
| 3 | 3.1 | Packaging of the native library | Decision | Build + LV (small) | 1.5 d | 0.5 d | 2 d |
| 3 | 3.3 | Remove the remaining XNET items and old names | Open | LV | 0.5 d | 0.5 d | 1 d |
| 3 | 3.4 | Clock pair, `Publish Clock` | Decision | LV | 1 d (0.5 d design) | 0.5 d | 1.5 d |
| 3 | 3.5 | VI package from `main` after the merge | Open | None | – | – | – |
| 3 | 3.10 | Test with an external CAN node | Open | Test | not estimated | – | – |
| 3 | 3.13 | `FIFO Write Timeouts` counter | Decision | LV (small) | not estimated | – | – |
| 3 | 3.15 | Reader plugin repo and its pull request; README notes | Decision | None | 1 h | – | 1 h |
| 3 | 3.17 | FIFO sizes of the two channels (message size and depth) | Open | LV (small) + Test | 1 h | 3 h | 0.5 d |
| 3 | 3.19 | Frame rate tests not done: CAN FD frames, send rates between 500 and 1000/s | Open | LV (small) + Python (small) + Test | 2 h | 2 h | 0.5 d |
| 3 | 3.20 | Multi-rate send test | Open | LV (small) + Test | 2 h | 2 h | 0.5 d |
| 3 | 3.21 | Cyclic frames from the device in the combined plugin | Decision | LV + Test | 1.5 d | 1 d | 2.5 d |
| 3 | 6.1 | Merge the classes `CANsub_Channel` and `CANsub_DirectChannel` | Decision | LV | 1 d | 0.5 d | 1 to 1.5 d |
| 4 | 4.1 | Transport time of the send path | Open | Test | – | 0.5 h | 0.5 h |
| 4 | 4.2 | Neutral default interface address | Open | LV (small) | 0.5 h | 0.5 h | 1 h |
| 4 | 4.3 | `Last Error` in the CAN status | Open | C + LV | with 5.3 | with 5.3 | – |
| 4 | 4.5 | Socket options on Windows | Open | LV | 0.5 d | 0.5 d (needs a Windows test) | 1 d |
| 4 | 4.6 | PTP check in `Test Same Channel.vi` | Open | LV (small) + Test | 2 h | 1 h | 3 h |
| 4 | 6.2 | C library version 2: states inside the library, direct decode to pcap | Open | C + LV + Build | not estimated (several days) | – | – |
| 4 | 6.3 | Smaller `pcap out` buffer of the class | Open | LV (small) + Test | 1 h | 1 h | 2 h |
| 4 | 6.4 | Status typedef with no strings in the read path | Open | LV | 0.5 d | 0.5 d | 1 d |
| 4 | 6.5 | Benchmark code in the library | Decision | LV | not estimated | – | – |
| 4 | 6.6 | Sample point and custom bit rate from the CIF port configuration | Decision | LV | not estimated | – | – |
| 4 | 6.7 | CIF error pattern in the API, common and C wrapper libraries | Decision | LV | 1 d | 0.5 d | 1.5 to 2 d |
| 5 | 5.1 | Hardware filter lists | Open | LV | 1 d | 0.5 d | 1.5 d |
| 5 | 5.2 | `phy` options and read-back | Open | LV | 0.5 d | 0.5 d | 1 d |
| 5 | 5.3 | Error frame type | Open | C (0.5 d) + LV (0.5 d) | 1 d | 0.5 d | 1.5 d |
| 5 | 5.4 | Device transmit sequences | Open | LV | 1.5 d | 1 d | 2.5 d |
| 5 | 5.5 | Device info, time and PTP status | Open | LV (small) | 0.5 d | 2 h | 0.75 d |
| 5 | 5.6 | Channel discovery | Open | LV (small) | 2 h | 1 h | 3 h |
| 5 | 5.7 | REST certificate check and mTLS | Open | LV + device setup | 0.5 d | 0.5 d | 1 d |
| 5 | 5.8 | Device reboot tool | Open | Python | 0.5 h | 0.5 h | 1 h |
| 5 | 5.9 | TX back-pressure | Open | Test (design later) | – | 0.5 d | 0.5 d |

**Total of the items that have an estimate:** about 27.5 to 28.5 d. Priority 1: about 4 to 4.5 d,
and two items with no estimate (3.6 is several days). Priority 2: about 5 d. Priority 3: about
7.5 d, and four items with no estimate. Priority 4: about 1.5 d. Priority 5: about 10 d. C code
is about 0.5 d of the total (5.3).

---

## 2. Details of the open items

### 1.4 Memory of the plugin loader process and of the manager process (0.5 d)

- **Status:** Open.
- **Why:** a memory increase that does not stop is a fault in a long deployment.
- **Known:** all observed, not examined.
  - Manager process (`lvrt Default_LabVIEW_Manager`): goes up at a constant rate of about
    13 MB in each hour while the combined plugin runs. 2026-12-03: +14 MB in 1 h. 2026-12-04:
    3,309,508 kB to 3,416,516 kB in 8 h (+107 MB), linear in 48 readings. Not known: if it also
    goes up with no plugin, or with a stock plugin.
  - Plugin loader process (`lvrt Default_LabVIEW`), during a run: no change in 8 h on
    2026-12-04 (1,447,592 kB in all readings). In the 1 h run of 2026-12-03 it went up by about
    2 MB each 10 min and came back after the unload; this was not seen again.
  - Plugin loader process, across loads: the level goes up with the number of loads (212 MB with
    no plugin on 2026-11-23, 1,270 MB on 2026-12-03, 1,448 MB on 2026-12-04; 1,366 MB after the
    last unload).
- **To do:**
  1. Manager: read its RSS each 10 min for 2 h with no plugin loaded, then for 2 h with a stock
     CIF plugin. If it goes up in the two cases, report it to the CIF owner.
  2. Loader: restart the CIF Manager. Then 5 times: load the combined plugin, run 1 minute,
     stop it, read `ps aux | grep lvrt | grep -v grep`. If the RSS goes up at each load, repeat
     with a stock CIF plugin.
- **Done when:** the manager increase is assigned to the manager or to our plugin, and a table
  of loader RSS against load count exists with the same assignment (first suspects in our
  class: the frame and pcap buffers in the class private data, about 166 kB for each object,
  and the TLS connection).

### 3.6 Combined plugin: two loops on one connection (not estimated, several days)

- **Status:** Open.
- **Why:** removes the lead time limit (1 to 2 ms) and the guard window of the read path.
  With no writer plugin, this limit applies to each user who sends.
- **Known:** concurrent read and write on one TLS connection is not tested.
  - Measured 2026-12-04: with a send period of 1 ms the plugin sends all frames, but it reads
    almost nothing (8 echoes of 60,000): no read fits between two sends that are less than the
    guard time apart. A send period of 2 ms works. Two loops remove this limit too.
- **To do:** first Test V1 of `ARCHITECTURE.md`, section 9 (TCP Read and TCP Write on one TLS
  connection from two loops). Then a reader loop that waits on the socket and a writer loop
  that waits on the input FIFO; divide the class object between the two loops.
- **Done when:** a message with `T_Out` = now is sent as fast as by the writer plugin, and the
  1 h test passes.

### 3.7 Combined plugin: U8 monitor (0.5 to 1 d)

- **Status:** Open.
- **Why:** the UI of the combined plugin does not show the received frames. The reader plugin
  does.
  With no reader plugin, no CANsub plugin has this view.
- **Known:** the parts are in the reader plugin: the subVI `Update U8 Monitor DVR.vi`, 3 class
  data elements, the monitor gRPC service, the UI display VI.
- **To do:** add the parts to the combined plugin.
- **Done when:** the UI shows the last received frames when `Enable U8 Array` is True.

### 3.8 Combined plugin: external clock in the guard check (not estimated)

- **Status:** Open.
- **Why:** with clock conversion on, version 1 does no read while a message waits for its send
  time.
  With no reader and writer plugins, this is the only path for a user of the external clock.
- **Known:** the guard check uses `T_Out` of the FIFO header as system time.
- **To do:** convert `T_Out` with `External Clock to System Clock.vi` before the guard check.
- **Done when:** with clock conversion on, frames are read while a message waits.

### 3.16 Test of the plugin gRPC calls (0.5 d)

- **Status:** Open.
- **Why:** the combined plugin is the one CANsub plugin, and its gRPC service
  `CanReaderWriterCansub` has new statistics fields. No test called the service.
- **Known:**
  - Tested (through the test helpers): the CIF core calls `Get Channels`, `Get Configuration`,
    `Update Configuration`, `Start`, `Stop` and `Get Status`.
  - Not tested: the five calls of the plugin service. `GetStatistics` (9 fields; `read_timeouts`,
    `read_frames` and `fifo_write_timeouts` are new) and `SendCanMessage`: the server VIs were
    changed and checked by a file review only. `GetCANStatus`: not called. `GetDevices` returns
    an empty list (item 5.6). `SetInterfaceBlink` is an XNET function with no CANsub equal.
  - The plugin UI is the usual client of these calls. It was not run with the combined plugin.
- **To do:**
  1. With the plugin in Execute and the sender on the second channel, call each of the five
     calls from a client (the plugin UI, or a Python script).
  2. Compare the 9 `GetStatistics` fields with the monitor values of `Get Status`.
  3. Send one frame with `SendCanMessage` and find it on the bus.
  4. Read `GetCANStatus` in Error Active.
  5. Decide what `GetDevices` and `SetInterfaceBlink` return (empty result or an error status)
     and write it in the VI descriptions.
- **Done when:** each call has a recorded result in `PLUGIN_TEST.md`, and the two decisions of
  step 5 are made.

### 3.18 Status call out of the send and read loop (1.5 to 2 d)

- **Status:** Open. This is the correction for the stalls of the closed item 1.5.
- **Why:** the REST status call runs in the same loop as the send and the read. While it waits
  for the device, no frame is sent and no frame is read.
- **Known:** measured on 2026-12-03 and 2026-12-04 with plugin build 1.0.0.3 (`PLUGIN_TEST.md`,
  "Stall analysis"):
  - `Logic.vi` calls `Update CAN Status.vi` after its inner loop, about 5 times in each second.
    The class makes a REST call one time in each second.
  - A normal call takes about 0.6 ms. Frames with a send time in the call are late by up to
    0.57 ms: 70 of the 98 frames that were more than 0.4 ms late in 1 h are on the 1 s raster of
    the call.
  - One call in 28,800 (8 h) took 20.9 ms. The two frames with a send time in that call were
    18.95 ms and 10.2 ms late, and went out 0.2 ms after the call ended. The cause of the slow
    answer of the device is not known.
  - The first call after the start takes about 77 ms (new TLS connection). It comes before the
    first frame.
  - Derived: the earlier stalls of 7, 17 and 31 ms have the same cause. The time limit of the
    call is 5 s, so a call with no answer can block the loop for 5 s.
  - Build 1.0.0.3 has the instrument: Monitor Doubles 1 to 4 = maximum duration of the status
    call (us), time of the last call above 2 ms (seconds of the day), count of calls above 2 ms,
    duration of the last such call (us).
  - Measured 2026-12-04: the one stall of the 8 h run is in the same second as a `curl`
    reading of the test monitor (01:58:15 UTC). In the frame rate test, slow calls of 29.1 ms
    and 18.6 ms came about 2.5 s after the start, when the sender connected to channel 2, and
    one of 13.0 ms came in a run with manual `curl` readings (3 frames late).
  - Measured 2026-12-04 in a proof run with 46 probe GET calls on new TLS connections: the one
    slow status call of the run (3.0 ms) is inside a probe call; no slow call in the half of
    the run with no probe. So a second REST client does slow the status call. One GET call has
    a small effect that occurs only sometimes (1 of 46). The delays of 13 to 29 ms were seen
    with clients that do more (a channel open, two calls one after the other). What makes a
    delay large is not known. In real use the second client can be a second plugin instance
    that opens a channel on the same device.
- **To do:**
  1. Design. Options: (a) a second loop in the plugin that owns the status call and gives the
     last status to `Logic.vi` with no wait; (b) a call in two parts in the class: send the
     request, then read the answer with a time limit of 0 in later cycles; (c) only a shorter
     time limit (this does not remove the 0.6 ms). Check what the class and the HTTPS client
     permit from two loops.
  2. Build, with the status policy as today (1 call in each second, a failure gives no error,
     error 5303 after 60 s).
  3. Test with the instruments of build 1.0.0.3 and `Latency ReaderWriter.vi`: 1 h, then 8 h.
  4. Decide if the instrument values stay in the Monitor Doubles.
- **Done when:** in an 8 h run no frame is more than 1 ms late in the writer path, the late
  frames are not on a 1 s raster, and the CAN status still updates one time in each second.

### 4.4 `One Shot`, `ACK Errors` (2 h)

- **Status:** Open.
- **Why:** two items of the plugin interface do not work or are not confirmed. With the
  combined plugin as the one plugin, a user has no other source for the acknowledgement count.
- **Known:** `One Shot` has no effect (no such device option found). Derived: the same-channel
  mode of the class does not read the transmit acknowledgements in `Write.vi`, so `ACK Errors`
  stays 0. With `Echo TX` on, each acknowledged frame comes back through `Read.vi`.
- **To do:** decide what the two items do (count from the echo frames, or remove the items).
  Test `ACK Errors` with no second node on the bus.
- **Done when:** the behaviour is tested and written in the VI descriptions.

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

### 2.2 Four plugin instances start at the same moment (0.5 d)

- **Status:** Open.
- **Why:** many REST calls at the same time can stop the REST server of the device.
- **Known:** one channel open makes about 9 REST calls with a 20 ms pause after each
  (`REST_Call_Paced.vi`, used in `CANsub_REST_Setup.vi`). Two plugins at the same time gave no
  fault (deprecated reader and writer plugins, 2026-11-23). Four were not tested; the bench has
  two channels in loopback.
  - Derived from the stall analysis of 2026-12-04 (item 3.18): the open of a channel by one
    instance probably slows the status calls of the instances that run. Measure this in the
    test: read Monitor Doubles 3 and 4 of an instance that runs while a second one starts.
- **To do:** connect channels 3 and 4 (a second loopback cable). Start four instances of the
  combined plugin together, one for each channel, 10 times.
- **Done when:** 10 starts of four instances give no REST fault and no entry in
  `cif_error.log`.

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

### 2.6 Device clock offset (2 h)

- **Status:** Open. The probable cause is found; the permanent setup is not decided.
- **Why:** the offset moves time between the reader path and the writer path values. The full
  loop value is not affected.
- **Known:**
  - Observed with NTP active on the PTP master: `offset_ns` of `GET /api/time/ptp` is usually
    below 4,000, with excursions of 40,000 to 240,000 that recover in minutes (92,689 on
    2026-11-23; about 240,000 on 2026-12-02; 40,463 on 2026-12-03). The PXIe stays within about
    0.3 us of the same master.
  - Measured: the PTP master of the bench is a PC with `ptp4l -H` and
    `phc2sys -s CLOCK_REALTIME -c <interface>`.
  - Probable cause (derived): NTP corrections of the system time go into the PTP time. The PXIe
    follows in seconds; the device needs minutes.
  - Measured with NTP off on the master: 6 readings in 1 h between -1,750 and +758
    (2026-12-03), and 50 readings in 8 h between -1,864 and +2,916 (2026-12-04). No excursion.
- **To do:** decide the permanent setup of the master (no NTP, or NTP that only slews slowly,
  or `phc2sys` in the other direction). Optional proof: log `offset_ns` each 10 s for 1 h with
  NTP on and compare the excursion times with the NTP log of the master.
- **Done when:** the rule for the master is in `HANDOFF.md`. Add to report 2.3 only if
  excursions occur with a steady master.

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
     confirms that the address is the right device. The plan for the reservation is a draft of
     2026-12-02 in the company repo `CANsub`, `network\CANsub-IP-reservation.md`: the PXIe is the
     DHCP server (`dnsmasq`), with one configuration file for a direct connection (one PXIe port
     for each device) and one for a switch (reservation by MAC address). The configuration
     files are not tested on a target.
  4. Optional second step (0.5 h test first): connect by the mDNS name in place of the IP
     address. Not known: if NI Linux RT resolves `.local` names. Test: `ping [ID]-eth.local` on
     the PXIe. mDNS operates only in one network segment. The reservation plan has the rule
     "connect by IP address, not by the `-eth.local` name", so this step needs a change of that
     rule.
  5. Build together with item 5.5 (same REST call).
- **Done when:** a channel open with the correct ID passes; with a wrong ID it gives the new
  error and the channel state on the device stays `stopped`; with no ID it passes as today.

### 3.1 Packaging of the native library (2 d)

- **Status:** Decision.
- **Why:** the library is copied by hand today.
- **Known:** decided in the review of 2026-12 and merged on 2026-12-07: the library and the
  certificate are at the standard CIF places, `/usr/lib/cif/libcansub_codec.so` and
  `/usr/lib/cif/cansub_root_cert.crt` on Linux, and `C:\Program Files\CIF_Foundation\Libraries\`
  on Windows. The name `libcansub_codec` stays. Tested on the PXIe with no file at the old
  places. `libcansub_codec.so` 1.3.0 is still built and copied by hand. Build steps:
  `c_functions\README.md`.
- **To do:** agree the name and path with the owner of the repo skeleton (it expects
  `libcansub_lv_wrapper.so` in `/usr/lib/cif/`). Replace the placeholder C++ wrapper in
  `src\Wrapper` with the C source and its CMake build; installers `.ipk` (NI Linux RT), NSIS
  (Windows), `.deb` (Ubuntu); dependency in the VI package. `CIF_BUILD.md`, step R10.
- **Done when:** a clean target gets the library and the certificate from an installer.

### 3.3 Remove the remaining XNET items and old names from the combined plugin (1 d)

- **Status:** Open.
- **Why:** the plugin is a renamed copy of an XNET plugin and still needs the XNET package.
- **Known:**
  - Disabled code in `gRPC Server`.
  - The `XNET Devices` element in the plugin data.
  - The latency helper and `Channel Read Write.vi` use the XNET frame typedef and
    `Flatten XNET CAN to pcap CAN.vi`.
  - The folder `Grpc\CAN_Writer_CANsub_wrapper` and the event case labels `CanWriterNixnet ...`
    in the gRPC server.
  - The one error of the plugin, `Invalid Interface` (code 500100, `Common\Typedef\Errors.ctl`,
    `Common\SubVIs\Add Error Core.vi`), has the text of the template: "The configured interface
    could not be found in the system. Refresh the interface list and check it is present." A
    CANsub interface is a text `<host>/<channel>` and there is no interface list. The error is
    called one time, in `Class\gRPC\gRPC Server.vi` (measured 2026-12-09). The error pattern
    itself is correct (`Add Error.vi`, `Add Error Core.vi`, `Append Error Location.vi` of
    `Errors_CIF_U.lvlib`); only the text is wrong.
- **To do:** remove the items; replace the XNET frame VIs with the CANsub frame VIs of the class
  repo; rename the folder and the labels. For `Invalid Interface`: find the condition that
  raises it in `gRPC Server.vi`; write a text for a CANsub interface, or remove the error if the
  class error 5301 (`Interface Not Valid`) covers the condition (0.5 h).
- **Done when:** the plugin and its tests load with no `CIF XNET CAN RW` package installed, and
  no error text of the plugin refers to an interface list.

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

### 3.10 Combined plugin: test with an external CAN node (not estimated)

- **Status:** Open.
- **Why:** in all tests the second sender was on the same device, so its frames can be in phase
  with the 0.5 ms WebSocket interval.
- **Known:** not tested.
  - First step done on 2026-12-04: the frame rate test was repeated with the sender on a
    Windows PC (a second machine, but the same CANsub: channel 2). The results were equal or a
    little worse than with the sender on the PXIe, so the sender load on the PXIe is not a
    limit (`PLUGIN_TEST.md`, "Frame rate test"). A sender that is not a CANsub channel is
    still not tested.
- **To do:** a latency run with a sender that is not a CANsub channel.
- **Done when:** the latency table of that run is in `PLUGIN_TEST.md`.

### 3.13 Combined plugin: `FIFO Write Timeouts` counter (not estimated)

- **Status:** Decision.
- **Why:** the counter stays 0 and can mislead.
- **Known:** derived, not proven: the output FIFO has no back-pressure, so a write does not
  time out; the consumer sees lost messages as FIFO drops. In a test with no consumer the
  counter stayed 0.
- **To do:** decide: remove the counter (proto field 9), or give the output FIFO back-pressure.
- **Done when:** the decision is made and the proto agrees with it.

### 3.15 Reader plugin repo and its pull request; README notes (1 h)

- **Status:** Decision (with the CIF owner) for the reader repo. The writer repo is done.
- **Why:** the reader plugin and the writer plugin are deprecated (decision 2026-12-03). The
  reader repo and its open pull request still exist, and a user can take the wrong plugin.
- **Known:**
  - Done 2026-12-04: the writer repo was renamed to `Plugin_CAN_ReaderWriter_CANsub` and now
    holds the combined plugin. The commits of the writer branch `feature/cansub-rw-class` are
    part of pull request 3, so the writer pull request is closed with no merge (decision of
    2026-12-04).
  - The reader plugin is tested (stages 1 to 3 in `PLUGIN_TEST.md`). No more work is planned
    on it. Its repo `Plugin_CAN_Reader_CANsub` and its pull request are open.
  - The README of the plugin repo names the combined plugin. It does not say yet that the
    plugin is also the one to use for read only and for write only.
- **To do:** decide for the reader repo: close its pull request with no merge and archive the
  repo, or merge it as the tested state. Add a deprecation note to its README that points to
  the plugin repo. Add the use for read only and write only to the README of the plugin repo.
- **Done when:** the decision is recorded here and the two READMEs have the notes.

### 3.17 FIFO sizes of the two channels (0.5 d)

- **Status:** Open. Replaces item 3.9.
- **Why:** two default settings of the CIF channels can limit a user: 120 bytes for one message
  to the input channel, and 64 messages that can wait in each FIFO. Priority 3, not 1: a
  publisher with larger values gets a larger FIFO (see "Known"), so the defaults do not block a
  user. Larger values in the plugin remove the dependence on the publisher.
- **Known:** read from the source, not tested (`PLUGIN_TEST.md`, "FIFO depth of the CIF
  channels"):
  - A message is one FIFO element with one or more pcap packets; each packet is one CAN frame.
    A classic frame with 8 data bytes is 32 bytes, a CAN FD frame with 64 data bytes is 88
    bytes. `T_Out` is one send time for the whole message.
  - Message size (`Max Bytes/Msg`): `CAN_Frames_TX` has 0, which gives the default of 120 bytes:
    3 classic frames or 1 large CAN FD frame. What happens with a larger message is not known.
    `CAN_Frames_RX` has 88 x 46 = 4048 bytes.
  - The publisher of a channel makes the FIFO from its own definition, and at the link the
    larger of the publisher value and the subscriber value is used (derived from
    `Adjust FIFO Size.vi`, not tested). So the 120 bytes and the 64 slots apply only when the
    publisher also uses the defaults, as the test helper does.
  - Cases with more than one frame in a message: a model step that sends a group of frames
    with one send time, a replay from a file, or the output of a reader (up to 46 frames)
    linked to the input of this plugin.
  - Depth (`Max Msg/FIFO`): `CAN_Frames_TX` has 0, which gives the default of 50; `CAN_Frames_RX`
    has 63. The FIFO gets 2^ceil(log2(`Max Msg/FIFO` + 1)) slots, so the two FIFOs have 64
    slots. If 63 or 64 messages can wait is not known.
  - Effect of the depth: send rate x lead time must be below 64 messages, and the output FIFO
    is full after 64 ms with no consumer.
  - The two settings are constants in `Common\SubVIs\Channels.vi` of the plugin. At the link,
    the larger of the publisher value and the subscriber value is used, if the channel is not
    connected yet (`Adjust FIFO Size.vi`).
  - No upper limit was found in the CIF channel VIs. The limit of the CIPC library was not
    read.
- **To do:**
  1. Test with the values of today: one message with 2 CAN FD frames of 64 data bytes to
     `CAN_Frames_TX`. Record the result (error, cut message, or drop).
  2. Test with the values of today: 100 messages in each second with a lead time of 1 s. The
     `dropped` count of `Latency ReaderWriter.vi` shows if 63 or 64 messages can wait.
  3. Decide the new values. Proposal: `CAN_Frames_TX` with 88 x 46 bytes and 255 messages;
     `CAN_Frames_RX` with 255 messages. Ask the CIF owner if a limit applies.
  4. Change the constants in `Channels.vi`, build, and do the two tests again.
- **Done when:** a message with 46 large frames is sent with no loss, the new depth is
  confirmed by the test of step 2, and the values and the rule for the sender are in
  `PLUGIN_TEST.md`.

### 3.19 Frame rate tests not done: CAN FD frames, send rates between 500 and 1000/s (0.5 d)

- **Status:** Open.
- **Why:** the frame rate test of 2026-12-04 did not cover two cases, so the limits of the
  plugin are not known for them.
- **Known:**
  - Measured (`PLUGIN_TEST.md`, "Frame rate test"): with classic frames of 8 data bytes, no
    frame is lost up to 3000 frames/s on the bus with 500 sent frames/s. A send period of 2 ms
    works; a send period of 1 ms does not (the plugin sends but does not read, item 3.6).
  - Not tested: send rates between 500 and 1000/s. `period (ms)` of `Latency ReaderWriter.vi`
    is in whole milliseconds, so the test VI cannot make them.
  - Not tested: CAN FD frames at a high rate. The test frames were classic frames. A CAN FD
    frame with 64 data bytes is 88 bytes as a pcap packet, so one message to `CAN_Frames_TX`
    holds one such frame with the default sizes (item 3.17). The sender `cansub_send_win.py`
    sends only classic frames.
  - Derived: at 500 kbit/s nominal and 2 Mbit/s data, a CAN FD frame with 64 data bytes takes
    about 0.4 ms on the bus, so the bus limit is near 2500 such frames/s.
- **To do:**
  1. Test VI: a period control in microseconds in place of `period (ms)`. Then runs of 60 s
     with send periods of 1.8, 1.6, 1.4 and 1.2 ms, to find where the reads stop.
  2. Sender: an option for CAN FD frames with 64 data bytes. Test VI: a CAN FD frame in
     `CAN Data` (the first 8 data bytes carry `T_Out`; check the echo test, which needs a data
     length of 8 today).
  3. Runs of 60 s with CAN FD frames at 500, 1000 and 2000 frames/s on the bus.
- **Done when:** the send period where reads stop is in `PLUGIN_TEST.md`, and the table of
  the CAN FD runs is there with the bus load of each run.

### 3.20 Multi-rate send test (0.5 d)

- **Status:** Open.
- **Why:** all tests used one send period. A real publisher sends messages at different rates,
  for example 20 Hz and 10 Hz.
- **Known:**
  - Read from `Logic.vi`: the plugin has no rates. It takes one message from `CAN_Frames_TX`,
    in FIFO sequence, waits for its `T_Out`, sends all its frames, then takes the next message.
    One `T_Out` is for the whole message. A message with a `T_Out` in the past is sent at once.
  - Derived: the publisher must write the messages in the sequence of their `T_Out`. A message
    with an earlier `T_Out` behind a later one waits and is sent late.
  - Not tested: two messages with the same `T_Out`, a stream with mixed periods, and a message
    that is behind a later one in the FIFO.
- **To do:**
  1. `Latency ReaderWriter.vi`: a second send period (or a list of periods) with its own
     identifier, so that the two streams can be told apart in the result.
  2. Runs of 60 s: 20 Hz with 10 Hz; two messages with the same `T_Out`; one run with the wrong
     sequence, to show the effect.
- **Done when:** the table of the runs is in `PLUGIN_TEST.md`, and the publisher rules in the
  README of the plugin repo are confirmed or corrected.

### 3.21 Cyclic frames from the device in the combined plugin (2.5 d, after items 5.4 and 3.18)

- **Status:** Decision (which option: static list in the configuration, a CIF channel for
  commands, or gRPC calls).
- **Why:** a frame that the device sends by itself has a timing error of some microseconds and
  does not depend on the PXIe. Frames sent by the plugin at `T_Out` are up to 0.25 ms late
  (99 %). Rest-bus frames with constant data do not need the model in each cycle.
- **Known:**
  - Device: 64 sequences for each channel, 32 frames for each sequence, period and spacing in
    whole milliseconds. A sequence stops when the channel closes. Measured in the bench
    evaluation of 2026: spacing error 99 % 3 us, maximum 12 us.
  - No data update in place: a new payload needs a new sequence (item 5.4).
  - Fits: constant frames; frames with a rolling counter (idea, not tested); data that changes
    seldom. Does not fit: signal values that change in each cycle; these stay on `CAN_Frames_TX`.
  - Not known: if sequence frames come back as echo frames; how sequence frames and plugin
    frames share the bus; the real time of one update.
- **To do:**
  1. Tests with no plugin change (Python client): echo frames of a sequence, a sequence
     together with frames from a second sender, the counter idea, the time of one update.
  2. Decide the option.
  3. Build on the class methods of item 5.4 and the worker of item 3.18: make the sequences
     after the open, make them again after a reconnect, delete them at the stop.
  4. Statistics: sequences made, running, failed.
- **Done when:** a constant cyclic frame from the plugin configuration is on the bus with the
  device timing in a 1 h run, together with frames at `T_Out`, and the limits are in the README.

### 4.1 Transport time of the send path (0.5 h)

- **Status:** Open.
- **Why:** the real time from the wake to the bus is not known.
- **Known:** with `Wake Offset (us)` = 100 the value "bus time - planned time" is the error
  against the plan: median -6.7 us in the 1 h run of the combined plugin.
- **To do:** one run with `Wake Offset (us)` = 0.
- **Done when:** the value is in `PLUGIN_TEST.md`.

### 4.3 `Last Error` in the CIF `CAN Status` (with 5.3)

- **Status:** Open.
- **Why:** `Last Error` is always None today.
- **Known:** the device gives the error type only in error frames on the WebSocket (flag bits 8
  to 12). `API_BUILD.md`, item B13.
- **To do:** `Read` keeps the type of the last error frame (needs 5.3).
- **Done when:** a bus error shows its type in the CAN status.

### 4.2 Neutral default interface address (1 h)

- **Status:** Open.
- **Why:** the repo will be public and the default is a bench address.
- **Known:** the `Interface` control of the combined plugin has the default `192.168.0.49/1`.
- **To do:** change the control default in the configuration typedef.
- **Done when:** no bench address is a default.

### 4.5 Socket options on Windows (1 d)

- **Status:** Open.
- **Why:** on Windows more latency is possible and a lost connection is found later.
- **Known:** `CANsub_TLS_Connect.vi` and `CANsub_Set_Keepalive.vi` set TCP_NODELAY and keepalive
  only on Linux. `API_BUILD.md`, item B15.
- **To do:** add `setsockopt` from `ws2_32.dll`.
- **Done when:** a Windows test shows the options are set.

### 4.6 PTP check in `Test Same Channel.vi` (3 h)

- **Status:** Open. From the review of the class pull request (2026-12-07); decided 2026-12-08:
  the manual check is in the VI description now, the subVI is this item.
- **Why:** the send time error of the test is "bus time (device clock) minus planned time
  (target clock)". With no common PTP master it shows the clock offset, and a reader of the
  result can take that for a fault of the class (this occurred in the review).
- **Known:** no VI of the repo calls `GET /api/time/ptp` today. The manual check is
  `curl -m 5 -sk https://<host>/api/time/ptp; echo`. Item 5.5 (device info, time and PTP
  status) needs the same call for the plugin.
- **To do:** a subVI in `src\Tests\SubVIs` that calls `GET /api/time/ptp` one time before the
  send loop and shows the PTP state and the offset on the front panel of the test. No call in
  the send loop.
- **Done when:** the test shows the PTP state and offset of the device, and a run with no PTP
  master shows it clearly.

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
  - The device has no call to change the data of a sequence. A new payload needs a new sequence
    and a delete of the old one (three REST calls, with a pause between calls; the phase of the
    frame starts again). So sequences fit constant frames and frames that change seldom.
  - Idea, not tested: a rolling counter with a checksum can be one sequence with one frame for
    each counter value (up to 32), `spacing_ms` = frame period.
  - The REST calls for sequences must run in the worker of item 3.18, not in the send and read
    loop.
- **To do:** API methods and class methods for the sequences. The use in the plugin is item 3.21.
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

### 6.1 Merge the classes `CANsub_Channel` and `CANsub_DirectChannel` (1 to 1.5 d)

- **Status:** Decision. From the review of the class pull request (2026-12-07). Question 5 to
  the reviewer is open: two classes (CIF class and one API class) or one class.
- **Why:** the parent `CANsub_Channel` has one child, `CANsub_DirectChannel`, with overrides. A
  reader of the code does not see why (the reviewer asked).
- **Known:** the parent was made for a second child, `CANsub_SharedChannel` (several plugins on
  one channel, `ARCHITECTURE.md`). The combined plugin replaced that plan on 2026-11-24, so the
  parent has no purpose. No performance problem is measured: 8 h run, full loop median 0.72 ms,
  99 % 0.83 ms, loader memory constant. The cost of the dynamic dispatch alone is not measured.
- **To do:** move the data and the VIs of `CANsub_DirectChannel` into `CANsub_Channel`, remove
  the dynamic dispatch, relink all API VIs, the examples and the tests. Keep `CAN RW CANsub`
  (CIF types) and the API class as two classes, unless the reviewer wants one.
- **Done when:** there is one API class, and all API and class tests pass.

### 6.2 C library version 2: states inside the library, direct decode to pcap (several days)

- **Status:** Open. From the review of the class pull request (2026-12-07). Agreed as backlog.
- **Why:** the reviewer wants no data copy between the two C calls of a read
  (`csb_decode_ws_to_can`, then `csb_frames_to_pcap_range`), and a library instance with a
  handle in place of state buffers that LabVIEW holds.
- **Known:** the two steps exist because the API gives frames to callers with no CIF, and
  because `Read.vi` returns at most `number to read` packets and keeps the other frames for the
  next call. A combined function must keep those frames inside the library. The time of the
  copy is not measured; the read path median is 0.36 ms and is set by the 0.5 ms send interval
  of the device. Three more points go with this item, because they need the same change of the
  C interface. First, `pending` (the bytes that `WS_Handshake.vi` read after the handshake):
  today `Read_Poll.vi` examines it at each read (one **Empty Array?**), and it cannot move into
  `Open.vi`, because the decoder needs frame arrays there; with the state inside the library,
  `Open.vi` can give the bytes to the library. Second, the frame arrays for 1756 frames (about
  140 kB for each object, derived) are not necessary with a direct decode. Third, the
  generated wrapper library `CANsub_Codec.lvlib` is replaced.
- **To do:** measure the copy time with the benchmark of the C library first. Then design the
  interface (create, destroy, reset, push bytes, read packets with a limit and the ID lists),
  the unit tests, the wrappers, the new library build for Linux and Windows, and the version
  check.
- **Done when:** the measurement shows the gain, or the item is closed with the measured value
  as the reason.

### 6.3 Smaller `pcap out` buffer of the class (2 h)

- **Status:** Open. From the review of the class pull request ("a maximum for the pcap
  output"). Analysis done 2026-12-09.
- **Why:** each object holds `pcap out` with 154,528 bytes (1756 x 88), made in
  `Initialize.vi`. A read uses much less.
- **Known:** read from `cansub_codec.c`: `csb_frames_to_pcap_range` needs an output of
  min(`max packets`, frames that remain) x 88 bytes, and `Read.vi` gives `number to read` as
  `max packets`. So `number to read` x 88 bytes are sufficient: 4,048 bytes for the combined
  plugin (46 packets), 5,632 bytes for the tests (64 packets). No C change is necessary. If the
  buffer is too small, the C function gives an error and writes nothing. The saving is about
  150 kB for each object; the frame arrays (about 140 kB) stay until item 6.2. `Initialize.vi`
  does not know `number to read`, and a new input changes the interface that the plugin calls.
- **To do:** `Initialize.vi` makes `pcap out` for 64 packets. `Read.vi` compares
  `number to read` x 88 with the buffer size and makes a larger buffer only when necessary
  (one allocation at the first read with a larger number, none after that). Test with
  `number to read` 46, 64 and 200.
- **Done when:** the tests pass with the three values and a run of the plugin shows no change
  of the read path.

### 6.4 Status typedef with no strings in the read path (1 d)

- **Status:** Open. From the review of the class pull request (2026-12-07). Agreed as backlog,
  low.
- **Why:** `CANsub_Status.ctl` has strings (`api version`, and `source` in `last error`), and
  `Read_Poll.vi` writes the status at each read.
- **Known:** with no error the strings are empty or do not change. No allocation problem is
  measured (loader memory constant in the 8 h run).
- **To do:** move `api version` to a value that only the setup writes; keep an error code in
  the status of the read path and the full error on the error wire.
- **Done when:** the cluster that `Read_Poll.vi` writes has no string.

### 6.5 Benchmark code in the library (not estimated)

- **Status:** Decision. From the review of the class pull request (2026-12-07). The reviewer
  must say which values he wants.
- **Why:** a user of the class must be able to measure it with no special build.
- **Known:** the combined plugin build 1.0.0.3 has one instrument: the duration of the status
  call (Monitor Doubles). The C library has a benchmark for the codec functions.
  `Test Same Channel.vi` gives the send time error and the read latency.
- **To do:** agree on the values (for example the duration of `Read.vi` and `Write.vi`, the
  number of encode passes), and on how they are switched on.
- **Done when:** the agreed values can be read with no source change.

### 6.6 Sample point and custom bit rate from the CIF port configuration (not estimated)

- **Status:** Decision. From the review of the class pull request (2026-12-07). Question 6 to
  the reviewer is open: where the utility that encodes and decodes the NI custom bit rate goes.
- **Why:** the CIF port configuration can carry a sample point in the custom bit rate value.
  The class does not read a sample point from that value today.
- **Known:** `Make Config.vi` makes the bit rates and sample points of the API configuration,
  and `C_Bit_Timing.vi` calculates the bit timing from them. Which sample points `Make
  Config.vi` sets is not examined for this item. Item 5.2 (`phy` options and read-back) is related. Proposal to the reviewer: the
  utility belongs in `CAN_RW_CORE`, so that all CAN hardware classes use the same one.
- **To do:** after the utility is available: take the sample points from it in `Make Config.vi`.
- **Done when:** a custom bit rate with a sample point gives that sample point on the device
  (read back from `GET /api/can/{ch}/phy`).

### 6.7 CIF error pattern in the API, common and C wrapper libraries (1.5 to 2 d)

- **Status:** Decision. The class layer is done (commit `c004267`, errors 5301 to 5304 with
  `Errors.ctl`, `Add Error CANsub.vi`, `Add Error CANsub Core.vi`). The reviewer was asked if
  he wants the other libraries too.
- **Why:** the reviewer asked for the CIF error VIs (`Errors_CIF_U.lvlib`).
- **Known:** measured 2026-12-08: 29 calls of `Error Cluster From Error Code.vi` in 25 VIs of
  `CANsub_API.lvlib`, `CANsub_Common.lvlib` and `CANsub_C.lvlib` (codes 5000 to 5207). These
  libraries are used with no CIF (examples, C tests); `Errors_CIF_U.lvlib` there makes CIF
  Utilities a dependency of them. Their errors go through the class with no change.
- **To do:** if the reviewer wants it: one `Errors.ctl` and one pair of `Add Error` VIs for
  each library, replace the 29 calls, run all API and class tests.
- **Done when:** decided; if yes, no call of `Error Cluster From Error Code.vi` is left.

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
for REST (5.7).

---

## 4. Done and closed

| ID | Item | Date | Result | Record |
|---|---|---|---|---|
| 3.2 (class) | Same-channel mode of the class: `Reads In Loop`, `Core\Start Reader Writer.vi`, `Write.vi`, `Initialize.vi`; test `Tests\Test Same Channel.vi` | 2026-12-01 | Pass with a 1 ms read limit: no frame lost in 7,000 sent and 9,999 received | `PLUGIN_TEST.md`, "Same-channel test of the class" |
| 3.2 (package) | VI package 0.1.0.4 with the class change | 2026-12-02 | Built and installed | `VIPM\` |
| 3.2 (plugin) | Combined plugin built: new proto and gRPC code, combined `Logic.vi`, `Service RX.vi`, two channels, 9 statistics, test helper `Latency ReaderWriter.vi` | 2026-12-02 | Tests from source pass; lead time limit between 1 ms and 2 ms | `PLUGIN_TEST.md`, "Combined plugin" |
| 3.2 (stage 3) | Combined plugin, packed library 1.0.0, 1 h with the CIF Manager at 100 sent and 141 received frames/s | 2026-12-03 | Pass: 360,000 sent = 360,000 echoes, 510,477 other frames, no drop, no error; full loop median 680 us, 99.9 % 943 us; one stall of 31 ms (item 1.5) | same |
| 3.2 (question) | Mean send time error +46 us in the class test against -0.8 us of the writer plugin | 2026-12-03 | Not seen in the plugin: writer path median -6.7 us in the 1 h run | same |
| 3.14 | One CANsub plugin in place of three | 2026-12-03 | Decided: the combined plugin is the one CANsub plugin. The reader and writer plugins are deprecated. The gaps 3.6, 3.7, 3.8 and 4.4 are now priority 1. The repos and pull requests are item 3.15 | this file |
| 1.1 | `Latency Writer.vi` counts FIFO time-outs | 2026-12-03 | Closed, not done: the helper belongs to a deprecated plugin. `Latency ReaderWriter.vi` counts `sent` and `dropped` | – |
| 1.2 | 1 h run of reader + writer at a real 100 frames/s | 2026-12-03 | Closed, not done: replaced by the 1 h run of the combined plugin at 100 sent frames/s | `PLUGIN_TEST.md`, "Combined plugin" |
| 1.6 | Device `frame_count` low after the stop | 2026-12-03 | Seen again (27, 108 and 51 frames low). Rule added: do not use `frame_count` after the stop as a reference count | `HANDOFF.md`, section 7 |
| 3.12 | Echoes not counted (3 of 6000 in a class test with read limit 0; 311 of 6000 in one plugin run from source) | 2026-12-03 | Closed: not seen again in six runs from source and in the 1 h run (360,000 echoes of 360,000 sent). The cause of the two events is not known | `PLUGIN_TEST.md`, "Combined plugin" |
| 5.10a, 5.10b | Single-channel monitor example; signal decode from a DBC file | 2026-12-03 | Removed from this backlog: the work is done elsewhere | – |
| 1.3 | Depth of the input FIFO `CAN_Frames_TX` | 2026-12-03 | Read from the source: 64 slots (default `Max Msg/FIFO` = 50, made 2^6 = 64 by the create VI) and 120 bytes for each message. Set in `Common\SubVIs\Channels.vi` of the plugin (0 = default) and in `Check and Override Channel Configuration.vi` of the CIF CAN FIFO. Rule: send rate x lead time must be below 64. Not confirmed by a test: if 63 or 64 messages can wait | `PLUGIN_TEST.md`, "FIFO depth of the CIF channels" |
| 3.9 | Combined plugin: depth of the output FIFO | 2026-12-03 | Closed, not done: now part of item 3.17, which has the depth and the message size of the two channels | this file |
| 1.5 | Cause of the stalls (7, 17 and 31 ms) | 2026-12-04 | Cause found with an 8 h run: the REST status call in `Logic.vi` blocks the send and read loop. One call took 20.9 ms, and the two frames with a send time in it were 18.95 ms and 10.2 ms late. The 0.6 ms of a normal call makes the small tail. The correction is item 3.18. Not known: why the device answered slowly | `PLUGIN_TEST.md`, "Stall analysis" |
| 3.11 | Combined plugin: rates above 243 frames/s | 2026-12-04 | Tested with 60 s runs. No frame lost up to 3000 frames/s on the bus (79 % bus load) with 500 sent frames/s: full loop median 0.55 to 0.94 ms, 99 % 1.4 to 1.9 ms, maximum 2.1 to 3.4 ms. A send period of 1 ms fails: the plugin sends but does not read (item 3.6). Not tested: send rates between 500 and 1000/s, CAN FD frames | `PLUGIN_TEST.md`, "Frame rate test" |
| 3.2 | Combined plugin: documents, push, pull request | 2026-12-04 | The combined plugin is on GitHub. The 18 local commits were put on top of the writer branch (same content, checked by the tree hash), pushed as `feature/cansub-rw-same-channel` to the renamed repo `CIF-Foundation/Plugin_CAN_ReaderWriter_CANsub`, and pull request 3 to `main` is open (21 commits). The test record is in `PLUGIN_TEST.md`. Still open: review and merge; README notes (item 3.15); package from `main` after the merge (item 3.5) | https://github.com/CIF-Foundation/Plugin_CAN_ReaderWriter_CANsub/pull/3 |
