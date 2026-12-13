# Klaw Controls: Wastewater PLC Free Samples

Klaw Controls makes practical, vendor-neutral templates for wastewater treatment plants and collection-system lift stations: IEC 61131-3 Structured Text logic, engineering documents, and (in the Integrator tier) clean-room Studio 5000, TIA Portal and CODESYS/PLCopen source files.

## What's in this free sample repo

| Path | Contents |
|---|---|
| `docs/Duplex-Lift-Station-Commissioning-Checklist.pdf` | Duplex Lift Station Commissioning Checklist (PDF) |
| `docs/Duplex-Lift-Station-Commissioning-Checklist.docx` | Same checklist, editable Word version |

The checklist covers a duplex lift station startup in order:

0. Safety and permits
1. Documents and backups
2. Pre-power inspection
3. Power-up and controller
4. I/O checkout (point-to-point)
5. Setpoints recorded (including the check that stop < lead start < lag start < high alarm)
6. Dry functional test (Hand, alternation, lead unavailable, fail-to-start, fail-to-run, anti-short-cycle, both pumps unavailable)
7. Backup float operation
8. Alarm tests (HMI, beacon/horn, SCADA/dialer, latch/reset)
9. Wet test with water
10. Telemetry / SCADA
11. Power failure and restart
12. Handover, punch list and sign-off

## Duplex pump alternation: what the logic has to handle

The full pack includes `FB_DuplexAlternation`, a two-pump lift station alternation block. It is a paid (Pro tier) item, so its source is not included here. These are the edge cases it is written around, and they are worth checking in any duplex station logic:

- Alternation only at the end of a pump-down cycle, never mid-run
- Alternation every cycle, or after a lead run-time limit
- An unavailable lead is bypassed and the other pump becomes lead
- Latched fail-to-start and fail-to-run detection from run feedback
- Over-temperature latched in the PLC even if the motor thermal self-resets
- Minimum off time and staggered starts, including after power restoration
- Uncommanded-run detection and a both-pumps-unavailable critical alarm

The commissioning checklist in this repo includes the field tests for most of these (section 6, Dry functional test).

## Links

- Free Duplex Lift Station Commissioning Checklist on Gumroad: https://klawcontrols.gumroad.com/l/ajnbwq
- Full 3-tier pack (Starter $29 / Pro $49 / Integrator $89): https://klawcontrols.gumroad.com/l/npqeoq
- Klaw Controls storefront: https://klawcontrols.gumroad.com/

## Disclaimer

> **Qualified-engineer review required.** These materials are generic, educational starting references. They are not engineered for any specific site, equipment, or process. They must be reviewed, adapted, and tested by a qualified control systems engineer before use on any live equipment or process. They are not a safety system and must not be used for safety-rated functions (emergency stops, safety relays, SIS). They do not replace applicable codes, standards, permits, manufacturer instructions, or site safety procedures. All default values are illustrative examples only.
>
> Platform source files (`.L5X`, `.scl`, `.xml`) in the paid Integrator tier are clean-room, importable source files. They must be imported, compiled, verified and tested by a qualified engineer in the target IDE.
>
> Independent work: not affiliated with, endorsed by, or derived from any employer, client, utility, municipality, or specific treatment facility.

## License

The free sample files in this repository are released under the MIT License. See [LICENSE](LICENSE).
