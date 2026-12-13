# FB_BasicDuplexAlt: tags and I/O

All BOOL unless noted. "Fail-safe" is the state the block assumes when the signal is lost or the wire is broken.

## Inputs

| Tag | Type | Fail-safe | Typical field source | Notes |
|---|---|---|---|---|
| `LeadCall` | BOOL | FALSE | Level logic: lead start to stop | Latched by your level control (start level on, stop level off). The block does not do level hysteresis. |
| `LagCall` | BOOL | FALSE | Level logic: lag start to stop, or high-level switch | Runs the second pump. Also counts as a lead call if `LeadCall` is off. |
| `P1_Ready` | BOOL | FALSE | HOA in Auto AND overload/VFD healthy | Wire so a broken wire reads FALSE (not ready). |
| `P2_Ready` | BOOL | FALSE | Same, pump 2 | |
| `P1_RunFbk` | BOOL | FALSE | Starter aux contact or VFD running | Needed for fail-to-start and fail-to-run. |
| `P2_RunFbk` | BOOL | FALSE | Same, pump 2 | |
| `FaultReset` | BOOL | FALSE | HMI reset pushbutton | Rising edge clears both latched fails. |
| `Cfg_FailTime` | TIME (ST/XML), DINT ms (L5X) | n/a | Setting | Default 10 s. One time for both fail-to-start and fail-to-run. |

## Outputs

| Tag | Type | Notes |
|---|---|---|
| `P1_RunCmd` | BOOL | Pump 1 run command (auto only). Hand mode stays hard-wired through the HOA. |
| `P2_RunCmd` | BOOL | Pump 2 run command. |
| `LeadPump` | INT | 1 or 2. 0 means no pump is available. After a call ends it shows the pump that will lead next. |
| `P1_Fail` | BOOL | Latched: commanded, no run feedback for `Cfg_FailTime`. |
| `P2_Fail` | BOOL | Same, pump 2. |
| `BothUnavailable` | BOOL | Neither pump can run in Auto. Send this to a critical alarm. |

## Internal tags

| Tag | Type | Notes |
|---|---|---|
| `Lead` | INT | Stored lead for the next call. Start value 1. Make it retentive so a power cycle does not reset the rotation. |
| `EffLead` | INT | Lead pump actually used this scan. |
| `Avail1`, `Avail2` | BOOL | Ready and not failed. |
| `Want1`, `Want2` | BOOL | Demand before the availability check. |
| `tFail1`, `tFail2` | TON | Fail timers. |
| `rReset`, `fLeadCall` | R_TRIG, F_TRIG | Edge detection. |

## Wiring example (one lift station)

| PLC point | Signal |
|---|---|
| DI | Pump 1 HOA in Auto and overload OK (series, so it reads TRUE only when both are good) |
| DI | Pump 2 HOA in Auto and overload OK |
| DI | Pump 1 running (starter aux) |
| DI | Pump 2 running |
| DO | Pump 1 run command (to the HOA Auto contact) |
| DO | Pump 2 run command |

## What it does

1. **Alternate each call.** When `LeadCall` drops, the lead flips to the pump that did not run. It never swaps while a pump is running.
2. **Lag on high level.** `LagCall` runs the other pump along with the lead. No delay, no stagger.
3. **Fail-to-run swap.** If a pump is commanded and run feedback is missing for `Cfg_FailTime` (never started, or dropped out), that pump is latched failed, its command drops, and the other pump takes the call. A reset clears the latch.

## What it leaves out on purpose

Lag start delay, staggered starts, minimum off time, run-time based alternation, manual swap, over-temperature and seal-fail handling, uncommanded-run detection. The paid Pro block covers those. If your station needs them, add them or use the full block.

## Bench checks to run before you trust it

Run these in simulation or with the pumps locked out:

1. Call, release, call again: the other pump should start on the second call.
2. Call with `LagCall` on: both pumps run. Drop `LagCall`: the lag pump stops, the lead keeps going.
3. Call with no run feedback on the lead: after `Cfg_FailTime` the lead drops, its Fail flag latches, and the other pump starts.
4. Run a pump, then drop its feedback: same result after `Cfg_FailTime`.
5. Pulse `FaultReset` with the problem fixed: the Fail flag clears.
6. Set both Ready inputs FALSE during a call: no pump starts and `BothUnavailable` is TRUE.

I ran these same cases against a scan-by-scan model of this logic and they behave as described. That is not a substitute for testing in your own PLC.
