# ============================================================
# Create-SAGE-Presentation.ps1
# Generates SAGE-Presentation.pptx using Office COM automation
# Pure ASCII strings only - no smart quotes, no Unicode arrows
# ============================================================

# Load System.Drawing for color conversion
Add-Type -AssemblyName System.Drawing

$OutputPath = Join-Path $PSScriptRoot "..\deliverables\SAGE-Presentation.pptx"
$OutputPath = [System.IO.Path]::GetFullPath($OutputPath)

# ---- Color helpers ----
$DARK   = "1f2328"
$WHITE  = "FFFFFF"
$PURPLE = "7c5cd8"
$BLUE   = "3b82d4"
$GREEN  = "34d399"
$AMBER  = "fbbf24"
$RED    = "ef4444"
$MUTED  = "8b949e"
$LIGHT  = "e6edf3"
$SURF   = "2d3748"

function OleColor([string]$hex) {
    return [System.Drawing.ColorTranslator]::ToOle(
        [System.Drawing.ColorTranslator]::FromHtml("#$hex"))
}

function Add-Slide {
    param($Prs, [int]$Layout)
    return $Prs.Slides.Add($Prs.Slides.Count + 1, $Layout)
}

function Set-SlideBackground {
    param($Slide, [string]$HexColor)
    $Slide.Background.Fill.Visible = $true
    $Slide.Background.Fill.Solid()
    $Slide.Background.Fill.ForeColor.RGB = OleColor $HexColor
    $Slide.FollowMasterBackground = $false
}

function Add-AccentBar {
    param($Slide, [string]$Color)
    $bar = $Slide.Shapes.AddShape(1, 0, 0, 8, 540)
    $bar.Fill.Visible = $true
    $bar.Fill.Solid()
    $bar.Fill.ForeColor.RGB = OleColor $Color
    $bar.Line.Visible = $false
}

function Add-TextBox {
    param($Slide,
          [float]$L, [float]$T, [float]$W, [float]$H,
          [string]$Text,
          [int]$Size = 16,
          [bool]$Bold = $false,
          [string]$FG = "FFFFFF",
          [string]$BG = "",
          [int]$Align = 1)
    $shape = $Slide.Shapes.AddTextbox(1, $L, $T, $W, $H)
    $tf = $shape.TextFrame
    $tf.TextRange.Text = $Text
    $tf.TextRange.Font.Size = $Size
    $tf.TextRange.Font.Bold = $Bold
    $tf.TextRange.Font.Color.RGB = OleColor $FG
    $tf.TextRange.ParagraphFormat.Alignment = $Align
    $tf.WordWrap = $true
    if ($BG -ne "") {
        $shape.Fill.Visible = $true
        $shape.Fill.ForeColor.RGB = OleColor $BG
        $shape.Fill.Solid()
    } else {
        $shape.Fill.Visible = $false
    }
    $shape.Line.Visible = $false
    return $shape
}

function Add-RoundBox {
    param($Slide,
          [float]$L, [float]$T, [float]$W, [float]$H,
          [string]$Text,
          [string]$Fill,
          [string]$BorderColor = "",
          [int]$Size = 12,
          [bool]$Bold = $false,
          [string]$FG = "FFFFFF",
          [int]$Align = 2)
    $box = $Slide.Shapes.AddShape(5, $L, $T, $W, $H)
    $box.Fill.Solid()
    $box.Fill.ForeColor.RGB = OleColor $Fill
    if ($BorderColor -ne "") {
        $box.Line.Visible = $true
        $box.Line.ForeColor.RGB = OleColor $BorderColor
        $box.Line.Weight = 1.5
    } else {
        $box.Line.Visible = $false
    }
    $box.TextFrame.TextRange.Text = $Text
    $box.TextFrame.TextRange.Font.Size = $Size
    $box.TextFrame.TextRange.Font.Bold = $Bold
    $box.TextFrame.TextRange.Font.Color.RGB = OleColor $FG
    $box.TextFrame.TextRange.ParagraphFormat.Alignment = $Align
    return $box
}

function Add-RectBox {
    param($Slide,
          [float]$L, [float]$T, [float]$W, [float]$H,
          [string]$Text,
          [string]$Fill,
          [string]$BorderColor = "",
          [int]$Size = 12,
          [bool]$Bold = $false,
          [string]$FG = "FFFFFF",
          [int]$Align = 1)
    $box = $Slide.Shapes.AddShape(1, $L, $T, $W, $H)
    $box.Fill.Solid()
    $box.Fill.ForeColor.RGB = OleColor $Fill
    if ($BorderColor -ne "") {
        $box.Line.Visible = $true
        $box.Line.ForeColor.RGB = OleColor $BorderColor
        $box.Line.Weight = 1.5
    } else {
        $box.Line.Visible = $false
    }
    $box.TextFrame.TextRange.Text = $Text
    $box.TextFrame.TextRange.Font.Size = $Size
    $box.TextFrame.TextRange.Font.Bold = $Bold
    $box.TextFrame.TextRange.Font.Color.RGB = OleColor $FG
    $box.TextFrame.TextRange.ParagraphFormat.Alignment = $Align
    return $box
}

