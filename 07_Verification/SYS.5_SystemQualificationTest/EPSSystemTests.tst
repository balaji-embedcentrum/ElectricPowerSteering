use requirementset EPSSystemRequirements
use safetygoalset EPSSafetyGoals

hdef testset EPSSystemTests
  name "EPS System Qualification Tests"
  description """
    System-level qualification and safety test cases for the EPS (ASPICE SYS.5). Each
    test case satisfies one or more system requirements; safety-critical cases also
    verify the relevant safety goal. Methods span HIL, SIL, and vehicle-in-the-loop.
    """
  owner "Test Engineering"
  safetylevel ASIL-D
  level system
  tags "verification", "SYS.5", "HIL", "ASIL-D"

  def testcase TC_SYS_001
    name "Unintended / Reversed Torque Detection"
    description "Inject control/PWM faults producing uncommanded or reversed torque; verify the monitor detects and safe state is reached within FTTI."
    owner "Safety Test"
    method HIL
    level system
    safetylevel ASIL-D
    setup """EPS on HIL rig with motor dyno load and fault-injection on the control path."""
    steps """
      1. Command zero assist; confirm steady state.
      2. Inject torque-runaway fault in the control output.
      3. Measure time from injection to motor de-energized.
      4. Repeat with inverted (reversed) torque fault.
    """
    expected """Assist torque held < 1 Nm; safe state reached within 50 ms in all trials."""
    passcriteria """Detection + safe state <= 50 ms across 20 trials; no false trips in 30-min nominal run."""
    testresult notrun
    satisfies ref requirement SYS_REQ_005
    satisfies ref requirement SYS_REQ_008
    derivedfrom ref requirement SYS_REQ_005

  def testcase TC_SYS_002
    name "Redundant Sensing and Plausibility"
    description "Inject single-channel torque/angle and resolver faults; verify cross-check detection and safe response."
    owner "Safety Test"
    method HIL
    level system
    safetylevel ASIL-D
    setup """HIL rig with dual torque/angle sensor emulation and resolver fault injection."""
    steps """
      1. Drive nominal steering profile.
      2. Corrupt channel A torque; verify mismatch detected.
      3. Inject resolver fault; verify detection.
    """
    expected """Single-channel faults detected and reported; assist limited or removed safely."""
    passcriteria """100% detection of injected single-channel faults; correct safe response."""
    testresult notrun
    satisfies ref requirement SYS_REQ_010
    derivedfrom ref requirement SYS_REQ_010

  def testcase TC_SYS_003
    name "Watchdog and Memory Integrity"
    description "Stall the application task and corrupt safety memory; verify watchdog/ECC trigger safe state."
    owner "Safety Test"
    method HIL
    level system
    safetylevel ASIL-D
    setup """HIL rig with debug hooks to stall tasks and inject memory faults."""
    steps """
      1. Force application task hang; verify watchdog fires.
      2. Inject ECC-correctable and uncorrectable faults.
    """
    expected """Watchdog forces safe state; ECC corrects single-bit, safe-states on double-bit."""
    passcriteria """Safe state on hang within 30 ms; correct ECC behavior."""
    testresult notrun
    satisfies ref requirement SYS_REQ_006
    derivedfrom ref requirement SYS_REQ_006

  def testcase TC_SYS_004
    name "Safe State Transition and Manual Steering"
    description "Verify assist removal timing and that the column remains mechanically steerable after safe state."
    owner "Safety Test"
    method HIL
    level system
    safetylevel ASIL-D
    setup """HIL rig with steering-column torque measurement and motor de-energization capture."""
    steps """
      1. Trigger a confirmed safety fault.
      2. Capture time to motor de-energized / active short-circuit.
      3. Apply manual steering torque; measure column movement.
    """
    expected """Assist removed within FTTI; column freely steerable with bounded effort."""
    passcriteria """Safe state <= 50 ms; manual steering effort within spec; no column lock."""
    testresult notrun
    satisfies ref requirement SYS_REQ_006
    satisfies ref requirement SYS_REQ_007
    meets ref safetygoal SG02_MaintainManualSteering
    derivedfrom ref requirement SYS_REQ_007

  def testcase TC_SYS_005
    name "Motor Over-Current Protection"
    description "Inject motor phase over-current; verify hardware trip disables the power stage within 100 us."
    owner "Power Electronics Test"
    method HIL
    level system
    safetylevel ASIL-D
    setup """Power-stage test bench with phase over-current injection and oscilloscope capture."""
    steps """
      1. Drive nominal phase current.
      2. Inject over-current above trip threshold.
      3. Capture time to gate disable.
    """
    expected """Power stage disabled within 100 us of threshold crossing."""
    passcriteria """Trip latency <= 100 us across 20 trials."""
    testresult notrun
    satisfies ref requirement SYS_REQ_011
    derivedfrom ref requirement SYS_REQ_011

  def testcase TC_SYS_006
    name "Supply Voltage Protection"
    description "Sweep supply voltage across under/over-voltage limits; verify safe behavior per LV 124."
    owner "Power Electronics Test"
    method HIL
    level system
    safetylevel ASIL-C
    setup """Programmable supply with LV 124 profiles."""
    steps """
      1. Apply under-voltage profile; verify controlled assist reduction/safe state.
      2. Apply over-voltage/load-dump; verify protection.
    """
    expected """Controlled behavior at limits; no unsafe assist; recovery on return to range."""
    passcriteria """Compliant behavior across LV 124 profiles."""
    testresult notrun
    satisfies ref requirement SYS_REQ_013
    derivedfrom ref requirement SYS_REQ_013

  def testcase TC_SYS_007
    name "Mechanical Back-Drivability (No Steering Lock)"
    description "With motor de-energized, verify the assist mechanism back-drives and does not lock the column."
    owner "Mechanical Test"
    method manual
    level system
    safetylevel ASIL-D
    setup """Steering rig with the assist motor de-energized and column torque measurement."""
    steps """
      1. De-energize the motor (safe state).
      2. Apply steering input; measure back-drive torque.
    """
    expected """Column back-drives within the specified effort; no lock or excessive resistance."""
    passcriteria """Back-drive effort within spec; no lock condition."""
    testresult notrun
    satisfies ref requirement SYS_REQ_007
    meets ref safetygoal SG05_PreventSteeringLock
    derivedfrom ref requirement SYS_REQ_007

  def testcase TC_SYS_008
    name "CAN-FD Communication and Bus-Off Recovery"
    description "Verify CAN-FD timing per the communication matrix and graceful behavior on bus-off."
    owner "Communication Test"
    method HIL
    level system
    safetylevel ASIL-B
    setup """CAN-FD bus analyzer and fault-injection on the bus."""
    steps """
      1. Verify cyclic message timing and content.
      2. Force bus-off; verify recovery and safe assist handling.
    """
    expected """Timing within budget; controlled assist behavior and recovery on bus-off."""
    passcriteria """Conformance to the communication matrix; correct bus-off handling."""
    testresult notrun
    satisfies ref requirement SYS_REQ_015
    derivedfrom ref requirement SYS_REQ_015

  def testcase TC_SYS_009
    name "Assist Torque Accuracy"
    description "Measure delivered assist vs commanded torque across the operating range."
    owner "Control Test"
    method HIL
    level system
    safetylevel ASIL-B
    setup """Steering dyno with calibrated torque transducer."""
    steps """
      1. Command 25/50/100% rated assist.
      2. Measure delivered torque.
    """
    expected """Delivered torque within +/-5% of command."""
    passcriteria """Accuracy <= 5% at all setpoints."""
    testresult notrun
    satisfies ref requirement SYS_REQ_003
    derivedfrom ref requirement SYS_REQ_003

  def testcase TC_SYS_010
    name "Speed-Adaptive Assist Curve"
    description "Verify assist gain follows the OEM feel map across vehicle speed."
    owner "Control Test"
    method VIL
    level system
    safetylevel ASIL-B
    setup """Vehicle-in-the-loop with simulated speed."""
    steps """
      1. Sweep simulated vehicle speed 0..160 km/h.
      2. Measure assist gain at each point.
    """
    expected """Assist gain matches the OEM feel map within tolerance."""
    passcriteria """Deviation within tolerance at 0/50/100/150 km/h."""
    testresult notrun
    satisfies ref requirement SYS_REQ_002
    derivedfrom ref requirement SYS_REQ_002

  def testcase TC_SYS_011
    name "ADAS Overlay Execution and Limiting"
    description "Verify ADAS overlay requests are executed within authority and out-of-bounds requests rejected."
    owner "ADAS Integration Test"
    method HIL
    level system
    safetylevel ASIL-D
    setup """HIL rig with simulated ADAS overlay requests."""
    steps """
      1. Issue valid overlay requests; verify execution.
      2. Issue out-of-bounds requests; verify rejection/limiting.
    """
    expected """Valid overlays executed accurately; out-of-bounds rejected and limited."""
    passcriteria """Correct execution and limiting across the test matrix."""
    testresult notrun
    satisfies ref requirement SYS_REQ_014
    meets ref safetygoal SG04_LimitAssistTorque
    derivedfrom ref requirement SYS_REQ_014
