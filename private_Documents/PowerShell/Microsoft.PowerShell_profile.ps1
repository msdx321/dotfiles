if ($PSVersionTable.PSVersion.Major -lt 7) { return }

$env:GOPATH ??= "$HOME/Workspace/go-lang"
foreach ($dir in "$HOME\.bun\bin", "$HOME\.local\bin") {
    if (($env:Path -split ';') -notcontains $dir) { $env:Path = "$dir;$env:Path" }
}
# Get-Command takes about 50 ms to report a missing command.
function Test-Tool($Name) {
    foreach ($dir in $env:Path -split ';') {
        if ([IO.File]::Exists("$dir\$Name.exe")) { return $true }
    }
    $false
}
$env:EDITOR ??= (Test-Tool nvim) ? 'nvim' : 'vim'

# `pwsh -Command` and `pwsh -File` also load this profile. Like .zshrc, the rest is
# interactive only, so scripts keep the built-in meaning of gc, gl, ls and cat.
$launchArgs = [Environment]::GetCommandLineArgs()
if ([Console]::IsInputRedirected -or [Console]::IsOutputRedirected -or
    ($launchArgs -match '^[-/](c|command|f|file|e|ec|enc|encodedcommand|noni|noninteractive)$' -and
     -not ($launchArgs -match '^[-/]noe'))) { return }

# ----------------------------------
# Line editing, history and completion
# ----------------------------------
if (Test-Tool fd) { $env:FZF_DEFAULT_COMMAND ??= 'fd --type f --hidden --exclude .git' }

Set-PSReadLineOption -EditMode Emacs -PredictionSource History -MaximumHistoryCount 50000
Set-PSReadLineOption -AddToHistoryHandler {
    param([string]$line)
    if ($line.StartsWith(' ')) { return $false }
    [Microsoft.PowerShell.PSConsoleReadLine]::GetDefaultAddToHistoryOption($line)
}
Set-PSReadLineKeyHandler -Key DownArrow -Function HistorySearchForward
Set-PSReadLineKeyHandler -Key UpArrow -Function HistorySearchBackward

if (Test-Tool fzf) {
    # Importing PSFzf takes about 340 ms, so the first of these keys autoloads it.
    if (Test-Path $PSScriptRoot\Modules\PSFzf) {
        Set-PSReadLineKeyHandler -Key Tab -BriefDescription FzfTab -ScriptBlock { Invoke-FzfTabCompletion }
        Set-PSReadLineKeyHandler -Chord Ctrl+t -BriefDescription FzfFiles -ScriptBlock { Invoke-FzfPsReadlineHandlerProvider }
        Set-PSReadLineKeyHandler -Chord Ctrl+r -BriefDescription FzfHistory -ScriptBlock { Invoke-FzfPsReadlineHandlerHistory }
    }

    # Same as fzf-glue: insert a history entry at the cursor, keeping the current line.
    Set-PSReadLineKeyHandler -Chord Ctrl+g -BriefDescription FzfGlue -ScriptBlock {
        $history = [string[]][Microsoft.PowerShell.PSConsoleReadLine]::GetHistoryItems().CommandLine
        [array]::Reverse($history)
        $picked = ([Linq.Enumerable]::Distinct($history) -join "`0") |
            fzf --read0 --scheme=history --bind=ctrl-r:toggle-sort --height=40% --reverse
        [Microsoft.PowerShell.PSConsoleReadLine]::InvokePrompt()
        if ($picked) { [Microsoft.PowerShell.PSConsoleReadLine]::Insert($picked -join "`n") }
    }
}

# ----------------------------------
# Directories
# ----------------------------------
function .. { Set-Location .. }
function ... { Set-Location ../.. }
function .... { Set-Location ../../.. }
function ..... { Set-Location ../../../.. }

# Starship replaces the prompt that zoxide hooks to record directories, so it loads first.
if (Test-Tool starship) { Invoke-Expression (starship init powershell --print-full-init | Out-String) }
if (Test-Tool zoxide) {
    Invoke-Expression (zoxide init powershell --hook pwd | Out-String)
    Set-Alias j zi
    Set-Alias zz zi
    Register-ArgumentCompleter -Native -CommandName z -ScriptBlock {
        param($word, $ast)
        if ($ast.CommandElements.Count -gt 2 -or $word -match '[\\/]|^[~.-]') { return }
        zoxide query --list --exclude $PWD.ProviderPath -- $word 2>$null | ForEach-Object {
            $text = $_ -match "[\s'&;(){}]" ? "'$($_ -replace "'", "''")'" : $_
            [Management.Automation.CompletionResult]::new($text, $_, 'ParameterValue', $_)
        }
    }
}

# ----------------------------------
# Command shortcuts
# ----------------------------------
if (Test-Tool bat) {
    Set-Alias rcat Get-Content
    Set-Alias cat bat -Force
}
if (Test-Tool nvim) { Set-Alias vim nvim }

if (Test-Tool eza) {
    # Command names ignore case here, so lS and lT cannot coexist with ls and lt.
    Set-Alias ls eza -Force
    function l { eza --long --binary --classify=auto @args }
    function ll { eza --long -a @args }
    function llm { eza --long -a --sort=modified @args }
    function la { eza -a --group-directories-first @args }
    function lC { eza --color-scale=size --long @args }
    function lX { eza --across @args }
    function lr { eza --recurse --all @args }
    function lg { eza --grid --color=always @args }
    function ld { eza --only-dirs @args }
    function lf { eza --only-files @args }
    function li { eza --icons=always --grid @args }
    function lh { eza --hyperlink --all @args }
    function lt { eza --long --sort=type @args }
    function lsize { eza --long --sort=size @args }
    function lmod { eza --long --modified --sort=modified @args }
    function ldepth { eza --level=2 @args }
    function lignore { eza --git-ignore @args }
    function tree { eza --tree @args }
}

# davidde/git, the same aliases Zim loads. Built-in aliases such as gi would hide its functions.
$gitPlugin = Join-Path $PSScriptRoot git.plugin.ps1
if (Test-Path $gitPlugin) {
    . $gitPlugin
    Get-Alias g* | Where-Object { Test-Path "Function:$($_.Name)" } | Remove-Alias -Force
}

# Bare `git` opens lazygit. A wrapper function would swallow `--` in `git checkout -- file`.
if (Test-Tool lazygit) {
    Set-PSReadLineKeyHandler -Key Enter -BriefDescription AcceptLineOrLazygit -ScriptBlock {
        $line = $cursor = $null
        [Microsoft.PowerShell.PSConsoleReadLine]::GetBufferState([ref]$line, [ref]$cursor)
        if ($line.Trim() -ceq 'git') {
            [Microsoft.PowerShell.PSConsoleReadLine]::Replace(0, $line.Length, 'lazygit')
        }
        [Microsoft.PowerShell.PSConsoleReadLine]::AcceptLine()
    }
}

$PSStyle.FileInfo.Directory = "`e[34m"
Remove-Variable dir, launchArgs, gitPlugin