function Add-SpeakerNote {
    param($Slide, [string]$Text)
    $Slide.NotesPage.Shapes[2].TextFrame.TextRange.Text = $Text
}

# ---- LAUNCH POWERPOINT ----
Write-Host "Launching PowerPoint..." -ForegroundColor Cyan
$ppt = New-Object -ComObject PowerPoint.Application
$ppt.Visible = 1
$prs = $ppt.Presentations.Add($false)
$prs.PageSetup.SlideWidth  = 720
$prs.PageSetup.SlideHeight = 540
Write-Host "Building slides..." -ForegroundColor Cyan

# ============================================================
# SLIDE 1 -- TITLE
# ============================================================
$s = Add-Slide $prs 12
Set-SlideBackground $s $DARK
Add-AccentBar $s $PURPLE
Add-TextBox $s 24 60  672 60 "SAGE"                                                    72 $true  $PURPLE "" 2 | Out-Null
Add-TextBox $s 24 130 672 40 "SAP Accelerated Generation Engine"                       28 $true  $WHITE  "" 2 | Out-Null
Add-TextBox $s 24 175 672 30 "IBM Bob-Powered SAP Delivery Productivity Platform"       18 $false $MUTED  "" 2 | Out-Null
Add-TextBox $s 24 215 672 50 "From requirement to production-ready SAP app in one conversation." 17 $false $LIGHT "" 2 | Out-Null
Add-TextBox $s 24 380 672 24 "IBM Bob Challenge  |  SAP S/4HANA 2023 / 2025"           13 $false $MUTED  "" 2 | Out-Null

$stats = @(
    @("90%",   "RAP time saved"),
    @("420",   "Dev-hours per project"),
    @("`$84K", "Consulting ROI")
)
$sx = 140
foreach ($st in $stats) {
    $b = Add-RoundBox $s $sx 300 140 70 "$($st[0])`n$($st[1])" $SURF "" 11 $false $MUTED 2
    $b.TextFrame.TextRange.Paragraphs(1).Font.Size  = 28
    $b.TextFrame.TextRange.Paragraphs(1).Font.Bold  = $true
    $b.TextFrame.TextRange.Paragraphs(1).Font.Color.RGB = OleColor $GREEN
    $b.TextFrame.TextRange.Paragraphs(2).Font.Size  = 11
    $b.TextFrame.TextRange.Paragraphs(2).Font.Bold  = $false
    $b.TextFrame.TextRange.Paragraphs(2).Font.Color.RGB = OleColor $MUTED
    $sx += 160
}
Add-SpeakerNote $s "Good morning. I am presenting SAGE -- SAP Accelerated Generation Engine -- an IBM Bob-powered productivity platform for SAP S/4HANA consulting teams. From requirement to production-ready SAP application in one conversation. I will show you a real problem, a real solution, and a live demonstration you can verify right now."

# ============================================================
# SLIDE 2 -- THE PROBLEM
# ============================================================
$s = Add-Slide $prs 12
Set-SlideBackground $s $DARK
Add-AccentBar $s $RED
Add-TextBox $s 24 16 672 36 "The SAP Consulting Productivity Crisis"       24 $true  $WHITE  "" 1 | Out-Null
Add-TextBox $s 24 55 672 22 "Where skilled consultant time is actually going" 14 $false $MUTED "" 1 | Out-Null

$rows = @(
    @("12 RAP artifacts",        "2-4 days",   "Manual, error-prone, no enforcement"),
    @("Technical specification", "4-8 hours",  "Written after the fact, never updated"),
    @("Code review",             "1-3 hrs/dev","Inconsistent, repeated mistakes"),
    @("UAT test cases",          "1 full day", "No traceability to business rules"),
    @("Transport strategy",      "2-4 hours",  "Wrong order can cause PROD failures"),
    @("Developer onboarding",    "1-2 days",   "Tribal knowledge, leaves the project")
)
$ry = 88
foreach ($row in $rows) {
    Add-TextBox $s 24  $ry 260 28 $row[0] 12 $false "e6edf3" | Out-Null
    Add-TextBox $s 290 $ry 110 28 $row[1] 12 $true  $AMBER  | Out-Null
    Add-TextBox $s 406 $ry 290 28 $row[2] 11 $false $MUTED  | Out-Null
    $ry += 30
}

$cb = Add-RoundBox $s 24 385 672 52 "6-month S/4HANA project  |  10 business objects  =  ~480 developer-hours on repetitive work" "2d1b1b" $RED 14 $true $WHITE 2
Add-SpeakerNote $s "Every SAP consulting team faces the same problem. The work is not intellectually hard -- it is repetitively complex. 12 artifacts per business object, strict naming conventions, activation dependency ordering, authorization added as an afterthought. On a 6-month project with 10 business objects, this is over 480 developer-hours of work that adds no business value. This is what SAGE eliminates."

