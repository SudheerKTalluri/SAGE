# ============================================================
# Create-SAGE-UserGuide.ps1
# Generates SAGE-User-Guide.docx via Office COM automation
# Pure ASCII strings only
# ============================================================

$OutputPath = Join-Path $PSScriptRoot "..\deliverables\SAGE-User-Guide.docx"
$OutputPath = [System.IO.Path]::GetFullPath($OutputPath)

$DARK = "1F2328"; $PURPLE = "7C5CD8"; $BLUE = "3B82D4"
$GREEN = "34D399"; $AMBER = "FBB724"; $RED = "EF4444"
$SURF = "F7F8FA"; $MUTED = "57606A"

function RGBFromHex([string]$h) {
    $h = $h.TrimStart('#')
    $r = [Convert]::ToInt32($h.Substring(0,2),16)
    $g = [Convert]::ToInt32($h.Substring(2,2),16)
    $b = [Convert]::ToInt32($h.Substring(4,2),16)
    return ($b -shl 16) -bor ($g -shl 8) -bor $r
}

function Add-Heading1 { param($doc,[string]$Text)
    $para = $doc.Content.Paragraphs.Add()
    $para.Range.Text = $Text
    try { $para.Style = $doc.Styles("Heading 1") } catch {}
    $para.Range.InsertParagraphAfter()
}
function Add-Heading2 { param($doc,[string]$Text)
    $para = $doc.Content.Paragraphs.Add()
    $para.Range.Text = $Text
    try { $para.Style = $doc.Styles("Heading 2") } catch {}
    $para.Range.InsertParagraphAfter()
}
function Add-Heading3 { param($doc,[string]$Text)
    $para = $doc.Content.Paragraphs.Add()
    $para.Range.Text = $Text
    try { $para.Style = $doc.Styles("Heading 3") } catch {}
    $para.Range.InsertParagraphAfter()
}
function Add-Body { param($doc,[string]$Text,[bool]$Bold=$false)
    $para = $doc.Content.Paragraphs.Add()
    $para.Range.Text = $Text
    try { $para.Style = $doc.Styles("Normal") } catch {}
    if ($Bold) { $para.Range.Font.Bold = $true }
    $para.Range.InsertParagraphAfter()
}
function Add-Bullet { param($doc,[string]$Text)
    $para = $doc.Content.Paragraphs.Add()
    $para.Range.Text = $Text
    try { $para.Style = $doc.Styles("List Bullet") } catch { $para.Range.Text = "  - $Text" }
    $para.Range.InsertParagraphAfter()
}
function Add-NumberedItem { param($doc,[string]$Text)
    $para = $doc.Content.Paragraphs.Add()
    $para.Range.Text = $Text
    try { $para.Style = $doc.Styles("List Number") } catch { $para.Range.Text = "  $Text" }
    $para.Range.InsertParagraphAfter()
}
function Add-Code { param($doc,[string]$Text)
    $para = $doc.Content.Paragraphs.Add()
    $para.Range.Text = $Text
    $para.Range.Font.Name = "Consolas"
    $para.Range.Font.Size = 9
    $para.Range.Font.Color = RGBFromHex $DARK
    $para.Range.ParagraphFormat.LeftIndent = 36
    $para.Range.ParagraphFormat.SpaceBefore = 2
    $para.Range.ParagraphFormat.SpaceAfter = 2
    $para.Range.ParagraphFormat.Shading.BackgroundPatternColor = RGBFromHex "F7F8FA"
    $para.Range.InsertParagraphAfter()
}
function Add-CalloutBox { param($doc,[string]$Text,[string]$BG="EFF6FF",[string]$FG="1E40AF")
    $para = $doc.Content.Paragraphs.Add()
    $para.Range.Text = $Text
    $para.Range.Font.Color = RGBFromHex $FG
    $para.Range.Font.Bold = $true
    $para.Range.Font.Size = 11
    $para.Range.ParagraphFormat.LeftIndent = 18
    $para.Range.ParagraphFormat.RightIndent = 18
    $para.Range.ParagraphFormat.SpaceBefore = 6
    $para.Range.ParagraphFormat.SpaceAfter = 6
    $para.Range.ParagraphFormat.Shading.BackgroundPatternColor = RGBFromHex $BG
    $para.Range.InsertParagraphAfter()
}
function Add-SimpleTable { param($doc,[string[]]$Headers,[string[][]]$Rows,[string]$HdrBG="1F2328")
    $tbl = $doc.Tables.Add($doc.Content.Paragraphs.Last.Range, ($Rows.Count + 1), $Headers.Count)
    $tbl.Style = "Table Grid"
    for ($c = 0; $c -lt $Headers.Count; $c++) {
        $cell = $tbl.Cell(1,$c+1)
        $cell.Range.Text = $Headers[$c]
        $cell.Range.Font.Bold = $true
        $cell.Range.Font.Size = 10
        $cell.Range.Font.Color = RGBFromHex "FFFFFF"
        $cell.Shading.BackgroundPatternColor = RGBFromHex $HdrBG
    }
    for ($r = 0; $r -lt $Rows.Count; $r++) {
        $bgc = if ($r % 2 -eq 0) { "FFFFFF" } else { "F7F8FA" }
        for ($c = 0; $c -lt $Rows[$r].Count; $c++) {
            $cell = $tbl.Cell($r+2,$c+1)
            $cell.Range.Text = $Rows[$r][$c]
            $cell.Range.Font.Size = 10
            $cell.Shading.BackgroundPatternColor = RGBFromHex $bgc
        }
    }
    $doc.Content.Paragraphs.Add() | Out-Null
}
function Add-Tip { param($doc,[string]$Text)
    Add-CalloutBox $doc "TIP: $Text" "ECFDF5" "065F46"
}
function Add-Warning { param($doc,[string]$Text)
    Add-CalloutBox $doc "IMPORTANT: $Text" "FEF3C7" "92400E"
}
function Add-PageBreak { param($doc)
    $rng = $doc.Content
    $rng.Collapse(0)
    $rng.InsertBreak(7)
}

