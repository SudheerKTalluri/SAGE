# SAGE Demo — Pre-Prepared Answers to SAGE's Clarifying Questions

Use these answers when SAGE asks its 8 structured questions during the live demo.
Have this file open on a second monitor or printed as a cheat sheet.

---

## Q1: Business Entity Name
**Answer:** PurchaseOrderApproval

## Q2: Key Fields and Data Fields
**Answer:**
```
Key fields:
- po_approval_uuid (RAW 16) — UUID, primary key
- po_number (EBELN, 10 chars) — Purchase Order number

Data fields:
- vendor_id (LIF10, 10 chars) — Vendor number
- company_code (BUKRS, 4 chars) — Company Code
- purchasing_org (EKORG, 4 chars) — Purchasing Organization
- total_amount (WERTV8, 15 dec) — Total PO Amount
- currency (WAERS, 5 chars) — Currency
- approval_status (ZPUR_APPR_STATUS, 1 char) — 0=Pending, 1=Approved, 2=Rejected, 3=Revision
- approval_level (ZPUR_APPR_LEVEL, 1 char) — 1=Single, 2=Two-Level
- approver1_id (UNAME, 12 chars) — First Approver
- approver2_id (UNAME, 12 chars) — Second Approver (for two-level)
- approver1_decision (ZPUR_DECISION, 1 char) — A=Approve, R=Reject, S=Send Back
- approver2_decision (ZPUR_DECISION, 1 char) — A=Approve, R=Reject, S=Send Back
- comments (TEXT255, 255 chars) — Approval comments
- po_description (TEXT40, 40 chars) — PO description
```

## Q3: Operations Required
**Answer:**
```
Standard: create, update, delete (with restrictions)
Custom actions:
- ApprovePO — approver clicks Approve button
- RejectPO  — approver clicks Reject button
- SendBack  — approver sends back for revision
- SubmitForApproval — requester submits draft PO for approval
```

## Q4: Draft Handling
**Answer:** Yes — approvers need to save partial comments before final decision

## Q5: Fiori App Type
**Answer:** List Report + Object Page with action buttons on the Object Page toolbar

## Q6: SAP Module
**Answer:** MM (Materials Management) — ties into ME21N/ME22N purchase order flow

## Q7: Namespace
**Answer:** ZPUR

## Q8: Authorization
**Answer:**
```
Generate a standard auth object ZPUR_APPROV with:
- ACTVT (01=create, 02=change, 03=display, 06=delete)
- WERKS (Plant) as org-level field
- EKORG (Purchasing Organization) as org-level field
Three roles:
- ZPUR_REQUESTER — can create and view
- ZPUR_APPROVER — can view and execute approval actions
- ZPUR_ADMIN — full access
```

---

## Demo Flow Notes

After SAGE receives these answers, it will generate in sequence:
1. DDIC table `ZPUR_PO_APPROV` (~30 seconds)
2. Domain `ZPUR_APPR_STATUS` + Data element
3. CDS Interface View `ZPURI_PurchaseOrderApproval`
4. CDS Projection View `ZPURC_PurchaseOrderApproval`
5. Behavior Definition with 4 actions + 2 validations + 2 determinations
6. Behavior Implementation class `ZCL_PURBP_PurchaseOrderApproval`
7. Metadata Extension with traffic light criticality
8. Service Definition `ZPURSD_PurchaseOrderApproval`
9. Service Binding `ZPURSB_PurchaseOrderApproval_O4`
10. Authorization Object `ZPUR_APPROV` + DCL source
11. ABAP Unit Tests (local test classes)
12. Technical Specification (HTML artifact)

**Total expected time: 3–4 minutes of generation**

---

## After Generation — Wow Moment 1: Tech Spec
Say: "SAGE just generated a complete technical specification automatically.
This document used to take 6 hours to write. Let me show you."
→ The HTML artifact appears with the full spec. Scroll through it briefly.

## After Generation — Wow Moment 2: Code Review
Say: "Now let me show you something that saves our tech leads 2 hours every sprint."
→ Paste `demo/flawed-code-sample.abap` into Bob
→ Say: "Review this ABAP code"
→ SAGE produces scored review report + refactored version

## After Generation — Wow Moment 3: Test Cases
Say: "Every validation in the behavior definition has automatically generated test cases.
No QA engineer needed to write these from scratch."
→ Point to the unit test section in the generated output
→ Highlight that test cases are traced to specific BDEF validations
