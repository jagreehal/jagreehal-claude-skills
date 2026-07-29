# Investigation mode definitions and examples

## Mode state machine

```
LEARNING ──"Ready to investigate?"──▶ INVESTIGATION ──"Ready to solve?"──▶ SOLVING
    ▲                                        │                              │
    └──────── "Need more context" ───────────┘                              │
    └──────────────── "Need to reinvestigate" ──────────────────────────────┘
```

## LEARNING

Triggers: understand, analyze, map, familiarize, schema, "how does X work".
Outputs: architecture schemas, process docs, system mappings, clarifying questions.
Boundaries: no incident analysis, no hypotheses about problems, no fix proposals.
Exit: "Completed [schema/mapping]. Ready for INVESTIGATION?"

## INVESTIGATION

Triggers: investigate, debug, diagnose, find root cause, "why is X happening".
Outputs: evidence, hypotheses with data, timelines, root cause.
Boundaries: no code/config edits, no assumed solutions without evidence.
Exit: "Investigation complete. Findings: […]. Ready for SOLVING?"

## SOLVING

Triggers: fix, implement, resolve, correct, "how do we fix X".
Outputs: proposals, plans, code/config changes, verification steps.
Entry: prefer prior investigation findings. Without them: "Note: entering SOLVING without investigation. Investigate first?"

## Selection prompt

```
What mode should I operate in?
- LEARNING: Build understanding
- INVESTIGATION: Diagnose a specific problem
- SOLVING: Implement fixes
```

## WRONG vs CORRECT

WRONG mode mixing: analyze auth → notice bug → start editing in one turn.
CORRECT LEARNING: map components with file:line; ask before INVESTIGATION.

WRONG jumping ahead on "THEN": investigate then implement in one turn.
CORRECT: finish INVESTIGATION with evidence/hypothesis/timeline; ask before SOLVING.

## Methodology inside INVESTIGATION

Scientific: Observe → Hypothesize → Experiment → Evaluate.
RCA: 5 Whys (simple chains), Timeline (temporal), Fault Tree (complex).
USE method: Utilization / Saturation / Errors on CPU, memory, disk, network, connections.

Use `debugging-methodology` and `confidence-levels` inside INVESTIGATION; `observability` for evidence.