# ---- LAUNCH WORD ----
Write-Host "Launching Word for User Guide..." -ForegroundColor Cyan
$word = New-Object -ComObject Word.Application
$word.Visible = $false
$doc = $word.Documents.Add()
$doc.PageSetup.LeftMargin = 72
$doc.PageSetup.RightMargin = 72
$doc.PageSetup.TopMargin  = 72
$doc.PageSetup.BottomMargin = 72

# ---- COVER PAGE ----
$tp = $doc.Content.Paragraphs.Add()
$tp.Range.Text = "SAGE"
$tp.Range.Font.Size = 60
$tp.Range.Font.Bold = $true
$tp.Range.Font.Color = RGBFromHex $PURPLE
$tp.Range.ParagraphFormat.Alignment = 1
$tp.Range.InsertParagraphAfter()

Add-Body $doc "SAP Accelerated Generation Engine" $true
$doc.Content.Paragraphs.Last.Range.ParagraphFormat.Alignment = 1
$doc.Content.Paragraphs.Last.Range.Font.Size = 20
$doc.Content.Paragraphs.Last.Range.Font.Color = RGBFromHex $DARK

Add-Body $doc "User Guide and Operating Manual"
$doc.Content.Paragraphs.Last.Range.ParagraphFormat.Alignment = 1
$doc.Content.Paragraphs.Last.Range.Font.Size = 16
$doc.Content.Paragraphs.Last.Range.Font.Color = RGBFromHex $MUTED

Add-Body $doc "How to Use IBM Bob SAGE SAP Development Assistant"
$doc.Content.Paragraphs.Last.Range.ParagraphFormat.Alignment = 1
$doc.Content.Paragraphs.Last.Range.Font.Size = 13
$doc.Content.Paragraphs.Last.Range.Font.Color = RGBFromHex $MUTED

