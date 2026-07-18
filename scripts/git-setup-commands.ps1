# ============================================================
# SAGE — Git Repository Initialization Commands
# Run these commands from the SAGE-SAP-Accelerated-Generation-Engine directory
# ============================================================

# STEP 1: Navigate to the repository root
Set-Location "C:\Users\SudheerTalluri\.bob\playground\SAGE-SAP-Accelerated-Generation-Engine"

# STEP 2: Initialize Git repository
git init
git config core.autocrlf input        # Normalize line endings on commit

# STEP 3: Set identity (update with your actual name/email)
git config user.name  "Your Name"
git config user.email "your.email@ibm.com"

# STEP 4: Stage all files
git add .

# STEP 5: Verify staged files (optional review before committing)
git status

# STEP 6: Initial commit
git commit -m "Initial commit: SAGE SAP Accelerated Generation Engine - IBM BOB Challenge Solution"

# STEP 7: Set default branch name to 'main'
git branch -M main

# STEP 8: Add remote origin (replace <YOUR_REPOSITORY_URL> with your GitHub/GitLab URL)
# git remote add origin <YOUR_REPOSITORY_URL>
# Example GitHub:
# git remote add origin https://github.com/YOUR_USERNAME/SAGE-SAP-Accelerated-Generation-Engine.git
# Example IBM GitHub Enterprise:
# git remote add origin https://github.ibm.com/YOUR_USERNAME/SAGE-SAP-Accelerated-Generation-Engine.git

# STEP 9: Push to remote
# git push -u origin main

# ============================================================
# BRANCH STRATEGY (recommended for collaborative submissions)
# ============================================================
# git checkout -b develop                           # Development branch
# git checkout -b feature/phase2-test-generator    # Feature branches
# git checkout main                                 # Return to main
# git merge develop --no-ff -m "Merge develop into main: Phase 2 skills"

# ============================================================
# TAGGING THE CHALLENGE SUBMISSION
# ============================================================
# git tag -a v1.0.0 -m "IBM BOB Challenge Submission v1.0.0 - SAGE MVP Complete"
# git push origin v1.0.0

# ============================================================
# VERIFYING REPOSITORY CONTENTS
# ============================================================
# git log --oneline --graph --all
# git ls-files                                      # List all tracked files
# git show HEAD --stat                              # Show what was committed
