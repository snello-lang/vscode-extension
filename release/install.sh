#!/bin/sh
# Copyright 2026 The Snello Programming Language. All rights reserved.
# Use of this source code is governed by a BSD-style
# license that can be found in the LICENSE file.

# Installs the Snello extension into VS Code on Linux or macOS from a
# release, in one line:
#
#	curl -fsSL https://raw.githubusercontent.com/snello-lang/vscode-extension/main/release/install.sh | sh
#
# It finds the editor's command first: the one SNELLO_EDITOR names,
# such as code-insiders, cursor or codium, else code on the path, else
# the command inside the application on macOS, where code is on the
# path only once the editor has been asked to put it there. It
# downloads snello.vsix of the latest release, or of the version
# SNELLO_EXTENSION_VERSION names, or of the newest pre-release while no
# release exists yet, and SHA256SUMS beside it, refuses a file the list
# does not vouch for, checks the file's provenance when the GitHub CLI
# is installed and signed in and says so when it is not, installs it
# with the editor's command, and ends by saying when snello, which the
# extension runs, is not on the path, and how to install it. A token in
# GH_TOKEN or GITHUB_TOKEN goes with the calls that find the release.
# Run again, it upgrades; the editor's Extensions view uninstalls.
# Needs curl.
set -eu

repo=snello-lang/vscode-extension
api=https://api.github.com/repos/$repo/releases
download=https://github.com/$repo/releases/download
version=${SNELLO_EXTENSION_VERSION:-}
file=snello.vsix
snello_install=https://raw.githubusercontent.com/snello-lang/snello/main/release/install.sh
macos_command="Visual Studio Code.app/Contents/Resources/app/bin/code"

say() { printf 'install.sh: %s\n' "$*"; }
fail() {
    printf 'install.sh: %s\n' "$*" >&2
    exit 1
}
need() { command -v "$1" >/dev/null 2>&1 || fail "needs $1"; }
tag_of() { sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -1; }
# releases reads a path of the releases API. Without a token GitHub
# answers an address 60 times an hour, so a shared one, an office's or
# a CI runner's, can be refused; a token in GH_TOKEN or GITHUB_TOKEN is
# sent with the call, handed to curl on its standard input so that no
# listing of the processes shows it. A token GitHub refuses, expired or
# wrong, is dropped and the call made without it, so that a token only
# ever raises the limit.
releases() {
    token=${GH_TOKEN:-${GITHUB_TOKEN:-}}
    if [ -n "$token" ] && printf 'header = "Authorization: Bearer %s"\n' "$token" | curl -fsSL --proto '=https' -K - "$api$1" 2>/dev/null; then
        return
    fi
    curl -fsSL --proto '=https' "$api$1"
}
# editor prints the path of the command that installs an extension.
editor() {
    if [ -n "${SNELLO_EDITOR:-}" ]; then
        command -v "$SNELLO_EDITOR" 2>/dev/null || fail "SNELLO_EDITOR names $SNELLO_EDITOR, which is not a command here"
        return
    fi
    if command -v code 2>/dev/null; then
        return
    fi
    for applications in /Applications "$HOME/Applications"; do
        if [ -x "$applications/$macos_command" ]; then
            printf '%s\n' "$applications/$macos_command"
            return
        fi
    done
    fail "VS Code's command, code, is not on the path: install VS Code from https://code.visualstudio.com, and on Linux open a new terminal; for another editor, set SNELLO_EDITOR to its command, such as cursor or codium"
}

need curl
code=$(editor)

# The version: the one named, else the latest release, else the newest
# pre-release while there is no release yet, since GitHub's latest
# release is never a pre-release.
if [ -n "$version" ]; then
    tag=v${version#v}
else
    tag=$(releases /latest 2>/dev/null | tag_of || true)
    if [ -z "$tag" ]; then
        tag=$(releases '?per_page=1' | tag_of)
        [ -n "$tag" ] || fail "no release found at https://github.com/$repo/releases"
        say "no release yet: installing the newest pre-release, ${tag#v}"
    fi
fi
version=${tag#v}

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
say "downloading $file $version from $download/$tag"
curl -fsL --proto '=https' --proto-redir =https --retry 3 -o "$work/$file" "$download/$tag/$file" || fail "release $tag has no $file: https://github.com/$repo/releases/tag/$tag"
curl -fsL --proto '=https' --proto-redir =https --retry 3 -o "$work/SHA256SUMS" "$download/$tag/SHA256SUMS" || fail "release $tag has no SHA256SUMS"
if command -v sha256sum >/dev/null 2>&1; then
    (cd "$work" && sha256sum -c --ignore-missing --quiet SHA256SUMS) || fail "$file does not match the release's SHA256SUMS: it is not the file the release published"
else
    (cd "$work" && shasum -a 256 -c --ignore-missing --quiet SHA256SUMS) || fail "$file does not match the release's SHA256SUMS: it is not the file the release published"
fi
say "checksum verified against SHA256SUMS"

if command -v gh >/dev/null 2>&1 && gh auth status >/dev/null 2>&1; then
    gh attestation verify "$work/$file" --repo "$repo" >/dev/null || fail "$file's provenance does not verify: it was not built by $repo's release workflow"
    say "provenance verified: built by $repo's release workflow"
else
    say "provenance not checked: the GitHub CLI, gh, signed in, checks it with gh attestation verify"
fi

say "installing with $code"
"$code" --install-extension "$work/$file" --force || fail "$code could not install $file"
say "installed the Snello extension $version: reload the editor's open windows to use it"

if command -v snello >/dev/null 2>&1; then
    say "the extension runs $(command -v snello)"
else
    say "snello is not on your path, and the extension runs it: install Snello with curl -fsSL $snello_install | sh, or set Snello: Server Path to the command"
fi
