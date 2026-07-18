---
name: sap-rap-fiori
description: >-
  Use when the user wants to build, scaffold, or generate SAP RAP business objects, CDS views,
  ABAP behavior definitions, behavior implementations, OData V4 services, Fiori Elements apps,
  metadata extensions, authorization objects, or ABAP unit tests for an S/4HANA RAP scenario.
  Also activates for requests like "create a RAP BO", "generate CDS views for [entity]",
  "build a Fiori Elements list report", or "implement RAP validations/determinations/actions".
---

# SAP RAP + Fiori Elements — End-to-End Artifact Generation Skill

Follow these steps in order to generate a complete, production-ready RAP + Fiori Elements solution.
Never skip a step. Generate complete code for every artifact — no stubs, no TODOs.

---

## Step 1 — Gather Requirements

Use the `ask_followup_question` tool to clarify the scenario before generating any code.

Ask:
1. **Business entity name** — What is the main business object? (e.g., Purchase Requisition, Sales Order, Leave Request, Equipment Notification)
2. **Key fields** — What are the primary key fields and main data fields? (names, types, lengths)
3. **Operations needed** — Which standard CRUD operations plus which custom actions? (create, update, delete, approve, reject, submit, post, etc.)
4. **Draft handling** — Is draft/save-as-draft required? (yes/no)
5. **Fiori app type** — List Report + Object Page, Worklist, or custom?
6. **SAP module context** — Which SAP module does this belong to? (FI, MM, SD, PP, PM, HR, custom Z-namespace)
7. **Namespace** — What Z/Y namespace to use? (e.g., Z, ZFIN, ZMM, ZAPP)
8. **Authorization** — Any specific authorization objects to check? Or generate a standard one?

Do NOT proceed to Step 2 until you have at least: entity name, key fields, namespace, and required operations.

---

## Step 2 — Generate the Data Model

Generate the DDIC transparent table definition.

Naming conventions:
- Table: `Z[NS]_[ENTITY]` (e.g., `ZAPP_LEAVE_REQ`)
- Use `mandt` as client field (type `MANDT`)
- Include standard administrative fields: `created_by`, `created_at`, `last_changed_by`, `last_changed_at`, `local_last_changed_at`
- Use semantic data elements where they exist (e.g., `UNAME`, `TIMESTAMP`, `TIMESTAMPL`)
- Set `@EndUserText.label` on every field

Output format: DDL Source (TADIR type `TABU` or `DTEL`/`DOMA` as needed).

Also generate:
- Any required domain definitions (`DDIC Domain`)
- Data element definitions with search help references where applicable

---

## Step 3 — Generate CDS Interface View (Base View)

Generate the **CDS Interface View** (also called the BO view or base view).

Naming: `Z[NS]I_[Entity]` (e.g., `ZAPPI_LeaveRequest`)

Include:
- `@AbapCatalog.viewEnhancementCategory: [#NONE]`
- `@AccessControl.authorizationCheck: #CHECK`
- `@EndUserText.label`
- `define root view entity` (for root) or `define view entity` (for child/association)
- All fields from the DDIC table with semantic annotations
- `_Association` navigation properties for parent/child and value help entities
- `@ObjectModel.usageType` annotations
- Key fields marked with `key`
- Correct `association` and `composition` keywords

For child entities use `define view entity ... as select from ... association to parent`.

---

## Step 4 — Generate CDS Projection View (Consumption View)

Generate the **CDS Projection View** on top of the interface view.

Naming: `Z[NS]C_[Entity]` (e.g., `ZAPPC_LeaveRequest`)

Include:
- `@EndUserText.label`
- `define root view entity ... provider contract transactional_query`
- Expose all fields needed in the UI
- `@UI` annotations for field labels, identification, and basic visibility
- `@Consumption.valueHelpDefinition` for foreign key fields (use existing standard value helps like `I_BusinessPartner`, `I_Plant`, etc., or generate Z value help views)
- `_Association` redirections

---

