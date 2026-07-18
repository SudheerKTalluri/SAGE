# ============================================================
# Create-SAGE-TechSpec.ps1
# Generates SAGE-Technical-Specification.docx via Office COM
# Pure ASCII strings only
# ============================================================

$OutputPath = Join-Path $PSScriptRoot "..\deliverables\SAGE-Technical-Specification.docx"
$OutputPath = [System.IO.Path]::GetFullPath($OutputPath)

$DARK   = "1F2328"; $PURPLE = "7C5CD8"; $BLUE = "3B82D4"
$GREEN  = "34D399"; $AMBER  = "FBB724"; $RED  = "EF4444"
$SURF   = "F7F8FA"; $BORDER = "E5E7EB"; $MUTED = "57606A"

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
    $para.Range.Font.Color = RGBFromHex $DARK
    $para.Range.InsertParagraphAfter()
}

function Add-Heading2 { param($doc,[string]$Text)
    $para = $doc.Content.Paragraphs.Add()
    $para.Range.Text = $Text
    try { $para.Style = $doc.Styles("Heading 2") } catch {}
    $para.Range.Font.Color = RGBFromHex $DARK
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
    try { $para.Style = $doc.Styles("List Bullet") } catch {
        $para.Range.Text = "  - $Text"
    }
    $para.Range.InsertParagraphAfter()
}

function Add-Code { param($doc,[string]$Text)
    $para = $doc.Content.Paragraphs.Add()
    $para.Range.Text = $Text
    $para.Range.Font.Name = "Consolas"
    $para.Range.Font.Size = 9
    $para.Range.Font.Color = RGBFromHex "1f2328"
    $para.Range.ParagraphFormat.LeftIndent = 36
    $para.Range.ParagraphFormat.SpaceBefore = 2
    $para.Range.ParagraphFormat.SpaceAfter  = 2
    $shading = $para.Range.ParagraphFormat.Shading
    $shading.BackgroundPatternColor = RGBFromHex "F7F8FA"
    $para.Range.InsertParagraphAfter()
}

function Add-SimpleTable {
    param($doc, [string[]]$Headers, [string[][]]$Rows, [string]$HdrBG = "1F2328")
    $tbl = $doc.Tables.Add($doc.Content.Paragraphs.Last.Range,
        ($Rows.Count + 1), $Headers.Count)
    $tbl.Style = "Table Grid"
    for ($c = 0; $c -lt $Headers.Count; $c++) {
        $cell = $tbl.Cell(1, $c+1)
        $cell.Range.Text = $Headers[$c]
        $cell.Range.Font.Bold = $true
        $cell.Range.Font.Size = 10
        $cell.Range.Font.Color = RGBFromHex "FFFFFF"
        $cell.Shading.BackgroundPatternColor = RGBFromHex $HdrBG
    }
    for ($r = 0; $r -lt $Rows.Count; $r++) {
        $bgc = if ($r % 2 -eq 0) { "FFFFFF" } else { "F7F8FA" }
        for ($c = 0; $c -lt $Rows[$r].Count; $c++) {
            $cell = $tbl.Cell($r+2, $c+1)
            $cell.Range.Text = $Rows[$r][$c]
            $cell.Range.Font.Size = 10
            $cell.Shading.BackgroundPatternColor = RGBFromHex $bgc
        }
    }
    $doc.Content.Paragraphs.Add() | Out-Null
}

function Add-PageBreak { param($doc)
    $rng = $doc.Content
    $rng.Collapse(0)
    $rng.InsertBreak(7)
}

function Add-CalloutBox { param($doc,[string]$Text,[string]$BG="EFF6FF",[string]$FG="1E40AF")
    $para = $doc.Content.Paragraphs.Add()
    $para.Range.Text = $Text
    $para.Range.Font.Color = RGBFromHex $FG
    $para.Range.Font.Bold  = $true
    $para.Range.Font.Size  = 11
    $para.Range.ParagraphFormat.LeftIndent  = 18
    $para.Range.ParagraphFormat.RightIndent = 18
    $para.Range.ParagraphFormat.SpaceBefore = 6
    $para.Range.ParagraphFormat.SpaceAfter  = 6
    $para.Range.ParagraphFormat.Shading.BackgroundPatternColor = RGBFromHex $BG
    $para.Range.InsertParagraphAfter()
}

