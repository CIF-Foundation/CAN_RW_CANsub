# Plugin tests on the PXIe

**Status 2026-12-03.** The combined plugin `Plugin_CAN_ReaderWriter_CANsub` is the one CANsub
plugin. It passed the tests from source and the 1 h test with the CIF Manager (first section
below). The reader plugin and the writer plugin are deprecated. Their test steps and results
(stages 1 to 3) stay in this file as history. The copy of this file from before the decision is
in `archive\2026-12-03_before_combined_plugin_only\`.

Bench: CANsub.4 at `192.168.0.49`, CH1 and CH2 connected with a loopback cable. PXIe-8862 at
`192.168.0.42`.

## Combined plugin (current)

Repo: `CIF-Foundation/Plugin_CAN_ReaderWriter_CANsub` (the former writer repo, renamed), branch `feature/cansub-rw-same-channel`, pull request 3. Class package:
`CAN RW CANsub` 0.1.0.4. All values in this section are measured if not marked differently.

### Setup

| Item | Value |
|---|---|
| Plugin | CH1 (`Interface` = `192.168.0.49/1`), sends one frame each 10 ms and reads on the same channel. Two CIF channels: `CAN_Frames_TX` (input), `CAN_Frames_RX` (output) |
| Second node | `cansub_send.py` on CH2, 7 ms period (7.07 ms real). It acknowledges the frames of the plugin and gives it frames to read |
| Bench project | `Tests\CANsub ReaderWriter Bench Test.lvproj` (7 plugin libraries under the real-time target) |
| Test VI | `Tests\Test Helpers\Latency ReaderWriter.vi`. It sets `Echo TX` in the plugin configuration, starts the plugin, writes messages with `T_Out` = now + `Offset (ns)`, reads the output FIFO, and stops the plugin when the frame count is complete |
| Counters of the test VI | `sent`, `dropped` (FIFO write that timed out), `echo count` (identifier of the sent frame and 8 data bytes), `id match count` (identifier of the sent frame), `other count` |

How the latency is measured: as in "How the latency is measured" of stage 3 below. The echo of a
sent frame gives the writer path (`t_bus` - `T_Out`), the reader path (`T0` - `t_bus`) and the
full loop (`T0` - `T_Out`). A frame of the second node gives the "other reader path".

### Sequence rules

1. Start the plugin (`Launch.vi` from source, or a load with the CIF Manager; do not start it).
   Then run the test VI. Then start the sender in the 10 s delay of the test VI. A sender that
   starts before the plugin opens CH1 gets no acknowledge; its frames collect in the device and
   go out as a burst when CH1 opens.
2. Read `GET /api/time/ptp` before and after each run. A device clock offset moves the writer
   path and the reader path by the same amount in opposite directions. The full loop does not
   change. No NTP on the PTP master during the session (`BACKLOG.md`, item 2.6).
3. The deployment from the bench project saves test helper files in 2025 format. Commit before
   the session and use `git checkout -- .` after it.

### Result from source (2026-12-02): PASS

Smoke test with `Channel Read Write.vi`: the loop sends and reads; `Read CAN FIFO.vi` with
timeout 0 gets 10 messages in each second with no FIFO read time-out and no drop.

Lead time 100 ms, 6000 frames, values in us:

| Run | Echoes | Writer path median / 99 % / max | Full loop median / 99 % / 99.9 % / max |
|---|---|---|---|
| 2 (sender started first) | 5689 | -10 / 233 / 492 | 679 / 834 / 841 / 1293 |
| 3 (correct sequence) | 6000 | not valid (device clock offset of about 240 us) | 681 / 833 / 968 / 1471 |

Lead time runs, 1000 frames each, device clock offset below 3.2 us, values in us:

| Lead time | Echoes | Writer path median / 99 % / max | Full loop median / 99 % / max |
|---|---|---|---|
| 5 ms | 1000 | -8 / 5 / 410 | 717 / 834 / 889 |
| 3 ms | 1000 | -5 / 6 / 320 | 662 / 844 / 950 |
| 2 ms | 1000 | -6 / 17 / 49 | 645 / 833 / 1281 |
| 1 ms | 1000 | 39 / 276 / 364 | 742 / 937 / 1290 |

- The lead time limit is between 1 ms and 2 ms. At 1 ms no frame is lost; frames are up to
  0.36 ms late.
- The maximum at 5 ms and 3 ms is one late wake of the plugin in each run (`Wake Error` max
  418 us and 323 us).
- Run 2: 311 of 6000 echoes were not in the echo count. Not seen again. The test VI had no
  `id match count` then. Closed after the 1 h run with no missing echo (`BACKLOG.md`, section 4, item 3.12).

### Result with the CIF Manager, 1 h (2026-12-03): PASS

Packed library `CAN_ReaderWriter_CANsub_Plugin.1.0.0.lvlibp` (library version 1.0.0.1), loaded by
the CIF Manager. `Frames to send` 360000, lead time 100 ms. NTP off on the PTP master.

| Criterion | Value |
|---|---|
| Echoes | `sent` = `echo count` = `id match count` = 360,000 |
| Drops and errors | `dropped` 0, `FIFO Drops` 0, `ACK Errors` 0, `cif_error.log` empty |
| Other frames received | 510,477 |
| CH1 in five readings | `error_active`, all error counters 0, 241 to 242 frames in each second |
| Device clock, six readings | -1,750 to +758 ns |

| Path (us) | Median | 99 % | 99.9 % | Max |
|---|---|---|---|---|
| Writer path | -6.7 | 234 | 271 | 31,343 |
| Reader path, echoes | 684 | 841 | 853 | 1,746 |
| Full loop | 680 | 834 | 943 | 31,711 |
| Reader path, other frames | 568 | 1,036 | 1,817 | 32,351 |

- One stall of 31 ms: `Wake Error` max 31,277 us, `Period` max 41,073 us. No frame was lost.
  Cause found on 2026-12-04: the status call in the loop ("Stall analysis" below).
- Observed, not examined: RSS of the plugin loader process went up by about 2 MB each 10 min
  (1,270,932 kB to 1,279,892 kB) and was 1,269,660 kB after the unload (`BACKLOG.md`, item 1.4).
- `frame_count` of CH1 after the stop was 51 less than the frames that the test VI received.

### Stall analysis, runs of 1 h and 8 h (2026-12-03 and 2026-12-04)

Purpose: find the cause of the rare stalls (31 ms in the 1 h run above). Plugin build 1.0.0.3
with two instruments, loaded by the CIF Manager, same setup and rates as above, NTP off on the
PTP master.

| Instrument | What it gives |
|---|---|
| `Latency ReaderWriter.vi` writes one row for each echo to the `result file` path, after the loop | `T_Out` (ns), writer path, reader path, full loop (ns): the time of each event |
| `Logic.vi` measures the duration of `Update CAN Status.vi` | Monitor Double 1: maximum (us). Double 2: time of the last call above 2 ms (seconds of the day). Double 3: count of calls above 2 ms. Double 4: duration of the last such call (us) |

| Run | Sent = echoes | Dropped | Other frames | Writer path median / 99 % / 99.99 % / max (us) | Full loop median / 99 % / 99.99 % / max (us) |
|---|---|---|---|---|---|
| 1 h | 360,000 | 0 | 510,399 | -6 / 236 / 489 / 571 | 679 / 834 / 1,379 / 1,762 |
| 8 h | 2,880,000 | 0 | 4,075,515 | -6 / 250 / 517 / 18,950 | 719 / 834 / 1,318 / 19,736 |

No error in the two runs; `cif_error.log` empty; CH1 `error_active` with all error counters 0 in
all readings. Each hour of the 8 h run has the same values: nothing grows with time.

**Result: the stalls are the REST status call in the send and read loop.**

- The first status call after the start takes about 77 ms (new TLS connection). It comes
  before the first frame. Measured in four runs.
- 8 h run, the one stall: the status call ran from 7095.5631 s to 7095.5840 s of the day
  (20.9 ms, 01:58:15 UTC). The two frames with `T_Out` = 7095.5652 s and 7095.5743 s were
  18.95 ms and 10.2 ms late, and were on the bus 0.2 ms after the call ended. The frames before
  and after were normal. No other call in 28,800 was above 2 ms.
- 1 h run, no stall: 70 of the 98 frames that were more than 0.4 ms late are on a raster of
  1.000325 s (3 % of all frames are near that raster). A normal status call takes about 0.6 ms
  one time in each second, and a frame with its send time in the call waits for it.
- Not known: why the device answered slowly one time. Derived: the earlier stalls of 7, 17 and
  31 ms have the same cause.
- The correction is `BACKLOG.md`, item 3.18.

Other results of the 8 h run (monitor script on the PXIe, one reading each 10 minutes):

- Device clock: `offset_ns` between -1,864 and +2,916 in 50 readings (`BACKLOG.md`, item 2.6).
- RSS of the plugin loader process: 1,447,592 kB in all readings. RSS of the manager process:
  3,309,508 kB to 3,416,516 kB, linear (`BACKLOG.md`, item 1.4).

For a long run, start the sender and a monitor loop with `nohup` on the PXIe, so that no
manual reading is necessary:

```
nohup sh -c 'for i in $(seq 1 50); do date -u; curl -m 5 -sk https://<device>/api/can/1; echo; curl -m 5 -sk https://<device>/api/time/ptp; echo; ps aux | grep lvrt | grep -v grep; echo ---; sleep 600; done' > run_monitor.log 2>&1 &
```

### Frame rate test (2026-12-04)

Plugin build 1.0.0.3 loaded by the CIF Manager. A paced sender on channel 2 (rate exact, from
a fixed schedule), run on the PXIe (runs P) or on a Windows PC (runs W). 500 kbit/s, lead time
20 ms, 60 s for each run. All values measured; one run for each line.

`sent` = `echo count` and `dropped` = 0 in all runs but P4. Values in us.

| Run | Plugin sends/s | Bus: frames/s, load | Echoes of sent | Writer path median / 99 % | Full loop median / 99 % / max |
|---|---|---|---|---|---|
| P1 | 200 | 343, 9 % | 12,000 of 12,000 | -8 / 4 | 772 / 829 / 1,355 |
| P2 | 333 | 475, 13 % | 20,000 of 20,000 | -6 / 28 | 487 / 833 / 2,381 |
| P3 | 500 | 643, 18 % | 30,000 of 30,000 | -5 / 7 | 461 / 679 / 3,377 |
| P4 | 1000 (real 948) | 1,091, 32 % | 8 of 60,000 | not valid | not valid |
| P5 | 200 | 700, 18 % | 12,000 of 12,000 | -5 / 25 | 445 / 494 / 12,931 |
| P6 | 333 | 1,334, 35 % | 20,000 of 20,000 | 26 / 34 | 498 / 512 / 1,508 |
| P7 | 500 | 2,500, 66 % | 30,000 of 30,000 | 86 / 244 | 605 / 1,357 / 2,143 |
| P8 | 500 | 3,000, 79 % | 30,000 of 30,000 | 158 / 274 | 937 / 1,899 / 2,085 |
| W3 | 500 | 642, 18 % | 30,000 of 30,000 | -7 / 123 | 447 / 1,315 / 3,413 |
| W6 | 333 | 604 to 1,573 | 20,000 of 20,000 | -3 / 274 | 473 / 1,012 / 2,960 |
| W7 | 500 | 2,490, 66 % | 30,000 of 30,000 | 39 / 292 | 552 / 1,937 / 3,353 |
| W8 | 500 | 2,923, 77 % | 30,000 of 30,000 | 85 / 336 | 584 / 1,941 / 2,379 |

- **Receive side:** no frame lost up to 3000 frames in each second on the bus.
- **Send period of 1 ms (P4):** the plugin sent all frames (the sender received 60,000), but it
  read only 1,072 frames. With a send period below the guard time (1.5 ms) the loop has no time
  for a read between two sends (derived). A send period of 2 ms works. Rates between 500 and
  1000 sends in each second were not tested.
- **Bus load:** the writer path median goes up with the bus load. The plugin frame (extended
  identifier) waits for the bus behind the sender frames (derived).
- **A small negative writer path** is correct: the plugin wakes `Wake Offset (us)` = 100 before
  the planned send time, and the frame is on the bus a few microseconds before that time.
- **Sender machine:** the W runs are equal or a little worse than the P runs, so the sender
  load on the PXIe is not a limit. The Windows sender sends in bursts at high rates (sends up
  to 13 ms late). On the PXIe the sender and the test VI use the same clock and keep a fixed
  phase, so the P values are probably a little too good (derived).
- **P5, maximum 12.9 ms:** one slow status call of 13.0 ms; 3 frames were late. See below.

**Slow status calls and a second REST client.** The one stall of the 8 h run (01:58:15.563 UTC)
is in the same second as a `curl` reading of the monitor script (01:58:15). In P4 and W7, slow
calls of 29.1 ms and 18.6 ms came about 2.5 s after the start, when the sender connected to
channel 2. Derived, not proven by a direct test: the device answers a status call slowly when a
second client makes a TLS connection or REST calls at the same time. Rule for latency tests: no
REST calls to the device from other clients during the measurement, or record their times.

**Proof run (2026-12-04).** One run of 120 s at 200 sends in each second. In the second half a
script made 46 GET calls to `/api/can/1`, one each 1.3 s, each on a new TLS connection (78 ms
for each call). Measured: no slow status call in the first half. One slow status call (3.0 ms)
in the second half, and it is inside one of the probe calls; the frame in it was 1.7 ms late.
The chance of this match by accident is about 3.5 %. So a second REST client does slow the
status call, but one GET call has a small effect that occurs only sometimes (1 of 46 calls).
The delays of 13 to 29 ms were seen with clients that do more (a channel open, or two calls
one after the other). What makes a delay large is not known.

### FIFO depth of the CIF channels (read from the source, 2026-12-03)

Sources: `Common\SubVIs\Channels.vi` and `Tests\Test Helpers\SubVIs\Link Test Channels.vi` of the
plugin repo; `Check and Override Channel Configuration.vi` (CAN FIFO), `Create.vi` (U8 FIFO) and
`Adjust FIFO Size.vi` of the repo `CIF_Channels_Core`. Not confirmed by a test.

| Channel | `Max Msg/FIFO` in `Channels.vi` | Slots in the FIFO | `Max Bytes/Msg` | Back-pressure |
|---|---|---|---|---|
| `CAN_Frames_TX` (input) | 0 = default of the CAN FIFO = 50 | 64 | 0 = default = 120 | True |
| `CAN_Frames_RX` (output) | 63 | 64 | 88 x 46 = 4048 | False |

- The create VI gives the FIFO 2^ceil(log2(`Max Msg/FIFO` + 1)) slots. So 50 becomes 64, and 63
  stays 64. This agrees with the 64 frames in each second that reached the bus with a lead time
  of 1 s (writer plugin, 2026-11-23). If 63 or 64 messages can wait is not known.
- **Rule for the sender:** send rate x lead time must be below 64 messages. Examples: 100
  messages in each second with a lead time of 100 ms needs 10 slots; with 1 s it needs 100 and
  messages are dropped. A write to the full input FIFO with a time-out of 0 is dropped with no
  error, so the sender must read `timed out?`.
- **Where the depth is set:** the publisher of a channel makes the FIFO from its own channel
  definition. At the link, the definition of the subscriber is sent as an override, and
  `Adjust FIFO Size.vi` makes the FIFO again with the larger of the two values, if the channel is
  not connected yet. So a larger `Max Msg/FIFO` for `CAN_Frames_TX` in `Channels.vi` of the
  plugin makes the input FIFO larger for each publisher.
- **Finding, derived, not tested:** `Max Bytes/Msg` of the input FIFO is 120. One CAN FD frame
  with 64 data bytes is 88 bytes as a pcap packet, so one message holds one such frame. What
  happens with a larger message is not known. This limit applies only when the publisher of the channel also uses the default: a publisher with a larger `Max Bytes/Msg` gets a larger FIFO (derived, not tested). The test and the change of the sizes are `BACKLOG.md`, item 3.17.

### Limits for the publisher of `CAN_Frames_TX`

The same table is in the README of the plugin repo, with no basis column.

| Limit | Value | Basis |
|---|---|---|
| Frames in one message | 64 in the worst case (CAN FD frames with 64 data bytes); with more, `Write.vi` sends the first part and then gives error 5302 | read from the VIs: `ws out` is 64 x 174 bytes, one encode call, `Check Consumed.vi`. Not tested. A correction is planned (review of 2026-12) |
| Size of one message | 120 bytes by default: 3 classic frames with 8 data bytes (32 bytes each), or 1 CAN FD frame with 64 data bytes (88 bytes). A publisher that sets a larger size gets a larger FIFO | read from the CIF source; derived for the publisher rule. Tested: 1 and 2 classic frames |
| Messages that can wait | 64 by default; send rate x lead time must be below 64 | read from the CIF source; agrees with 64 frames/s at a lead time of 1 s (2026-11-23) |
| Time between two send times | 2 ms or more if the plugin must also read | measured: 2 ms works, 1 ms does not ("Frame rate test") |
| Lead time | 2 ms or more before `T_Out`; with 1 ms no frame is lost and frames are up to 0.36 ms late | measured (lead time runs) |
| Frames in one output message (`CAN_Frames_RX`) | 46 | setting `Frames to read`, read from the VIs |
| Frames of one message on the bus | all in one send to the device; only the first is at `T_Out`, the next follow at bus speed | read from `Write.vi`; the bus spacing is derived (about 0.25 ms for a classic frame at 500 kbit/s) |
| Separate messages | not combined; a message with a `T_Out` in the past is sent at once | read from `Logic.vi` |
| Plugin instances | one for each CANsub channel | device rule, measured |

Not tested yet: a message with more than 2 frames, a stream with mixed rates (`BACKLOG.md`,
item 3.20), CAN FD frames at a high rate (item 3.19).

### Limits

- The second node is on the same device (`BACKLOG.md`, item 3.10).
- 100 sent and 141 received frames in each second; higher rates are not tested (item 3.11).
- Read only and write only use of the combined plugin were not run as separate tests. Derived
  from the loop design: with no message in the input FIFO the loop only reads, and with no
  frame on the bus it only sends.
- Not in the combined plugin: the U8 monitor of the reader plugin (item 3.7), reads during a
  wait with the external clock (item 3.8), a count of the transmit acknowledgements (item 4.4).

---

# History: reader plugin and writer plugin (deprecated 2026-12-03)

The sections below are the record of the two deprecated plugins (steps R7, R8, R9). They are
not maintained. The stage 3 facts about the CIF Manager and the latency method also apply to
the combined plugin.

**Status 2026-11-20:** stage 1 (reader plugin alone) passed with package 0.1.0.2. Stage 2 (writer
and reader together) passed on 2026-11-20 after a restart of the device.

Repos: `C:\Dev\CIF\Plugin_CAN_Reader_CANsub`, `C:\Dev\CIF\Plugin_CAN_Writer_CANsub`, branch
`feature/cansub-rw-class` in each. Bench: CANsub.4 at `192.168.0.49`, CH1 and CH2 connected with
a loopback cable.

## Terms

- **Launch.vi** (`Callable Library\Core\`): starts the plugin and its gRPC server. It runs until
  the plugin is unloaded. It shows `gRPC Server Port` only after it stops.
- **Channel Read Write.vi** (`Tests\Test Helpers\`): the test client of a plugin. It connects to
  the plugin, links test channels, starts the plugin, and exchanges data with the CAN FIFO of the
  plugin. The reader version shows the received frames. The writer version sends the frames of
  its `CAN Data` control every 100 ms.
- **Sender**: the script `cansub_send.py` (python-can with the `cansub` interface), run on the
  PXIe in the Python environment `/home/admin/cansub-venv`. The PC has no environment with
  python-can-cansub. Frame k has the ID `0x100 + k mod 4`, and the data is k as 8 bytes,
  big-endian.

## Bench project of the reader and writer plugins (history)

`Plugin_CAN_Reader_CANsub\Tests\CANsub Plugins Bench Test.lvproj` holds the reader and the writer
plugin under one real-time target, so that one project deploys all test VIs. The two plugin repos
must be next to each other in one folder. Make it one time:

1. LabVIEW 2025: **File** > **Create Project...** > **Blank Project**. Save it at the path above.
2. **Project** > **Properties** > **Save version** = `21.0`.
3. Right-click the project root > **New** > **Targets and Devices...** > add the PXIe.
4. Right-click the target > **Add** > **File...** and add these 14 files:

| Reader repo | Writer repo |
|---|---|
| `Callable Library\CAN_Reader_CANsub_Plugin.lvlib` | `Callable Library\CAN_Writer_CANsub_Plugin.lvlib` |
| `Class\CAN_Reader_CANsub_Plugin.lvclass` | `Class\CAN_Writer_CANsub_Plugin.lvclass` |
| `Common\CAN_Reader_CANsub_Common.lvlib` | `Common\CAN_Writer_CANsub_Common.lvlib` |
| `Grpc\CAN_Reader_CANsub_wrapper\CAN_Reader_CANsub_Wrapper.lvlib` | `Grpc\CAN_Writer_CANsub_wrapper\CAN_Writer_CANsub_Wrapper.lvlib` |
| `Grpc\CanReaderCansub_server\CanReaderCansub_server.lvlib` | `Grpc\CanWriterCansub_server\CanWriterCansub_server.lvlib` |
| `Grpc\CanReaderCansub_client\CanReaderCansub_client.lvlib` | `Grpc\CanWriterCansub_client\CanWriterCansub_client.lvlib` |
| `Tests\Test Helpers\CAN_Reader_CANsub_Test_Helpers.lvlib` | `Tests\Test Helpers\CAN_Writer_CANsub_Test_Helpers.lvlib` |

5. Do not add the two UI libraries. No item may show a conflict mark.
6. Right-click the target > **Connect**. Open the two `Launch.vi` and the two
   `Channel Read Write.vi` under the target: all four Run arrows must be good. If one is broken,
   record the Error List text and stop.
7. **File** > **Save Project** (the project file only).

Rules: do not save plugin VIs or classes from this project (items under a real-time target are
saved in the editor format, not in 2021 format; at close use **Don't Save - All**). Edit the
plugins only in their own test projects, under My Computer. Close the other plugin projects
before you connect this one to the target.

## Stage 1: reader plugin alone (history)

The sender owns CH1. The reader plugin owns CH2. Use the reader `Launch.vi` and the reader
`Channel Read Write.vi` of the bench project. (The first pass of this stage, 2026-11-20, used the
reader items under the RT target of `CAN_Reader_CANsub Interactive Test.lvproj`.)

### Part 1. Before each test session

1. Stop all other VIs on the PXIe that use the CANsub (one client for each channel).
2. Make sure that `ptp4l` and `phc2sys` run on the PXIe.
3. On the PC: `curl -k https://192.168.0.49/api/can/2` must show `"state":"stopped"`.

