use functionset EPSSystemFunctions
use block MCU_ControlSoftware

hdef functionset MCU_ControlFunctions
  name "Steering ECU Software Functions (SWE.2)"
  description """
    Software-level functional decomposition of the steering ECU control software. These
    functions decompose the system FOC, monitor, and fault-management functions into
    software units allocated to the control-software block.
    """
  owner "ECU Software Team"
  safetylevel ASIL-D
  tags "MCU", "software-functions", "SWE.2"

  def function CurrentControlLoop
    name "d/q Current Control Loop"
    description "Park/Clarke transforms and d/q current PI regulators"
    owner "ECU Software Team"
    level module
    safetylevel ASIL-D
    functiontype function
    decomposedfrom ref function FieldOrientedControl
    allocatedto ref block MCU_ControlSoftware

  def function SVPWMModulator
    name "SVPWM Modulator"
    description "Space-vector PWM duty computation with dead-time insertion"
    owner "ECU Software Team"
    level module
    safetylevel ASIL-D
    functiontype function
    decomposedfrom ref function FieldOrientedControl
    allocatedto ref block MCU_ControlSoftware

  def function TorqueEnvelopeMonitor
    name "Torque Envelope Monitor"
    description "Level-2 independent check of assist torque against the safe envelope"
    owner "ECU Software Team"
    level module
    safetylevel ASIL-D
    functiontype function
    decomposedfrom ref function AssistTorqueMonitor
    allocatedto ref block MCU_ControlSoftware

  def function FaultDebouncer
    name "Fault Debouncer and Classifier"
    description "Debounce, classify, and dispatch fault responses; service the watchdog"
    owner "ECU Software Team"
    level module
    safetylevel ASIL-D
    functiontype function
    decomposedfrom ref function FaultManagement
    allocatedto ref block MCU_ControlSoftware
