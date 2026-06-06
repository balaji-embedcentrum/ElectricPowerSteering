use requirementset MCU_SoftwareReqs

hdef testset MCU_SoftwareTests
  name "Steering ECU Software Qualification Tests"
  description """
    Software qualification test cases (ASPICE SWE.6) for the steering ECU control
    software. Each case satisfies a software requirement and runs in SIL/PIL.
    """
  owner "ECU Software Test"
  safetylevel ASIL-D
  level module
  tags "verification", "SWE.6", "SIL", "PIL"

  def testcase TC_SW_001
    name "Current Loop Numerical Accuracy"
    description "Verify Park/Clarke + PI current-loop math against reference vectors in SIL."
    owner "ECU Software Test"
    method SIL
    level module
    safetylevel ASIL-D
    setup """SIL harness with reference vector set for the current loop."""
    steps """1. Feed reference d/q inputs. 2. Compare outputs to golden values."""
    expected """Outputs match references within numerical tolerance."""
    passcriteria """Max error within tolerance over the full vector set."""
    testresult notrun
    satisfies ref requirement MCU_SWREQ_001
    derivedfrom ref requirement MCU_SWREQ_001

  def testcase TC_SW_002
    name "SVPWM Duty and Dead-Time"
    description "Verify SVPWM duty computation and dead-time insertion."
    owner "ECU Software Test"
    method PIL
    level module
    safetylevel ASIL-D
    setup """PIL on target with oscilloscope on PWM outputs."""
    steps """1. Command modulation indices. 2. Capture PWM and dead-time."""
    expected """Correct duties; dead-time within spec at all operating points."""
    passcriteria """Dead-time and duty within tolerance."""
    testresult notrun
    satisfies ref requirement MCU_SWREQ_002
    derivedfrom ref requirement MCU_SWREQ_002

  def testcase TC_SW_003
    name "Monitor Partition Freedom-From-Interference"
    description "Verify the level-2 monitor partition is isolated from the application partition."
    owner "ECU Software Test"
    method PIL
    level module
    safetylevel ASIL-D
    setup """PIL with memory-protection enabled and fault injection into the application partition."""
    steps """1. Corrupt application memory. 2. Verify monitor partition integrity and detection."""
    expected """Monitor unaffected; violation detected and safe state requested."""
    passcriteria """No cross-partition corruption; detection within budget."""
    testresult notrun
    satisfies ref requirement MCU_SWREQ_003
    derivedfrom ref requirement MCU_SWREQ_003

  def testcase TC_SW_004
    name "Fault Debounce and Classification"
    description "Verify fault debouncing avoids false trips while meeting the FTTI for real faults."
    owner "ECU Software Test"
    method SIL
    level module
    safetylevel ASIL-D
    setup """SIL with fault catalogue stimulus."""
    steps """1. Apply transient and persistent faults. 2. Verify classification and timing."""
    expected """Transients filtered; persistent faults classified and dispatched within budget."""
    passcriteria """No false trips; FTTI met for persistent faults."""
    testresult notrun
    satisfies ref requirement MCU_SWREQ_004
    derivedfrom ref requirement MCU_SWREQ_004