### Part 2. Runs

**Run 1: start with no traffic**

1. In `Launch.vi`, set `Plugin Name` to `CAN_Reader_CANsub`. Run it.
2. In `Channel Read Write.vi`, write down the default of `plugin gRPC address` and keep it. Run.
3. Wait 5 s. Then do the `curl` command again.

| Item | Expected |
|---|---|
| The two VIs | continue to run, no error dialog |
| `Node Status` | the state shows that the plugin runs |
| `curl` result | `"state":"error_active"` (the plugin opened CH2) |
| `XNET CAN Data` | empty |

**Run 2: 50 frames** (the two VIs still run)

First, on the PXIe, with the plugin running: `curl -m 5 -sk https://192.168.0.49/api/version`
must answer `"05.00"`. This proves that the plugin does not block the REST server of the device
(it did before the status rate limit of package 0.1.0.2).

One time, from the PC (copy the script to the PXIe):

```
scp cansub_send.py admin@<rt-ip>:/home/admin/
```

Then in an SSH session on the PXIe:

```
source /home/admin/cansub-venv/bin/activate
python /home/admin/cansub_send.py --channel 192.168.0.49@1 --count 50 --period-ms 100
```

| Item | Expected |
|---|---|
| Script output | `sent 50 frames, IDs 0x100 to 0x103` |
| `XNET CAN Data` | changes during the 5 s; IDs 0x100 to 0x103, 8 data bytes, the last byte counts up |
| `Header` | changes with each packet |
| `error out` | no error |

