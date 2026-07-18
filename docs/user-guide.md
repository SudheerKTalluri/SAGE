# SAGE — SAP Accelerated Generation Engine
## User Guide and Operating Manual
### How to Use IBM Bob SAGE SAP Development Assistant

---

| Field | Value |
|---|---|
| Document Title | SAGE User Guide |
| Version | 1.0 |
| Audience | SAP Developers, Consultants, Technical Architects |
| Platform | IBM Bob |
| SAP Release | S/4HANA 2023 / S/4HANA 2025 |

---

## Table of Contents

1. Introduction
2. Prerequisites
3. Opening the IBM Bob SAGE Workspace
4. Selecting SAP Expert Mode
5. Using the RAP/Fiori Generation Skill
6. Using the Code Review Skill
7. Using the Technical Specification Skill
8. Using Project Configuration (project.config.md)
9. Complete Application Development Walkthrough
10. Best Practices
11. Troubleshooting Guide
12. Frequently Asked Questions

---

## 1. Introduction

### What is SAGE?

SAGE (SAP Accelerated Generation Engine) is a project-aware SAP development assistant built on IBM Bob. It transforms a plain-English requirement into a complete, production-ready SAP application — including all 12 RAP artifacts, a technical specification, automated code review, and a transport checklist — in a single guided conversation.

### What SAGE Does

| Capability | What It Replaces | Time Saved |
|---|---|---|
| RAP artifact generation | 2–4 days manual development | ~90% |
| Technical specification | 4–8 hours of documentation | ~97% |
| Clean ABAP code review | 1–3 hours per developer | ~95% |
| Test case generation | 1 full day of QA work | ~97% |
| Transport strategy | 2–4 hours per release | ~96% |

### What SAGE Does NOT Do

- SAGE does not connect to your SAP system — it generates code that you activate in ADT
- SAGE does not create transport requests — it generates the transport checklist
- SAGE does not replace architectural judgment — it automates procedural execution
- SAGE does not guarantee bug-free code — it generates standards-compliant starting points

### Who Should Use This Guide

- **ABAP/RAP Developers** — daily artifact generation and code review
- **Fiori/UI5 Developers** — metadata extension, manifest, launchpad configuration
- **Functional Consultants** — requirement input, review generated specs
- **Technical Leads** — code review, transport strategy, documentation
- **Project Managers** — understanding SAGE's productivity impact

---

## 2. Prerequisites

Before using SAGE, ensure the following are in place:

### Software Requirements

| Requirement | Version | Notes |
|---|---|---|
| IBM Bob | Latest | Must be installed and running |
| ABAP Development Tools (ADT) | Latest | For activating generated artifacts |
| SAP S/4HANA system | 2023 or 2025 | For activating and testing |
| Git client (optional) | Any | For version-controlling workspace files |

### Knowledge Prerequisites

| Topic | Level Required |
|---|---|
| SAP RAP (RESTful Application Programming) | Basic understanding |
| ABAP syntax | Read-level (to review generated code) |
| CDS (Core Data Services) | Basic understanding |
| SAP Fiori Elements | Awareness |
| SAP ADT | Able to create and activate objects |

> You do NOT need to be an expert to use SAGE. SAGE is designed so that a developer with basic ABAP knowledge can produce expert-quality artifacts by following SAGE's guided workflow.

### SAGE Installation Verification

Confirm these files exist before starting:

```
C:\Users\{username}\.bob\settings\custom_modes.yaml
  → Must contain a "sap-expert" entry

C:\Users\{username}\.bob\skills\sap-rap-fiori\SKILL.md
C:\Users\{username}\.bob\skills\sap-code-review\SKILL.md
C:\Users\{username}\.bob\skills\sap-tech-spec\SKILL.md
```

If any file is missing, refer to the SAGE setup guide (`sap-dev-workspace-plan.md`).

---

## 3. Opening the IBM Bob SAGE Workspace

### Step 1: Open IBM Bob

Launch IBM Bob from your desktop or browser. The default workspace is:

```
C:\Users\{username}\.bob\playground\
```

This is where your `project.config.md` and all generated artifacts will be stored.