Add-Body $doc ""
Add-SimpleTable $doc @("Field","Value") @(
    @("Audience","SAP Developers, Consultants, Technical Architects"),
    @("Platform","IBM Bob"),
    @("SAP Release","S/4HANA 2023 / S/4HANA 2025"),
    @("Version","1.0")
)
Add-CalloutBox $doc "From requirement to production-ready SAP application in one conversation." "F3E8FF" $PURPLE
Add-PageBreak $doc

# ---- CH 1 ----
Add-Heading1 $doc "1. Introduction"
Add-Body $doc "SAGE (SAP Accelerated Generation Engine) is a project-aware SAP development assistant built on IBM Bob. It transforms a plain-English requirement into a complete, production-ready SAP application -- including all 12 RAP artifacts, a technical specification, automated code review, and a transport checklist -- in a single guided conversation."
Add-SimpleTable $doc @("Capability","What It Replaces","Time Saved") @(
    @("RAP artifact generation","2-4 days manual development","~90%"),
    @("Technical specification","4-8 hours of documentation","~97%"),
    @("Clean ABAP code review","1-3 hours per developer","~95%"),
    @("Test case generation","1 full day of QA work","~97%"),
    @("Transport strategy","2-4 hours per release","~96%")
)
Add-Heading2 $doc "What SAGE Does NOT Do"
@(
    "SAGE does not connect to your SAP system -- it generates code you activate in ADT",
    "SAGE does not create transport requests -- it generates the transport checklist",
    "SAGE does not replace architectural judgment -- it automates procedural execution",
    "SAGE does not guarantee bug-free code -- it generates standards-compliant starting points"
) | ForEach-Object { Add-Bullet $doc $_ }

# ---- CH 2 ----
Add-Heading1 $doc "2. Prerequisites"
Add-Heading2 $doc "Software Requirements"
Add-SimpleTable $doc @("Requirement","Version","Notes") @(
    @("IBM Bob","Latest","Must be installed and running"),
    @("ABAP Development Tools (ADT)","Latest","For activating generated artifacts"),
    @("SAP S/4HANA system","2023 or 2025","For activating and testing"),
    @("Git client (optional)","Any","For version-controlling workspace files")
)
Add-Heading2 $doc "Knowledge Prerequisites"
Add-SimpleTable $doc @("Topic","Level Required") @(
    @("SAP RAP (RESTful Application Programming)","Basic understanding"),
    @("ABAP syntax","Read-level (to review generated code)"),
    @("CDS (Core Data Services)","Basic understanding"),
    @("SAP Fiori Elements","Awareness"),
    @("SAP ADT","Able to create and activate objects")
)
Add-Tip $doc "You do NOT need to be an expert to use SAGE. SAGE is designed so that a developer with basic ABAP knowledge can produce expert-quality artifacts by following the guided workflow."
Add-Heading2 $doc "SAGE Installation Verification"
Add-Body $doc "Confirm these files exist before starting:"
Add-Code $doc "C:\Users\{username}\.bob\settings\custom_modes.yaml  -- must contain sap-expert"
Add-Code $doc "C:\Users\{username}\.bob\skills\sap-rap-fiori\SKILL.md"
Add-Code $doc "C:\Users\{username}\.bob\skills\sap-code-review\SKILL.md"
Add-Code $doc "C:\Users\{username}\.bob\skills\sap-tech-spec\SKILL.md"

# ---- CH 3 ----
Add-Heading1 $doc "3. Opening the IBM Bob SAGE Workspace"
Add-Heading2 $doc "Step 1: Open IBM Bob"
Add-Body $doc "Launch IBM Bob from your desktop or browser. The default workspace is:"
Add-Code $doc "C:\Users\{username}\.bob\playground\"
Add-Heading2 $doc "Step 2: Verify project.config.md Exists"
Add-Body $doc "Open the file explorer panel in Bob and confirm:"
Add-Code $doc "{workspace}/"
Add-Code $doc "  project.config.md          <- SAGE project memory"
Add-Code $doc "  sap-rap-fiori-starter-plan.md"
Add-Code $doc "  demo\"
Add-Heading2 $doc "Step 3: Configure project.config.md"
Add-Body $doc "Open project.config.md and update at minimum:"
Add-Code $doc "## Namespace and Naming Conventions"
Add-Code $doc "Z_NAMESPACE: ZPUR    <- change to your project namespace"
Add-Code $doc ""
Add-Code $doc "## SAP Module Context"
Add-Code $doc "PRIMARY_MODULE: MM   <- change to your module"
Add-Warning $doc "Setting the correct namespace in project.config.md ensures every artifact SAGE generates uses your project's naming conventions automatically."

