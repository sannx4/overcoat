$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
$Godot = if ($env:GODOT_BIN) { $env:GODOT_BIN } else { "godot" }
function Invoke-GodotChecked {
    param([string[]] $GodotArgs)
    $Result = & $Godot @GodotArgs 2>&1
    $Exit = $LASTEXITCODE
    $Result | Write-Output
    if ($Exit -ne 0 -or (($Result | Out-String) -match '(?m)(^|\s)(SCRIPT ERROR|ERROR):')) {
        throw "Godot verification failed: $GodotArgs"
    }
}
Invoke-GodotChecked -GodotArgs @("--headless", "--path", "game", "--editor", "--import", "--quit")
foreach ($Test in @("bootstrap", "physics", "camera", "pointer", "gestures", "router", "dash", "leap", "redirect", "wall_kick", "comfort", "focus", "sensitivity", "scope", "shot_gate", "raycast", "dressing", "baseline_visual", "portrait_visual", "framing_visual", "frame_diagnostics", "trace_visual", "hit_regions", "round", "round_hud", "weapon_view", "loadout", "gesture_visuals", "move_guide", "vault_visual", "redirect_pips", "kick_trim", "hero_art", "weapon_art", "preferences", "duel", "foundry")) {
    Invoke-GodotChecked -GodotArgs @("--headless", "--path", "game", "--script", "res://tests/test_$Test.gd", "--", "--isolated-profile")
}
Invoke-GodotChecked -GodotArgs @("--headless", "--path", "game", "--quit-after", "30", "--", "--isolated-profile")
Push-Location website
try {
    npm test
    if ($LASTEXITCODE -ne 0) { throw "npm test failed" }
    npm run test:components
    if ($LASTEXITCODE -ne 0) { throw "Component render check failed" }
    npm run build
    if ($LASTEXITCODE -ne 0) { throw "npm build failed" }
} finally { Pop-Location }
