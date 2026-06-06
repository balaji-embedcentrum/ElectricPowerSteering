hdef specification EPSSystemSpec
  name "Electric Power Steering — System Specification"
  description """
    Reactive system specification for the EPS, generated from the Sylang MBSE model.
    Covers stakeholder requirements, system architecture, functional decomposition,
    requirements traceability, interfaces, and the ISO 26262 safety chain. Live
    queries keep tables in sync with the model.
    """
  owner "Systems Engineering Team"
  version "1.0"

  def section Overview
    name "1. System Overview"
    description "High-level architecture and use cases"

    def spec ArchitectureOverview
      name "System Architecture"
      description "Top-level block decomposition of the EPS into seven subsystems"
      source "EPS.blk"

    def diagram SystemBlockDiagram
      name "System Block Diagram"
      description "Hierarchical block decomposition of the EPS"
      source "EPS.blk"

    def diagram OperatingStateDiagram
      name "Operating State Machine"
      description "EPS operating states from POST to safe state"
      source "EPSOperatingStates.smd"

    def diagram UseCaseDiagram
      name "Operational Use Cases"
      description "Actors and operational use cases for the EPS"
      source "EPSUseCases.ucd"

  def section StakeholderRequirements
    name "2. Stakeholder Requirements"
    description "OEM and regulatory requirements (SYS.1)"

    def table OEMReqTable
      name "OEM Requirements"
      description "Customer technical requirements"
      source "../02_SYS.1_RequirementsElicitation/OEMRequirements.req"
      orderby identifier asc
      columns identifier, name, safetylevel, status

    def table RegulatoryReqTable
      name "Regulatory Requirements"
      description "Homologation and standards requirements"
      source "../02_SYS.1_RequirementsElicitation/RegulatoryRequirements.req"
      orderby identifier asc
      columns identifier, name, safetylevel, status

  def section SystemRequirements
    name "3. System Requirements"
    description "System-level requirements (SYS.2)"

    def table FunctionalReqTable
      name "Functional Requirements"
      description "System functional requirements"
      source "../03_SYS.2_SystemRequirements/EPSSystemRequirements.req"
      where reqtype = functional
      orderby identifier asc
      columns identifier, name, description, status, safetylevel

    def table SafetyReqTable
      name "Safety Requirements (ASIL-C / ASIL-D)"
      description "Safety-critical requirements requiring formal verification"
      source "../03_SYS.2_SystemRequirements/EPSSystemRequirements.req"
      where safetylevel in [ASIL-C, ASIL-D]
      orderby safetylevel desc
      columns identifier, name, description, safetylevel, verificationcriteria

  def section Architecture
    name "4. Functional Architecture"
    description "System functions and their allocation"

    def table FunctionTable
      name "System Functions"
      description "Functional decomposition with allocation and safety level"
      source "EPSSystemFunctions.fun"
      orderby identifier asc
      columns identifier, name, safetylevel, functiontype

    def spec InterfaceOverview
      name "System Interfaces"
      description "Signals, operations, datatypes, and parameters at the system boundary"
      source "EPSSystemInterfaces.ifc"

  def section Safety
    name "5. Functional Safety"
    description "ISO 26262 safety chain summary"

    def spec ItemDefinition
      name "Item Definition"
      description "EPS item boundary and operating modes"
      source "../05_FUSA_FunctionalSafety/EPSItem.itm"

    def table SafetyGoalTable
      name "Safety Goals"
      description "Safety goals with ASIL and FTTI"
      source "../05_FUSA_FunctionalSafety/EPSSafetyGoals.sgl"
      orderby identifier asc
      columns identifier, name, safetylevel
