use featureset EPSFeatures
use configset EPSFeatures_Config
use interfaceset EPSSystemInterfaces
use block TorqueAngleSensor
use block Sensors
use block MotorControlUnit
use block SteeringMotor
use block PowerSupply
use block Communication
use block MechanicalAssist

hdef functionset EPSSystemFunctions
  name """Electric Power Steering System Functions"""
  description """
    System-level functional decomposition of the EPS. Defines torque/angle sensing,
    assist torque computation, field-oriented motor control, speed-adaptive assist,
    comfort functions, the independent safety monitor, fault management, and the
    safe-state transition. Each function is allocated to a subsystem block, traced
    to features, and wired to interface signals/operations.
  """
  owner """System Architecture Team"""
  safetylevel ASIL-D
  tags "EPS", "system-functions", "FOC", "safety", "assist"

  def function TorqueSensorProcessing
    name """Driver Torque and Angle Processing"""
    description """
      Reads the dual-redundant torque/angle sensor, performs cross-channel
      plausibility checking, filtering, and offset compensation, and provides the
      validated driver torque and steering angle used by the assist computation.
    """
    owner """Sensing Team"""
    level system
    safetylevel ASIL-D
    functiontype function
    needs ref signal SteeringAngle
    provides ref signal DriverTorque
    provides ref signal SteeringAngleValidated
    enables ref feature TorqueAngleSensing
    allocatedto ref block TorqueAngleSensor

  def function MotorPositionSensing
    name """Motor Rotor Position Sensing"""
    description """
      Acquires rotor electrical angle from the resolver/encoder and derives motor
      speed for the field-oriented control loop and field weakening.
    """
    owner """Sensing Team"""
    level system
    safetylevel ASIL-D
    functiontype function
    provides ref signal RotorPosition
    provides ref signal MotorSpeed
    enables ref feature FieldOrientedControl
    allocatedto ref block Sensors

  def function PhaseCurrentSensing
    name """Phase Current Sensing"""
    description """
      Measures the motor phase currents via shunt/Hall sensors for the inner FOC
      current loop and for over-current protection.
    """
    owner """Sensing Team"""
    level system
    safetylevel ASIL-D
    functiontype function
    provides ref signal PhaseCurrentA
    provides ref signal PhaseCurrentB
    provides ref signal PhaseCurrentC
    enables ref feature FieldOrientedControl
    allocatedto ref block Sensors

  def function AssistTorqueControl
    name """Assist Torque Control"""
    description """
      Core assist law. Computes the assist torque command from validated driver
      torque, steering angle, and vehicle speed, then arbitrates with comfort and
      ADAS overlay requests within authority limits. Decomposes into the FOC and
      speed-adaptive functions.
    """
    owner """Control Systems Team"""
    level system
    safetylevel ASIL-D
    functiontype solution
    needs ref signal DriverTorque
    needs ref signal SteeringAngleValidated
    needs ref signal VehicleSpeed
    provides ref operation AssistControlOp
    provides ref signal AssistTorqueCommand
    enables ref feature AssistMotorControl
    allocatedto ref block MotorControlUnit
    decomposesto ref function FieldOrientedControl
    decomposesto ref function SpeedAdaptiveAssist

  def function FieldOrientedControl
    name """Field-Oriented Motor Control"""
    description """
      Inner motor control: Park/Clarke transforms, d/q current PI regulators, and
      space-vector PWM generation that realizes the commanded assist torque on the
      PMSM assist motor with dead-time insertion.
    """
    owner """Control Systems Team"""
    level system
    safetylevel ASIL-D
    functiontype function
    needs ref signal AssistTorqueCommand
    needs ref signal RotorPosition
    needs ref signal PhaseCurrentA
    needs ref signal PhaseCurrentB
    needs ref signal PhaseCurrentC
    provides ref operation MotorDriveOp
    provides ref signal PWMOutputs
    enables ref feature FieldOrientedControl
    allocatedto ref block MotorControlUnit
    decomposedfrom ref function AssistTorqueControl

  def function SpeedAdaptiveAssist
    name """Speed-Adaptive Assist Shaping"""
    description """
      Scales the assist gain curve by vehicle speed — high assist at parking speed,
      tapering to reduced assist at highway speed — and applies the OEM steering-feel
      shaping.
    """
    owner """Control Systems Team"""
    level system
    safetylevel ASIL-B
    functiontype function
    needs ref signal VehicleSpeed
    provides ref signal AssistTorqueCommand
    enables ref feature SpeedAdaptiveAssist
    allocatedto ref block MotorControlUnit
    decomposedfrom ref function AssistTorqueControl

  def function ReturnToCenterControl
    name """Active Return-to-Center"""
    description """
      Closed-loop steering-wheel return-to-center control after a turn, compensating
      for system friction to deliver a natural on-center feel.
    """
    owner """Control Systems Team"""
    level system
    safetylevel QM
    functiontype function
    needs ref signal SteeringAngleValidated
    provides ref signal AssistTorqueCommand
    enables ref feature ReturnToCenter
    allocatedto ref block MotorControlUnit
    when ref config c_ReturnToCenter

  def function ActiveDampingControl
    name """Active Damping"""
    description """
      Velocity-proportional damping torque that suppresses steering oscillation and
      nibble for improved stability and comfort.
    """
    owner """Control Systems Team"""
    level system
    safetylevel QM
    functiontype function
    needs ref signal MotorSpeed
    provides ref signal AssistTorqueCommand
    enables ref feature ActiveDamping
    allocatedto ref block MotorControlUnit
    when ref config c_ActiveDamping

  def function ADASInterfaceControl
    name """ADAS Steering Interface Control"""
    description """
      Receives steering angle/torque overlay requests from the ADAS domain, validates
      them against authority and rate limits, and injects them into the assist law.
    """
    owner """Control Systems Team"""
    level system
    safetylevel ASIL-D
    functiontype function
    needs ref signal ADASRequest
    provides ref operation ADASInterfaceOp
    enables ref feature AssistMotorControl
    allocatedto ref block MotorControlUnit

  def function AssistTorqueMonitor
    name """Independent Assist Torque Monitor"""
    description """
      Independent monitoring channel (E-Gas style level-2 monitor) that verifies the
      actual assist torque against a safe envelope derived from driver torque and
      speed, and requests safe state on violation to prevent self-steering.
    """
    owner """Safety Team"""
    level system
    safetylevel ASIL-D
    functiontype function
    needs ref signal AssistTorqueCommand
    needs ref signal AssistTorqueActual
    needs ref signal DriverTorque
    provides ref operation SafetyShutdown
    detects ref failuremode FM_MCU_TorqueRunaway
    enables ref feature TorqueMonitor
    allocatedto ref block MotorControlUnit

  def function FaultManagement
    name """Central Fault Management"""
    description """
      Aggregates faults from all monitoring functions, classifies them by severity,
      debounces, logs DTCs, and coordinates the response (derating, warning, or safe
      state) within the fault tolerant time interval.
    """
    owner """Safety Team"""
    level system
    safetylevel ASIL-D
    functiontype function
    needs ref signal FaultStatus
    provides ref signal EPSStatus
    detects ref failuremode FM_TAS_ChannelMismatch
    detects ref failuremode FM_SENS_ResolverFault
    enables ref feature LossOfAssistDetection
    allocatedto ref block MotorControlUnit

  def function SafeStateTransition
    name """Safe State Transition"""
    description """
      Deterministically removes assist by de-energizing the motor and engaging the
      active short-circuit / freewheel path so the driver retains manual steering,
      within the FTTI, on any safety-relevant fault.
    """
    owner """Safety Team"""
    level system
    safetylevel ASIL-D
    functiontype function
    needs ref signal FaultStatus
    provides ref operation SafetyShutdown
    enables ref feature SafeStateControl
    allocatedto ref block MotorControlUnit

  def function OverCurrentProtection
    name """Motor Over-Current Protection"""
    description """
      Hardware-assisted detection of motor phase over-current with fast gate
      shutdown to protect the power stage and bound assist torque.
    """
    owner """Power Electronics Team"""
    level system
    safetylevel ASIL-D
    functiontype function
    needs ref signal PhaseCurrentA
    provides ref operation SafetyShutdown
    enables ref feature OverCurrentProtection
    allocatedto ref block SteeringMotor

  def function OverTemperatureProtection
    name """Over-Temperature Protection"""
    description """
      Monitors ECU and motor temperatures, applies graduated assist derating, and
      commands shutdown above the maximum temperature.
    """
    owner """Thermal Team"""
    level system
    safetylevel ASIL-B
    functiontype function
    needs ref signal ECUTemperature
    needs ref signal MotorTemperature
    provides ref signal EPSStatus
    enables ref feature OverTemperatureProtection
    allocatedto ref block MotorControlUnit

  def function OverVoltageProtection
    name """Supply Over/Under-Voltage Protection"""
    description """
      Monitors the supply voltage and transitions the EPS to a safe state on
      out-of-range supply per LV 124.
    """
    owner """Power Electronics Team"""
    level system
    safetylevel ASIL-C
    functiontype function
    needs ref signal SupplyVoltage
    provides ref operation SafetyShutdown
    enables ref feature OverVoltageProtection
    allocatedto ref block PowerSupply

  def function PowerSupplyManagement
    name """Power Supply Management"""
    description """
      Regulates and monitors the ECU and motor supply rails (12V or 48V variant),
      provides power-good status, and manages reverse-polarity and load-dump
      protection.
    """
    owner """Power Electronics Team"""
    level system
    safetylevel ASIL-C
    functiontype function
    provides ref signal SupplyVoltage
    provides ref operation PowerSupplyMgmtOp
    enables ref feature CoreSubsystems
    allocatedto ref block PowerSupply

  def function CommunicationManagement
    name """Communication Management"""
    description """
      Manages CAN-FD (and optional FlexRay) communication: receives vehicle speed and
      ADAS requests, broadcasts EPS status, and serves UDS diagnostic requests per the
      OEM communication matrix.
    """
    owner """Communication Team"""
    level system
    safetylevel ASIL-B
    functiontype function
    needs ref signal EPSStatus
    provides ref signal VehicleSpeed
    provides ref signal ADASRequest
    provides ref operation CommunicationMgmtOp
    enables ref feature CANInterface
    allocatedto ref block Communication
    when ref config c_CANInterface

  def function DiagnosticManagement
    name """Diagnostic Management"""
    description """
      UDS diagnostic services, non-volatile DTC storage with freeze frames, and
      service/calibration routines for end-of-line and workshop use.
    """
    owner """Diagnostics Team"""
    level system
    safetylevel QM
    functiontype function
    needs ref signal EPSStatus
    provides ref operation DiagnosticReport
    enables ref feature FaultLogging
    allocatedto ref block Communication