### Step 2: Verify the Workspace Contains project.config.md

Open the file explorer panel in Bob (or use Windows Explorer) and confirm:

```
C:\Users\{username}\.bob\playground\
├── project.config.md          ← SAGE project memory
├── sap-rap-fiori-starter-plan.md
└── demo\
    └── ...
```

If `project.config.md` is missing, copy it from the SAGE template:
→ File location: `C:\Users\{username}\.bob\playground\project.config.md`
→ Fill in your project's namespace, module, and team details before starting.

### Step 3: Configure project.config.md for Your Project

Open `project.config.md` and update at minimum:

```markdown
## Project Identity
| Project Name | Your S/4HANA Project Name |
| SAP Release  | S/4HANA 2023               |

## Namespace and Naming Conventions
Z_NAMESPACE: Z       ← change to your project namespace (e.g., ZMM, ZFI, ZHR)

## SAP Module Context
PRIMARY_MODULE: MM   ← change to your module
```

> **Important:** Setting the correct namespace in `project.config.md` ensures every artifact SAGE generates uses your project's naming conventions automatically.

---

## 4. Selecting SAP Expert Mode

### Step 1: Open the Mode Picker

In IBM Bob, locate the mode selector at the bottom of the chat interface (or in the top navigation, depending on your Bob version). It typically shows the current mode name.

### Step 2: Select "SAP Expert"

Click the mode selector and choose **SAP Expert** from the list.

If SAP Expert does not appear:
1. Check that `~/.bob/settings/custom_modes.yaml` contains the `sap-expert` entry
2. Reload Bob (the mode file hot-reloads, but a full reload resolves display issues)
3. Verify the YAML file has no syntax errors (no curly quotes, no em-dashes)

### Step 3: Verify Mode is Active

Type a simple test message:

```
What is SAP RAP?
```

A correctly activated SAP Expert mode will respond with a structured answer beginning with:
1. Requirement Understanding
2. Recommended Architecture

and will use SAP-specific terminology throughout.

### What SAP Expert Mode Provides

Once active, every Bob response will:
- Follow the 11-section SAP response structure
- Use SAP S/4HANA 2023/2025 best practices
- Prefer RAP, CDS, Fiori Elements, OData V4
- Avoid obsolete techniques (classic Dynpro, SE38 reports) unless explicitly requested
- Read `project.config.md` automatically when generating artifacts

---

## 5. Using the RAP/Fiori Generation Skill

### Overview

The `sap-rap-fiori` skill generates all 12 artifacts required for a complete SAP RAP business object and its Fiori Elements application. It activates automatically when you describe a RAP development requirement.

### How to Trigger It

**Option A — Natural language (recommended):**
```
"I need to build a Purchase Order Approval workflow for MM module, namespace ZPUR."
```

**Option B — Explicit skill invocation:**
```
/sap-rap-fiori
```

### The 8 Clarifying Questions

After triggering the skill, SAGE will ask 8 structured questions. Answer them clearly and concisely.

| Question | Example Answer |
|---|---|
| Q1: Business entity name | `PurchaseOrderApproval` |
| Q2: Key fields and data fields | `po_uuid (RAW16), po_number (EBELN), vendor_id, total_amount, status` |
| Q3: Operations required | `create, update, delete, Approve action, Reject action` |
| Q4: Draft handling | `Yes` |
| Q5: Fiori app type | `List Report + Object Page` |
| Q6: SAP module | `MM` |
| Q7: Namespace | `ZPUR` |
| Q8: Authorization | `Generate standard auth object ZPUR_APPROV with ACTVT + WERKS` |

> **Tip:** You can provide all answers in a single structured message to speed up the process.

### Expected Output

After answering the 8 questions, SAGE will generate the following artifacts in order:

