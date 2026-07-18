# SAGE — Solution Architecture
**Technical Reference | Part 8 Supporting Document**

---

## Overview

This document provides the detailed architecture of SAGE, including component relationships, file structure, deployment model, and technical design decisions.

---

## Architecture Layers

```
+----------------------------------------------------------+
|                    USER INTERFACE                        |
|              IBM BOB Chat Interface                      |
|         (plain English requirement input)                |
+----------------------------------------------------------+
                           |
                           v
+----------------------------------------------------------+
|                  SAP EXPERT CUSTOM MODE                  |
|  File: ~/.bob/settings/custom_modes.yaml                |
|  Slug: sap-expert                                        |
|  Persona: S/4HANA 2023/2025 Technical Architect          |
|  Response format: 11-section structured output           |
|  Stack: RAP, CDS, Fiori, OData V4, Auth, Testing, Docs  |
+----------------------------------------------------------+
                           |
          +----------------+------------------+
          |                |                  |
          v                v                  v
+------------------+ +-------------+ +------------------+
| sap-rap-fiori    | | sap-code-   | | sap-tech-spec    |
| SKILL.md         | | review      | | SKILL.md         |
|                  | | SKILL.md    | |                  |
| 12-step RAP and  | | 40+ rule    | | 12-section HTML  |
| Fiori generation | | ABAP quality| | specification    |
| procedure        | | assessment  | | generator        |
|                  | |             | |                  |
| Input: business  | | Input: ABAP | | Input: session   |
| requirement      | | code        | | artifacts        |
| Output: 12 SAP   | | Output:     | | Output: HTML     |
| artifacts        | | score +     | | technical spec   |
|                  | | findings +  | |                  |
|                  | | verdict +   | |                  |
|                  | | refactor    | |                  |
+------------------+ +-------------+ +------------------+
                           |
                           v
+----------------------------------------------------------+
|                  PROJECT MEMORY                          |
|  File: {workspace}/project.config.md                    |
|  Read at: session start                                  |
|  Scope: per project workspace                            |
|  Stores:                                                 |
|    - Z_NAMESPACE (e.g., ZPUR)                           |
|    - Object naming patterns                              |
|    - SAP module (MM, FI, SD, HR, PM)                    |
|    - Default draft handling preference                   |
|    - Authorization strategy                              |
|    - Transport strategy                                  |
|    - Value help entity references                        |
|    - Standard admin field definitions                    |
|    - Project knowledge log                               |
+----------------------------------------------------------+
                           |
                           v
+----------------------------------------------------------+
|                 GENERATED SAP ARTIFACTS                  |
|                                                          |
|  DDIC Transparent Table                                  |
|  CDS Interface View (@AccessControl, @Semantics)        |
|  CDS Projection View (value help bindings)              |
|  Behavior Definition (managed, draft, auth master)      |
|  Behavior Implementation Class (Clean ABAP)             |
|  Metadata Extension (@UI annotations, facets)           |
|  Service Definition (OData V4 entity sets)              |
|  Service Binding (OData V4 - UI type)                   |
|  Authorization Object + DCL (pfcg_auth)                 |
|  ABAP Unit Tests (CDS test doubles)                     |
|  HTML Technical Specification (12 sections)             |
+----------------------------------------------------------+
```

---

## Component Detail

### SAP Expert Custom Mode

| Property | Value |
|----------|-------|
| File | `~/.bob/settings/custom_modes.yaml` |
| Scope | Global (all IBM BOB workspaces) |
| Activation | Mode picker in IBM BOB UI |
| Response format | 11 sections: Requirement, Architecture, Design, ABAP, Fiori, Performance, Security, Testing, Documentation, Code Review, Output |
| SAP version targeting | S/4HANA 2023 and 2025 |
| Prohibited patterns | Classic Dynpro, function module APIs, SE38 reports, synchronous BOR workflows |

### sap-rap-fiori Skill

