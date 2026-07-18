# SAP RAP + Fiori Elements — Starter Plan Template

> **How to use this template:**
> 1. Copy this file and rename it: `[entity-name]-rap-plan.md`
> 2. Find-replace `[ENTITY]`, `[Entity]`, `[NS]`, `[MODULE]`, `[DESCRIPTION]` with your values.
> 3. Fill in the field lists, operations, and requirements in each sub-task.
> 4. Open the plan in Bob (agent mode) and reference it in each implementation sub-task.
>
> **Placeholders:**
> - `[ENTITY]`      — UPPER_CASE entity name used in DDIC/object names (e.g., `LEAVE_REQUEST`)
> - `[Entity]`      — PascalCase entity name used in CDS/class names (e.g., `LeaveRequest`)
> - `[NS]`          — Your Z namespace prefix (e.g., `Z`, `ZHR`, `ZFI`, `ZMM`)
> - `[MODULE]`      — SAP module (e.g., FI, MM, SD, HR, PM, custom)
> - `[DESCRIPTION]` — Short business description (e.g., "Employee Leave Request Management")

---

## Overview

**Business Object:** `[ENTITY]`
**Description:** `[DESCRIPTION]`
**SAP Module:** `[MODULE]`
**Namespace:** `[NS]`
**Draft Handling:** Yes / No
**Fiori App Type:** List Report + Object Page / Worklist / Custom

### Key Fields
| Field Name | Type | Length | Description |
|---|---|---|---|
| `[field_1]` | `[ABAP type]` | `[len]` | `[description]` |
| `[field_2]` | `[ABAP type]` | `[len]` | `[description]` |

### Operations Required
- [ ] Create
- [ ] Update
- [ ] Delete
- [ ] Custom Action: `[ActionName]` — `[description]`
- [ ] Custom Action: `[ActionName]` — `[description]`

---

## Sub-Task 1 — Data Model Design

**Status:** [ ] pending

### Intent
Design and generate the DDIC transparent table, domains, and data elements that form the
persistence layer for the `[ENTITY]` RAP business object.

### Expected Outcomes
- Transparent table `[NS]_[ENTITY]` with all key and data fields, admin fields, and correct data types.
- Any required domain and data element definitions.
- Table is activatable in the ABAP Dictionary (no dependency errors).

### Todo List
1. Define table `[NS]_[ENTITY]` with all fields from the key fields list above.
2. Include standard admin fields: `created_by (SYUNAME)`, `created_at (TIMESTAMPL)`, `last_changed_by (SYUNAME)`, `last_changed_at (TIMESTAMPL)`, `local_last_changed_at (TIMESTAMPL)`.
3. Add `mandt (MANDT)` as first key field (client-dependent table).
4. Create domain `[NS]_[ENTITY]_STATUS` for status field if a status field is required.
5. Create corresponding data element `[NS]_[ENTITY]_STATUS` using the domain.
6. If draft is enabled: generate draft table `[NS]D_[Entity]` with draft admin fields.

### Relevant Context
- Naming: table = `[NS]_[ENTITY]`, draft table = `[NS]D_[Entity]`
- Admin fields must use semantic data elements (`SYUNAME`, `TIMESTAMPL`) for standard RAP integration
- Activate table before creating CDS views

---

## Sub-Task 2 — CDS Interface Views

**Status:** [ ] pending

### Intent
Generate the CDS interface view (BO base view) for `[Entity]`. This is the lowest layer in the
RAP CDS stack and must not contain any UI annotations.

### Expected Outcomes
- CDS interface view `[NS]I_[Entity]` selecting from `[NS]_[ENTITY]`.
- All table fields exposed with correct aliases and semantic annotations.
- Associations defined for all foreign key relationships.
- `@AccessControl.authorizationCheck: #CHECK` active (DCL will be added in Sub-Task 8).
- View is activatable with no syntax errors.

### Todo List
1. Generate `define root view entity [NS]I_[Entity]` selecting from `[NS]_[ENTITY]`.
2. Add `@AbapCatalog.viewEnhancementCategory: [#NONE]`.
3. Add `@ObjectModel.usageType` for transactional processing.
4. Expose all fields; use field aliases matching DDIC field names in PascalCase.
5. Add `@Semantics` annotations for admin fields (`createdBy`, `createdAt`, `lastChangedBy`, etc.).
6. Define `association [1..1] to I_BusinessPartner` (or other relevant standard associations).
7. Define composition/to-parent for any child entities.
8. Add value help associations: `_[ValueHelpEntity]` for each foreign key field.

### Relevant Context
- Interface view naming: `[NS]I_[Entity]`
- Do NOT add `@UI` annotations here — those go in the metadata extension
- Use `$projection.[FieldName]` for redirected associations in child views

