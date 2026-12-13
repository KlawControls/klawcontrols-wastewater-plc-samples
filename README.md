# Klaw Controls: Wastewater PLC Free Samples

A small set of free, practical starting points for wastewater lift station controls, written by Klaw Controls, a 15-year NYS Grade 4A wastewater operator.

There are two things in here:

1. A **duplex lift station commissioning checklist** (PDF and editable Word).
2. A **basic duplex pump alternation block** in Structured Text, PLCopen XML and a Studio 5000 Add-On Instruction.

## Who this is for

- Operators and techs who are moving into controls work and want to see how simple duplex alternation is put together.
- Programmers and integrators who want a clean starting point or a commissioning checklist they can hand to a crew.
- Anyone who wants a short, readable example to compare against their own station logic.

It is a sample. It is not a finished station program.

## Files

| Path | What it is |
|---|---|
| `samples/basic-duplex-alternation/FB_BasicDuplexAlt.st` | IEC 61131-3 Structured Text function block |
| `samples/basic-duplex-alternation/FB_BasicDuplexAlt.plcopen.xml` | Same block as a PLCopen TC6 XML v2.01 export |
| `samples/basic-duplex-alternation/FB_BasicDuplexAlt_AOI.L5X` | Same logic as a Studio 5000 Add-On Instruction |
| `samples/basic-duplex-alternation/TAGS-AND-IO.md` | Tag list, I/O table, bench checks |
| `docs/Duplex-Lift-Station-Commissioning-Checklist.pdf` | Commissioning checklist, PDF |
| `docs/Duplex-Lift-Station-Commissioning-Checklist.docx` | Same checklist, editable Word version |
| `LICENSE` | MIT |

## What the alternation block does

Two pumps, one wet well. Your level logic decides when to call for pumping. This block decides which pump runs.

- **Alternates every call.** When a call ends, the other pump leads next time. It never swaps while a pump is running.
- **Lag on high level.** If `LagCall` comes on, the second pump runs with the lead.
- **Swaps on fail-to-run.** If a pump is commanded and run feedback does not show up for `Cfg_FailTime` (10 s by default), or drops out while running, that pump latches failed and the other pump takes the call. A reset clears it.
- **Flags both pumps out.** `BothUnavailable` goes true when neither pump can run in Auto.

It is simple on purpose. There is no lag delay, no staggered starts, no minimum off time, no run-time alternation, no over-temperature or seal-fail handling, and no uncommanded-run check. Level start/stop setpoints and hysteresis are not in this block either. They come in as `LeadCall` and `LagCall` from your own level logic.

See `samples/basic-duplex-alternation/TAGS-AND-IO.md` for the tag list and bench checks.

## How to import

### CODESYS and other PLCopen XML tools
1. Open a CODESYS V3.5 project.
2. Project > Import PLCopenXML, choose `FB_BasicDuplexAlt.plcopen.xml`, select the POU, OK.
3. Make sure the Standard library is referenced (it uses TON, R_TRIG, F_TRIG).
4. Create an instance in a program, wire the inputs and outputs, and build.

TwinCAT 3 and other CODESYS-based IDEs can usually read the same file. Menu names differ, so check yours.

### Studio 5000 Logix Designer
1. In the Controller Organizer, right-click Assets > Add-On Instructions > Import Add-On Instruction.
2. Pick `FB_BasicDuplexAlt_AOI.L5X`.
3. Create a tag of type `FB_BasicDuplexAlt` (for example `LS01_ALT`) and call it from a routine. The instruction shows its parameters after import. Check the order it shows before you wire anything.
4. Verify the controller and fix anything your firmware flags.

Timers in the AOI are in milliseconds (`Cfg_FailTime` is a DINT, 10000 by default). The file is exported as v33. It has not been opened in every version, so confirm in yours.

### Siemens TIA Portal and other platforms
There is no SCL file in this repo. The `.st` file is plain IEC Structured Text, so you can port it by hand. Timers become your platform's on-delay timers, and `Lead` should be retentive so a power cycle does not reset the rotation.

## Checklist

The commissioning checklist walks a duplex lift station startup in order, from safety and permits through I/O checkout, setpoints, dry and wet tests, alarm tests, power failure and restart, and sign-off. Use it with your own site procedures.

Free download page: https://klawcontrols.gumroad.com/l/ajnbwq

## Limitations

- This is a sample. It is simplified on purpose.
- I checked the logic against a scan-by-scan model. I have not run it on PLC hardware, and I have not opened the XML or L5X in every IDE and firmware version. Import, build and test it in yours.
- Verify everything before field use. Default values are examples. Check wiring conventions, fail-safe states and timing against your own station.
- It is not a safety system. Do not use it for emergency stops, safety relays or anything safety-rated.
- No warranty of any kind. You are responsible for what you run on your equipment.

## More

The full pack is at https://klawcontrols.gumroad.com/l/npqeoq.

## Disclaimer

> **Qualified-engineer review required.** These materials are generic, educational starting references. They are not engineered for any specific site, equipment, or process. They must be reviewed, adapted, and tested by a qualified control systems engineer before use on any live equipment or process. They are not a safety system and must not be used for safety-rated functions (emergency stops, safety relays, SIS). They do not replace applicable codes, standards, permits, manufacturer instructions, or site safety procedures. All default values are illustrative examples only.
>
> Independent work: not affiliated with, endorsed by, or derived from any employer, client, utility, municipality, or specific treatment facility.

## License

The files in this repository are released under the MIT License. See [LICENSE](LICENSE).
