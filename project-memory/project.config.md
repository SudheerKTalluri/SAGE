# SAGE Project Configuration
# ============================================================
# This file is the PROJECT MEMORY for SAGE (SAP Accelerated Generation Engine).
# IBM Bob reads this file at the start of every session when SAP Expert mode is active.
# Fill in every section before starting development. Keep it updated as decisions change.
# ============================================================

## Project Identity

| Field              | Value                                      |
|--------------------|--------------------------------------------|
| Project Name       | [e.g., Acme Corp S/4HANA Implementation]   |
| Client             | [e.g., Acme Corporation]                   |
| SAP Release        | S/4HANA 2023 / S/4HANA 2025               |
| Project Phase      | [Blueprint / Realization / Go-Live / Support] |
| Start Date         | [YYYY-MM-DD]                               |
| System Landscape   | DEV: [SID] | QA: [SID] | PROD: [SID]     |

---

## Namespace and Naming Conventions

### Primary Namespace
```
Z_NAMESPACE: Z          # e.g., Z, ZFI, ZMM, ZHR, ZAPP
```

### Object Naming Pattern
All generated objects MUST follow these exact patterns. SAGE enforces these on every artifact.

| Artifact              | Pattern                          | Example                     |
|-----------------------|----------------------------------|-----------------------------|
| DDIC Table            | `[NS]_[ENTITY]`                  | `ZMM_PO_APPROVAL`           |
| Draft Table           | `[NS]D_[Entity]`                 | `ZMMD_PoApproval`           |
| CDS Interface View    | `[NS]I_[Entity]`                 | `ZMMI_PoApproval`           |
| CDS Projection View   | `[NS]C_[Entity]`                 | `ZMMC_PoApproval`           |
| Behavior Definition   | `[NS]I_[Entity]`                 | `ZMMI_PoApproval`           |
| Behavior Impl Class   | `ZCL_[NS]BP_[Entity]`            | `ZCL_ZMMBP_POAPPROVAL`      |
| Metadata Extension    | `[NS]C_[Entity]`                 | `ZMMC_PoApproval`           |
| Service Definition    | `[NS]SD_[Entity]`                | `ZMMSD_PoApproval`          |
| Service Binding       | `[NS]SB_[Entity]_O4`             | `ZMMSB_PoApproval_O4`       |
| Authorization Object  | `[NS]_[ENTITY]` (max 10 chars)   | `ZMM_POAPPR`                |
| DCL Source            | `[NS]I_[Entity]`                 | `ZMMI_PoApproval`           |
| Package                | `[NS]_[MODULE]_[FEATURE]`        | `ZMM_APPROVAL`              |
| Dev Class (workbench) | `[NS]_[MODULE]`                  | `ZMM`                       |

### Naming Rules
- CDS view names: PascalCase (e.g., `PoApproval`, not `PO_APPROVAL`)
- DDIC table names: UPPER_SNAKE_CASE (e.g., `ZMM_PO_APPROVAL`)
- ABAP class names: UPPER_CASE (e.g., `ZCL_ZMMBP_POAPPROVAL`)
- No special characters other than underscore in object names
- Maximum 30 characters for CDS view names
- Maximum 16 characters for DDIC table names

---

## SAP Module Context

### Primary Module
```
PRIMARY_MODULE: MM       # FI | MM | SD | PP | PM | HR | PS | CS | custom
```

### Module-Specific Conventions
```
# Uncomment and fill in the module you are working with:

# FI Module:
# COMPANY_CODE_FIELD: CompanyCode
# FISCAL_YEAR_FIELD: FiscalYear
# POSTING_DATE_FIELD: PostingDate
# STANDARD_AUTH_OBJECT: F_BKPF_BUK

# MM Module:
# PLANT_FIELD: Plant
# PURCHASING_ORG_FIELD: PurchasingOrganization
# MATERIAL_FIELD: Material
# STANDARD_AUTH_OBJECT: M_BEST_EKO

# SD Module:
# SALES_ORG_FIELD: SalesOrganization
# DISTRIBUTION_CHANNEL_FIELD: DistributionChannel
# DIVISION_FIELD: Division
# STANDARD_AUTH_OBJECT: V_VBAK_VKO

# HR Module:
# PERSONNEL_AREA_FIELD: PersonnelArea
# EMPLOYEE_GROUP_FIELD: EmployeeGroup
# STANDARD_AUTH_OBJECT: P_ORGIN
```