# ---- LAUNCH WORD ----
Write-Host "Launching Word..." -ForegroundColor Cyan
$word = New-Object -ComObject Word.Application
$word.Visible = $false
$doc = $word.Documents.Add()
$doc.PageSetup.LeftMargin   = 72
$doc.PageSetup.RightMargin  = 72
$doc.PageSetup.TopMargin    = 72
$doc.PageSetup.BottomMargin = 72

# ---- COVER PAGE ----
$titlePara = $doc.Content.Paragraphs.Add()
$titlePara.Range.Text = "SAGE"
$titlePara.Range.Font.Size = 60; $titlePara.Range.Font.Bold = $true
$titlePara.Range.Font.Color = RGBFromHex $PURPLE
$titlePara.Range.ParagraphFormat.Alignment = 1
$titlePara.Range.InsertParagraphAfter()

Add-Body $doc "SAP Accelerated Generation Engine" $true
$doc.Content.Paragraphs.Last.Range.ParagraphFormat.Alignment = 1
$doc.Content.Paragraphs.Last.Range.Font.Size = 22
$doc.Content.Paragraphs.Last.Range.Font.Color = RGBFromHex $DARK

Add-Body $doc "Technical Specification Document"
$doc.Content.Paragraphs.Last.Range.ParagraphFormat.Alignment = 1
$doc.Content.Paragraphs.Last.Range.Font.Size = 16
$doc.Content.Paragraphs.Last.Range.Font.Color = RGBFromHex $MUTED

Add-Body $doc ""

Add-SimpleTable $doc @("Field","Value") @(
    @("Document Title","SAGE Technical Specification"),
    @("Version","1.0"),
    @("Status","Final -- IBM Bob Challenge Submission"),
    @("Platform","IBM Bob"),
    @("SAP Release","S/4HANA 2023 / S/4HANA 2025"),
    @("Author","Generated by SAGE via IBM Bob"),
    @("Classification","Internal / Challenge Submission")
)

Add-CalloutBox $doc "From requirement to production-ready SAP application in one conversation." "F3E8FF" $PURPLE

Add-PageBreak $doc

# ---- SECTION 1 ----
Add-Heading1 $doc "1. Document Purpose"
Add-Body $doc "This document provides the complete technical specification for SAGE (SAP Accelerated Generation Engine), an IBM Bob-powered SAP development productivity platform built for the IBM Bob Challenge."
Add-Body $doc "SAGE solves a specific, measurable problem in SAP S/4HANA consulting: the disproportionate amount of skilled consultant time spent on repetitive artifact generation, documentation, and code review."
Add-Heading2 $doc "In-Scope"
@(
    "IBM Bob custom mode configuration (sap-expert)",
    "Three Bob skills: sap-rap-fiori, sap-code-review, sap-tech-spec",
    "Project memory architecture (project.config.md)",
    "End-to-end RAP + Fiori Elements generation workflow",
    "Code review and quality gate enforcement",
    "Technical specification generation"
) | ForEach-Object { Add-Bullet $doc $_ }
Add-Heading2 $doc "Out-of-Scope"
@(
    "SAP system connectivity or ADT plugin integration (Phase 2)",
    "Automated transport creation (Phase 2)",
    "CI/CD pipeline integration (Phase 2)",
    "Real-time SAP system access (Phase 3)"
) | ForEach-Object { Add-Bullet $doc $_ }

# ---- SECTION 2 ----
Add-Heading1 $doc "2. Solution Overview"
Add-Body $doc "SAGE is a project-aware SAP development co-pilot that operates as a layered configuration on top of IBM Bob. It combines three capabilities into a single consulting accelerator."
Add-SimpleTable $doc @("Capability","Description","Time Impact") @(
    @("Generate","12 production-ready RAP + Fiori artifacts in one guided conversation","2-4 days -> 30-45 min"),
    @("Review","40+ SAP-specific Clean ABAP rules, scored verdict + refactored version","1-3 hours -> under 1 min"),
    @("Document","Complete HTML Technical Specification from artifacts -- always in sync","4-8 hours -> 10 min")
)
Add-Heading2 $doc "What SAGE Is NOT"
@(
    "SAGE is not an SAP system integration tool -- it does not connect to SAP directly",
    "SAGE is not a deployment tool -- generated artifacts require developer review and ADT activation",
    "SAGE is not a replacement for SAP expertise -- it accelerates experts, it does not substitute",
    "SAGE is not a general-purpose chatbot -- it is scoped to SAP S/4HANA workflows"
) | ForEach-Object { Add-Bullet $doc $_ }