# ============================================================
# SLIDE 3 -- CURRENT LIFECYCLE
# ============================================================
$s = Add-Slide $prs 12
Set-SlideBackground $s $DARK
Add-AccentBar $s $AMBER
Add-TextBox $s 24 16 672 36 "Traditional SAP Development -- Where Time Is Lost"     24 $true  $WHITE  "" 1 | Out-Null
Add-TextBox $s 24 55 672 22 "The bottleneck map: 80% of time in the red zones"      14 $false $MUTED  "" 1 | Out-Null

$phases    = @("Requirement`n1 hr", "Design`n4 hrs", "Development`n2-4 DAYS", "Review`n2-3 hrs", "Documentation`n4-8 HRS", "Testing`n1 DAY")
$bottlenecks = @(2, 4)
$px = 24
for ($i = 0; $i -lt $phases.Count; $i++) {
    if ($i -in $bottlenecks) { $col = $RED } else { $col = $SURF }
    $b = Add-RoundBox $s $px 90 104 60 $phases[$i] $col "" 11 $true $WHITE 2
    if ($i -lt ($phases.Count - 1)) {
        Add-TextBox $s ($px + 108) 112 16 20 ">" 16 $true $MUTED "" 2 | Out-Null
    }
    $px += 120
}

$pain = @(
    "No naming convention enforcement -- inconsistent artifacts across the team",
    "Copy-paste from prior project -- bugs inherit from previous bugs",
    "Authorization designed after UAT -- rework cost is 10x higher",
    "Specs never match implementation -- knowledge lives only in the developer's head",
    "New developer joins -- 2 days of senior time to explain conventions"
)
$py2 = 170
foreach ($p in $pain) {
    Add-TextBox $s 32 $py2 664 22 "  - $p" 12 $false $MUTED | Out-Null
    $py2 += 24
}
Add-SpeakerNote $s "This is the current lifecycle. The red boxes are where SAP developers spend most of their time. Not solving business problems -- creating DDIC tables, copying CDS views from last project, writing specs no one reads. Authorization, testing, and documentation are routinely compressed under project pressure. That is where production incidents originate."

# ============================================================
# SLIDE 4 -- SOLUTION OVERVIEW
# ============================================================
$s = Add-Slide $prs 12
Set-SlideBackground $s $DARK
Add-AccentBar $s $BLUE
Add-TextBox $s 24 16 672 36 "SAGE -- How It Works"                              24 $true  $WHITE "" 1 | Out-Null
Add-TextBox $s 24 55 672 22 "A project-aware co-pilot -- not a code generator"  14 $false $MUTED "" 1 | Out-Null

$flow = @(
    @("Developer Input",          "Plain-English requirement",                        $SURF, $WHITE),
    @("IBM Bob SAP Expert Mode",  "S/4HANA 2023/2025 Persona + 11-section response",  $SURF, $BLUE),
    @("Project Memory",           "project.config.md -- namespace, naming, standards", $SURF, $GREEN),
    @("SAP Specialized Skills",   "sap-rap-fiori  |  sap-code-review  |  sap-tech-spec", $SURF, $PURPLE),
    @("Generated Output",         "12 production-ready artifacts + spec + review",     $SURF, $AMBER)
)
$fy = 90
foreach ($f in $flow) {
    $fb = Add-RoundBox $s 180 $fy 360 44 "$($f[0])`n$($f[1])" $f[2] $f[3] 11 $false $MUTED 2
    $fb.TextFrame.TextRange.Paragraphs(1).Font.Size = 14
    $fb.TextFrame.TextRange.Paragraphs(1).Font.Bold = $true
    $fb.TextFrame.TextRange.Paragraphs(1).Font.Color.RGB = OleColor $f[3]
    $fb.TextFrame.TextRange.Paragraphs(2).Font.Size = 11
    $fb.TextFrame.TextRange.Paragraphs(2).Font.Color.RGB = OleColor $MUTED
    if ($fy -lt 370) {
        Add-TextBox $s 352 ($fy + 46) 16 18 "v" 14 $true $MUTED "" 2 | Out-Null
    }
    $fy += 66
}
Add-SpeakerNote $s "SAGE has three layers. IBM Bob in SAP Expert mode for the S/4HANA 2023/2025 persona. project.config.md for project memory -- your namespace, naming conventions, and standards applied automatically. Three specialized skills that encode SAP best practices as governed, reproducible procedures. The output is not a starting point -- it is production-ready code."

# ============================================================
# SLIDE 5 -- WHY NOT CHATGPT
# ============================================================
$s = Add-Slide $prs 12
Set-SlideBackground $s $DARK
Add-AccentBar $s $PURPLE
Add-TextBox $s 24 16 672 36 "Why Not ChatGPT or Claude?"                              24 $true  $WHITE "" 1 | Out-Null
Add-TextBox $s 24 55 672 22 "Five capabilities that general AI cannot provide"         14 $false $MUTED "" 1 | Out-Null

