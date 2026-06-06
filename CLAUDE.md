# CLAUDE.md — Electric Power Steering (EPS) MBSE Project

This repository is a **Model-Based Systems Engineering (MBSE) digital twin** of an
Electric Power Steering system, written entirely in **Sylang** (an ontology-based DSL
for MBSE). It is an ISO 26262 **ASIL-D** automotive example, structured along the
**Automotive SPICE (ASPICE)** process reference model.

It is one of a family of Sylang demo projects (automotive / aerospace / medical). The
companion automotive reference is the `AutoInverter` repository.

## How to read this project

The folders are numbered so the engineering flow reads top-to-bottom, and named with the
ASPICE process IDs:

| Folder | ASPICE | Contents |
|---|---|---|
| `EPSProductLine.ple` (root) | — | The product-line root (exactly one per project) |
| `01_PLE_ProductLine/` | — | Feature model (`.fml`), variants (`.vml`), generated config (`.vcf`) |
| `02_SYS.1_RequirementsElicitation/` | SYS.1 | OEM + regulatory stakeholder requirements, stakeholder use cases |
| `03_SYS.2_SystemRequirements/` | SYS.2 | System requirements (refine the OEM/regulatory reqs) |
| `04_SYS.3_SystemArchitecture/` | SYS.3 | Functions, system block, interfaces, use cases, state machine, spec |
| `05_FUSA_FunctionalSafety/` | ISO 26262 | Item, HARA, safety goals, mechanisms, system FMEA, FTAs, dashboard |
| `06_Subsystems/` | SYS.3 → SWE/HWE | Seven subsystems, each with its own `.blk/.req/.ifc/.flr` and an `SWE.*`/`HWE.*` split |
| `07_Verification/` | SYS.5 / SWE.6 | System, software, and safety-validation test suites |
| `08_MAN.3_ProjectManagement/` | MAN.3 | Agents and a brief sprint summary (snapshot — not maintained live) |
| `sylang-help/` | — | Sylang language reference (boilerplate) |

The seven subsystems are: **TorqueAngleSensor, Sensors, MotorControlUnit, SteeringMotor,
PowerSupply, Communication, MechanicalAssist**. Subsystems with both software and hardware
(TorqueAngleSensor, Sensors, MotorControlUnit, Communication) contain `SWE.1/SWE.2` and
`HWE.1/HWE.2` subfolders; hardware-only subsystems contain only `HWE.*`.

## Requirement layers and traceability

Four requirement layers, connected with the `ref` keyword for full bilateral traceability:

```
OEM + Regulatory (SYS.1, reqtype stakeholder/compliance)
        │  refinedfrom
        ▼
System requirements (SYS.2)  ──implements──►  System functions (SYS.3)
        │  refinedfrom                              │ allocatedto
        ▼                                           ▼
Subsystem requirements (06_Subsystems)        Subsystem blocks
        │  refinedfrom
        ▼
Software (SWE.1) + Hardware (HWE.1) requirements
        │  (verification)
        ▼
Test cases (SYS.5 / SWE.6) ── satisfies ──► requirements
```

The ISO 26262 chain runs in parallel: `EPSItem.itm` → `EPSHazards.haz` (HARA) →
`EPSSafetyGoals.sgl` → safety requirements (`meets ref safetygoal`) → `EPSSafetyMechanisms.sam`,
with `EPSSystemFMEA.flr` + subsystem FMEAs feeding the two fault trees
(`SelfSteering.fta`, `LossOfAssist.fta`). The safe state for every goal is **assist
removal with manual steering retained**.

## Sylang conventions (must follow)

- **2-space indentation, no tabs.** Indentation is significant.
- **One `hdef` per file**, and the `hdef` identifier **must equal the filename stem**.
- Every cross-file reference is `ref <type> <Name>` with a matching `use <type> <Name>`
  import at the top. Identifiers are globally unique across the project.
- Triple-quoted `"""..."""` for long/multi-line strings; single `"..."` for short atoms.
- `.vcf` is **generated** from a `.vml` (here, `EPS_Premium.vml`) — do not hand-edit.
- In a `.blk`, the only nested `def` is `def characteristic`; signals/operations live in `.ifc`.
- Safety levels use the ISO 26262 enum `ASIL-A|ASIL-B|ASIL-C|ASIL-D|QM` (Sylang also
  supports `SIL-1..4`, used by the aerospace/medical sibling projects).

See `sylang-help/SYLANG_COMPLETE_REFERENCE.md` for the full language reference.

## Validating the model

From a checkout of `sylang-core`:

```
node packages/cli/dist/cli.js parse  .   # symbol counts (parse check)
node packages/cli/dist/cli.js trace  .   # traceability
```

In Sylang Studio, open the folder and use the coverage / traceability views.