# ---- SECTION 3 ----
Add-Heading1 $doc "3. Business Problem Statement"
Add-Heading2 $doc "3.1 Quantified Pain Points"
Add-SimpleTable $doc @("Activity","Manual Effort","Root Cause") @(
    @("RAP BO development (12 artifacts)","2-4 days per BO","Procedural complexity, no automation"),
    @("Technical specification","4-8 hours per BO","Manual writing, spec drifts from code"),
    @("Code review (Clean ABAP)","1-3 hrs per developer","No automated enforcement tool"),
    @("UAT test case creation","1 full day per BO","Manual writing, inconsistent coverage"),
    @("Transport strategy","2-4 hours per release","Manual ordering, error-prone"),
    @("Authorization design","4-8 hours per BO","Added as afterthought, expensive rework"),
    @("Developer onboarding","1-2 days senior time","Tribal knowledge, no persistence")
)
Add-Heading2 $doc "3.2 Root Cause Analysis"
Add-Body $doc "The underlying cause: SAP development requires consistent application of complex procedural knowledge that is highly specific to the platform, project conventions, and team standards -- but this knowledge is not currently encoded anywhere a tool can apply automatically."
Add-Heading2 $doc "3.3 Business Impact"
Add-CalloutBox $doc "6-month S/4HANA implementation  |  10 business objects`n~480 developer-hours on repetitive artifact work  ->  ~60 hours with SAGE`nNet saving: 420 hours = approx. 84,000 USD at 200/hr (conservative estimate)" "D1FAE5" "065F46"

# ---- SECTION 4 ----
Add-Heading1 $doc "4. Architecture Overview"
Add-Heading2 $doc "4.1 Layered Architecture"
Add-Code $doc "LAYER 1 -- IBM BOB PLATFORM"
Add-Code $doc "  Custom Mode: sap-expert"
Add-Code $doc "  Workspace: project.config.md"
Add-Code $doc "  Tool Groups: read / edit / execute / skill / subagent / mode / mcp"
Add-Code $doc ""
Add-Code $doc "LAYER 2 -- SAP SPECIALIZED SKILLS"
Add-Code $doc "  sap-rap-fiori    : 12-step RAP + Fiori generation procedure"
Add-Code $doc "  sap-code-review  : 40+ rule ABAP quality enforcement"
Add-Code $doc "  sap-tech-spec    : HTML technical specification generator"
Add-Code $doc ""
Add-Code $doc "LAYER 3 -- GENERATED SAP ARTIFACTS"
Add-Code $doc "  DDIC -> CDS -> BDEF -> BIL -> Metadata -> Service -> Auth -> Tests"
Add-Code $doc "  Technical Specification -> Transport Checklist -> Review Report"
Add-Heading2 $doc "4.2 Deployment Topology"
Add-SimpleTable $doc @("Component","Location","Type") @(
    @("SAP Expert mode","~/.bob/settings/custom_modes.yaml","Global (all workspaces)"),
    @("sap-rap-fiori skill","~/.bob/skills/sap-rap-fiori/SKILL.md","Global skill"),
    @("sap-code-review skill","~/.bob/skills/sap-code-review/SKILL.md","Global skill"),
    @("sap-tech-spec skill","~/.bob/skills/sap-tech-spec/SKILL.md","Global skill"),
    @("project.config.md","{workspace}/project.config.md","Per-project workspace file"),
    @("Generated artifacts","{workspace}/ or {workspace}/src/","Per-project workspace files")
)