$hdrs = @("Capability", "ChatGPT / Claude", "SAGE on IBM Bob")
$xpos = @(24, 260, 480)
$hy = 90
for ($c = 0; $c -lt 3; $c++) {
    $hw = if ($c -eq 0) { 230 } else { 214 }
    Add-RectBox $s $xpos[$c] $hy $hw 26 $hdrs[$c] $SURF "" 11 $true $MUTED 1 | Out-Null
}
$hy += 28
$compRows = @(
    @("Project namespace awareness", "Resets each session",        "Reads project.config.md always"),
    @("Naming conventions",          "Generic output",             "YOUR project enforced"),
    @("Artifact dependency order",   "Unknown to model",           "Encoded in skill procedure"),
    @("40+ SAP-specific rules",      "Generic OOP review",         "RAP, CDS, ABAP-specific"),
    @("Enterprise data governance",  "Public cloud -- NDA risk",   "IBM Bob -- stays local")
)
foreach ($r in $compRows) {
    Add-TextBox $s 24  $hy 230 28 $r[0]         12 $false "e6edf3" | Out-Null
    Add-TextBox $s 260 $hy 214 28 "X  $($r[1])" 12 $false $RED    | Out-Null
    Add-TextBox $s 480 $hy 214 28 "OK $($r[2])" 12 $true  $GREEN  | Out-Null
    $hy += 30
}
Add-TextBox $s 24 370 672 36 "A general AI gives generic answers. SAGE gives YOUR answers, for YOUR project, every time." 14 $false $LIGHT "" 2 | Out-Null
Add-SpeakerNote $s "This is the question every judge will have. Context, consistency, and governance. ChatGPT resets every conversation -- no project memory. SAGE reads project.config.md and applies your namespace automatically. ChatGPT gives two developers two different answers. SAGE enforces the same 12-step skill procedure every time. IBM Bob runs locally -- client data never leaves the enterprise boundary."

# ============================================================
# SLIDE 6 -- ARCHITECTURE
# ============================================================
$s = Add-Slide $prs 12
Set-SlideBackground $s $DARK
Add-AccentBar $s $BLUE
Add-TextBox $s 24 16 672 36 "SAGE -- Full Technical Architecture"              24 $true  $WHITE "" 1 | Out-Null
Add-TextBox $s 24 55 672 22 "Three layers  |  Five components  |  One workspace" 14 $false $MUTED "" 1 | Out-Null

$layers = @(
    @("LAYER 1 -- IBM BOB PLATFORM",      "Custom Mode: sap-expert  |  Workspace: project.config.md  |  Tools: read/edit/execute/skill",  $SURF, $PURPLE),
    @("LAYER 2 -- SAP SPECIALIZED SKILLS", "sap-rap-fiori (12-step)  |  sap-code-review (40+ rules)  |  sap-tech-spec (HTML spec)",       $SURF, $BLUE),
    @("LAYER 3 -- GENERATED SAP ARTIFACTS","DDIC | CDS | BDEF | BIL | Metadata | Service | Auth | Tests | Tech Spec | Transport",          $SURF, $GREEN)
)
$ly = 90
foreach ($l in $layers) {
    $lb = Add-RectBox $s 24 $ly 672 60 "$($l[0])`n$($l[1])" $l[2] $l[3] 11 $false $MUTED 1
    $lb.TextFrame.TextRange.Paragraphs(1).Font.Size = 13
    $lb.TextFrame.TextRange.Paragraphs(1).Font.Bold = $true
    $lb.TextFrame.TextRange.Paragraphs(1).Font.Color.RGB = OleColor $l[3]
    $lb.TextFrame.TextRange.Paragraphs(2).Font.Size = 11
    $lb.TextFrame.TextRange.Paragraphs(2).Font.Color.RGB = OleColor $MUTED
    if ($ly -lt 250) { Add-TextBox $s 352 ($ly + 62) 16 18 "v" 14 $true $MUTED "" 2 | Out-Null }
    $ly += 82
}

$files = @(
    "~/.bob/settings/custom_modes.yaml  ->  SAP Expert mode",
    "~/.bob/skills/sap-rap-fiori/SKILL.md  ->  Generation",
    "~/.bob/skills/sap-code-review/SKILL.md  ->  Review",
    "~/.bob/skills/sap-tech-spec/SKILL.md  ->  Documentation",
    "{workspace}/project.config.md  ->  Project memory"
)
$fy2 = 348
foreach ($f in $files) {
    Add-TextBox $s 32 $fy2 664 22 "  - $f" 11 $false $MUTED | Out-Null
    $fy2 += 22
}
Add-SpeakerNote $s "The architecture has three layers. IBM Bob at the top provides the platform -- custom mode for persona, workspace files for project memory, tool groups for file system access. The skills layer encodes SAP best practices as deterministic markdown procedures. The output layer produces actual SAP development artifacts ready to paste into ADT and activate. All configuration is human-readable markdown. Updates take minutes."