**Run 3: stop**

1. In `Channel Read Write.vi`, set **Unload**.
2. Do the `curl` command again.

| Item | Expected |
|---|---|
| `Channel Read Write.vi` | stops, `error out` has no error |
| `Launch.vi` | stops, no error, `gRPC Server Port` shows a number. If it continues after 10 s, abort it |
| `curl` result | `"state":"stopped"` (the plugin closed CH2) |

### If a run fails

| Symptom | Do |
|---|---|
| Deploy error or broken Run arrow | Record the Error List text. Do not change code |
| `Channel Read Write.vi` stops at once with an error | Record the error code and text. The usual cause is the gRPC address |
| Error 5301 | The plugin got an `RX Interface` that is not `<host>/<channel>`. A configuration file on the PXIe has a different value than the default `192.168.0.49/2` |
| Error 5004 or a TLS error | The certificate `/usr/lib/cif/cansub_root_cert.crt` on the target (`C:\Program Files\CIF_Foundation\Libraries\cansub_root_cert.crt` on Windows), or the network path to the device |
| Run 2: no frames, no error | Do the `curl` command for channel 1 and channel 2 and record the two results |

### Record after the test

1. The results of runs 1 to 3, and screenshots of the two front panels after run 2.
2. The default of `plugin gRPC address` and the `gRPC Server Port` value.
3. The value of `x-y` (no prediction).
4. Each dialog that LabVIEW showed at the deploy (for example a missing component on the target).