# ---- SECTION 5 ----
Add-Heading1 $doc "5. IBM Bob Configuration"
Add-Heading2 $doc "5.1 Custom Mode: sap-expert"
Add-Body $doc "File: ~/.bob/settings/custom_modes.yaml | Slug: sap-expert | Scope: Global"
Add-Body $doc "The mode embodies the persona of a senior SAP S/4HANA 2023/2025 Technical Architect with deep expertise in ABAP, RAP, CDS, Fiori Elements, OData V4, BTP, authorization design, performance optimization, and transport management."
Add-Heading3 $doc "11-Section Response Format"
@(
    "1. Requirement Understanding",
    "2. Recommended Architecture",
    "3. Technical Design",
    "4. ABAP Development",
    "5. Fiori/UI5",
    "6. Performance Optimization",
    "7. Security",
    "8. Testing",
    "9. Documentation",
    "10. Code Review (when code provided)",
    "11. Output (complete runnable code)"
) | ForEach-Object { Add-Bullet $doc $_ }
Add-Heading2 $doc "5.2 Skill Activation Triggers"
Add-SimpleTable $doc @("Skill","Auto-Activates On","Manual Trigger") @(
    @("sap-rap-fiori","'build a RAP BO', 'create CDS views', 'Fiori app for'","/sap-rap-fiori"),
    @("sap-code-review","'review this ABAP', pasted ABAP code block","/sap-code-review"),
    @("sap-tech-spec","'create technical spec', 'document this BO'","/sap-tech-spec")
)
Add-Heading2 $doc "5.3 Project Memory: project.config.md"
Add-SimpleTable $doc @("Section","Effect on Generated Artifacts") @(
    @("Z_NAMESPACE","Applied to all generated object names"),
    @("Object Naming Pattern table","Every artifact follows the defined pattern"),
    @("Standard Value Help Entities","Used in @Consumption.valueHelpDefinition"),
    @("Standard Administrative Fields","Admin fields with exact semantic annotations"),
    @("Clean ABAP Enforcement Rules","Applied by sap-code-review skill"),
    @("Auth Strategy","Determines authorization master type in BDEF"),
    @("Transport Strategy","Applied to generated transport checklist"),
    @("Project Knowledge Log","Context for project-specific questions")
)

# ---- SECTION 6 ----
Add-Heading1 $doc "6. Component Design"
Add-Heading2 $doc "6.1 SAP Expert Mode"
Add-SimpleTable $doc @("Property","Value") @(
    @("Input","Any user message in an IBM Bob session"),
    @("Processing","Activate S/4HANA 2023/2025 persona, apply 11-section format, bias to modern stack"),
    @("Output","Structured SAP-specific responses with complete runnable code"),
    @("Acceptance Criteria","Mode in picker, 11-section responses, modern ABAP syntax, no obsolete patterns")
)
Add-Heading2 $doc "6.2 sap-rap-fiori Skill"
Add-Body $doc "Purpose: Automate complete end-to-end generation of a SAP RAP business object and its Fiori Elements application in a deterministic 12-step procedure."
Add-SimpleTable $doc @("Step","Artifact","Key Rules Applied") @(
    @("1","Requirements gathering","8 structured questions via ask_followup_question"),
    @("2","DDIC table","Admin fields, domain for status, client field first"),
    @("3","CDS Interface View","@AccessControl #CHECK, @Semantics on admin fields"),
    @("4","CDS Projection View","provider contract transactional_query, value help bindings"),
    @("5","Behavior Definition","managed, draft, lock, auth master, operations, actions, mapping"),
    @("6","Behavior Implementation","READ ENTITIES, MODIFY ENTITIES, reported/failed, feature control"),
    @("7","Metadata Extension","@UI.headerInfo, lineItem, selectionField, facet, fieldGroup"),
    @("8","Service Definition","All entity sets and value help views exposed"),
    @("9","Service Binding","OData V4 - UI type, activation note"),
    @("10","Authorization + DCL","Auth object with ACTVT + org fields, pfcg_auth DCL aspect"),
    @("11","ABAP Unit Tests","Local test classes, CDS/OSQL test doubles, CL_ABAP_UNIT_ASSERT"),
    @("12","Technical Specification","Auto-invokes sap-tech-spec skill for HTML artifact")
)
Add-Heading2 $doc "6.3 sap-code-review Skill"
Add-Body $doc "Scoring Formula: Score = 100 - (Critical x 15) - (Major x 5) - (Minor x 1)"
Add-SimpleTable $doc @("Verdict","Condition") @(
    @("APPROVED","Score >= 90, zero CRITICAL findings"),
    @("APPROVED WITH MINOR ISSUES","Score 75-89, zero CRITICAL findings"),
    @("REQUIRES REWORK","Score 50-74, OR one or more MAJOR findings"),
    @("BLOCKED","Any CRITICAL finding present")
)
Add-Heading2 $doc "6.4 sap-tech-spec Skill"
Add-Body $doc "Generates a complete 12-section Technical Specification as an HTML artifact from the current session artifacts. Always in sync with the code because derived from the same generation step."
Add-Heading2 $doc "6.5 project.config.md -- Project Memory"
Add-Body $doc "Lifecycle: Created once at project start. Updated as decisions are made. Read by SAGE at the start of every session. Committed to project version control alongside the code."