# ---- CH 4 ----
Add-Heading1 $doc "4. Selecting SAP Expert Mode"
@(
    "In IBM Bob, locate the mode selector at the bottom of the chat interface",
    "Click the mode selector and choose 'SAP Expert' from the list",
    "Verify activation by typing: 'What is SAP RAP?' -- you should see a structured 11-section response"
) | ForEach-Object { Add-NumberedItem $doc $_ }
Add-Heading2 $doc "Troubleshooting Mode Not Appearing"
@(
    "Check that ~/.bob/settings/custom_modes.yaml contains the sap-expert entry",
    "Reload Bob (the mode file hot-reloads, but a full reload resolves display issues)",
    "Verify the YAML file has no syntax errors (no curly quotes, no em-dashes)"
) | ForEach-Object { Add-Bullet $doc $_ }

# ---- CH 5 ----
Add-Heading1 $doc "5. Using the RAP/Fiori Generation Skill"
Add-Heading2 $doc "How to Trigger"
Add-Body $doc "Option A -- Natural language (recommended):"
Add-Code $doc "I need to build a Purchase Order Approval RAP BO for MM module, namespace ZPUR."
Add-Body $doc "Option B -- Explicit skill invocation:"
Add-Code $doc "/sap-rap-fiori"
Add-Heading2 $doc "The 8 Clarifying Questions"
Add-SimpleTable $doc @("Question","Example Answer") @(
    @("Q1: Business entity name","PurchaseOrderApproval"),
    @("Q2: Key fields and data fields","po_approval_uuid (RAW16), po_number (EBELN), vendor_id, total_amount, status"),
    @("Q3: Operations required","create, update, delete; actions: ApprovePO, RejectPO, SendBack"),
    @("Q4: Draft handling","Yes"),
    @("Q5: Fiori app type","List Report + Object Page"),
    @("Q6: SAP module","MM"),
    @("Q7: Namespace","ZPUR"),
    @("Q8: Authorization","Auth object ZPUR_APPROV with ACTVT + WERKS, EKORG")
)
Add-Heading2 $doc "Expected Output"
Add-Body $doc "SAGE generates 12 artifacts in dependency order:"
Add-Code $doc "1.  ZPUR_PO_APPROV              DDIC transparent table"
Add-Code $doc "2.  Domain ZPUR_APPR_STATUS     Status domain with fixed values"
Add-Code $doc "3.  ZPURI_PurchaseOrderApproval CDS interface view"
Add-Code $doc "4.  ZPURC_PurchaseOrderApproval CDS projection view"
Add-Code $doc "5.  ZPURI_PurchaseOrderApproval BDEF (4 actions, 3 validations, 2 determinations)"
Add-Code $doc "6.  ZCL_PURBP_PurchaseOrderApproval BIL class (approx 300 lines Clean ABAP)"
Add-Code $doc "7.  ZPURC_PurchaseOrderApproval DDLX metadata extension"
Add-Code $doc "8.  ZPURSD_PurchaseOrderApproval  Service definition"
Add-Code $doc "9.  ZPURSB_PurchaseOrderApproval_O4 Service binding (OData V4 - UI)"
Add-Code $doc "10. ZPUR_APPROV                 Authorization object + DCL"
Add-Code $doc "11. Local test classes          ABAP unit tests"
Add-Code $doc "12. HTML Technical Specification Artifact"