---

## Sub-Task 3 — CDS Projection Views

**Status:** [ ] pending

### Intent
Generate the CDS projection view (consumption/UI view) for `[Entity]`. This is the layer exposed
to the OData service and consumed by Fiori Elements.

### Expected Outcomes
- Projection view `[NS]C_[Entity]` built on `[NS]I_[Entity]`.
- `provider contract transactional_query` declared.
- All fields required in the Fiori UI are exposed.
- `@Consumption.valueHelpDefinition` annotations on all foreign key fields.
- View is activatable with no syntax errors.

### Todo List
1. Generate `define root view entity [NS]C_[Entity] provider contract transactional_query`.
2. Select from `[NS]I_[Entity]` as `_[Entity]`.
3. Expose all UI-relevant fields (exclude internal technical fields).
4. Add `@Consumption.valueHelpDefinition` for fields like plant, company code, business partner.
5. Redirect all associations: `_[Association] redirected to composition child [NS]C_[ChildEntity]`.
6. Add `@Search.searchable: true` and `@Search.defaultSearchElement: true` on the main search field.

### Relevant Context
- Projection view naming: `[NS]C_[Entity]`
- `provider contract transactional_query` is mandatory for Fiori Elements List Report / OData V4

---

## Sub-Task 4 — RAP Behavior Definition

**Status:** [ ] pending

### Intent
Generate the behavior definition (`.bdef`) that declares all operations, validations,
determinations, actions, locking, draft, and authorization for `[Entity]`.

### Expected Outcomes
- Behavior definition `[NS]I_[Entity]` fully declared.
- All standard operations (create/update/delete) and custom actions listed.
- All validations and determinations declared with correct trigger conditions.
- Draft table reference included if draft is enabled.
- Syntax-clean and activatable.

### Todo List
1. Declare `managed implementation in class [NS]BP_[Entity] unique`.
2. Add `with draft` + `draft table [NS]D_[Entity]` if draft is required.
3. Declare `define behavior for [NS]I_[Entity] alias [entity]`.
4. Add `lock master`, `authorization master ( instance )`.
5. Declare operations: `create`, `update`, `delete` as needed.
6. Declare each validation: `validation Validate[Field] on save { field [Field]; create; update; }`.
7. Declare each determination: `determination Set[Field] on modify { field [TriggerField]; }`.
8. Declare each action: `action [ActionName] result [1] $self`.
9. Add draft actions if draft enabled: `draft action Edit`, `draft action Activate`, etc.
10. Add `side effects` blocks for actions that change related fields.
11. Add `mapping` block aligning CDS field names to DDIC column names.

### Relevant Context
- BDEF name = interface CDS view name: `[NS]I_[Entity]`
- Implementation class name: `[NS]BP_[Entity]` (later renamed to `ZCL_[NS]BP_[Entity]` as class)
- Validation trigger: `on save` for data consistency, `on modify` for immediate feedback

---

## Sub-Task 5 — RAP Behavior Implementation

**Status:** [ ] pending

### Intent
Generate the ABAP behavior implementation class containing all validation, determination,
action, and authorization logic for `[Entity]`.

### Expected Outcomes
- ABAP class `ZCL_[NS]BP_[Entity]` implementing all methods declared in the `.bdef`.
- Each validation enforces a specific business rule and reports errors via `reported` structure.
- Each determination correctly derives field values and modifies instances via `MODIFY ENTITIES`.
- Each action performs its state transition and returns result.
- Clean ABAP throughout: inline declarations, constructor expressions, no obsolete syntax.

### Todo List
1. Generate class definition `ZCL_[NS]BP_[Entity] ... FOR BEHAVIOR OF [NS]I_[Entity]`.
2. Implement `FOR VALIDATE ON SAVE` for each validation method:
   - `READ ENTITIES ... FIELDS ( ... ) WITH CORRESPONDING #( keys ) INTO DATA(lt_entity)`.
   - Apply business rule.
   - Append to `failed-[entity]` and `reported-[entity]` on violation.
3. Implement `FOR DETERMINE ON MODIFY` for each determination method:
   - Read trigger field value.
   - Calculate derived field.
   - `MODIFY ENTITIES ... UPDATE FIELDS ( [DerivedField] ) WITH ...`.
4. Implement each action method: read, validate, modify, set result.
5. Implement `FOR INSTANCE AUTHORIZATION`:
   - `AUTHORITY-CHECK OBJECT '[NS]_[ENTITY]' ID 'ACTVT' FIELD requested_auth-[entity]-actvt`.
6. Validate inputs before any DB modification (no injection risk).