```
1.  ZPUR_PO_APPROV              DDIC transparent table
2.  Domain ZPUR_APPR_STATUS     Status domain
3.  ZPURI_PurchaseOrderApproval CDS interface view (root)
4.  ZPURC_PurchaseOrderApproval CDS projection view
5.  ZPURI_PurchaseOrderApproval BDEF with 4 actions, 3 validations, 2 determinations
6.  ZCL_PURBP_PurchaseOrderApproval  BIL class (Clean ABAP, ~300 lines)
7.  ZPURC_PurchaseOrderApproval DDLX metadata extension
8.  ZPURSD_PurchaseOrderApproval Service definition
9.  ZPURSB_PurchaseOrderApproval_O4 Service binding (OData V4 - UI)
10. ZPUR_APPROV                 Authorization object + DCL
11. Local test classes          ABAP unit tests
12. HTML Technical Specification Artifact
```

### Copying Artifacts to ADT

1. Copy each artifact's DDL/ABAP code from the Bob chat
2. In ADT, create the corresponding object type (DDIC Table, CDS View, etc.)
3. Paste the code and activate
4. Follow the activation sequence in the generated transport checklist (dependencies first)

### Example: Leave Request Management

```
User: "Build a Leave Request approval BO for HR module. Employees submit leave requests,
       managers approve or reject them. Namespace ZHR, draft handling yes."

SAGE: "I'll guide you through building this. Let me confirm a few details...
      Q1: Entity name — is 'LeaveRequest' correct?
      ..."

[After 8 questions — SAGE generates all 12 artifacts for ZHR_LEAVE_REQUEST]
```

---

## 6. Using the Code Review Skill

### Overview

The `sap-code-review` skill reviews any ABAP code against 40+ SAP-specific rules and produces a scored verdict with a fully refactored clean version.

### How to Trigger It

**Option A — Paste code and request review:**
```
[paste ABAP code here]

Review this code.
```

**Option B — Natural language trigger:**
```
"Check this class for Clean ABAP violations."
"Is this RAP implementation correct?"
"Find bugs in this behavior implementation."
```

**Option C — Explicit skill invocation:**
```
/sap-code-review
```

Then paste the code when prompted.

### Reading the Review Output

**The verdict line:**
```
VERDICT: BLOCKED (Score: 45/100)
```

| Verdict | Meaning | Action Required |
|---|---|---|
| APPROVED | Score ≥ 90, no critical issues | Transport to QA approved |
| APPROVED WITH MINOR ISSUES | Score 75–89, no critical issues | Fix minors in next sprint |
| REQUIRES REWORK | Score 50–74 or major issues | Fix majors before QA transport |
| BLOCKED | Any critical issue present | Must fix before any transport |

**Reading individual findings:**
```
CRITICAL [CR-04] Line 47: Authority check result not evaluated
  Problem: AUTHORITY-CHECK at line 47 — sy-subrc is never read.
           This means unauthorized users can proceed without restriction.
  Fix:     Add "IF sy-subrc <> 0." after the check and append to reported structure.
```

**The refactored version:**
After the findings, SAGE provides the complete refactored class. Every changed line is marked with `"#SAGE_REFACTOR: [reason]` so you can review exactly what was changed and why.

### Example: Reviewing a BIL Method

```
User: [pastes validate_po_number method]
      "Review this validation method."

SAGE: "Code type: RAP Validation (FOR VALIDATE ON SAVE)
       Project config: Found (namespace ZPUR, module MM)

       VERDICT: REQUIRES REWORK (Score: 68/100)

       MAJOR [MJ-01]: Separate DATA declarations at lines 5–8
         Use inline DATA(lv_var) instead of upfront declarations block.

       MAJOR [MJ-04]: MOVE statement at line 14
         Replace: MOVE ls_po-number TO lv_po_num
         With:    lv_po_num = ls_po-number.

       MAJOR [RAP-08]: Only 'failed' populated — 'reported' missing
         Both tables must be populated when a validation rejects.

       ─── REFACTORED VERSION ───
       [complete clean version follows]"
```

---

## 7. Using the Technical Specification Skill

### Overview

The `sap-tech-spec` skill generates a complete, structured HTML Technical Specification document from the artifacts generated in a SAGE session. It is automatically invoked as Step 12 of the RAP/Fiori generation workflow, but can also be triggered independently.

### How to Trigger It

**After a generation session (most common):**
```
"Create the technical specification for the BO we just built."
```