| Property | Value |
|----------|-------|
| File | `~/.bob/skills/sap-rap-fiori/SKILL.md` |
| Activation | Natural language trigger or explicit `/sap-rap-fiori` |
| Steps | 12 (requirements through technical specification) |
| Dependency encoding | Step order reflects SAP activation dependency chain |
| Draft handling | Optional — configured by answering clarifying question |
| Authorization | Generated as Step 10, not deferred |
| Unit tests | Generated as Step 11 with CDS test double infrastructure |

### sap-code-review Skill

| Property | Value |
|----------|-------|
| File | `~/.bob/skills/sap-code-review/SKILL.md` |
| Activation | Natural language trigger or explicit `/sap-code-review` |
| Rule count | 40+ rules across Clean ABAP, RAP patterns, performance, security |
| Scoring | 100 - (Critical x 15) - (Major x 5) - (Minor x 1) |
| Verdicts | APPROVED, APPROVED WITH MINOR ISSUES, REQUIRES REWORK, BLOCKED |
| BLOCKED condition | Any CRITICAL finding present |
| Output | Score + classified findings + verdict + complete refactored class |

### sap-tech-spec Skill

| Property | Value |
|----------|-------|
| File | `~/.bob/skills/sap-tech-spec/SKILL.md` |
| Activation | Natural language trigger or explicit `/sap-tech-spec` |
| Sections | 12 sections including data model, CDS hierarchy, auth, transport, activation order |
| Source | Derived from session artifacts, not written from memory |
| Format | HTML artifact for sharing or review board submission |

### project.config.md

| Property | Value |
|----------|-------|
| Scope | Per project workspace |
| Read timing | Start of each IBM BOB session |
| Key fields | Z_NAMESPACE, PRIMARY_MODULE, DEFAULT_DRAFT, AUTH_STRATEGY |
| Effect | All generated artifacts use project namespace, naming, and standards |
| Maintenance | Updated by technical lead as project decisions are made |

---

## Deployment Topology

```
Enterprise Environment
+----------------------------------------------------+
|                                                    |
|  Developer Workstation                             |
|  +----------------------------------------------+ |
|  |  IBM BOB (local)                             | |
|  |  +------------------------------------------+| |
|  |  | ~/.bob/settings/custom_modes.yaml        || |
|  |  | ~/.bob/skills/sap-rap-fiori/SKILL.md     || |
|  |  | ~/.bob/skills/sap-code-review/SKILL.md   || |
|  |  | ~/.bob/skills/sap-tech-spec/SKILL.md     || |
|  |  +------------------------------------------+| |
|  |                                              | |
|  |  Project Workspace                           | |
|  |  +------------------------------------------+| |
|  |  | project.config.md (project memory)       || |
|  |  | src/ (generated artifacts for ADT)        || |
|  |  +------------------------------------------+| |
|  +----------------------------------------------+ |
|                                                    |
|  SAP ABAP Development Tools (ADT)                 |
|  SAP S/4HANA System (activation and testing)      |
|                                                    |
+----------------------------------------------------+
     No external AI service calls from SAGE
```

---

## Design Decisions

| Decision | Rationale |
|----------|-----------|
| Skills as markdown files | Human-readable, auditable, version-controllable, hot-reloadable — no redeployment required for updates |
| 12-step procedure with encoded order | SAP activation dependencies are not obvious; encoding them prevents developer errors |
| Authorization in Step 10 of generation | Authorization designed after development is a common source of rework; embedding it in generation eliminates this |
| project.config.md as single source of truth | Eliminates per-session re-explanation of project standards; ensures consistency across team members |
| Verdict system with BLOCKED | Provides a concrete quality gate that maps to the transport decision; BLOCKED is unambiguous |

---

## Integration Points

SAGE does not integrate with external systems. All inputs and outputs are within the IBM BOB session. Generated artifacts are copied manually to SAP ADT for activation. This is intentional — SAGE generates code for human review, not for automated deployment.

Future integration candidates (Phase 2/3): SAP ADT file system integration, transport request creation, SAP Note lookup.
