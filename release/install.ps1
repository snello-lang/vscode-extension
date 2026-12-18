# Copyright 2026 The Snello Programming Language. All rights reserved.
# Use of this source code is governed by a BSD-style
# license that can be found in the LICENSE file.

# Installs the Snello extension into VS Code on Windows from a release,
# in one line, in PowerShell 5.1 or later:
#
#	irm https://raw.githubusercontent.com/snello-lang/vscode-extension/main/release/install.ps1 | iex
#
# It finds the editor's command first: the one SNELLO_EDITOR names,
# such as code-insiders, cursor or codium, else code on the Path, else
# the command inside VS Code's installation, for the user or for the
# machine. It downloads snello.vsix of the latest release, or of the
# version SNELLO_EXTENSION_VERSION names, or of the newest pre-release
# while no release exists yet, and SHA256SUMS beside it, refuses a file
# the list does not vouch for, checks the file's provenance when the
# GitHub CLI is installed and signed in and says so when it is not,
# installs it with the editor's command, and ends by saying when
# snello, which the extension runs, is not on the Path, and how to
# install it. A token in GH_TOKEN or GITHUB_TOKEN goes with the calls
# that find the release. Run again, it upgrades; the editor's
# Extensions view uninstalls.
# The preferences are the session's under iex, so they are set for the
# script and put back at its end.
$preferences = @{ ErrorAction = $ErrorActionPreference; Progress = $ProgressPreference }
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue' # the progress bar makes a download crawl on PowerShell 5.1

$repo = 'snello-lang/vscode-extension'
$api = "https://api.github.com/repos/$repo/releases"
$download = "https://github.com/$repo/releases/download"
$version = $env:SNELLO_EXTENSION_VERSION
$work = $null # the session's under iex: the cleanup must never remove a directory of the user's
$file = 'snello.vsix'
$snelloInstall = 'https://raw.githubusercontent.com/snello-lang/snello/main/release/install.ps1'
$installedCommands = @(
    (Join-Path $env:LOCALAPPDATA 'Programs\Microsoft VS Code\bin\code.cmd'),
    (Join-Path $env:ProgramFiles 'Microsoft VS Code\bin\code.cmd')
)

function Say($text) { Write-Host "install.ps1: $text" }
# Get-Releases reads a URL of the releases API. Without a token GitHub
# answers an address 60 times an hour, so a shared one, an office's or
# a CI runner's, can be refused; a token in GH_TOKEN or GITHUB_TOKEN is
# sent with the call. A token GitHub refuses, expired or wrong, is
# dropped and the call made without it, so that a token only ever
# raises the limit.
function Get-Releases($url) {
    $token = if ($env:GH_TOKEN) { $env:GH_TOKEN } else { $env:GITHUB_TOKEN }
    if ($token) {
        try { return Invoke-RestMethod $url -Headers @{ Authorization = "Bearer $token" } } catch { }
    }
    Invoke-RestMethod $url
}
# Fail ends the script with a terminating error, never with exit, which
# under iex would close the terminal the script was pasted into.
function Fail($text) { throw "install.ps1: $text" }
# Find-Editor returns the path of the command that installs an
# extension.
function Find-Editor {
    if ($env:SNELLO_EDITOR) {
        $named = Get-Command $env:SNELLO_EDITOR -ErrorAction SilentlyContinue
        if (-not $named) { Fail "SNELLO_EDITOR names $($env:SNELLO_EDITOR), which is not a command here" }
        return $named.Source
    }
    $onPath = Get-Command code -ErrorAction SilentlyContinue
    if ($onPath) { return $onPath.Source }
    foreach ($candidate in $installedCommands) {
        if (Test-Path $candidate) { return $candidate }
    }
    Fail "VS Code's command, code, is not on the Path: install VS Code from https://code.visualstudio.com and open a new terminal; for another editor, set SNELLO_EDITOR to its command, such as cursor or codium"
}