### Not known before the test

- The default of `plugin gRPC address` (not read from the VI file).
- Where the plugin gets its configuration at start. If a configuration file for the plugin name
  is on the PXIe, its `RX Interface` is used and not the default.
- If the CIF and NI-XNET components that the two VIs need are on the PXIe.
  `Channel Read Write.vi` uses an XNET conversion VI for the display.

### Result of stage 1 (2026-11-20, package 0.1.0.2): PASS

| Run | Result |
|---|---|
| 1 | The two VIs ran with no error. `curl` for channel 2 showed `"state":"error_active"` while the plugin ran (so the REST server of the device answered). `XNET CAN Data` empty, `Node Status` updated |
| 2 | 50 frames sent, 50 received: `Ctr` = 50, monitor values Iterations 50 and Read Frames 50. Last frame ID 0x101, data `00 00 00 00 00 00 00 31` (frame 49, correct). One frame in each packet |
| 3 | Stopped with no error; channel 2 showed `"state":"stopped"` |

Facts found: `Launch.vi` shows `gRPC Server Port` while it runs, and the port is assigned at the
start (45669 in this run; the default of `plugin gRPC address` was `localhost:51930` and had to be
changed). The packet time in the raw bytes was 1795184259.494787 s (TAI); the display showed
08:17:02.4947869 local time, which is the same instant in UTC minus 37 s. Period average 94.7 ms,
Execute maximum 101 ms (the 100 ms read timeout). `x-y` showed -1.7E+18 (not a useful value with
this class).

