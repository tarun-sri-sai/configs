# starship config
Invoke-Expression (&starship init powershell)

# tmux alias
function txss {
    & tmux -u new-session -As default
}

# zoxide config (always initialize zoxide at the end of the file)
Invoke-Expression (& { (zoxide init powershell | Out-String) })

# direnv config (it goes below zoxide)
$env:HOME = $env:USERPROFILE
$direnvDir = "$env:LOCALAPPDATA\Microsoft\WinGet\Packages\direnv.direnv_Microsoft.Winget.Source_8wekyb3d8bbwe"
$env:PATH = "$direnvDir;$env:PATH"
Invoke-Expression "$(direnv hook pwsh)"