# ============================================================
# SLIDE 7 -- RAP GENERATION
# ============================================================
$s = Add-Slide $prs 12
Set-SlideBackground $s $DARK
Add-AccentBar $s $GREEN
Add-TextBox $s 24 16 672 36 "12-Step RAP + Fiori Elements Generation"                       24 $true  $WHITE "" 1 | Out-Null
Add-TextBox $s 24 55 672 22 "Dependency-ordered  |  Project-aware  |  Production-ready"      14 $false $MUTED "" 1 | Out-Null

$steps = @(
    @("1",  "Requirements",          "8 guided questions"),
    @("2",  "DDIC Table",            "Admin fields, domain, draft table"),
    @("3",  "CDS Interface View",    "@AccessControl, @Semantics, assoc"),
    @("4",  "CDS Projection View",   "provider contract, value help"),
    @("5",  "Behavior Definition",   "operations, validations, actions"),
    @("6",  "Behavior Impl.",        "Clean ABAP, READ/MODIFY ENTITIES"),
    @("7",  "Metadata Extension",    "@UI.headerInfo, lineItem, facets"),
    @("8",  "Service Definition",    "OData V4 entity sets exposed"),
    @("9",  "Service Binding",       "OData V4 - UI, activation note"),
    @("10", "Auth + DCL",            "ZPUR_APPROV, pfcg_auth aspect"),
    @("11", "ABAP Unit Tests",       "CDS test doubles, 100% coverage"),
    @("12", "Technical Spec",        "HTML artifact -- always in sync")
)
$cx = 24; $cy = 88; $col = 0
foreach ($step in $steps) {
    $sb = Add-RoundBox $s $cx $cy 156 50 "Step $($step[0])  $($step[1])`n$($step[2])" $SURF $GREEN 9 $false $MUTED 2
    $sb.TextFrame.TextRange.Paragraphs(1).Font.Size = 11
    $sb.TextFrame.TextRange.Paragraphs(1).Font.Bold = $true
    $sb.TextFrame.TextRange.Paragraphs(1).Font.Color.RGB = OleColor $GREEN
    $sb.TextFrame.TextRange.Paragraphs(2).Font.Size = 9
    $sb.TextFrame.TextRange.Paragraphs(2).Font.Color.RGB = OleColor $MUTED
    $col++
    if ($col -eq 4) { $col = 0; $cx = 24; $cy += 56 } else { $cx += 164 }
}
Add-TextBox $s 24 418 672 36 "2-4 days manual  ->  30-45 minutes with SAGE  =  ~90% time reduction" 15 $true $GREEN "" 2 | Out-Null
Add-SpeakerNote $s "Here is the heart of SAGE -- 12 steps, always in this order. The order matters: SAP requires specific activation dependencies. BDEF cannot activate before the CDS interface view. Service binding needs the service definition. SAGE gets this right every time because the procedure is encoded in the skill. Step 11 generates ABAP unit tests covering 100% of declared validation rules. Step 12 auto-generates the technical specification. Total: 30-45 minutes versus 2-4 days."

# ============================================================
# SLIDE 8 -- CODE REVIEW
# ============================================================
$s = Add-Slide $prs 12
Set-SlideBackground $s $DARK
Add-AccentBar $s $RED
Add-TextBox $s 24 16 672 36 "SAGE Code Review -- 40+ Rules, Instant Verdict"             24 $true  $WHITE "" 1 | Out-Null
Add-TextBox $s 24 55 672 22 "CRITICAL | MAJOR | MINOR  --  Score + Verdict + Refactored" 14 $false $MUTED "" 1 | Out-Null

$inText = "INPUT: Flawed ABAP Code`n`nSELECT * FROM zpur_po_approv`n  INTO TABLE @DATA(lt_po).`n`nLOOP AT lt_po INTO ls_po.`n  SELECT SINGLE * FROM lfa1  [N+1]`n  AUTHORITY-CHECK ... [never checked]`n  INSERT zpur_po_approv ... [direct DB]`nENDLOOP."
$inbox = Add-RectBox $s 24 88 320 180 $inText "1a0a0a" $RED 10 $false $LIGHT 1
$inbox.TextFrame.TextRange.Font.Name = "Consolas"

Add-TextBox $s 352 158 36 24 ">>>" 14 $true $BLUE "" 2 | Out-Null

$outText = "VERDICT: BLOCKED (28/100)`n`n[CRITICAL] CR-01: SELECT * full table scan`n[CRITICAL] CR-04: Auth check ignored`n[CRITICAL] CR-05: Direct INSERT in RAP`n[CRITICAL] CR-08: SQL injection risk`n[MAJOR]    MJ-01: No inline declarations`n[MAJOR]    PF-01: SELECT inside LOOP`n`nRefactored clean version: [generated]"
$outbox = Add-RectBox $s 392 88 304 180 $outText "0a1a0a" $GREEN 10 $false $LIGHT 1
$outbox.TextFrame.TextRange.Font.Name = "Consolas"

Add-TextBox $s 24 278 672 28 "Technical lead review: 45 minutes.  SAGE review: under 60 seconds." 14 $true $MUTED "" 2 | Out-Null