try {
    if ($PSVersionTable.PSVersion.Major -lt 6) {
        [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    }
    $code = Find-Editor

    # The version: the one named, else the latest release, else the
    # newest pre-release while there is no release yet, since GitHub's
    # latest release is never a pre-release.
    if ($version) {
        $tag = 'v' + $version.TrimStart('v')
    } else {
        $tag = $null
        try { $tag = (Get-Releases "$api/latest").tag_name } catch { $tag = $null }
        if (-not $tag) {
            $newest = @(Get-Releases "${api}?per_page=1") # ? is a character of a variable's name, so $api is braced
            if ($newest.Count -eq 0) { Fail "no release found at https://github.com/$repo/releases" }
            $tag = $newest[0].tag_name
            Say "no release yet: installing the newest pre-release, $($tag.TrimStart('v'))"
        }
    }
    $version = $tag.TrimStart('v')

    $work = Join-Path ([IO.Path]::GetTempPath()) ('snello-extension-install-' + [IO.Path]::GetRandomFileName())
    New-Item -ItemType Directory -Path $work | Out-Null
    $vsix = Join-Path $work $file
    Say "downloading $file $version from $download/$tag"
    try {
        Invoke-WebRequest "$download/$tag/$file" -OutFile $vsix -UseBasicParsing
        Invoke-WebRequest "$download/$tag/SHA256SUMS" -OutFile (Join-Path $work 'SHA256SUMS') -UseBasicParsing
    } catch {
        Fail "release $tag has no $file or no SHA256SUMS: https://github.com/$repo/releases/tag/$tag"
    }

    $listed = Get-Content (Join-Path $work 'SHA256SUMS') | Where-Object { $_ -match "\s\*?$([regex]::Escape($file))$" }
    $expected = if ($listed) { ($listed -split '\s+')[0].ToLower() } else { '' }
    $actual = (Get-FileHash $vsix -Algorithm SHA256).Hash.ToLower()
    if (-not $expected -or $actual -ne $expected) {
        Fail "$file does not match the release's SHA256SUMS: it is not the file the release published"
    }
    Say 'checksum verified against SHA256SUMS'

    # gh and the editor's command write to their standard error even
    # when they succeed, which PowerShell before 7.2 turns into a
    # terminating error under Stop, so they run under Continue and are
    # judged by their exit codes.
    $ErrorActionPreference = 'Continue'
    $gh = Get-Command gh -ErrorAction SilentlyContinue
    $signedIn = $false
    if ($gh) {
        & gh auth status *> $null
        $signedIn = ($LASTEXITCODE -eq 0)
    }
    $verified = $false
    if ($signedIn) {
        & gh attestation verify $vsix --repo $repo *> $null
        $verified = ($LASTEXITCODE -eq 0)
    }
    if ($signedIn -and -not $verified) { Fail "$file's provenance does not verify: it was not built by $repo's release workflow" }
    if ($verified) {
        Say "provenance verified: built by $repo's release workflow"
    } else {
        Say 'provenance not checked: the GitHub CLI, gh, signed in, checks it with gh attestation verify'
    }

    Say "installing with $code"
    & $code --install-extension $vsix --force
    if ($LASTEXITCODE -ne 0) { Fail "$code could not install $file" }
    Say "installed the Snello extension ${version}: reload the editor's open windows to use it"

    $snello = Get-Command snello -ErrorAction SilentlyContinue
    if ($snello) {
        Say "the extension runs $($snello.Source)"
    } else {
        Say "snello is not on your Path, and the extension runs it: install Snello with irm $snelloInstall | iex, or set Snello: Server Path to the command"
    }
} finally {
    if ($work) { Remove-Item $work -Recurse -Force -ErrorAction SilentlyContinue }
    $ErrorActionPreference = $preferences.ErrorAction
    $ProgressPreference = $preferences.Progress
}