## Step 5 — Generate Behavior Definition

Generate the **Behavior Definition** (`.bdef`).

Naming: same as root CDS interface view `Z[NS]I_[Entity]`

Include:
- `managed` or `unmanaged` keyword (prefer `managed` for new development)
- `implementation in class Z[NS]BP_[Entity] unique`
- `with draft` if draft handling was requested (include `draft table Z[NS]D_[Entity]`)
- Standard operations: `create`, `update`, `delete` as appropriate
- `lock master` on root entity
- `authorization master ( instance )` or `authorization master ( global )`
- All validations: `validation Validate[FieldName] on save { ... }`
- All determinations: `determination Set[FieldName] on modify { ... }`
- All actions: `action [ActionName] result [1] $self`
- Side effects declarations for each action/determination
- `mapping` block from CDS fields to DDIC table fields
- For draft: `draft action Edit`, `draft action Activate`, `draft action Discard`, `draft action Resume`

---

## Step 6 — Generate Behavior Implementation Class

Generate the **Behavior Implementation (BIL) ABAP class**.

Naming: `ZCL_[NS]BP_[Entity]` (e.g., `ZCL_APPBP_LEAVEREQUEST`)

Structure:
```abap
CLASS zcl_[ns]bp_[entity] DEFINITION
  PUBLIC
  ABSTRACT
  FINAL
  FOR BEHAVIOR OF z[ns]i_[entity].

  ...

ENDCLASS.
```

Implement every method declared in the `.bdef`:

**For each Validation:**
- Read all instances using `READ ENTITIES`
- Apply business rule checks
- Report failed instances using `APPEND VALUE #( ... ) TO failed-[entity]`
- Append error messages using `APPEND VALUE #( ... ) TO reported-[entity]`

**For each Determination:**
- Read triggering instances using `READ ENTITIES ... FIELDS ( ... )`
- Calculate/derive field values
- Update using `MODIFY ENTITIES ... UPDATE FIELDS ( ... )`

**For each Action:**
- Read instances with `READ ENTITIES`
- Execute business logic
- Modify state with `MODIFY ENTITIES`
- Set action result with `result`

**Authorization check:**
- Implement `FOR INSTANCE AUTHORIZATION` or `FOR GLOBAL AUTHORIZATION` as declared

Use Clean ABAP throughout:
- Inline declarations everywhere
- `VALUE #()`, `CORRESPONDING #()`, `NEW #()`
- `LOOP AT ... INTO DATA(...)` not `INTO wa`
- Exception classes for errors
- No `WRITE`, no `MESSAGE ... TYPE 'E'` in RAP context — use `reported` structure

---

## Step 7 — Generate Metadata Extension

Generate the **Metadata Extension** (`.ddlx`) for the projection view.

Naming: `Z[NS]C_[Entity]` (same name as projection view)

Include all required `@UI` annotations:
- `@UI.headerInfo` — title, description fields
- `@UI.presentationVariant` — default sort order
- `@UI.selectionField` — which fields appear in the filter bar
- `@UI.lineItem` — columns for the list report table (position, label, importance)
- `@UI.identification` — fields shown on the object page header
- `@UI.facet` — facets/tabs on the object page (FieldGroup, Collection, ReferenceFacet)
- `@UI.fieldGroup` — grouping of fields within a facet
- `@UI.hidden` — for technical/key fields not shown in UI
- `@UI.dataPoint` — for KPI/rating display

---

## Step 8 — Generate Service Definition and Service Binding

**Service Definition** (`.srvd`):
```ddl
@EndUserText.label: '[Entity] Service'
define service Z[NS]SD_[Entity] {
  expose Z[NS]C_[Entity] as [Entity];
  expose Z[NS]C_[ValueHelp] as [ValueHelp];
}
```

**Service Binding** (`.srvb`):
- Type: `OData V4 - UI` for Fiori Elements
- Binding name: `Z[NS]SB_[Entity]_O4`
- Include activation instructions

---

## Step 9 — Generate Authorization Object and DCL