$verdicts = @("APPROVED", "APPROVED W/ MINOR ISSUES", "REQUIRES REWORK", "BLOCKED")
$vcols    = @($GREEN, $GREEN, $AMBER, $RED)
$vx = 24
for ($vi = 0; $vi -lt 4; $vi++) {
    $vb = Add-RoundBox $s $vx 320 158 30 $verdicts[$vi] $SURF $vcols[$vi] 10 $true $vcols[$vi] 2
    $vx += 166
}
Add-SpeakerNote $s "The code review skill applies 40 SAP-specific rules. These include RAP-specific patterns that no general AI knows: using MESSAGE TYPE E in a RAP handler is critical -- you must use the REPORTED structure. COMMIT WORK inside a RAP handler corrupts the transaction. The BLOCKED verdict means no transport to QA until all critical findings are resolved. The refactored version is complete and copy-paste ready."

# ============================================================
# SLIDE 9 -- TECH SPEC
# ============================================================
$s = Add-Slide $prs 12
Set-SlideBackground $s $DARK
Add-AccentBar $s $BLUE
Add-TextBox $s 24 16 672 36 "Living Technical Specification -- Always in Sync"         24 $true  $WHITE "" 1 | Out-Null
Add-TextBox $s 24 55 672 22 "Generated FROM the code  |  Not from memory  |  Never out of date" 14 $false $MUTED "" 1 | Out-Null

$sects = @(
    @("1",  "Document Header",      "Version, status, project, author"),
    @("2",  "Business Requirement", "Module, stakeholders, scope"),
    @("3",  "Artifact Inventory",   "12 objects, TADIR types, packages"),
    @("4",  "Data Model",           "All fields, types, admin fields"),
    @("5",  "CDS Hierarchy",        "DDIC -> Interface -> Projection -> Service"),
    @("6",  "Operations & Rules",   "Validations, determinations, actions"),
    @("7",  "UI Design",            "Fiori app, annotations, facets"),
    @("8",  "Authorization",        "Auth object, activity matrix, DCL"),
    @("9",  "Transport Strategy",   "Ordered table, post-import steps"),
    @("10", "Activation Sequence",  "Dependency-ordered numbered steps"),
    @("11", "Known Risks",          "Dependencies, limitations, open items"),
    @("12", "Approval Block",       "Prepared / Reviewed / Approved by")
)
$sc = 0
foreach ($sect in $sects) {
    $bx = if ($sc -lt 6) { 24 }   else { 356 }
    $by = if ($sc -lt 6) { 88 + ($sc * 36) } else { 88 + (($sc - 6) * 36) }
    $sb2 = Add-RectBox $s $bx $by 312 32 "$($sect[0]).  $($sect[1]) -- $($sect[2])" $SURF "" 11 $false $LIGHT 1
    $sb2.TextFrame.TextRange.Paragraphs(1).Font.Bold = $true
    $sc++
}
Add-TextBox $s 24 306 672 36 "Traditional: 6 hours from memory.   With SAGE: 10 minutes, generated from the code." 14 $true $GREEN "" 2 | Out-Null
Add-SpeakerNote $s "Technical documentation is the most consistently skipped activity in SAP projects -- not because consultants are lazy, but because there is always another ticket. SAGE generates the specification FROM the artifacts it just created. The field table matches the DDIC table exactly. The operations table matches the BDEF exactly. This is a living specification -- regenerated automatically whenever the implementation changes."

# ============================================================
# SLIDE 10 -- DEMO SCENARIO
# ============================================================
$s = Add-Slide $prs 12
Set-SlideBackground $s $DARK
Add-AccentBar $s $PURPLE
Add-TextBox $s 24 16 672 36 "Live Demo -- Purchase Order Approval in 5 Minutes"     24 $true  $WHITE "" 1 | Out-Null
Add-TextBox $s 24 55 672 22 "MM module  |  Namespace ZPUR  |  Two-level approval  |  Draft handling" 14 $false $MUTED "" 1 | Out-Null

