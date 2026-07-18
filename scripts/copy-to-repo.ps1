# SAGE Git Setup Script
# Run this from the SAGE-SAP-Accelerated-Generation-Engine directory
# PowerShell 5.1+

$root = Split-Path $PSScriptRoot -Parent
$repo = Join-Path $root "SAGE-SAP-Accelerated-Generation-Engine"

Write-Host "Copying IBM BOB configuration files..." -ForegroundColor Cyan

# 1. Copy custom_modes.yaml
$bobSettings = "C:\Users\$env:USERNAME\.bob\settings\custom_modes.yaml"
if (Test-Path $bobSettings) {
    Copy-Item $bobSettings "$repo\bob-config\custom_modes.yaml" -Force
    Write-Host "  + custom_modes.yaml" -ForegroundColor Green
} else {
    Write-Host "  ! custom_modes.yaml not found at $bobSettings" -ForegroundColor Yellow
}

# 2. Copy skill files
$skills = @("sap-rap-fiori","sap-code-review","sap-tech-spec")
foreach ($skill in $skills) {
    $src = "C:\Users\$env:USERNAME\.bob\skills\$skill\SKILL.md"
    $dst = "$repo\bob-config\skills\$skill\SKILL.md"
    if (Test-Path $src) {
        Copy-Item $src $dst -Force
        Write-Host "  + $skill/SKILL.md" -ForegroundColor Green
    } else {
        Write-Host "  ! $skill SKILL.md not found" -ForegroundColor Yellow
    }
}

# 3. Copy project memory
Copy-Item "$root\project.config.md" "$repo\project-memory\project.config.md" -Force
Write-Host "  + project.config.md" -ForegroundColor Green

# 4. Copy docs (markdown versions)
$docMaps = @{
    "$root\deliverables\SAGE-Technical-Specification.md" = "$repo\docs\technical-specification.md"
    "$root\deliverables\SAGE-User-Guide.md"               = "$repo\docs\user-guide.md"
    "$root\deliverables\SAGE-Presentation-Outline.md"     = "$repo\presentation\SAGE-Presentation-Outline.md"
}
foreach ($src in $docMaps.Keys) {
    if (Test-Path $src) {
        Copy-Item $src $docMaps[$src] -Force
        Write-Host ("  + " + (Split-Path $src -Leaf)) -ForegroundColor Green
    }
}

# 5. Copy PPTX deliverable
if (Test-Path "$root\deliverables\SAGE-Presentation.pptx") {
    Copy-Item "$root\deliverables\SAGE-Presentation.pptx" "$repo\presentation\SAGE-Presentation.pptx" -Force
    Write-Host "  + SAGE-Presentation.pptx" -ForegroundColor Green
}

# 6. Copy demo files
$demoFiles = @("demo-input.md","demo-script.md","demo-answers.md","judge-qa.md","flawed-code-sample.abap","README.md")
foreach ($f in $demoFiles) {
    $src = "$root\demo\$f"
    if (Test-Path $src) {
        Copy-Item $src "$repo\demo\$f" -Force
        Write-Host "  + demo/$f" -ForegroundColor Green
    }
}

# 7. Copy expected output
$eoFiles = Get-ChildItem "$root\demo\expected-output\" -File 2>$null
foreach ($f in $eoFiles) {
    Copy-Item $f.FullName "$repo\demo\expected-output\$($f.Name)" -Force
    Write-Host "  + demo/expected-output/$($f.Name)" -ForegroundColor Green
}

# 8. Copy generator scripts
$scriptFiles = @("Create-SAGE-Presentation.ps1","Create-SAGE-TechSpec.ps1","Create-SAGE-UserGuide.ps1")
foreach ($f in $scriptFiles) {
    $src = "$root\scripts\$f"
    if (Test-Path $src) {
        Copy-Item $src "$repo\scripts\$f" -Force
        Write-Host "  + scripts/$f" -ForegroundColor Green
    }
}

# 9. Create screenshots placeholder
$placeholder = "# Demo Screenshots`n`nPlace your SAGE demo screenshots here.`n`nRecommended:`n- sage-mode-selector.png`n- sage-rap-generation.png`n- sage-code-review-blocked.png`n- sage-tech-spec-output.png`n- sage-project-config.png"
Set-Content -Path "$repo\screenshots\demo-images\README.md" -Value $placeholder -Encoding UTF8
Write-Host "  + screenshots/demo-images/README.md" -ForegroundColor Green

Write-Host "`nAll files copied successfully." -ForegroundColor Cyan
Write-Host "Next step: cd $repo && git init" -ForegroundColor Yellow