# ---- SECTION 7 ----
Add-Heading1 $doc "7. End-to-End Workflow"
Add-Heading2 $doc "7.1 Standard RAP BO Development Workflow"
@(
    "Step 1: Developer opens IBM Bob, selects SAP Expert mode, SAGE loads project.config.md",
    "Step 2: Developer describes requirement in natural language, sap-rap-fiori skill auto-activates",
    "Step 3: Developer answers 8 clarifying questions (approx 2 minutes)",
    "Step 4: SAGE generates 12 artifacts in dependency order (3 to 5 minutes)",
    "Step 5: sap-tech-spec skill auto-generates HTML Technical Specification",
    "Step 6: Optional -- developer pastes code, sap-code-review produces scored report + refactored version",
    "Step 7: Developer copies artifacts to ADT, activates in dependency order, runs unit tests"
) | ForEach-Object { Add-Bullet $doc $_ }
Add-Heading2 $doc "7.2 Workflow Decision Points"
Add-SimpleTable $doc @("Decision","SAGE Behavior") @(
    @("Draft handling = Yes","Adds 'with draft', generates draft table, adds draft actions"),
    @("Draft handling = No","Standard BDEF without draft"),
    @("Module = MM","Applies MM-specific org fields (WERKS, EKORG) to auth object"),
    @("Module = FI","Applies FI-specific org fields (BUKRS, KOKRS) to auth object"),
    @("project.config.md not found","Uses default SAP naming conventions, notes absence in output")
)

# ---- SECTION 8 ----
Add-Heading1 $doc "8. Security Considerations"
Add-Heading2 $doc "8.1 Enterprise Deployment Model"
Add-Body $doc "IBM Bob runs in the enterprise's local environment. No user messages, generated artifacts, project configurations, or workspace files leave the enterprise boundary. This is a fundamental requirement for SAP consulting projects under client NDAs and data protection regulations."
Add-Heading2 $doc "8.2 Generated Code Security Standards"
@(
    "Every RAP BO includes 'authorization master (instance)' in the BDEF",
    "A FOR INSTANCE AUTHORIZATION method is generated in the BIL class",
    "sy-subrc is always checked after every authority check -- enforced by CR-04 rule",
    "DCL source with pfcg_auth aspect restricts CDS view access at framework level",
    "Dynamic SQL only with cl_abap_dyn_prg validation -- enforced by CR-08 rule",
    "No hardcoded MANDT in WHERE clauses -- enforced by CR-09 rule"
) | ForEach-Object { Add-Bullet $doc $_ }

# ---- SECTION 9 ----
Add-Heading1 $doc "9. Performance Considerations"
Add-Heading2 $doc "9.1 Generated Code Performance Standards"
@(
    "READ ENTITIES with explicit FIELDS specification -- never read all fields unnecessarily",
    "No SELECT inside RAP handler methods -- all data access via READ ENTITIES",
    "MODIFY ENTITIES used for all writes -- single batch operation",
    "Large tables passed by reference not by value",
    "No SELECT * -- enforced by CR-01 rule in every code review"
) | ForEach-Object { Add-Bullet $doc $_ }
Add-Heading2 $doc "9.2 SAGE Session Performance"
Add-SimpleTable $doc @("Request Type","Expected Time") @(
    @("Single artifact (one CDS view)","30-60 seconds"),
    @("Full 12-artifact RAP BO","3-5 minutes"),
    @("Code review (standard class)","30-90 seconds"),
    @("Technical specification","1-3 minutes")
)