**For an existing object (describe it):**
```
"Generate a technical spec for ZMM_PURCHASE_ORDER — [describe the fields and operations]"
```

**Explicit skill invocation:**
```
/sap-tech-spec
```

### What the HTML Artifact Contains

The generated HTML artifact includes 12 sections:

1. **Document header** — title, version, status badge, project metadata
2. **Business requirement** — 3–5 sentence summary, module, stakeholders
3. **Artifact inventory** — complete color-coded table (dict=amber, CDS=blue, ABAP=purple, service=green, auth=red)
4. **Data model** — all fields with types, lengths, key indicators, admin fields
5. **CDS hierarchy** — three-layer stack (DDIC → Interface → Projection → Service)
6. **Operations** — validations table, determinations table, actions table
7. **UI design** — Fiori app type, list columns, object page facets
8. **Authorization** — auth object fields, activity matrix, DCL rule, role recommendations
9. **Transport strategy** — ordered table with correct TADIR object types
10. **Activation sequence** — numbered dependency-ordered steps with verification notes
11. **Known risks** — dependencies, limitations, open items
12. **Approval block** — sign-off table with version history

### Saving the Specification

After viewing the HTML artifact in Bob, save the markdown version to your workspace:

```
User: "Save the specification to the workspace as po-approval-tech-spec.md"

SAGE: [uses write_file tool to save markdown summary]
```

---

## 8. Using Project Configuration

### Why project.config.md Matters

`project.config.md` is the single most impactful file in the SAGE workspace. Without it, SAGE generates generic SAP artifacts. With it, SAGE generates artifacts that follow YOUR project's exact conventions — automatically, every time, for every developer on the team.

### Key Settings to Configure

**Most important — set these before your first generation:**

```markdown
## Namespace and Naming Conventions
Z_NAMESPACE: ZPUR    ← Your project's Z-namespace

## SAP Module Context
PRIMARY_MODULE: MM    ← Your primary module

## Standard Administrative Fields
[leave as-is — these are SAP standard and should not change]

## Clean ABAP Enforcement Rules
[leave as-is for STRICT enforcement, or change to STANDARD for less strict]
```

**Useful for documentation:**

```markdown
## Project Identity
| Project Name | Acme Corp S/4HANA 2023 Implementation |
| Client       | Acme Corporation                      |
| System Landscape | DEV: S4D | QA: S4Q | PROD: S4P     |

## Team Configuration (in Project Knowledge Log)
Team:
  Technical Lead: "Jane Smith"
  ABAP Developers: ["John Doe", "Mary Jones"]
```

### How project.config.md Affects Generation

| Setting in config | Effect on generated artifacts |
|---|---|
| `Z_NAMESPACE: ZPUR` | All object names use ZPUR prefix (ZPUR_PO_APPROV, ZPURI_*, etc.) |
| `PRIMARY_MODULE: MM` | Auth object gets WERKS + EKORG org-level fields automatically |
| `DEFAULT_DRAFT: YES` | All BOs generated with draft handling unless you say no |
| `AUTH_STRATEGY: INSTANCE` | BDEF uses `authorization master (instance)` |
| Standard value help table | `@Consumption.valueHelpDefinition` uses I_Supplier instead of a Z value help view |

### Adding a New Project

When starting a new project:

1. Copy `project.config.md` to the new project workspace
2. Update all placeholder fields (`[e.g., Acme Corp]`, `[YYYY-MM-DD]`, etc.)
3. Set the correct `Z_NAMESPACE` and `PRIMARY_MODULE`
4. Add any project-specific business rules to the `Project Knowledge Log` section
5. Keep updating it as decisions are made — treat it as a living document

---

## 9. Complete Application Development Walkthrough

### Scenario: Build Purchase Order Approval Application

This walkthrough demonstrates a complete SAGE session from requirement to ready-to-activate artifacts.

---

#### Step 1: Set Up Project Configuration

Open `project.config.md` and confirm:
```
Z_NAMESPACE: ZPUR
PRIMARY_MODULE: MM
DEFAULT_DRAFT: YES
AUTH_STRATEGY: INSTANCE
```

#### Step 2: Select SAP Expert Mode