---

## Standard Value Help Entities

SAGE uses these standard CDS entities for value help annotations. Do NOT generate Z value help views for these — use the standard ones.

| Field Type          | Standard Entity              | Notes                              |
|---------------------|------------------------------|------------------------------------|
| Company Code        | `I_CompanyCode`              | @Consumption.valueHelpDefinition   |
| Plant               | `I_Plant`                    |                                    |
| Business Partner    | `I_BusinessPartnerBasic`     |                                    |
| Currency            | `I_Currency`                 |                                    |
| Unit of Measure     | `I_UnitOfMeasure`            |                                    |
| Country             | `I_Country`                  |                                    |
| Purchasing Org      | `I_PurchasingOrganization`   |                                    |
| Sales Organization  | `I_SalesOrganization`        |                                    |
| Cost Center         | `I_CostCenter`               |                                    |
| GL Account          | `I_GLAccount`                |                                    |
| Material            | `I_Product`                  |                                    |
| Vendor / Supplier   | `I_Supplier`                 |                                    |
| Customer            | `I_Customer`                 |                                    |

---

## Standard Administrative Fields

Every RAP transparent table MUST include these fields exactly as specified. SAGE enforces this.

```abap
" Mandatory admin fields for every RAP table:
created_by          TYPE syuname,
created_at          TYPE timestampl,
last_changed_by     TYPE syuname,
last_changed_at     TYPE timestampl,
local_last_changed_at TYPE timestampl,
```

CDS semantic annotations for admin fields:
```cds
@Semantics.user.createdBy: true         CreatedBy;
@Semantics.systemDateTime.createdAt: { preferredSQLFunction: #DATS_ADD_SECONDS } CreatedAt;
@Semantics.user.lastChangedBy: true     LastChangedBy;
@Semantics.systemDateTime.lastChangedAt: { preferredSQLFunction: #DATS_ADD_SECONDS } LastChangedAt;
@Semantics.systemDateTime.localInstanceLastChangedAt: { preferredSQLFunction: #DATS_ADD_SECONDS } LocalLastChangedAt;
```

---

## Status Field Convention

All business objects with a workflow status MUST use this pattern:

```abap
" Domain: [NS]_[ENTITY]_STATUS
" Values:
"   'OPEN'     = 10  New / Open
"   'SUBM'     = 20  Submitted for Approval
"   'INRV'     = 30  In Review
"   'APPR'     = 40  Approved
"   'REJT'     = 50  Rejected
"   'CANC'     = 90  Cancelled
```

ABAP constant class: `ZCL_[NS]_CONSTANTS` — holds all domain fixed values as constants.

---

## Draft Handling Decision

```
DEFAULT_DRAFT: YES     # YES = all new BOs use draft by default | NO = no draft unless specified
```

When draft is enabled, SAGE automatically:
- Adds `with draft` to the BDEF
- Generates draft table `[NS]D_[Entity]`
- Adds draft actions: Edit, Activate, Discard, Resume
- Adds `etag master LocalLastChangedAt` to the BDEF

---

## Transport and Package Strategy

```
DEV_PACKAGE_ROOT:   Z[NS]                    # e.g., ZMM
TRANSPORT_LAYER:    [e.g., ZDEV]
TRANSPORT_STRATEGY: ONE_PER_FEATURE          # ONE_PER_FEATURE | ONE_PER_SPRINT | ONE_PER_BO
```

### Transport Object Type Reference (for checklist generation)
| ABAP Object Type | Description              |
|------------------|--------------------------|
| `TABD`           | DDIC transparent table   |
| `DOMA`           | Domain                   |
| `DTEL`           | Data element             |
| `DDLS`           | CDS view (DDL source)    |
| `BDEF`           | Behavior definition      |
| `CLAS`           | ABAP class               |
| `DDLX`           | Metadata extension       |
| `SRVD`           | Service definition       |
| `SRVB`           | Service binding          |
| `DCLS`           | DCL access control       |

---

## Clean ABAP Enforcement Rules

SAGE enforces these rules on ALL generated and reviewed code. Violations are flagged in code review.