## Stage 2: writer and reader together (history)

The writer test helper sends the frames of its `CAN Data` control to the writer plugin every
100 ms. The writer plugin sends them on CH1 (`TX Interface` = `192.168.0.49/1`). The reader
plugin receives them on CH2 and its test helper shows them. All four VIs run from the bench
project.

### Part 1. Before the session

`curl -m 5 -sk https://192.168.0.49/api/can/1` and `.../can/2` must show `"state":"stopped"`.
No other client on CH1 or CH2 (no sender script).

### Part 2. Runs

**Run 1: start the reader, then the writer**

1. Reader `Launch.vi` (`Plugin Name` = `CAN_Reader_CANsub`): run, read `gRPC Server Port`.
2. Reader `Channel Read Write.vi`: set `plugin gRPC address` to `localhost:<reader port>`, run.
3. Writer `Launch.vi` (`Plugin Name` = `CAN_Writer_CANsub`): run, read its `gRPC Server Port`.
4. Writer `Channel Read Write.vi`: set `plugin gRPC address` to `localhost:<writer port>`. In
   `CAN Data`, make one element: `identifier` = 0x200, `extended?` off, `type` = CAN Data,
   `payload` = `01 02 03 04 05 06 07 08`. Keep `Offset (ns)` at its default. Run.