# ---- CH 6 ----
Add-Heading1 $doc "6. Using the Code Review Skill"
Add-Heading2 $doc "How to Trigger"
Add-Body $doc "Option A -- Paste code and request review:"
Add-Code $doc "[paste ABAP code here]"
Add-Code $doc "Review this code."
Add-Body $doc "Option B -- Explicit:"
Add-Code $doc "/sap-code-review"
Add-Heading2 $doc "Reading the Review Output"
Add-SimpleTable $doc @("Verdict","Meaning","Action Required") @(
    @("APPROVED","Score >= 90, no critical issues","Transport to QA approved"),
    @("APPROVED WITH MINOR ISSUES","Score 75-89, no critical issues","Fix minors in next sprint"),
    @("REQUIRES REWORK","Score 50-74 or major issues","Fix majors before QA transport"),
    @("BLOCKED","Any critical issue present","Must fix before any transport")
)
Add-Tip $doc "The refactored clean version is always complete and copy-paste ready. Not a diff -- the entire corrected class with every changed line marked '#SAGE_REFACTOR: [reason]'."

# ---- CH 7 ----
Add-Heading1 $doc "7. Using the Technical Specification Skill"
Add-Heading2 $doc "How to Trigger"
Add-Body $doc "After a generation session (most common):"
Add-Code $doc "Create the technical specification for the BO we just built."
Add-Body $doc "Explicit invocation:"
Add-Code $doc "/sap-tech-spec"
Add-Heading2 $doc "What the HTML Artifact Contains"
@(
    "Document header with version, status, project metadata",
    "Business requirement summary",
    "Artifact inventory (12 objects, TADIR types, color-coded)",
    "Complete data model (all fields, types, admin fields)",
    "CDS view hierarchy (DDIC -> Interface -> Projection -> Service)",
    "Operations and business rules (validations, determinations, actions)",
    "Authorization concept (auth object, activity matrix, DCL, role recommendations)",
    "Transport strategy (ordered table, post-import steps)",
    "Activation sequence (numbered dependency-ordered steps)",
    "Approval block (prepared by / reviewed by / approved by)"
) | ForEach-Object { Add-Bullet $doc $_ }

# ---- CH 8 ----
Add-Heading1 $doc "8. Using Project Configuration (project.config.md)"
Add-Heading2 $doc "Why It Matters"
Add-Body $doc "project.config.md is the single most impactful file in the SAGE workspace. Without it, SAGE generates generic SAP artifacts. With it, SAGE generates artifacts that follow YOUR project's exact conventions -- automatically, every time, for every developer on the team."
Add-Heading2 $doc "Key Settings"
Add-SimpleTable $doc @("Setting","Effect on Generated Artifacts") @(
    @("Z_NAMESPACE: ZPUR","All object names use ZPUR prefix (ZPUR_PO_APPROV, ZPURI_*, etc.)"),
    @("PRIMARY_MODULE: MM","Auth object gets WERKS + EKORG org-level fields automatically"),
    @("DEFAULT_DRAFT: YES","All BOs generated with draft handling unless you say no"),
    @("AUTH_STRATEGY: INSTANCE","BDEF uses 'authorization master (instance)'"),
    @("Standard value help table","@Consumption.valueHelpDefinition uses I_Supplier vs. a Z value help view")
)
Add-Heading2 $doc "Adding a New Project"
@(
    "Copy project.config.md to the new project workspace",
    "Update all placeholder fields",
    "Set the correct Z_NAMESPACE and PRIMARY_MODULE",
    "Add project-specific business rules to the Project Knowledge Log section",
    "Keep updating it as decisions are made -- treat it as a living document"
) | ForEach-Object { Add-NumberedItem $doc $_ }