### Mandatory (Critical — must fix before transport)
- [ ] No `SELECT *` — always specify field list
- [ ] No `SELECT ... ENDSELECT` loops — use `SELECT ... INTO TABLE`
- [ ] No `MOVE ... TO` — use `=` assignment
- [ ] No `WRITE` statements in classes
- [ ] No `MESSAGE ... TYPE 'E'` in RAP context — use `reported` structure
- [ ] Inline declarations everywhere: `DATA(lv_var)`, `DATA(lt_table)`, `DATA(ls_struct)`
- [ ] No `FIELD-SYMBOL` when a `DATA` reference suffices
- [ ] Constructor expressions: `VALUE #(...)`, `NEW #(...)`, `CORRESPONDING #(...)`
- [ ] Exception-based error handling: `TRY ... CATCH cx_... ENDTRY`
- [ ] No obsolete: `CALL FUNCTION` for internal logic (use class methods), `FORM`/`PERFORM`

### Important (Major — fix before code review sign-off)
- [ ] Method length: max 20 lines (extract to private methods if longer)
- [ ] No commented-out code in transport
- [ ] All methods have meaningful names (verb + noun: `validate_amount`, `set_status`)
- [ ] Constants in constant class, not inline magic values
- [ ] No direct `sy-*` system field reads outside of designated utility methods

### Advisory (Minor — fix before UAT)
- [ ] ABAP Doc comments on all public methods
- [ ] No single-letter variable names except loop counters
- [ ] Explicit typing — avoid `TYPE REF TO object`

---

## Authorization Concept

```
AUTH_STRATEGY: INSTANCE    # INSTANCE | GLOBAL | NONE
```

### Standard Activity Values (ACTVT)
| Value | Meaning         |
|-------|-----------------|
| `01`  | Create          |
| `02`  | Change/Update   |
| `03`  | Display/Read    |
| `06`  | Delete          |
| `16`  | Execute/Run     |

### Org-Level Auth Fields for This Project
```
# Uncomment the ones that apply:
# ORG_AUTH_FIELD_1: BUKRS   # Company Code
# ORG_AUTH_FIELD_2: WERKS   # Plant
# ORG_AUTH_FIELD_3: EKORG   # Purchasing Org
# ORG_AUTH_FIELD_4: VKORG   # Sales Org
```

---

## Fiori / UI5 Configuration

```
FIORI_THEME:        sap_horizon          # sap_horizon | sap_fiori_3
APP_NAMESPACE:      com.[client].[module] # e.g., com.acme.mm
SEMANTIC_OBJECT_PREFIX: Z[NS]            # e.g., ZMM
LAUNCHPAD_CATALOG:  Z_[NS]_CATALOG       # e.g., Z_MM_CATALOG
LAUNCHPAD_GROUP:    Z_[NS]_GROUP         # e.g., Z_MM_GROUP
```

---

## Integration Points

List any external systems, BAPIs, function modules, or APIs this project calls:

| Interface     | Type         | Object Name              | Direction | Notes                        |
|---------------|--------------|--------------------------|-----------|------------------------------|
| [example]     | BAPI         | `BAPI_PO_CREATE1`        | Outbound  | Called from BIL action       |
| [example]     | RFC           | `Z_GET_APPROVAL_STATUS`  | Inbound   | Called by external system    |
| [example]     | OData V4     | `ZMMSD_PoApproval`       | Outbound  | Consumed by Fiori app        |

---

## Project Knowledge Log

Use this section to record decisions, patterns discovered, and known issues. SAGE reads this
when answering project-specific questions.

### Architecture Decisions
- [DATE] [DECISION]: e.g., "2024-01-15: Decided to use managed RAP for all new BOs — unmanaged only if legacy DB access required"
- [DATE] [DECISION]: e.g., "2024-01-16: All Fiori apps use List Report + Object Page — no freestyle UI5"

### Known Issues and Workarounds
- [DATE] [ISSUE]: e.g., "2024-02-01: CDS value help for I_Plant requires explicit client handling in BTP systems"

### Team Standards
- Code reviews: every PR reviewed by tech lead before transport to QA
- Unit test coverage: minimum 80% of validation methods
- Documentation: technical spec generated by SAGE after each BO completion
- Transport naming: use format `[PROJECT]_[SPRINT]_[FEATURE]` (e.g., `ACME_S03_PO_APPROVAL`)
