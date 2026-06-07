# Consensus Protocol Installation Script for Hermes Agent
# Copies skills and plugin to the Hermes home directory

Write-Host "Installing Consensus Protocol for Hermes Agent..." -ForegroundColor Cyan

$hermesHome = "$env:USERPROFILE\.hermes"
$skillsDest = "$hermesHome\skills\consensus"
$pluginDest = "$hermesHome\plugins\consensus-protocol"

# Create directories
New-Item -ItemType Directory -Force -Path $skillsDest | Out-Null
New-Item -ItemType Directory -Force -Path "$skillsDest\consensus-track" | Out-Null
New-Item -ItemType Directory -Force -Path "$skillsDest\consensus-check" | Out-Null
New-Item -ItemType Directory -Force -Path "$skillsDest\consensus-audit" | Out-Null
New-Item -ItemType Directory -Force -Path "$skillsDest\consensus-bridge" | Out-Null
New-Item -ItemType Directory -Force -Path $pluginDest | Out-Null

$adapterRoot = Split-Path -Parent $PSScriptRoot

# Copy skills
Write-Host "  Copying skills..."
Copy-Item "$adapterRoot\skills\consensus\DESCRIPTION.md" $skillsDest -Force
Copy-Item "$adapterRoot\skills\consensus-track\SKILL.md" "$skillsDest\consensus-track\" -Force
Copy-Item "$adapterRoot\skills\consensus-check\SKILL.md" "$skillsDest\consensus-check\" -Force
Copy-Item "$adapterRoot\skills\consensus-audit\SKILL.md" "$skillsDest\consensus-audit\" -Force
Copy-Item "$adapterRoot\skills\consensus-bridge\SKILL.md" "$skillsDest\consensus-bridge\" -Force

# Copy plugin
Write-Host "  Copying plugin..."
Copy-Item "$adapterRoot\plugin.yaml" $pluginDest -Force
Copy-Item "$adapterRoot\__init__.py" $pluginDest -Force

Write-Host "✅ Consensus Protocol installed for Hermes Agent" -ForegroundColor Green
Write-Host ""
Write-Host "Skills installed to: $skillsDest"
Write-Host "Plugin installed to: $pluginDest"
Write-Host ""
Write-Host "Usage:"
Write-Host "  /consensus-track   — Scan and update consensus state"
Write-Host "  /consensus-check   — Display consensus summary"
Write-Host "  /consensus-audit   — Run adversarial audit"
Write-Host "  /consensus-bridge  — Bridge to workflow gates"
