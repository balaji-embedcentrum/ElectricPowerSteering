use requirementset EPSSystemRequirements
use safetygoalset EPSSafetyGoals

hdef testset SafetyValidationTests
  name "EPS Safety Validation Tests"
  description """
    Safety validation test cases that validate the EPS safety goals at the vehicle/HIL
    level (ISO 26262 Part 4 verification of the technical safety concept). Each case
    meets a safety goal and satisfies the associated safety requirement.
    """
  owner "Functional Safety Validation"
  safetylevel ASIL-D
  level system
  tags "safety-validation", "ISO-26262", "FTTI", "VIL"

  def testcase TC_SAFE_001
    name "SG-01 Validation — No Self-Steering"
    description "Fault-injection campaign validating that no single fault produces unintended steering and safe state is reached within FTTI."
    owner "Functional Safety Validation"
    method VIL
    level system
    safetylevel ASIL-D
    setup """Vehicle-in-the-loop with comprehensive single-fault injection list."""
    steps """1. Inject each fault from the FMEA list. 2. Measure unintended torque and safe-state timing."""
    expected """No unintended torque > 1 Nm; safe state within 50 ms for all faults."""
    passcriteria """100% of single faults handled within FTTI."""
    testresult notrun
    satisfies ref requirement SYS_REQ_005
    meets ref safetygoal SG01_PreventSelfSteering
    derivedfrom ref requirement SYS_REQ_005

  def testcase TC_SAFE_002
    name "SG-02/SG-05 Validation — Manual Steering Always Available"
    description "Validate manual steerability and back-drivability across all loss-of-assist and lock scenarios."
    owner "Functional Safety Validation"
    method VIL
    level system
    safetylevel ASIL-D
    setup """VIL with assist removed under each loss-of-assist and mechanism-fault scenario."""
    steps """1. Trigger each scenario. 2. Verify column remains steerable within effort limits."""
    expected """Steering always available; no lock; bounded manual effort."""
    passcriteria """Manual steerability retained in 100% of scenarios."""
    testresult notrun
    satisfies ref requirement SYS_REQ_007
    meets ref safetygoal SG02_MaintainManualSteering
    meets ref safetygoal SG05_PreventSteeringLock
    derivedfrom ref requirement SYS_REQ_007

  def testcase TC_SAFE_003
    name "SG-03/SG-04 Validation — Direction and Torque Bound"
    description "Validate reversed-assist detection and assist-torque envelope limiting."
    owner "Functional Safety Validation"
    method HIL
    level system
    safetylevel ASIL-D
    setup """HIL with reversed-sign and over-assist fault injection."""
    steps """1. Inject reversed-assist faults. 2. Inject over-assist faults. 3. Measure response."""
    expected """Reversed and excessive assist detected and removed within 50 ms."""
    passcriteria """All direction/envelope violations handled within FTTI."""
    testresult notrun
    satisfies ref requirement SYS_REQ_008
    satisfies ref requirement SYS_REQ_009
    meets ref safetygoal SG03_PreventReversedAssist
    meets ref safetygoal SG04_LimitAssistTorque
    derivedfrom ref requirement SYS_REQ_008
