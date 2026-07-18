# SAGE Demo — Live Input Text

## Instructions
Copy the text below and paste it into IBM Bob (SAP Expert mode active).
This is the opening message that triggers the sap-rap-fiori skill.

---

## PASTE THIS INTO IBM BOB:

```
I need to build a Purchase Order Approval RAP business object for the MM module.

The business requirement is:
- Purchasing managers submit purchase orders for approval before posting to SAP.
- POs above $50,000 require two-level approval (supervisor + finance director).
- POs below $50,000 require single-level approval.
- Approvers can approve, reject, or send back for revision.
- All approval decisions are logged with timestamp and comments.
- The Fiori app should show a list of pending approvals with traffic light status indicators.

Namespace: ZPUR
Draft handling: Yes (approvers can save partial reviews)
Fiori app type: List Report + Object Page
```

---

## Expected SAGE Response
SAGE will activate the `sap-rap-fiori` skill and ask 8 clarifying questions.
Use `demo/demo-answers.md` for pre-prepared answers to keep the demo moving fast.