# ---- SECTION 10 ----
Add-Heading1 $doc "10. Error Handling"
Add-SimpleTable $doc @("Scenario","SAGE Behavior") @(
    @("Insufficient field information","Skill asks follow-up questions before generating"),
    @("project.config.md missing","Uses generic Z namespace, warns in output"),
    @("Partial code snippet in review","Reviews visible code, notes limitations in report"),
    @("BDEF submitted for review","Applies only RAP-specific and structural rules"),
    @("Legacy FORM-based code","Flags as legacy, generates class-based refactored version")
)

# ---- SECTION 11 ----
Add-Heading1 $doc "11. Maintenance Approach"
Add-Heading2 $doc "11.1 Skill Updates"
Add-Body $doc "Skills are markdown files -- the most maintainable form of knowledge encoding. When SAP releases new features:"
@(
    "Open the relevant SKILL.md file in any text editor",
    "Update the affected step",
    "Save the file -- Bob hot-reloads skills automatically",
    "No redeployment, no retraining, no vendor dependency"
) | ForEach-Object { Add-Bullet $doc $_ }
Add-Heading2 $doc "11.2 project.config.md Maintenance"
Add-SimpleTable $doc @("Event","Required Update") @(
    @("Architecture decision made","Add to Architecture Decisions section"),
    @("New integration point discovered","Add to Integration Points table"),
    @("Known issue identified","Add to Known Issues section"),
    @("New developer joins","Share the workspace -- no other onboarding needed")
)

# ---- SECTION 12 ----
Add-Heading1 $doc "12. Future Enhancements"
Add-Heading2 $doc "Phase 2 -- Extended Skill Suite"
Add-SimpleTable $doc @("Skill","Purpose","Trigger") @(
    @("sap-test-generator","BDEF-to-UAT test cases, 100% rule traceability","'generate test cases'"),
    @("sap-transport","Release checklist, import sequence, release notes","'transport strategy'"),
    @("sap-odata-debug","OData V4 error root cause analysis","OData error messages"),
    @("sap-performance-review","AMDP + SQL optimization guidance","'optimize this SQL'")
)
Add-Heading2 $doc "Phase 3 -- Enterprise Integration"
Add-SimpleTable $doc @("Enhancement","Description") @(
    @("SAP Incident Assistant","Analyze ABAP dump traces (ST22), system log entries, suggest fixes"),
    @("SAP Note Assistant","Find relevant SAP Notes, analyze applicability, guide implementation"),
    @("BTP Integration Advisor","Integration Suite scenario design and mapping generation"),
    @("Project Knowledge Base","Auto-populated from all SAGE sessions, queryable by team")
)

# ---- SECTION 13 ----
Add-Heading1 $doc "13. Example Usage Scenarios"
Add-Heading2 $doc "Scenario A: New Business Object -- Leave Request Management"
Add-Body $doc "Developer types: 'Create a Leave Request approval BO for HCM. Namespace ZHR, draft handling yes.'"
Add-Body $doc "SAGE activates sap-rap-fiori skill, asks 8 questions, reads project.config.md (ZHR namespace, HR module), generates all 12 artifacts with HR-specific authorization fields (PERSA, PERSG), and produces the complete technical specification."
Add-Heading2 $doc "Scenario B: Code Review Before QA Transport"
Add-Body $doc "Developer pastes a behavior implementation class. SAGE activates sap-code-review skill, applies 40+ rules, returns BLOCKED verdict (score 28/100) with 4 critical findings: SELECT *, ignored authority check, direct INSERT in RAP context, SQL injection. Provides complete refactored version."
Add-Heading2 $doc "Scenario C: Client Architecture Review Documentation"
Add-Body $doc "Technical lead types: 'Create the technical specification for the PO Approval BO we just built.' SAGE activates sap-tech-spec skill, reads project.config.md, assembles 12-section spec from session artifacts, generates HTML artifact ready for client review board."

Add-Body $doc ""
Add-CalloutBox $doc "Document generated by SAGE -- SAP Accelerated Generation Engine  |  IBM Bob Platform  |  Version 1.0" "F3E8FF" $PURPLE

# ---- SAVE ----
Write-Host "Saving to: $OutputPath" -ForegroundColor Cyan
$doc.SaveAs2($OutputPath, 16)
$doc.Close()
$word.Quit()
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($word) | Out-Null
[GC]::Collect(); [GC]::WaitForPendingFinalizers()
Write-Host "Done: SAGE-Technical-Specification.docx" -ForegroundColor Green