$segs = @(
    @("0:00", "Hook",         "Without SAGE: 3 days. With SAGE: watch.",            $RED),
    @("0:30", "Requirements", "SAGE asks 8 structured questions",                    $AMBER),
    @("1:30", "Generation",   "12 artifacts generated live",                         $BLUE),
    @("3:30", "Wow Moments",  "Project config + code review + test cases",           $PURPLE),
    @("4:00", "Numbers",      "420 dev-hours saved  |  `$84K per project",           $GREEN),
    @("4:45", "Close",        "SAGE. Built on IBM Bob.",                             $MUTED)
)
$tx = 24
foreach ($seg in $segs) {
    $tb = Add-RectBox $s $tx 88 112 70 "$($seg[0])`n$($seg[1])`n$($seg[2])" $SURF $seg[3] 9 $false $MUTED 2
    $tb.TextFrame.TextRange.Paragraphs(1).Font.Size = 10
    $tb.TextFrame.TextRange.Paragraphs(1).Font.Bold = $true
    $tb.TextFrame.TextRange.Paragraphs(1).Font.Color.RGB = OleColor $seg[3]
    $tb.TextFrame.TextRange.Paragraphs(2).Font.Size = 11
    $tb.TextFrame.TextRange.Paragraphs(2).Font.Bold = $true
    $tb.TextFrame.TextRange.Paragraphs(2).Font.Color.RGB = OleColor $WHITE
    $tb.TextFrame.TextRange.Paragraphs(3).Font.Size = 9
    $tb.TextFrame.TextRange.Paragraphs(3).Font.Color.RGB = OleColor $MUTED
    $tx += 118
}
$artifacts = @(
    "ZPUR_PO_APPROV (DDIC)",
    "ZPURI_PurchaseOrderApproval (CDS Interface)",
    "ZPURC_PurchaseOrderApproval (CDS Projection)",
    "ZPURI_PurchaseOrderApproval.bdef (4 actions, 3 validations)",
    "ZCL_PURBP_PurchaseOrderApproval (BIL class, 300+ lines)",
    "Metadata Extension (traffic lights)",
    "Service Definition + OData V4 Binding",
    "ZPUR_APPROV auth object + DCL",
    "ABAP Unit Tests (100% coverage)",
    "Fiori manifest.json + i18n",
    "HTML Technical Specification"
)
$ay = 176
foreach ($a in $artifacts) {
    Add-TextBox $s 32 $ay 664 18 "  - $a" 10 $false $MUTED | Out-Null
    $ay += 19
}
Add-SpeakerNote $s "The demo scenario is Purchase Order Approval -- common enough that every judge understands it, complex enough to show: two-level approval, draft handling, traffic light status, 4 custom actions, 3 validations, authorization with WERKS and EKORG. I will type the requirement, answer 8 questions in 60 seconds, and watch 12 artifacts appear. Then show the code review BLOCKED verdict. Then the auto-generated technical specification."

# ============================================================
# SLIDE 11 -- PRODUCTIVITY IMPACT
# ============================================================
$s = Add-Slide $prs 12
Set-SlideBackground $s $DARK
Add-AccentBar $s $GREEN
Add-TextBox $s 24 16 672 36 "Estimated Productivity Impact"                                         24 $true  $WHITE "" 1 | Out-Null
Add-TextBox $s 24 55 672 22 "Conservative projections based on SAP consulting benchmarks -- actual results vary" 13 $false $AMBER "" 1 | Out-Null

$impactRows = @(
    @("RAP BO (12 artifacts)",      "2-4 days",      "30-45 min",      "~90%"),
    @("Technical specification",    "4-8 hours",     "10 min auto",    "~97%"),
    @("Code review / developer",    "1-3 hours",     "< 1 min",        "~95%"),
    @("UAT test cases",             "1 full day",    "15 min",         "~97%"),
    @("Transport strategy",         "2-4 hours",     "5 min",          "~96%"),
    @("Developer onboarding",       "1-2 days",      "Self-serve",     "~85%")
)
$iy = 88
foreach ($row in $impactRows) {
    Add-TextBox $s 24  $iy 240 26 $row[0] 12 $false "e6edf3" | Out-Null
    Add-TextBox $s 270 $iy 130 26 $row[1] 12 $false $RED    | Out-Null
    Add-TextBox $s 406 $iy 130 26 $row[2] 12 $true  $GREEN  | Out-Null
    Add-TextBox $s 542 $iy  80 26 $row[3] 13 $true  $BLUE   | Out-Null
    $iy += 28
}
$roi = Add-RoundBox $s 24 268 672 58 "6-month project  |  10 business objects:  ~480 hrs manual  ->  ~60 hrs with SAGE`nNet saving: 420 developer-hours  =  ~`$84,000 at `$200/hr consulting rate" "0a2a0a" $GREEN 14 $true $GREEN 2
Add-SpeakerNote $s "These estimates are grounded in real benchmarks. The 2-4 day RAP BO estimate comes from SAP's own learning journey documentation. The 90% reduction applies to artifact generation and documentation only -- not the full development cycle. Developers still review, activate, and test. Even at 50% of stated estimates, the ROI exceeds 40,000 dollars per project. This compounds across every project in a consulting firm's portfolio."

# ============================================================
# SLIDE 12 -- ROADMAP
# ============================================================
$s = Add-Slide $prs 12
Set-SlideBackground $s $DARK
Add-AccentBar $s $BLUE
Add-TextBox $s 24 16 672 36 "SAGE Roadmap -- Beyond the MVP"                                        24 $true  $WHITE "" 1 | Out-Null
Add-TextBox $s 24 55 672 22 "Skills are markdown files -- SAP updates reflected in minutes, not months" 14 $false $MUTED "" 1 | Out-Null

