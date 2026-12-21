if ($PSVersionTable.PSVersion.Major -lt 7) { return }

if (Get-Command oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config "$env:POSH_THEMES_PATH/powerlevel10k_lean.omp.json" | Invoke-Expression
}

Import-Module ZLocation -ErrorAction SilentlyContinue
if (Import-Module PSReadLine -PassThru -ErrorAction SilentlyContinue) {
    Set-PSReadLineOption -EditMode Emacs
    Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
    Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward
    Set-PSReadLineOption -PredictionSource History
    if (Import-Module PSFzf -PassThru -ErrorAction SilentlyContinue) {
        Set-PSReadLineKeyHandler -Key Tab -ScriptBlock { Invoke-FzfTabCompletion }
        Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
    }
}
if ($PSStyle) { $PSStyle.FileInfo.Directory = "`e[34m" }