Click the mode picker in Bob → select **SAP Expert**

#### Step 3: Describe the Requirement

Type or paste into Bob:

```
I need to build a Purchase Order Approval RAP business object for the MM module.

Business requirement:
- Purchasing managers submit purchase orders for approval before posting.
- POs above $50,000 require two-level approval.
- Approvers can approve, reject, or send back for revision.
- All decisions are logged with timestamp and comments.
- Fiori app: List Report showing pending approvals with traffic light status.

Namespace: ZPUR
Draft: Yes
Fiori: List Report + Object Page
```

#### Step 4: Answer the 8 Clarifying Questions

SAGE will ask each question in sequence. Answer as follows:

| Q | Answer |
|---|---|
| Entity name | `PurchaseOrderApproval` |
| Key fields | `po_approval_uuid (RAW16, key), po_number (EBELN)` |
| Data fields | `vendor_id, company_code, total_amount, currency, approval_status, approver1_id, comments` |
| Operations | `create, update, delete; actions: ApprovePO, RejectPO, SendBack, SubmitForApproval` |
| Draft | `Yes` |
| Fiori type | `List Report + Object Page` |
| Module | `MM` |
| Authorization | `Auth object ZPUR_APPROV, fields: ACTVT, WERKS, EKORG` |

#### Step 5: Review Generated Artifacts

SAGE will generate each artifact in sequence. As they appear:

- **DDIC table** → Verify field names, types, admin fields are correct
- **CDS views** → Verify associations and value help bindings match your data model
- **BDEF** → Verify all operations and custom actions are declared
- **BIL class** → Review key methods (validate_po_number, set_approval_level, approve_po)
- **Metadata extension** → Verify UI annotations produce the Fiori layout you need
- **Auth object** → Confirm ACTVT values and org fields are correct

#### Step 6: Request Technical Specification

```
User: "Generate the technical specification for this business object."
```

