# Electric Power Steering (EPS) — Sylang MBSE Digital Twin

A complete **Model-Based Systems Engineering** model of an automotive **Electric Power
Steering** system, authored in [Sylang](https://github.com/balaji-embedcentrum/sylang).
It demonstrates a full **ISO 26262 ASIL-D** safety case and **ASPICE**-aligned work
products — from OEM stakeholder requirements down to software/hardware requirements and
verification — all cross-referenced into one connected digital twin.

This is part of a family of Sylang demo projects spanning **automotive, aerospace, and
medical** domains.

## What's modeled

- **Product line** with three variants — Standard (column-assist, 12V), Premium
  (rack-assist, 48V, comfort + cybersecurity), Commercial (high-force rack-assist).
- **Stakeholder layer (SYS.1)** — OEM and regulatory requirements (UN R79, FMVSS 126,
  ISO 26262, ISO 21434, CISPR 25).
- **System layer (SYS.2/SYS.3)** — system requirements, functions, the system block,
  interfaces, operational states, and use cases.
- **Functional safety (ISO 26262)** — item definition, HARA, five safety goals, safety
  mechanisms (E-Gas 3-level monitoring concept), system FMEA, and fault trees for
  self-steering and loss-of-assist.
- **Seven subsystems** — TorqueAngleSensor, Sensors, MotorControlUnit, SteeringMotor,
  PowerSupply, Communication, MechanicalAssist — each with a software/hardware split
  where applicable.
- **Verification** — system qualification, software qualification, and safety-validation
  test suites.

## Structure

The repository is organized by ASPICE process (`01_PLE_…`, `02_SYS.1_…`, … `08_MAN.3_…`).
See [CLAUDE.md](CLAUDE.md) for the full folder map, the requirement-traceability flow,
and the Sylang authoring conventions.

## Key safety concept

The steering column is always mechanically connected, so the **safe state is removal of
assist** (motor de-energized, active short-circuit / freewheel) with manual steering
retained. The dominant hazard is therefore **unintended (self-) steering**, addressed by
an independent assist-torque monitor and a hardware safe-state path within a 50 ms FTTI.

## Tooling

Open the folder in **Sylang Studio**, or validate from the `sylang-core` CLI:

```
node packages/cli/dist/cli.js parse .
```

## License

Demonstration content for the Sylang MBSE toolchain.