# ---- CH 9 ----
Add-Heading1 $doc "9. Complete Walkthrough -- Purchase Order Approval"
Add-Heading2 $doc "Scenario"
Add-Body $doc "Build a complete Purchase Order Approval application: managers submit POs for approval, POs above 50,000 USD require two-level approval, approvers can approve/reject/send-back."
Add-Heading2 $doc "Step 1: Configure project.config.md"
Add-Code $doc "Z_NAMESPACE: ZPUR"
Add-Code $doc "PRIMARY_MODULE: MM"
Add-Code $doc "DEFAULT_DRAFT: YES"
Add-Code $doc "AUTH_STRATEGY: INSTANCE"
Add-Heading2 $doc "Step 2: Activate SAP Expert Mode"
Add-Body $doc "Click the mode picker -> select SAP Expert."
Add-Heading2 $doc "Step 3: Describe the Requirement"
Add-Code $doc "I need to build a Purchase Order Approval RAP BO for MM module."
Add-Code $doc "POs above 50,000 USD require two-level approval."
Add-Code $doc "Approvers: approve, reject, or send back for revision."
Add-Code $doc "Namespace: ZPUR, Draft: Yes, Fiori: List Report + Object Page"
Add-Heading2 $doc "Step 4: Answer the 8 Questions"
Add-Body $doc "Use the demo/demo-answers.md file for pre-prepared answers."
Add-Heading2 $doc "Step 5: Review Generated Artifacts"
@(
    "DDIC table: verify field names, types, admin fields",
    "CDS views: verify associations and value help bindings",
    "BDEF: verify all operations and custom actions",
    "BIL class: review validate_po_number, set_approval_level, approve_po methods",
    "Metadata extension: verify traffic light criticality annotation",
    "Auth object: confirm ACTVT values and WERKS/EKORG org fields"
) | ForEach-Object { Add-Bullet $doc $_ }
Add-Heading2 $doc "Step 6: Generate Technical Specification"
Add-Code $doc "Generate the technical specification for this business object."
Add-Heading2 $doc "Step 7: Code Review"
Add-Code $doc "[paste ZCL_PURBP_PurchaseOrderApproval class]"
Add-Code $doc "Review this BIL class."
Add-Heading2 $doc "Step 8: Activate in ADT (Dependency Order)"
@(
    "Activate ZPUR_PO_APPROV (DDIC table) -- verify in SE11",
    "Activate ZPURI_PurchaseOrderApproval (CDS interface view)",
    "Activate ZPURC_PurchaseOrderApproval (CDS projection view)",
    "Activate ZPURI_PurchaseOrderApproval (BDEF)",
    "Activate ZCL_PURBP_PurchaseOrderApproval (class) -- run unit tests",
    "Activate ZPURC_PurchaseOrderApproval (DDLX metadata extension)",
    "Activate ZPURSD_PurchaseOrderApproval (service definition)",
    "Activate ZPURSB_PurchaseOrderApproval_O4 (service binding) -- Publish manually",
    "Activate ZPURI_PurchaseOrderApproval (DCL source)"
) | ForEach-Object { Add-NumberedItem $doc $_ }
Add-Heading2 $doc "Step 9: Test Fiori App"
@(
    "Launch Fiori Launchpad in your system",
    "Navigate to /ui2/flp#ZPurchaseOrderApproval-manage",
    "Verify List Report loads with selection fields and traffic light status",
    "Verify Object Page shows correct facets and action buttons",
    "Verify draft save works",
    "Verify Approve/Reject/SendBack actions transition status correctly"
) | ForEach-Object { Add-Bullet $doc $_ }

# ---- CH 10 ----
Add-Heading1 $doc "10. Best Practices"
Add-Heading2 $doc "For Developers"
@(
    "Always fill in project.config.md before your first generation -- most of SAGE's value comes from project memory",
    "Answer all 8 clarifying questions specifically -- vague answers produce vague artifacts",
    "Review generated code before activating -- SAGE generates standards-compliant code but you are responsible",
    "Use code review before every transport to QA -- a BLOCKED verdict before QA is a 5-minute fix",
    "Regenerate the technical spec after every significant change -- run /sap-tech-spec, it takes 10 minutes"
) | ForEach-Object { Add-Bullet $doc $_ }
Add-Heading2 $doc "For Technical Leads"
@(
    "Define project.config.md on day 1, not day 30 -- late convention definition means mass artifact renaming",
    "Use SAGE for onboarding -- a new developer opening SAGE gets project-aware answers immediately",
    "Frame code review as: SAGE pre-reviews before I do -- removes defensiveness, increases voluntary usage",
    "Update the Project Knowledge Log regularly -- every architecture decision should be in the log"
) | ForEach-Object { Add-Bullet $doc $_ }
Add-Warning $doc "Never paste client system designs into public AI tools. SAGE runs locally via IBM Bob. Use it for all SAP project work that is subject to client NDA obligations."