### Relevant Context
- Use `RAISE SHORTDUMP` only for truly unexpected technical errors
- Use `reported` structure (never `MESSAGE`) for user-facing validation errors
- All DB access inside BIL goes through `READ ENTITIES` / `MODIFY ENTITIES` (not direct Open SQL)

---

## Sub-Task 6 — OData Service Setup

**Status:** [ ] pending

### Intent
Generate the service definition and service binding that expose `[Entity]` as an OData V4
service consumable by Fiori Elements and external clients.

### Expected Outcomes
- Service definition `[NS]SD_[Entity]` exposing the projection view and all value help views.
- Service binding `[NS]SB_[Entity]_O4` of type `OData V4 - UI`.
- Service is activatable and the metadata document is accessible.
- Service URL noted for use in `manifest.json`.

### Todo List
1. Generate service definition `[NS]SD_[Entity]` exposing `[NS]C_[Entity]` as `[Entity]`.
2. Also expose all value help projection views in the same service definition.
3. Generate service binding `[NS]SB_[Entity]_O4` referencing the service definition.
4. Note the service binding URL pattern: `/sap/opu/odata4/sap/[service]/srvd/sap/[srvd]/0001/`.
5. Provide activation instructions (right-click → Publish in ADT).

### Relevant Context
- Service binding naming: `[NS]SB_[Entity]_O4` (suffix `_O4` for OData V4)
- OData V4 - UI binding is required for Fiori Elements `sap.fe.templates`

---

## Sub-Task 7 — Fiori Elements App

**Status:** [ ] pending

### Intent
Generate the Fiori Elements app configuration for a List Report + Object Page (or Worklist)
application consuming the OData V4 service for `[Entity]`.

### Expected Outcomes
- `manifest.json` fully configured with data source, models, routing, and Fiori app metadata.
- `i18n/i18n.properties` with all text keys.
- Launchpad tile configuration (semantic object, action, intent parameters).
- Metadata extension (`[NS]C_[Entity]`.ddlx) with all `@UI` annotations for list, header, facets.

### Todo List
1. Generate `webapp/manifest.json`:
   - `sap.app.dataSources` pointing to OData V4 service URL.
   - `sap.ui5.models.mainModel` using `sap.ui.model.odata.v4.ODataModel`.
   - `sap.ui5.routing.routes`: `[Entity]List` (ListReport target) and `[Entity]Details` (ObjectPage target).
   - `sap.ui5.dependencies.libs`: include `sap.fe.templates`.
   - `sap.fiori.archeType: transactional`.
2. Generate metadata extension `[NS]C_[Entity]`:
   - `@UI.headerInfo` with `typeName`, `typeNamePlural`, `title.value`, `description.value`.
   - `@UI.selectionField` on filterable fields.
   - `@UI.lineItem` with all list columns (position, label, criticality if applicable).
   - `@UI.facet` for Object Page: at minimum `GeneralInfo` and `[Section]` field groups.
   - `@UI.fieldGroup` grouping related fields per facet.
3. Generate `i18n/i18n.properties` with app title, entity labels, action button labels.
4. Document launchpad tile config: semantic object = `[SemanticObject]`, action = `manage`.

### Relevant Context
- List Report template ID: `sap.fe.templates.ListReport`
- Object Page template ID: `sap.fe.templates.ObjectPage`
- `entitySet` in routing must match the entity set name exposed in the service definition

---

## Sub-Task 8 — Authorization Concept

**Status:** [ ] pending

### Intent
Define and implement the authorization concept for `[Entity]`, including the authorization object,
authority checks in the BIL, and CDS access control via DCL.

### Expected Outcomes
- Authorization object `[NS]_[ENTITY]` defined with `ACTVT` and any org-level fields.
- Authority check in the BIL `FOR INSTANCE AUTHORIZATION` method.
- DCL source `[NS]I_[Entity]` restricting CDS access to authorized users.
- Authorization role concept documented.

### Todo List
1. Define authorization object `[NS]_[ENTITY]` (max 10 chars) with fields:
   - `ACTVT` (from class `ACTVT`): activities 01, 02, 03, 06
   - Optional: `[NS]PLANT`, `[NS]CCODE`, or other org-level fields
2. Implement `FOR INSTANCE AUTHORIZATION` in `ZCL_[NS]BP_[Entity]`:
   - Check `ACTVT` 01 for create, 02 for update, 06 for delete, 03 for display.
3. Generate DCL source `[NS]I_[Entity]` with `pfcg_auth` aspect.
4. Document which roles should contain the auth object and with which field values.
5. Ensure `@AccessControl.authorizationCheck: #CHECK` is set on the interface view.

### Relevant Context
- DCL name must match the CDS view entity name exactly
- `pfcg_auth` aspect binds DCL to PFCG role maintenance

---