**Authorization Object** (transaction `SU21`-equivalent DDL):
- Object name: `Z[NS]_[ENTITY]` (max 10 chars)
- Fields: `ACTVT` (activity: 01=create, 02=change, 03=display, 06=delete) plus any org-level fields

**Authority Check in BIL:**
```abap
AUTHORITY-CHECK OBJECT 'Z[NS]_[ENTITY]'
  ID 'ACTVT' FIELD '02'.
IF sy-subrc <> 0.
  " report authorization failure
ENDIF.
```

**DCL Source** for CDS access control:
```ddl
@MappingRole: true
define role Z[NS]I_[Entity] {
  grant select on Z[NS]I_[Entity]
    where ( [OrgField] ) = aspect pfcg_auth( Z[NS]_[ENTITY], [OrgField], ACTVT = '03' );
}
```

---

## Step 10 — Generate ABAP Unit Tests

Generate a local test class inside the BIL class file.

Cover:
- Each validation: happy path + at least 2 negative cases
- Each determination: verify field is correctly derived
- Each action: verify state transition is correct
- Authorization: verify correct behavior when auth is missing

Use:
- `CL_ABAP_TESTDOUBLE` for dependency injection
- `CDS Test Double Framework` (`CL_CDS_TEST_ENVIRONMENT`) for CDS-based reads
- `OSQL Test Double Framework` (`CL_OSQL_TEST_ENVIRONMENT`) for direct DB reads
- `CL_ABAP_UNIT_ASSERT` for all assertions

Structure:
```abap
CLASS ltc_[entity]_validation DEFINITION FINAL FOR TESTING
  RISK LEVEL HARMLESS
  DURATION SHORT.
  ...
ENDCLASS.
```

---

## Step 11 — Generate Fiori Elements App Configuration

Generate:
- **`manifest.json`** with:
  - `sap.app`: id, title, description, applicationVersion, dataSources (OData V4)
  - `sap.ui5`: dependencies (sap.fe.templates), models (mainModel binding to OData service),
    routing (targets: ListReport, ObjectPage), contentDensities
  - `sap.fiori`: registrationIds, archeType: transactional
- **Launchpad tile configuration**:
  - Semantic Object: `Z[Entity]` (or standard semantic object if applicable)
  - Action: `manage`, `display`, `create`
  - Parameters: optional default filter values
- **`i18n/i18n.properties`** with all UI text keys

---

## Step 12 — Generate Technical Specification Summary

Produce a markdown technical specification table covering:

| Artifact | Object Name | Type | Description |
|---|---|---|---|
| DDIC Table | `Z[NS]_[ENTITY]` | Transparent Table | Main persistence |
| Interface View | `Z[NS]I_[Entity]` | CDS View Entity | BO base view |
| Projection View | `Z[NS]C_[Entity]` | CDS View Entity | UI consumption view |
| Behavior Definition | `Z[NS]I_[Entity]` | BDEF | RAP operations |
| Behavior Implementation | `ZCL_[NS]BP_[Entity]` | ABAP Class | Business logic |
| Metadata Extension | `Z[NS]C_[Entity]` | DDLX | UI annotations |
| Service Definition | `Z[NS]SD_[Entity]` | SRVD | OData exposure |
| Service Binding | `Z[NS]SB_[Entity]_O4` | SRVB | OData V4 UI binding |
| Authorization Object | `Z[NS]_[ENTITY]` | Auth Object | Field-level auth |
| DCL Source | `Z[NS]I_[Entity]` | DCL | CDS access control |
| Draft Table | `Z[NS]D_[Entity]` | Transparent Table | Draft persistence |
| Unit Test Class | `ZCL_[NS]BP_[Entity]` | ABAP Class (local) | Local test classes |

Also include:
- Transport strategy: one transport per artifact type (dict objects, programs, Fiori)
- Activation sequence: table → domain/DE → CDS views (bottom-up) → BDEF → class → service → DCL
- Known dependencies and constraints