$roadPhases = @(
    @("Phase 1 -- MVP  [COMPLETE]", $GREEN,
      "sap-expert mode  |  sap-rap-fiori skill (12-step)  |  sap-code-review (40+ rules)",
      "sap-tech-spec  |  project.config.md  |  PO Approval demo  |  15 demo files"),
    @("Phase 2 -- Extended Skill Suite", $AMBER,
      "sap-test-generator: BDEF-to-UAT test cases (100% rule traceability)",
      "sap-transport: release checklist  |  sap-odata-debug  |  sap-performance-review"),
    @("Phase 3 -- Enterprise AI Platform", $BLUE,
      "SAP Incident Assistant  |  SAP Note Assistant  |  BTP Integration Advisor",
      "Project Knowledge Base  |  Team analytics dashboard  |  Multi-project portfolio")
)
$rpy = 90
foreach ($ph in $roadPhases) {
    $pb = Add-RectBox $s 24 $rpy 672 64 "$($ph[0])`n$($ph[2])`n$($ph[3])" $SURF $ph[1] 11 $false $MUTED 1
    $pb.TextFrame.TextRange.Paragraphs(1).Font.Size = 13
    $pb.TextFrame.TextRange.Paragraphs(1).Font.Bold = $true
    $pb.TextFrame.TextRange.Paragraphs(1).Font.Color.RGB = OleColor $ph[1]
    $pb.TextFrame.TextRange.Paragraphs(2).Font.Size = 11
    $pb.TextFrame.TextRange.Paragraphs(2).Font.Color.RGB = OleColor $MUTED
    $pb.TextFrame.TextRange.Paragraphs(3).Font.Size = 11
    $pb.TextFrame.TextRange.Paragraphs(3).Font.Color.RGB = OleColor $MUTED
    $rpy += 78
}
Add-SpeakerNote $s "The roadmap extends SAGE from a development accelerator into a full SAP consulting productivity platform. Phase 2 adds four skills targeting remaining repetitive activities. Phase 3 is the longer vision -- a complete SAP AI co-pilot. Key architectural advantage: skills are markdown files. When SAP releases S/4HANA 2025 with new BDEF keywords, we update one file. No retraining. No redeployment. No vendor dependency."

# ============================================================
# SLIDE 13 -- CONCLUSION
# ============================================================
$s = Add-Slide $prs 12
Set-SlideBackground $s $DARK
Add-AccentBar $s $PURPLE
Add-TextBox $s 24 16 672 36 "SAGE -- Business Value Summary" 24 $true $WHITE "" 1 | Out-Null

$panels = @(
    @("The Problem Solved", "SAP teams spend 80% of time on repetitively complex work. SAGE reclaims that time.", $RED),
    @("The Solution",       "Generate: 12 RAP artifacts  |  Review: 40+ SAP rules  |  Document: Living spec from code", $BLUE),
    @("Why IBM Bob",        "Local enterprise deployment  |  Workspace persistence  |  Skill architecture  |  Hot-reload", $PURPLE)
)
$panx = 24
foreach ($p in $panels) {
    $pb2 = Add-RoundBox $s $panx 60 216 100 "$($p[0])`n$($p[1])" $SURF $p[2] 10 $false $MUTED 2
    $pb2.TextFrame.TextRange.Paragraphs(1).Font.Size = 12
    $pb2.TextFrame.TextRange.Paragraphs(1).Font.Bold = $true
    $pb2.TextFrame.TextRange.Paragraphs(1).Font.Color.RGB = OleColor $p[2]
    $pb2.TextFrame.TextRange.Paragraphs(2).Font.Size = 10
    $pb2.TextFrame.TextRange.Paragraphs(2).Font.Color.RGB = OleColor $MUTED
    $pb2.TextFrame.WordWrap = $true
    $panx += 226
}
Add-TextBox $s 24 172 672 50 "SAGE does not replace SAP consultants.`nIt gives them back the time to do the work only they can do." 16 $false $LIGHT "" 2 | Out-Null

$impact = @(
    "~90% reduction in artifact generation time",
    "~97% reduction in documentation effort",
    "~420 dev-hours saved per project  |  ~`$84K ROI"
)
$iy2 = 240
foreach ($imp in $impact) {
    Add-TextBox $s 32 $iy2 664 26 "  + $imp" 15 $true $GREEN | Out-Null
    $iy2 += 28
}
Add-TextBox $s 24 345 672 40 "SAGE is live. The demo is real. The files are on disk.  Ask to see anything, right now." 15 $true $WHITE "" 2 | Out-Null
Add-SpeakerNote $s "SAP consultants spent years learning ABAP, CDS, RAP, Fiori, authorization design, transport management. Then they spend 80% of their day creating DDIC tables. SAGE gives them that time back. Not theoretically -- the mode is in Bob, the skills are in the filesystem, the project config is in the workspace. Everything I showed today can be verified in five minutes. That is SAGE. Thank you."

# ============================================================
# SAVE
# ============================================================
Write-Host "Saving to: $OutputPath" -ForegroundColor Cyan
$prs.SaveAs($OutputPath)
$prs.Close()
$ppt.Quit()
[System.Runtime.InteropServices.Marshal]::ReleaseComObject($ppt) | Out-Null
[GC]::Collect()
[GC]::WaitForPendingFinalizers()
Write-Host "Done: SAGE-Presentation.pptx" -ForegroundColor Green
