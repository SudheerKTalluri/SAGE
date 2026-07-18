---
name: sap-code-review
description: >-
  Use when the user wants to review, audit, check, or improve ABAP code quality. Activates for
  requests like "review this ABAP", "check this code for Clean ABAP", "is this correct RAP code",
  "find bugs in this class", "refactor this method", "code review", or when ABAP code is pasted
  directly into the conversation without explicit instructions.
---

# SAP Clean ABAP Code Review Skill

Perform a structured, scored code review of the provided ABAP code against SAP Clean ABAP
guidelines, S/4HANA 2023/2025 best practices, RAP-specific rules, and security standards.

Always produce:
1. A scored findings report (structured table)
2. A fully refactored clean version of the code
3. A summary verdict

Never produce partial reviews. Never skip the refactored version.

---

## Step 1 — Load Project Context

Before reviewing, check if `project.config.md` exists in the workspace.
Use `read_file` to read `project.config.md`.

If found: extract the Clean ABAP Enforcement Rules section and apply project-specific naming
conventions in your review. Note which namespace and patterns are expected.

If not found: apply standard SAP Clean ABAP guidelines without project-specific context.
Mention in the review header that no project config was found.

---

## Step 2 — Identify the Code Type

Determine which category the submitted code belongs to:

- **RAP Behavior Implementation** — class FOR BEHAVIOR OF, READ ENTITIES, MODIFY ENTITIES
- **RAP Validation** — FOR VALIDATE ON SAVE method
- **RAP Determination** — FOR DETERMINE ON MODIFY method
- **RAP Action** — FOR ACTION method
- **CDS View** — define view entity, define root view entity
- **Behavior Definition** — managed/unmanaged, define behavior for
- **ABAP Class** — CLASS ... DEFINITION / IMPLEMENTATION
- **ABAP Report** — REPORT statement
- **Function Module / Form** — legacy code
- **AMDP** — BY DATABASE PROCEDURE

State the identified code type at the top of the review.

---

## Step 3 — Apply the Review Checklist

Evaluate the code against ALL applicable rules below. For each violation found, record:
- Rule ID
- Severity: CRITICAL / MAJOR / MINOR
- Line number (if identifiable)
- Description of the violation
- Recommended fix (one sentence)

### CRITICAL Rules (transport blockers — must fix)

**CR-01** No `SELECT *` — every SELECT must list explicit fields
**CR-02** No `SELECT ... ENDSELECT` loops — use `SELECT ... INTO TABLE @DATA(lt_result)`
**CR-03** No `MESSAGE ... TYPE 'E'/'A'/'X'` in RAP context — use `reported` and `failed` structures
**CR-04** No `AUTHORITY-CHECK` result ignored — always check `sy-subrc` after authority check
**CR-05** No direct DB write (`INSERT/UPDATE/DELETE/MODIFY` on DDIC tables) inside RAP BIL — use `MODIFY ENTITIES`
**CR-06** No `COMMIT WORK` inside RAP BIL — RAP framework manages commit
**CR-07** No `RAISE EXCEPTION TYPE cx_sy_*` for business errors — use `reported` structure
**CR-08** No dynamic SQL without input validation (`cl_abap_dyn_prg=>check_*` required)
**CR-09** No hardcoded client `MANDT = '100'` in WHERE clauses — use `@sy-mandt` or CDS client handling
**CR-10** No `FORM`/`PERFORM` in new development — use class methods

### MAJOR Rules (fix before code review sign-off)

**MJ-01** No inline declaration used where applicable — `DATA(lv_x)` instead of separate `DATA:` block
**MJ-02** No constructor expression used where applicable — `VALUE #(...)`, `NEW #(...)`, `CORRESPONDING #(...)`
**MJ-03** Method body exceeds 20 lines — extract to private helper methods
**MJ-04** No `MOVE ... TO` — use direct `=` assignment
**MJ-05** Missing `TRY ... CATCH` around calls that raise exceptions (file access, RFC calls, type conversions)
**MJ-06** Commented-out code present — remove before transport
**MJ-07** Magic number/string literals inline — define as constants in a constants class
**MJ-08** Variable name is single letter or meaningless abbreviation (except loop counters `i`, `j`)
**MJ-09** `READ TABLE ... WITH KEY` without `BINARY SEARCH` on sorted tables
**MJ-10** `LOOP AT ... WHERE` instead of `LOOP AT ... INTO DATA(ls) WHERE` with inline declaration
**MJ-11** `sy-subrc` not checked after `READ TABLE`, `FIND`, `AUTHORITY-CHECK`
**MJ-12** `FIELD-SYMBOL` used where `DATA` reference is sufficient and simpler
**MJ-13** `cl_abap_unit_assert` not used in test classes — raw IF checks instead
**MJ-14** Missing `ABSTRACT` or `FINAL` keyword on RAP BIL class definition

### MINOR Rules (advisory — fix before UAT)