SAGE creates the HTML Technical Specification artifact. Open it in the Bob artifact viewer. Review:
- Data model accuracy
- Transport strategy (confirm activation sequence is correct)
- Authorization concept (confirm roles match your client's requirements)

#### Step 7: Review the Generated Code

```
User: [paste the generated ZCL_PURBP_PurchaseOrderApproval class]
      "Review this BIL class."
```

If SAGE returns APPROVED or APPROVED WITH MINOR ISSUES, proceed to ADT.
If REQUIRES REWORK or BLOCKED, apply the fixes from the refactored version.

#### Step 8: Activate in ADT

Follow the activation sequence from the transport checklist:

1. Activate `ZPUR_PO_APPROV` (DDIC table) — verify in SE11
2. Activate `ZPURI_PurchaseOrderApproval` (CDS interface view) — verify with F9 preview
3. Activate `ZPURC_PurchaseOrderApproval` (CDS projection view)
4. Activate `ZPURI_PurchaseOrderApproval` (BDEF) — verify syntax check
5. Activate `ZCL_PURBP_PurchaseOrderApproval` (ABAP class) — run unit tests (ATC)
6. Activate `ZPURC_PurchaseOrderApproval` (DDLX metadata extension)
7. Activate `ZPURSD_PurchaseOrderApproval` (service definition)
8. Activate `ZPURSB_PurchaseOrderApproval_O4` (service binding) — Publish manually
9. Activate `ZPURI_PurchaseOrderApproval` (DCL source)

#### Step 9: Test the Fiori App

1. Launch Fiori Launchpad in your system
2. Navigate to `/ui2/flp#ZPurchaseOrderApproval-manage`
3. Verify:
   - List Report loads with selection fields
   - Traffic light criticality shows for Approval Status
   - Object Page opens with correct facets
   - Action buttons (Approve, Reject, Send Back) appear and are enabled/disabled correctly
   - Draft save works (create a record, navigate away, confirm draft indicator)

#### Step 10: Transport to QA

Use the transport checklist from the Technical Specification to create transport requests in STMS. Follow the mandatory post-import steps:
- Publish service binding in QA system
- Assign launchpad tile to catalog and group
- Assign authorization role to QA test users

---

## 10. Best Practices

### For Developers

**1. Always fill in project.config.md before your first generation.**
Half the value of SAGE comes from project memory. A blank project.config.md means generic artifacts that need manual adjustment.

**2. Answer all 8 clarifying questions specifically.**
Vague answers produce vague artifacts. "Some fields" is worse than "po_number (EBELN), vendor_id (LIF10), total_amount (WERTV8)".

**3. Review generated code before activating.**
SAGE generates standards-compliant code, but you are responsible for understanding what you activate. Read the key methods — especially validations and actions.

**4. Use code review before every transport to QA.**
Paste the generated or written code into Bob. A BLOCKED verdict before QA is a 5-minute fix. A BLOCKED verdict discovered in production is a 5-day incident.

**5. Regenerate the technical spec after every change.**
Run `/sap-tech-spec` after any significant change to your business object. The spec takes 10 minutes and eliminates the documentation backlog.

### For Technical Leads

**1. Define project.config.md on day 1, not day 30.**
The later you define conventions, the more artifacts need to be renamed.

**2. Use SAGE for onboarding.**
A new developer who reads project.config.md and runs one SAGE session understands the project's conventions better than one who reads the old spec document from the previous sprint.

**3. Use the code review skill as a quality gate, not a punishment.**
Frame it as: "SAGE pre-reviews before I do" — not as catching mistakes. This removes the defensiveness and makes developers more likely to run it voluntarily.

**4. Update the Project Knowledge Log in project.config.md regularly.**
Every architecture decision, known issue, and workaround that lives in your head should be in the log. SAGE reads it. Your successor will thank you.

### For the Whole Team

**1. Keep project.config.md in version control.**
Treat it like code. It's as important as any other project file.

**2. Never paste client system designs into public AI tools.**
SAGE runs locally via IBM Bob. Use it. Do not supplement it with public ChatGPT for sensitive SAP work.

**3. Activate artifacts in dependency order.**
Always follow the transport checklist sequence. Activating a BDEF before its CDS view is the most common activation error.

---

## 11. Troubleshooting Guide

### Problem: SAP Expert mode does not appear in the mode picker

**Cause:** YAML syntax error in `custom_modes.yaml`, or invalid slug.

**Solution:**
1. Open `C:\Users\{username}\.bob\settings\custom_modes.yaml`
2. Check for: curly quotes (`""`), em-dashes (`—`), invalid slug characters (underscores, spaces)
3. Ensure `slug: sap-expert` (only letters, digits, hyphens)
4. Save and reload Bob

---

### Problem: sap-rap-fiori skill does not auto-activate

**Cause:** Skill description does not match the request phrasing, or skill file has a syntax error in frontmatter.

**Solution:**
1. Use explicit trigger: `/sap-rap-fiori`
2. If that fails, open `~/.bob/skills/sap-rap-fiori/SKILL.md`
3. Check the frontmatter section (between the `---` markers) for YAML errors
4. Ensure `name: sap-rap-fiori` matches the directory name exactly

---

### Problem: Generated artifacts do not use my project namespace

**Cause:** `project.config.md` is missing, empty, or has an incorrect `Z_NAMESPACE` value.

**Solution:**
1. Open `project.config.md` in the workspace
2. Ensure the file contains: `Z_NAMESPACE: ZPUR` (replace ZPUR with your namespace)
3. Restart the Bob session (close and reopen) so SAGE re-reads the config
4. Regenerate the affected artifact

---

### Problem: Code review does not produce a BLOCKED verdict on obviously bad code

**Cause:** The `sap-code-review` skill may not have activated, or the code type was not identified correctly.

**Solution:**
1. Explicitly invoke the skill: `/sap-code-review`
2. Then paste your code in the next message
3. If the review seems incomplete, add context: "This is a RAP Behavior Implementation class"

---

### Problem: Technical specification HTML artifact is incomplete

**Cause:** Insufficient context in the conversation — SAGE couldn't find all artifact details.

**Solution:**
1. Run the generation and spec in the same Bob session (don't start a new conversation)
2. If starting fresh, provide artifact details explicitly:
   ```
   "Generate a tech spec. Table: ZPUR_PO_APPROV. Fields: [list]. Operations: [list]."
   ```

---

### Problem: Generated CDS view fails to activate in ADT

**Cause:** Dependencies not activated first, or naming exceeds CDS length limits.

**Solution:**
1. Follow the activation sequence in the transport checklist (table first, then CDS bottom-up)
2. Check CDS view name length: maximum 30 characters
3. Verify data element references exist in the system (standard data elements like EBELN, BUKRS must exist)

---

### Problem: Service binding cannot be published

**Cause:** Service definition not fully activated, or conflicting service exists.

**Solution:**
1. Verify the service definition (`ZPURSD_*`) is activated without errors
2. Check `/IWFND/MAINT_SERVICE` or `/IWFND/V4_ADMIN` for existing registrations
3. If a conflict exists, deactivate the old service binding before activating the new one

---

## 12. Frequently Asked Questions

**Q: Can I use SAGE without project.config.md?**
A: Yes. SAGE uses default SAP naming conventions (Z namespace) when no config is found. You will see a warning in the output. For best results, always configure project.config.md before starting development.

---

**Q: Can SAGE generate artifacts for child entities (compositions)?**
A: Yes. When describing your requirement, mention the parent-child relationship: "The PO Approval has line items. Each line item has material, quantity, and price." SAGE will generate child CDS views with correct `to parent` associations and composition declarations in the BDEF.

---

**Q: How do I update SAGE when SAP releases new features in S/4HANA 2025?**
A: Open the relevant skill file (`~/.bob/skills/sap-rap-fiori/SKILL.md`) and update the affected steps. The skill hot-reloads — no restart or redeployment needed. This is one of the key advantages of the skill architecture.

---

**Q: Can multiple developers use SAGE on the same project?**
A: Yes. Share `project.config.md` via your project's version control system. Each developer has their own IBM Bob installation but reads the same project config. All developers get project-consistent artifacts automatically.

---

**Q: Does SAGE work for unmanaged RAP (not managed)?**
A: Yes. In the requirements step, answer "unmanaged" when asked about the implementation type. SAGE adjusts the BDEF (`unmanaged implementation in class...`) and generates an unmanaged BIL class structure. Note: managed RAP is preferred for new development — use unmanaged only when accessing legacy tables that cannot be adapted.

---

**Q: Can SAGE generate artifacts for BTP (Business Technology Platform)?**
A: SAGE is primarily designed for on-premise S/4HANA RAP development. For BTP scenarios (CAP, SAPUI5 freestyle, Integration Suite), the `sap-expert` mode can provide guidance, but the specialized skills are optimized for on-premise RAP/Fiori Elements. BTP-specific skills are on the SAGE roadmap (Phase 3).

---

**Q: What should I do if generated code does not compile in ADT?**
A: Common causes are: (1) the data elements referenced (e.g., EBELN, LIF10) don't exist in your system — use SE11 to verify; (2) the CDS association target doesn't exist — verify standard views like I_BusinessPartner are available; (3) namespace issues — check your system's namespace registration. Paste the ADT error message into Bob and ask "Why does this CDS view fail to activate?" — SAGE will diagnose and fix.

---

**Q: Is the generated code production-ready, or do I need to review it?**
A: The generated code is structurally correct, follows Clean ABAP standards, and enforces SAP RAP patterns. You should always review it before activating — specifically: (1) confirm the business rules in validation methods match your requirements; (2) confirm the action state transitions match your workflow; (3) confirm the auth org fields match your client's organizational structure. SAGE handles the structure. You handle the business logic confirmation.

---

**Q: Can I add custom SAGE instructions for my team?**
A: Yes — in two ways. (1) Add project-specific business rules to the `Project Knowledge Log` section of `project.config.md`. SAGE reads these and applies them in generated validations. (2) Create additional workspace-scoped skills in `.bob/skills/` within your project workspace. These override global skills with the same name.

---

*End of User Guide*

---

**Document Control:**

| Version | Date | Author | Changes |
|---|---|---|---|
| 1.0 | 2025 | SAGE / IBM Bob | Initial release — IBM Bob Challenge submission |