# ---- CH 11 ----
Add-Heading1 $doc "11. Troubleshooting Guide"
$issues = @(
    @("SAP Expert mode not in picker","YAML syntax error in custom_modes.yaml -- check for curly quotes or em-dashes","Edit ~/.bob/settings/custom_modes.yaml, fix YAML, reload Bob"),
    @("sap-rap-fiori skill not activating","Skill description does not match phrasing, or SKILL.md frontmatter error","Use explicit trigger /sap-rap-fiori, or check SKILL.md YAML frontmatter"),
    @("Generated artifacts use wrong namespace","project.config.md missing or Z_NAMESPACE not set","Open project.config.md, set Z_NAMESPACE, restart Bob session, regenerate"),
    @("Code review doesn't find obvious violations","sap-code-review skill not activated, code type not identified","Use /sap-code-review, then paste code; add context: 'This is a RAP BIL class'"),
    @("Tech spec HTML artifact incomplete","Insufficient context in session -- artifacts not found","Generate spec in same session as generation, or provide field list explicitly"),
    @("CDS view fails to activate in ADT","Dependencies not activated first, or name exceeds 30 chars","Follow activation sequence in transport checklist; check SE11 for data elements"),
    @("Service binding cannot be published","Service definition not activated, or conflicting service exists","Verify SRVD is activated; check /IWFND/V4_ADMIN for conflicts")
)
Add-SimpleTable $doc @("Problem","Cause","Solution") $issues

# ---- CH 12 ----
Add-Heading1 $doc "12. Frequently Asked Questions"
$faqs = @(
    @("Can I use SAGE without project.config.md?","Yes. SAGE uses default Z namespace when no config is found. A warning appears. For best results, always configure project.config.md first."),
    @("Can SAGE generate child entities?","Yes. Describe the parent-child relationship in your requirement. SAGE generates child CDS views with correct to-parent associations and composition declarations."),
    @("How do I update SAGE for S/4HANA 2025?","Open the relevant SKILL.md file and update the affected steps. Skills hot-reload -- no restart or redeployment needed."),
    @("Can multiple developers use SAGE?","Yes. Share project.config.md via version control. Each developer has their own IBM Bob but reads the same project config."),
    @("Does SAGE work for unmanaged RAP?","Yes. Answer 'unmanaged' when asked about the implementation type. Note: managed RAP is preferred for new development."),
    @("Can SAGE generate for BTP?","SAGE is optimized for on-premise S/4HANA RAP. BTP-specific skills are on the Phase 3 roadmap."),
    @("What if generated code doesn't compile?","Paste the ADT error message into Bob: 'Why does this CDS view fail to activate?' SAGE diagnoses and fixes."),
    @("Is generated code production-ready?","Structurally correct and Clean ABAP compliant, yes. Always review business rules in validations and action state transitions before activating.")
)
foreach ($faq in $faqs) {
    Add-Body $doc "Q: $($faq[0])" $true
    Add-Body $doc "A: $($faq[1])"
    Add-Body $doc ""
}

Add-Body $doc ""
Add-CalloutBox $doc "User Guide generated by SAGE -- SAP Accelerated Generation Engine  |  IBM Bob Platform  |  Version 1.0" "F3E8FF" $PURPLE

# ---- SAVE ----
Write-Host "Saving to: $OutputPath" -ForegroundColor Cyan
$doc.SaveAs2($OutputPath, 16)
$doc.Close()
$word.Quit()
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
[GC]::Collect(); [GC]::WaitForPendingFinalizers()
Write-Host "Done: SAGE-User-Guide.docx" -ForegroundColor Green