## Sub-Task 9 — Unit and Integration Tests

**Status:** [ ] pending

### Intent
Generate ABAP Unit Tests covering all validations, determinations, and actions in the
`ZCL_[NS]BP_[Entity]` behavior implementation class.

### Expected Outcomes
- Local test class `LTC_[Entity]_VALIDATION` with at least 2 positive and 2 negative test methods per validation.
- Local test class `LTC_[Entity]_DETERMINATION` verifying each derived field.
- Local test class `LTC_[Entity]_ACTION` verifying each action's state change.
- All tests use test doubles (no real DB access).
- Tests pass with `RISK LEVEL HARMLESS`, `DURATION SHORT`.

### Todo List
1. Set up `CL_CDS_TEST_ENVIRONMENT` for mocking `[NS]I_[Entity]` CDS reads.
2. Set up `CL_OSQL_TEST_ENVIRONMENT` for any direct DDIC table reads.
3. For each validation, generate:
   - `test_[validation]_valid_data_passes` — valid input, assert `failed` is empty.
   - `test_[validation]_invalid_[rule]_fails` — violating input, assert `failed` has 1 entry.
   - `test_[validation]_empty_[field]_fails` — blank mandatory field, assert error reported.
4. For each determination, generate:
   - `test_[determination]_derives_correct_value` — verify output field matches expected.
5. For each action, generate:
   - `test_[action]_transitions_status_correctly` — verify status field after action.
   - `test_[action]_blocked_in_wrong_status` — verify action fails from invalid start state.
6. Run tests via ADT → right-click class → Run As → ABAP Unit Test.

### Relevant Context
- Use `CL_ABAP_UNIT_ASSERT=>assert_equals`, `assert_not_initial`, `assert_initial`, `fail`
- Test doubles must be set up in `CLASS_SETUP` and torn down in `CLASS_TEARDOWN`

---

## Sub-Task 10 — Documentation and Transport Strategy

**Status:** [ ] pending

### Intent
Generate the technical specification document and define the transport request strategy
for promoting `[Entity]` RAP solution from DEV to QA to PROD.

### Expected Outcomes
- Technical specification markdown document covering all artifacts, data flows, and interfaces.
- Transport strategy table with correct object types and transport sequence.
- Activation sequence documented to avoid dependency errors during import.

### Todo List
1. Generate technical specification covering:
   - Business requirement summary
   - Data model (table structure, field descriptions)
   - CDS view hierarchy diagram (interface → projection → service)
   - RAP operations and business rules per validation/determination
   - Authorization concept
   - Integration points (if any: BAPIs called, events raised, APIs consumed)
2. Define transport strategy:

| Sequence | Object Type | Object Name | Transport Type |
|---|---|---|---|
| 1 | TABU (Dict) | `[NS]_[ENTITY]` | Workbench (dict) |
| 2 | DDLS (CDS) | `[NS]I_[Entity]` | Workbench |
| 3 | DDLS (CDS) | `[NS]C_[Entity]` | Workbench |
| 4 | BDEF | `[NS]I_[Entity]` | Workbench |
| 5 | CLAS | `ZCL_[NS]BP_[Entity]` | Workbench |
| 6 | DDLX | `[NS]C_[Entity]` | Workbench |
| 7 | SRVD | `[NS]SD_[Entity]` | Workbench |
| 8 | SRVB | `[NS]SB_[Entity]_O4` | Workbench |
| 9 | DCLS | `[NS]I_[Entity]` | Workbench |
| 10 | SICF (Fiori app) | `[NS]_[ENTITY]_APP` | Workbench |

3. Document mandatory activation sequence (must follow dependency order above).
4. Note any manual post-import steps (service binding publish, launchpad tile assignment).

### Relevant Context
- All RAP objects are Workbench transports (not Customizing)
- Service binding must be manually published after transport import in target system
- Launchpad tile configuration may require a separate Customizing transport (system-specific)

---

## Plan Validation Checklist

- [ ] Sub-Task 1: DDIC table created and activated
- [ ] Sub-Task 2: CDS interface view activated
- [ ] Sub-Task 3: CDS projection view activated
- [ ] Sub-Task 4: Behavior definition activated (no syntax errors)
- [ ] Sub-Task 5: Behavior implementation class created, all methods implemented
- [ ] Sub-Task 6: Service definition and binding activated; metadata document accessible
- [ ] Sub-Task 7: Fiori app runs on launchpad; List Report and Object Page load
- [ ] Sub-Task 8: Authorization check blocks unauthorized users; DCL restricts CDS reads
- [ ] Sub-Task 9: All unit tests pass (0 failures, 0 errors)
- [ ] Sub-Task 10: Technical spec complete; transport strategy reviewed and approved
