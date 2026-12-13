(*=============================================================================
  Klaw Controls  Free Sample : Basic Duplex Pump Alternation
  File     : FB_BasicDuplexAlt.st    v1.0    Language: IEC 61131-3 Structured Text
  Vendor-neutral. Standard library only (TON, R_TRIG, F_TRIG).
  License  : MIT (see LICENSE in the repository root)
  -----------------------------------------------------------------------------
  QUALIFIED-ENGINEER REVIEW REQUIRED. This is a free sample, simplified on
  purpose. It is a generic, educational starting reference only. It is not
  engineered for any specific site, equipment, or process. Review, adapt and
  test it before use on any live equipment or process. It is not a safety
  system and must not be used for safety-rated functions (emergency stops,
  safety relays, SIS). No warranty. All default values are examples only.
  -----------------------------------------------------------------------------
  What it does:
    1. Alternate lead pump on each call (swap when the call ends, never mid-run)
    2. Lag pump runs on the high-level call (LagCall)
    3. Fail-to-start / fail-to-run: no run feedback for Cfg_FailTime latches a
       fail for that pump and the other pump takes the call
  What it does NOT do (on purpose): lag delay, staggered starts, minimum off
  time, run-time alternation, over-temp or seal-fail handling, uncommanded-run
  detection, manual swap. Level logic (start/stop/lag setpoints and hysteresis)
  lives outside this block. It only sees LeadCall and LagCall.
 =============================================================================*)

FUNCTION_BLOCK FB_BasicDuplexAlt
VAR_INPUT
    LeadCall    : BOOL;           (* - | FALSE | Lead demand. Latched start-to-stop by your level logic *)
    LagCall     : BOOL;           (* - | FALSE | Lag demand (high level). Latched lag-start-to-stop *)
    P1_Ready    : BOOL;           (* - | FALSE | Pump 1 HOA in Auto AND overload/VFD healthy *)
    P2_Ready    : BOOL;           (* - | FALSE | Pump 2 HOA in Auto AND overload/VFD healthy *)
    P1_RunFbk   : BOOL;           (* - | FALSE | Pump 1 running (aux contact or VFD running) *)
    P2_RunFbk   : BOOL;           (* - | FALSE | Pump 2 running *)
    FaultReset  : BOOL;           (* - | FALSE | Clears latched pump fails (rising edge) *)
    Cfg_FailTime: TIME := T#10S;  (* s | n/a | Max time commanded with no run feedback *)
END_VAR
VAR_OUTPUT
    P1_RunCmd       : BOOL;       (* - | OFF | Pump 1 run command *)
    P2_RunCmd       : BOOL;       (* - | OFF | Pump 2 run command *)
    LeadPump        : INT;        (* 0-2 | 0 | Pump acting as lead (0 = none available) *)
    P1_Fail         : BOOL;       (* - | TRUE | Pump 1 failed to start / failed to run (latched) *)
    P2_Fail         : BOOL;       (* - | TRUE | Pump 2 failed to start / failed to run (latched) *)
    BothUnavailable : BOOL;       (* - | TRUE | No pump available. Wire to a critical alarm *)
END_VAR
VAR
    Lead            : INT := 1;   (* Stored lead for the next call. RETAIN recommended *)
    EffLead         : INT;
    Avail1, Avail2  : BOOL;
    Want1, Want2    : BOOL;
    tFail1, tFail2  : TON;
    rReset          : R_TRIG;
    fLeadCall       : F_TRIG;     (* End of call *)
END_VAR

fLeadCall(CLK := LeadCall);
rReset(CLK := FaultReset);

(* 1. Alternate on each call. When a call ends, the next lead is the pump that did NOT run this one.
      Never swaps mid-run. EffLead still holds last scan's result here. *)
IF fLeadCall.Q AND (EffLead <> 0) THEN
    Lead := 3 - EffLead;
END_IF;

(* 2. Fail-to-start / fail-to-run: pump commanded but no run feedback for Cfg_FailTime. Latched. *)
tFail1(IN := P1_RunCmd AND NOT P1_RunFbk, PT := Cfg_FailTime);
tFail2(IN := P2_RunCmd AND NOT P2_RunFbk, PT := Cfg_FailTime);
IF tFail1.Q THEN P1_Fail := TRUE; END_IF;
IF tFail2.Q THEN P2_Fail := TRUE; END_IF;
IF rReset.Q THEN
    P1_Fail := FALSE;
    P2_Fail := FALSE;
END_IF;

(* 3. A pump is available when it is ready (HOA in Auto, no overload) and not failed *)
Avail1 := P1_Ready AND NOT P1_Fail;
Avail2 := P2_Ready AND NOT P2_Fail;

(* 4. Pick the lead. Use the stored lead if it is available, otherwise the other pump.
      This is the fail-to-run swap: a failed lead drops out and the other pump takes the call. *)
IF Lead = 1 THEN
    IF Avail1 THEN EffLead := 1;
    ELSIF Avail2 THEN EffLead := 2;
    ELSE EffLead := 0;
    END_IF;
ELSE
    IF Avail2 THEN EffLead := 2;
    ELSIF Avail1 THEN EffLead := 1;
    ELSE EffLead := 0;
    END_IF;
END_IF;

(* 5. Demand. LeadCall runs the lead pump. LagCall (high level) also runs the other pump. *)
Want1 := FALSE;
Want2 := FALSE;
IF EffLead = 1 THEN
    Want1 := LeadCall OR LagCall;
    Want2 := LagCall;
ELSIF EffLead = 2 THEN
    Want2 := LeadCall OR LagCall;
    Want1 := LagCall;
END_IF;

(* 6. Outputs. Any pump that is not available is never commanded. *)
P1_RunCmd := Want1 AND Avail1;
P2_RunCmd := Want2 AND Avail2;
LeadPump := EffLead;
BothUnavailable := NOT Avail1 AND NOT Avail2;

END_FUNCTION_BLOCK