5. Wait 10 s. Then on the PXIe: `curl -m 5 -sk https://192.168.0.49/api/can/1` and `.../can/2`.

| Item | Expected |
|---|---|
| The four VIs | run, no error |
| Reader `XNET CAN Data` | ID 0x200, payload `01 ... 08`, a new packet about 10 times in each second |
| Reader `Ctr` | counts up by about 10 in each second |
| `curl` channel 1 | `"state":"error_active"`, `"tx_error_count":0`, `frame_count` goes up |
| `curl` channel 2 | `"state":"error_active"`, `"rx_error_count":0` |

**Run 2: change the data while it runs**

In the writer helper, change `payload` byte 1 to `AA`. Expected: the reader shows `AA` in less
than 1 s.

**Run 3: stop**

Set **Unload** in the writer helper, then in the reader helper. Expected: all four VIs stop with
no error; `curl` shows `"state":"stopped"` for the two channels.

### Record after the test

The results of the three runs, a screenshot of each helper during run 1, the writer monitor
values (Iterations, Written Frames, FIFO Read Timeouts, FIFO Drops, ACK Errors), and the reader
monitor values.

### If a run fails

| Symptom | Do |
|---|---|
| The writer helper stops with error 5302 | The pcap bytes from the writer helper are not in the format that the class expects. Record the error text |
| Reader shows nothing, channel 1 `tx_error_count` goes up | No acknowledgement on the bus: check the cable CH1 to CH2 and that the reader runs |
| A deploy conflict dialog | Record the text. Do not select an option that removes running VIs without reading it |
| `curl` times out while the two plugins run | Stop the two plugins and record it: two plugins make two REST status calls in each second |

### Result of stage 2 (2026-11-20, package 0.1.0.2, device restarted before the test): PASS

| Test | Result |
|---|---|
| 10 minutes, writer on CH1 and reader on CH2 | reader `Ctr` 6333 at the stop; REST answered each 2 minutes (5 of 5, 73 ms to 79 ms) |
| 5 start and stop cycles, reader unloaded first | no failure |
| 5 start and stop cycles, writer unloaded first | no failure |
| second 10 minutes | reader `Ctr` 6055 at the stop; REST 5 of 5 (74 ms to 82 ms) |
| 10 minutes with package 0.1.0.3 (status failure policy, pause in the channel open) | no failure, about 6,000 frames; REST answered during the run; clean stop |

