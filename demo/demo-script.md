# SAGE 5-Minute Demo Script
## IBM Bob Challenge — Live Presentation

---

## Pre-Demo Setup (T-30 minutes before presenting)

### Screen Setup
1. IBM Bob open in browser — SAP Expert mode selected (visible in mode picker)
2. `demo/demo-input.md` open in a split panel or second monitor
3. `demo/demo-answers.md` open as reference (print or separate screen)
4. `demo/expected-output/` folder open in file explorer as backup
5. `demo/flawed-code-sample.abap` ready to copy (keep in clipboard)
6. Font size in Bob set to 16px+ for audience visibility
7. Screen resolution: 1920x1080 minimum

### Browser Tabs Pre-Opened
- Tab 1: IBM Bob (main demo)
- Tab 2: Workspace file explorer showing all created files
- Tab 3: `sap-consulting-productivity-solution.md` rendered (backup reference)

### Backup Plan
If live generation is slow or connectivity is an issue:
→ Switch to `demo/expected-output/` and narrate the pre-generated artifacts
→ The demo still works — you are showing the OUTPUTS not the live typing speed

---

## MINUTE 0:00 — 0:30 | THE HOOK

**[Speak]**
> "Every SAP consulting team I've worked with faces the same problem every Monday morning.
> A developer receives a new requirement. Today's example: build a Purchase Order Approval workflow.
> [pause]
> Without a tool like SAGE, the developer opens their ABAP IDE, starts creating a DDIC table,
> then CDS views, then a behavior definition... Three days later, they have something testable.
> Three. Days. For one business object. That happens ten times per project.
>
> With SAGE, watch what happens."

**[Action]**
→ Click into IBM Bob, confirm SAP Expert mode is visible

---

## MINUTE 0:30 — 1:30 | REQUIREMENTS GATHERING

**[Speak]**
> "I'm going to type a simple requirement in plain English. Watch how SAGE responds."

**[Action]**
→ Paste the requirement text from `demo/demo-input.md` into Bob

> "SAGE has activated the sap-rap-fiori skill automatically — it recognized this is a RAP development request.
> Now it's asking me 8 structured questions to understand the business object before generating anything.
> That's the first differentiator: SAGE doesn't guess. It confirms before it generates."

**[Action]**
→ Answer the 8 questions using `demo/demo-answers.md`
→ Keep answers concise — about 30 seconds total

---

## MINUTE 1:30 — 3:30 | ARTIFACT GENERATION (THE MAIN DEMO)

**[Speak as artifacts appear — narrate in real time]**

When DDIC table appears:
> "There's the DDIC table — ZPUR_PO_APPROV — with all fields, admin fields, and our ZPUR namespace applied automatically from the project config."

When CDS views appear:
> "Interface view, projection view — notice the @AccessControl annotation, the @Semantics on admin fields, the value help bindings for Vendor and Company Code using standard SAP entities. All of this is based on SAP best practices, not guesswork."

When BDEF appears:
> "The behavior definition — four custom actions: Approve, Reject, SendBack, Submit. Three validations. Two determinations. All with correct trigger declarations and side effects. A senior developer would spend two hours writing this correctly. SAGE just did it in seconds."

When BIL class appears:
> "The behavior implementation class — 300 lines of Clean ABAP. READ ENTITIES for every data read — never a direct SELECT. MODIFY ENTITIES for every write — never a direct INSERT. The RAP framework manages the transaction. This is production-grade code."

When metadata extension appears:
> "Metadata extension — the UI annotations. Header info, selection fields, list report columns with traffic light criticality for the approval status. The Fiori List Report will render correctly from this."

> "Let me show you the total time: [check elapsed time]. That's everything. All 12 artifacts. From a plain English requirement."

---

## MINUTE 3:30 — 4:00 | THREE WOW MOMENTS

### WOW MOMENT 1: Project Memory (15 seconds)
**[Speak]**
> "Notice every object uses ZPUR — that came from project.config.md. If I had a different project open with namespace ZFI, every artifact would use ZFI. SAGE knows YOUR project."

### WOW MOMENT 2: Code Review (30 seconds)
**[Speak]**
> "Now let me show you what saves our technical leads two hours every sprint."

**[Action]**
→ Paste `demo/flawed-code-sample.abap` into Bob
→ Type: "Review this ABAP code"

**[Speak as results appear]**
> "SAGE identified: a SELECT * full table scan, a SELECT inside a LOOP, an unhandled authority check, and a SQL injection vulnerability. Severity-ranked. With the exact corrected code.
> Score: [read score]. VERDICT: BLOCKED — cannot transport to QA.
> This review used to take our tech lead 45 minutes. SAGE did it in 30 seconds."

### WOW MOMENT 3: Test Cases (15 seconds)
**[Speak]**
> "And every validation in the behavior definition has auto-generated ABAP unit tests.
> [point to the unit test class section]
> ValidatePoNumber has three test cases. ValidateTotalAmount has three.
> Test coverage is 100% of declared rules. By design. Not by effort."

---

## MINUTE 4:00 — 4:45 | THE NUMBERS

**[Speak]**
> "Let me put this in business terms.
>
> One purchase order approval business object — three days of developer work — became 45 minutes.
> The technical specification — six hours of documentation — was generated automatically.
> The code review — two hours of senior time per developer — took 30 seconds.
> The test cases — one full day of QA work — are already written.
>
> On a typical 6-month S/4HANA implementation with 10 business objects,
> SAGE saves 420 developer-hours. At $200 per hour, that's $84,000
> returned to the client or reinvested in higher-value work.
>
> And unlike ChatGPT, SAGE knows THIS project. THIS namespace. THESE conventions.
> Every developer on the team gets the same quality, the same standards, every day."

---

## MINUTE 4:45 — 5:00 | CLOSE

**[Speak]**
> "SAGE doesn't replace SAP consultants. It eliminates the 80% of their day
> that is repetitively complex but not intellectually demanding —
> so they can spend their time on the 20% that actually requires their expertise.
>
> That's SAGE. Built on IBM Bob.
> Thank you."

---

## BACKUP: If Live Generation Takes Too Long

If SAGE is generating slowly (>2 minutes for first response):

**[Speak]**
> "While SAGE is generating — let me show you what the output looks like."
→ Switch to `demo/expected-output/` in the file explorer
→ Walk through pre-generated artifacts one by one
→ Return to Bob for the code review segment (which is faster)

The demo still hits all three wow moments. The pre-generated outputs are real artifacts.

---

## Timing Summary

| Minute | Segment | Action |
|--------|---------|--------|
| 0:00–0:30 | Hook | Describe the problem verbally |
| 0:30–1:30 | Requirements | Paste input, answer 8 questions |
| 1:30–3:30 | Generation | Narrate artifacts as they appear |
| 3:30–4:00 | Wow moments | Project config, code review, test cases |
| 4:00–4:45 | Numbers | Business impact metrics |
| 4:45–5:00 | Close | One-sentence closing |
