# ============================================================
# SAGE — Git Quick Setup (run this once Git is installed)
# Paste into PowerShell after installing Git for Windows
# https://git-scm.com/download/win
# ============================================================

$repoPath = "C:\Users\$env:USERNAME\.bob\playground\SAGE-SAP-Accelerated-Generation-Engine"

# Navigate to repo
Set-Location $repoPath

# Initialize
git init
git config core.autocrlf input

# Identity (replace with your details)
git config user.name  "Sudheer Talluri"
git config user.email "sudheer.talluri@ibm.com"

# Stage everything
git add .
git status

# Initial commit
git commit -m "Initial commit: SAGE SAP Accelerated Generation Engine - IBM BOB Challenge Solution"

# Rename branch to main
git branch -M main

# Tag the submission
git tag -a v1.0.0 -m "IBM BOB Challenge Submission v1.0.0 - SAGE MVP"

# ---- Remote (fill in your URL then uncomment) ----
# GitHub:
# git remote add origin https://github.com/YOUR_USERNAME/SAGE-SAP-Accelerated-Generation-Engine.git

# IBM GitHub Enterprise:
# git remote add origin https://github.ibm.com/YOUR_USERNAME/SAGE-SAP-Accelerated-Generation-Engine.git

# GitLab:
# git remote add origin https://gitlab.com/YOUR_USERNAME/SAGE-SAP-Accelerated-Generation-Engine.git

# Push:
# git push -u origin main
# git push origin v1.0.0

Write-Host "Repository initialized. Add remote and push when ready." -ForegroundColor Green