Before the restart of the device, the same test failed at random times (4 of 12 cycles, then 1 of
10): the REST server of the device stopped for 20 s to 30 s and the device closed the open
channels. Two explanations were tested with `cansub_rest_overlap_test.py` (CANSub repo,
`hil_test\`) and are **not** the cause: two REST requests at the same moment (600 pairs, no
fault), and the number of requests or of new TLS connections after a restart (9000 requests and
3000 connections, no fault). The failures started after two tests that sent REST calls with no
pause (the first plugin run with no rate limit, and a polling test), and they ended with the
restart. Probable, not proven: after such an overload the REST server stays in a weak state until
the device is restarted. Rule: after each stop of the REST server, restart the device
(`POST /api/reboot` or power cycle) before the next test, and check PTP (`GET /api/time/ptp`,
`"state":"tracking"`).

Phase 1 limits of the plugins: `Publish Clock` is ignored (backlog B16), `One Shot` has no
effect, `GetDevices` returns an empty list, `SetInterfaceBlink` returns an error status.

## Stage 3 (R9): bench test with the CIF Manager (history; reader and writer plugins)

**Status 2026-11-23: done, see the result below.** Decisions: the CIF Manager loads the reader and the writer
plugin; the test helpers feed the writer and read the reader (no third plugin). Latency to
measure: the reader path, the writer path, and the full loop. Run time 1 h.

### Facts about the CIF Manager on the target (from the `CIF_Manager` repo)

| Item | Detail |
|---|---|
| Install package | `cif-lvcore` (`.ipk` for NI Linux RT) |
| Manager program | `/usr/local/cif/manager/cif_manager_startup.rtexe`, a link to the version for the LabVIEW runtime on the target (21, 23 or 25) |
| How it runs | a second LabVIEW runtime process (`lvrt`), started with `launch_lvrt_cif.sh` or `launch_rt.py` |
| Network port | gRPC on TCP port 15882 |
| Settings file | `/home/lvuser/CIF/cif.conf` |
| Logs | `/var/local/cif/logs/` (`cif_info.log`, `cif_error.log`, `cif_config.log`), time in UTC |

### Step 1. Is the CIF Manager installed and running? (SSH session on the target)

```
opkg list-installed | grep -i cif
ls -l /usr/local/cif/manager/
ls -l /usr/local/cif/manager/loaders/
opkg list-installed | grep labview-realtime
ps aux | grep -E "lvrt|cif" | grep -v grep
netstat -ltnp 2>/dev/null | grep 15882
tail -n 20 /var/local/cif/logs/cif_info.log
ls /usr/local/cif/
ls /home/lvuser/CIF/ 2>/dev/null
```

From the PC: `Test-NetConnection <rt-ip> -Port 15882`.

| Result | Meaning |
|---|---|
| a line with `cif-lvcore` | the package is installed |
| `cif_manager_startup.rtexe -> ..._25.rtexe` | the link agrees with a LabVIEW 2025 runtime |
| a `LISTEN` line for `:15882`, two `lvrt` processes | the manager runs |
| no line for 15882 | the manager does not run |

### How the plugins are built and loaded

| Item | Detail |
|---|---|
| Build | `Build Library\CAN_<Reader or Writer>_CANsub_BuildRT.lvproj`, build specification `PluginRT` |
| Output | `C:\Users\Public\Documents\CIF\builds\CAN_<...>_CANsubPlugin\rt\CAN_<...>_CANsub_Plugin.1.0.0.lvlibp` |
| On the target | `/usr/local/cif/plugins/<Type>.<x.y.z>.lvlibp` |
| Load | CIF Manager UI on the PC, or `cif_manager_tool.py` (gRPC, port 15882) |
| Processes on the target | three `lvrt` processes: the normal runtime (test helpers), the manager, and the default plugin loader. The reader and the writer plugin run together in the default loader process. |

### How the latency is measured

| Time | Source | Clock |
|---|---|---|
| `T_Out` | planned send time; `Latency Writer.vi` sets it in the FIFO header and in the frame data (I64, big-endian) | target, UTC |
| `t_bus` | time of the frame on the bus, in the pcap packet | device (PTP), TAI |
| `T0` | time in the header of the reader FIFO | target, UTC |

- Writer path = `t_bus - (T_Out + correction)`. Reader path = `(T0 + correction) - t_bus`.
  Full loop = `T0 - T_Out`. Correction = 37 s (TAI - UTC).
- The full loop uses the target clock only. The split into writer path and reader path includes
  the clock offset of the device against the PTP master.
- Writer plugin `Wake Offset (us)` = 100, so a frame is on the bus a few microseconds before `T_Out`.
- Check `GET /api/time/ptp` before each run. Start the PTP client on the target with
  `ptp4l -i eno0 -s -m` and `phc2sys -s eno0 -c CLOCK_REALTIME -w -m`.

### Result of stage 3 (2026-11-23, package 0.1.0.3, plugins loaded by the CIF Manager): PASS, with one limit

**Run 1: 2 min, 10 frames in each second, 1,334 frames**

| Metric | Median | 99 % | Maximum |
|---|---|---|---|
| Full loop | 640 us | 1,180 us | 1,395 us |
| Reader path | 650 us | 1,190 us | - |
| Writer path | mean -10.0 us | - | +60.7 us (minimum -21.8 us) |

**Run 2: 60 min (19:04 to 20:05 UTC), 231,289 frames**

| Criterion | Result |
|---|---|
| Lost frames | 0: reader count = `frame_count` of channel 2 = 231,289. The counters of channel 1 and channel 2 were equal in six readings during the run. |
| Bus errors | 0, state `error_active` in all readings |
| Plugin errors | none, `cif_error.log` empty |
| REST server of the device | answered in all readings |
| Writer **FIFO Drops** | 0 |

| Metric | Median | 90 % | 99 % | 99.9 % | 99.99 % | Maximum |
|---|---|---|---|---|---|---|
| Full loop | 640 us | 840 us | 890 us | 1,010 us | 1,600 us | 17,074 us |
| Reader path | 650 us | 840 us | 890 us | 920 us | 1,340 us | 17,058 us |
| Writer path | mean -0.8 us | - | 190 us | 210 us | 750 us | 964 us (minimum -45.7 us) |

Two frames in the hour were slow in the reader path (about 7 ms and 17 ms). The cause is not known.

**Limit of run 2: 64 frames in each second, not 100.** The helper made 362,265 write calls
(100 in each second); 231,289 frames reached the bus. `Latency Writer.vi` calls
`Write CAN FIFO.vi` with a timeout of 0 and does not read `timed out?`, and `sent` counts the
calls. With `Offset (ns)` = 1E9 the FIFO was full, and a write to a full FIFO is dropped with no
count. With `Offset (ns)` = 1E8, 100 frames in each second reached the bus (observed, not
recorded). The FIFO depth of 64 is probable from the rate, not confirmed.

**Observations, not examined**

- After the stop, `frame_count` of channel 1 was 231,262 (27 less than channel 2).
- Memory (RSS) of the plugin loader process: 1,164,972 kB before the start, 1,165,996 kB from
  10 to 50 min, 1,178,028 kB at 60 min. The level before a run goes up when plugins are unloaded
  and loaded again (212 MB with no plugin, 774 MB after the first load, 1,165 MB before run 2).
- Device clock offset (`offset_ns`) in seven readings: 292 to 1,204 in four, and -3,235, -9,530
  and 92,689 in three.

### Open after stage 3

- Count `timed out?` in `Latency Writer.vi`; then a 1 h run at a real 100 frames in each second.
- Memory test: load and unload the plugins some times and read the RSS.
- Cause of the two slow frames in the reader path.
- Test with a REST server that stops; start of four plugins at the same moment.

## Same-channel test of the class (2026-12-01; not history: the combined plugin uses this class mode)

This is a test of the class, not of a plugin. It was done before the work on the combined plugin
`Plugin_CAN_ReaderWriter_CANsub`, to see if one loop can send on time and read on the same channel.

### What the test VI does

`src\Tests\Test Same Channel.vi`, run from source on the PXIe:

- Object A (channel 1, opened with `Start Reader Writer.vi`, `Echo TX` on) sends one frame
  (ID 0x100) at each planned time and reads in the same loop. The payload is the planned time.
  The echo of each frame gives the **send time error**: bus time minus planned time.
- Object B (channel 2, opened with `Start Writer.vi`) sends one frame (ID 0x200) at a different
  period from a second loop. These frames give the **read latency** of A: time of the read on the
  PXIe minus bus time.
- Loop of A: if the next send time is less than `guard (us)` away, sleep to the send time
  (`Sleep Until Future Time.vi`, `wake offset (us)`) and call `Write`. Else call `Read` with
  `read timeout (ms)`.
- `Tests\SubVIs\Latency Summary.vi` gives minimum, median, 99 %, 99.9 %, maximum and mean.

### Setup

CANsub.4 firmware 02.05.00, CH1 connected to CH2, PXIe-8862. A: 1 frame each 10 ms. B: 1 frame
each 7 ms. `guard (us)` 1500, `wake offset (us)` 100. CAN FD mode, 500 kbit/s and 2 Mbit/s; the
frames are classic frames with 8 data bytes. Clocks: the PXIe and the device are clients of the
same PTP master; PXIe `offsetFromMaster` 35 ns; device `offset_ns` 11,841 before run 1, 3,340
before run 2, -1,008 after run 2. No reading after run 3.

Before the runs: `Test Streaming.vi` passed as before (the reader and writer modes are not
changed). The two channels were `stopped` before each run.

### Result: PASS with the 1 ms read limit

| | Run 1 | Run 2 | Run 3 |
|---|---|---|---|
| `frames to send` / `read timeout (ms)` | 1000 / 1 | 6000 / 1 | 6000 / 0 |
| `error out` | no error | no error | no error |
| `sent` / `echo count` | 1000 / 1000 | 6000 / 6000 | 6000 / **5997** |
| `peer sent` / `rx count` | 1428 / 1428 | 8571 / 8571 | 8571 / 8571 |
| `Total Frames RW` / `Frames Filtered` | 3428 / 0 | 20571 / 0 | 20568 / 0 |
| Send time error (us): min / median / mean | 20 / 61 / 68 | -0.9 / 44 / 46 | 34 / 41 / 47 |
| Send time error (us): 99 % / 99.9 % / max | 100 / 113 / 483 | 80 / 99 / 491 | 275 / 439 / 582 |
| Read latency (us): min / median / mean | 304 / 355 / 449 | 319 / 358 / 435 | 316 / 595 / 637 |
| Read latency (us): 99 % / 99.9 % / max | 863 / 1,175 / 1,346 | 859 / 868 / 1,357 | 1,689 / 1,779 / 2,064 |

### Findings

- With `read timeout (ms)` = 1, no frame was lost in 7000 sent and 9999 received frames.
- The send time stays good: 99.9 % of the frames are less than 0.1 ms late. One frame in each run
  was about 0.49 ms late.
- Read latency with the 1 ms limit: median 0.36 ms, 99.9 % 0.87 ms, maximum 1.36 ms.
- `read timeout (ms)` = 0 is worse in each value, and 3 of 6000 echoes were not read. The cause
  is not known. Use 1 ms.
- Confirmed by the counts: `Echo TX` gives the TX acknowledgements to `Read`; an empty `Filter`
  accepts all frames; `Parse Next Socket CAN.vi` moves to the next packet when it gets the same
  array again (the pcap class keeps an offset, so start each batch with a fresh class value).
- Derived from run 2 (mean, median, 99 %), not measured directly: the read latency has two
  groups, near 0.36 ms and near 0.86 ms (about 16 % of the frames). The step of 0.5 ms is the
  WebSocket send interval of the device.

### Limits

- The peer is on the same device. Its frames can be in phase with the 0.5 ms send interval, so
  the read latency distribution for an external node can be different.
- Short runs (10 s and 62 s) at 243 frames in each second in total.
- The mean send time error is +46 us; the writer plugin measured -0.8 us in stage 3. The cause is
  not known. The clock offsets were below 12 us.
- The 3 echoes that were not read with read limit 0 are not explained.