**MN-01** Missing ABAP Doc comment (`"!`) on public methods
**MN-02** Parameter names not self-documenting (`iv_x` instead of `iv_amount`)
**MN-03** `TYPE REF TO object` used instead of explicit typed reference
**MN-04** Unnecessary intermediate variable — inline the expression
**MN-05** `CONCATENATE` used instead of string template `|{ }|`
**MN-06** `CONDENSE`/`SHIFT` used instead of `cl_abap_string_utilities` methods
**MN-07** `AT NEW` / `AT END OF` in LOOP — use ABAP 7.40+ group-by or sorted-loop approach
**MN-08** Exception class name does not follow `CX_[NS]_[DESCRIPTION]` pattern

### RAP-Specific Rules

**RAP-01** `READ ENTITIES` not used for reading own BO instances — direct SELECT used instead
**RAP-02** Missing `FIELDS ( ... )` specification in `READ ENTITIES` — reads all fields unnecessarily
**RAP-03** `MODIFY ENTITIES` result not checked — `REPORTED` and `FAILED` structures ignored
**RAP-04** Missing `mapped`, `failed`, `reported` parameter forwarding in action/validation return
**RAP-05** Draft action not declared in BDEF when `with draft` is specified
**RAP-06** Missing `etag master` in BDEF for optimistic locking
**RAP-07** `AUTHORITY-CHECK` not implemented in `FOR INSTANCE AUTHORIZATION` method
**RAP-08** Validation method does not append to both `failed` and `reported` — only one populated
**RAP-09** Determination method missing `MODIFY ENTITIES ... UPDATE FIELDS` — reads but never writes
**RAP-10** Side effects not declared in BDEF for actions that modify other fields

### Performance Rules

**PF-01** N+1 query pattern — SELECT inside a LOOP over a table
**PF-02** Missing secondary index on frequently filtered non-key fields (flag for DBA review)
**PF-03** `ORDER BY` in SELECT on non-index fields — sort in ABAP instead or add index
**PF-04** `LIKE '%value%'` pattern in WHERE clause — prevents index usage, use full-text search
**PF-05** Large internal table processed with `READ TABLE ... WITH KEY` instead of `HASHED TABLE`

---

## Step 4 — Produce the Review Report

Output the review in this exact format:

```
═══════════════════════════════════════════════════════
 SAP CLEAN ABAP CODE REVIEW — [Code Type]
 Reviewed against: SAP S/4HANA 2023 Clean ABAP Guide
 Project config: [Found / Not found]
═══════════════════════════════════════════════════════

VERDICT: [APPROVED / APPROVED WITH MINOR ISSUES / REQUIRES REWORK / BLOCKED]

Score: [X]/100
  Critical violations: [n]  (-15 pts each, blocks transport)
  Major violations:    [n]  (-5 pts each)
  Minor violations:    [n]  (-1 pt each)

───────────────────────────────────────────────────────
 FINDINGS
───────────────────────────────────────────────────────

[For each finding:]
[SEVERITY] [RULE-ID] — [Short title]
  Line ~[N]: [Exact quote of offending code]
  Problem:   [Explanation of why this is wrong]
  Fix:       [One-sentence recommended fix]

───────────────────────────────────────────────────────
 REFACTORED CLEAN VERSION
───────────────────────────────────────────────────────
[Complete refactored code — no stubs, no omissions]

───────────────────────────────────────────────────────
 SUMMARY
───────────────────────────────────────────────────────
[2-4 sentences summarising the main quality issues and
the most impactful improvements made in the refactor]
```

---

## Step 5 — Verdict Rules

Apply these thresholds:

| Verdict                   | Condition                                     |
|---------------------------|-----------------------------------------------|
| `APPROVED`                | Score >= 90, zero CRITICAL findings           |
| `APPROVED WITH MINOR ISSUES` | Score 75–89, zero CRITICAL findings        |
| `REQUIRES REWORK`         | Score 50–74, OR one or more MAJOR findings    |
| `BLOCKED`                 | Any CRITICAL finding present                  |

A `BLOCKED` verdict means the code must not be transported to QA until all CRITICAL violations
are resolved. State this explicitly in the review output.

---

## Step 6 — Handle Edge Cases

**If only a code snippet (not a full class) is provided:**
Review what is visible. Note at the top: "Partial snippet reviewed — full class context not available. CR-04 and CR-07 cannot be fully assessed."

**If a Behavior Definition (BDEF) is provided instead of ABAP:**
Apply only RAP-specific rules (RAP-01 through RAP-10) and structural BDEF rules. Skip ABAP syntax rules.

**If a CDS view is provided:**
Apply: CR-09, PF-01 through PF-05, and CDS-specific checks:
- Missing `@AccessControl.authorizationCheck`
- Missing `@AbapCatalog.viewEnhancementCategory`
- `SELECT *` equivalent: `select from table` without field list
- Missing `@Semantics` on admin fields
- `association` declared but never exposed in field list

**If legacy code (FORM/FUNCTION MODULE) is provided:**
Flag as MJ-14 equivalent: "Legacy construct — migrate to class method". Still review for
all other applicable rules and produce a class-based refactored version.
