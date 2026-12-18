<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="images/logo-dark.png">
    <img alt="Snello" src="images/logo-light.png" width="220">
  </picture>
</p>

<p align="center">
  Language support for the <a href="https://github.com/snello-lang/snello">Snello programming language</a>:<br>
  Go's syntax, memory safety without a garbage collector.
</p>

---

## Features

| | |
|---|---|
| **Errors as you type** | Every error the compiler reports, the borrow checker's included, on the word it names, as you type, saved or not, from Snello's own checker through its language server, `snello lsp`. |
| **Hover** | On a name, its declaration as the checker types it, with its doc comment; on an expression, its type. |
| **Go to definition** | From a name to its declaration, in the module, a module it requires or the standard library. |
| **Find references and rename** | Every use of a name across the module, and a rename of all of them at once, refused when the program would no longer compile or would mean something else. |
| **Counts over declarations** | Over each function, type, trait and method, and each constant and variable of a package, how many names refer to it, `4 references`, and over a trait and its methods how many implement them, `2 implementations`; a click opens the list beside the code. The counts follow what you type in the file, and those of other packages follow when you save. They need Snello 0.1.0-rc.1 or later; an older one shows none. |
| **Go to implementations** | From a trait to the types that implement it, and from its method to theirs. It needs Snello 0.1.0-rc.1 or later. |
| **Outline and symbols** | A file's declarations as a tree, and every declaration of the module found by a few of its letters. |
| **Tests** | The Testing view lists every package's tests, benchmarks and examples, as the language server finds them, and a run button sits beside each one. Run a test, a file, a package or everything; a subtest shows under its test as it runs. A failed check is shown at its line, and when it compared two values, as `expect.Equal` does, as a diff of what it got and what it wanted. A continuous run runs a package's tests again each time one of its files is saved. |
| **Run** | **Run** and **Debug** above every `func main`, **Snello: Run Program**, and the Run button of the editor's title bar run the program in the integrated terminal, where it reads your input and <kbd>Ctrl</kbd>+<kbd>C</kbd> stops it. A `snello` launch configuration sets its arguments, environment, directory and backend for <kbd>F5</kbd> and **Run Without Debugging**. |
| **Debug** | Breakpoints in `.snello` files, stepping, the call stack and the variables, which show as the program writes them, for a program or for one test through the Testing view's Debug button. Each session builds the program for the debugger, so Restart runs the code as it now is. The extension starts `lldb-dap` on macOS and gdb 14 or later on Linux, both tested; on Windows it starts `lldb-dap` from LLVM, which is not tested yet, and `snello debug`, which runs `cdb`, is the tested way to debug there. |
| **Formatting** | **Format Document** and every save lay the file out as `snello fmt` does, through the language server: tabs, operators spaced by their precedence, fields and comments in columns, and the imports grouped as standard, the module's own and required. Only the lines that change are edited, and a file that does not parse is left as it is. Snello's formatter is the default for Snello files, so VS Code never asks which to use. It needs a `snello` with `fmt`; an older one formats nothing. |
| **Completion** | After a dot, the members of what is before it; on a name, every name visible there; in an import, the packages. |
| **Syntax highlighting** | Keywords, declarations and calls; the predeclared types, traits, functions and constants, `Ordering`'s `Less`, `Equal` and `Greater` among them; attributes such as `@cli.Help`; numbers in every base; strings with their escapes and `fmt` verbs; raw strings and characters. |
| **Colours from the checker** | Once the language server answers, each name is coloured for what the checker resolved it to, a struct, a trait, a function, a field, a parameter and the rest, with constants read-only and the language's own names, `int`, `len`, `true` or `xs.Push`, as its library's; keywords that direct control, `if`, `for`, `match`, `return`, apart from the rest; and attributes. A name the language adds is coloured with no update to the extension. While a file does not parse it keeps the colours it had. A theme without rules for these colours shows them with the grammar's, and every keyword but those of control flow in the colour of `func` and `struct`. It needs a `snello` with semantic tokens; with an older one, or none, the grammar colours everything as before. |
| **File icons** | `.snello` files, `snello.mod` and `snello.lock` show Snello's icons in the Explorer and on the editor's tabs, under any file icon theme that has no icon of its own for them, such as the default, Seti. A theme with its own icon for them shows that one, and Minimal and None show no file icons. |
| **Comments** | Toggle line comments with <kbd>Cmd</kbd>+<kbd>/</kbd> and block comments with <kbd>Shift</kbd>+<kbd>Option</kbd>+<kbd>A</kbd> (<kbd>Ctrl</kbd> and <kbd>Alt</kbd> elsewhere). |
| **Brackets** | Matching, auto-closing pairs and surrounding a selection with brackets or quotes. |
| **Indentation** | The next line indents after an opening bracket, and a closing one moves back out. |
| **Module files** | `snello.mod` is highlighted by its directives, `snello`, `require` and `link`, with its versions, names, directories, repository URLs and `//` comments; a word spelled wrong for its place is marked: an unknown directive, a malformed version, a name or library the compiler refuses, a URL without a scheme git fetches from, and a word past the last a directive takes. A missing word, and the rest of what the compiler checks of a URL, are the compiler's to report. `snello.lock` is highlighted by its four fields: the repository, the version, the commit and the hash. |

Every `.snello` file opens as Snello:

```snello
func (c mut Canvas) Add(s Shape) {
    c.shapes.Push(s)
}

func area(s Shape) f64 {
    return match s {
        Circle(radius) => 3.14 * radius * radius,
        Rect(w, h)     => w * h,
    }
}
```

## Installation

The extension starts Snello's language server, which is part of the `snello` command, so it needs Snello installed: the [Snello README](https://github.com/snello-lang/snello#quick-start) has the one-line install. The extension finds `snello` on the `PATH`; if it is elsewhere, set **Snello: Server Path** (`snello.serverPath`) to the command's absolute path, and the server starts again with it. **Snello: Restart Language Server** starts it again at any time, after a new `snello` is installed for instance. Without `snello`, the extension says so once and highlights as before. In Restricted Mode, the folder's own settings cannot choose the command; the server, which only reads files, runs as anywhere else.

The extension needs Snello 0.1.0-alpha.2 or later for its tests, runs and debugging; an older `snello` still checks as you type. It is not on the Marketplace yet. On Linux and macOS, one line installs it into VS Code:

```sh
curl -fsSL https://raw.githubusercontent.com/snello-lang/vscode-extension/main/release/install.sh | sh
```

On Windows, in PowerShell:

```powershell
irm https://raw.githubusercontent.com/snello-lang/vscode-extension/main/release/install.ps1 | iex
```

The script downloads `snello.vsix` from the newest release, refuses a file its `SHA256SUMS` does not vouch for, checks its provenance when the GitHub CLI is installed and signed in, and installs it with VS Code's command, `code`, found on the path or in VS Code's installation. Run again, it upgrades. `SNELLO_EXTENSION_VERSION` names a version to install, such as `0.1.0-alpha.2`, and `SNELLO_EDITOR` another editor's command, such as `code-insiders`, `cursor` or `codium`. It says when `snello` is not on the path, with the line that installs it.

To install by hand instead, download `snello.vsix` from the newest release on the [Releases page](https://github.com/snello-lang/vscode-extension/releases), and install it from the Command Palette with **Extensions: Install from VSIX…**, or from a terminal:

```sh
code --install-extension snello.vsix
```

Each release lists `SHA256SUMS` beside it, and `gh attestation verify snello.vsix --repo snello-lang/vscode-extension` checks that the file is the one this repository's release workflow built. The releases are pre-releases while Snello is one. To build the extension from this repository instead, [CONTRIBUTING.md](CONTRIBUTING.md) says how.

## Settings

| Setting | What it does |
|---|---|
| `snello.serverPath` | The absolute path of the `snello` command the server runs as, `snello lsp`, and that runs, tests and builds; empty, the first `snello` on the `PATH` |
| `snello.backend` | The backend programs and tests are built through, `llvm` or `c`; empty, the command's default |
| `snello.debugAdapterPath` | The debug adapter a program is debugged through, `lldb-dap` or `gdb`; empty, `lldb-dap` on macOS and Windows, found through `xcrun` or the `PATH`, and `gdb` on Linux |
| `snello.codeLens.references` | Whether each declaration shows how many names refer to it; on |
| `snello.codeLens.implementations` | Whether each trait and its methods show how many implement them; on |

A launch configuration of type `snello` runs or debugs a program, or with `"mode": "test"` debugs the tests `-run` picks:

```json
{
  "type": "snello",
  "request": "launch",
  "name": "Debug a test",
  "mode": "test",
  "program": "${workspaceFolder}/shapes",
  "args": ["-run", "^TestArea$"]
}
```

Snello files are formatted on save by Snello's formatter and indented with tabs, as the formatter lays them out: the extension sets `editor.formatOnSave`, `editor.defaultFormatter` and `editor.insertSpaces` for `[snello]`, which your own settings for `[snello]` override.

Programs and tests run only in a trusted workspace; in Restricted Mode the extension highlights and checks as before, and runs nothing.

## Development

[CONTRIBUTING.md](CONTRIBUTING.md) says how to find work and what a pull request needs; everyone follows [the code of conduct](CODE_OF_CONDUCT.md).

The extension needs VS Code 1.91 or later. Run `npm ci` once, then open this folder in VS Code and press <kbd>F5</kbd>: a second window opens with the extension loaded; open any `.snello` file or `snello.mod` in it, such as one from the Snello repository's `examples/`. After editing the grammar, reload that window with <kbd>Cmd</kbd>+<kbd>R</kbd> to see the change.

| Path | What it holds |
|---|---|
| `package.json` | The `snello` language and the `.snello` extension, its defaults, Snello's formatter on save and tabs, the `snello.mod` and `snello.lock` languages and their file names, the grammar each uses, the settings, the `snello` debug type and its launch configuration, the command, what Restricted Mode allows, the server's colours mapped to the grammar's scopes and its two modifiers, and the one dependency, `vscode-languageclient` |
| `extension.js` | Starts the parts below |
| `client.js` | The client: it starts `snello lsp` the first time a Snello file opens in a window, starts it again when `snello.serverPath` changes, and stops it when the window closes; every language feature is the server's, and it asks the server for the runnables, `snello/runnables` |
| `command.js` | Where the `snello` command is, and the backend flag a run is given |
| `lens.js` | The counts over declarations: which the settings show, and the list a click opens |
| `counts.js` | What each count is: its setting, its command and the request that lists what it counted |
| `tests.js` | The Testing view: the tree from the runnables, a run as `snello test -json`, the Debug and continuous profiles |
| `events.js` | The events of `snello test -json` read as a run goes, with no editor in it, so `npm test` tests it |
| `run.js` | The Run and Debug lenses, the `snello` launch configuration, and a program run in the integrated terminal |
| `debug.js` | Each session's build for the debugger, `snello build -debug -o` or `snello test -c -debug -o`, and the relay to the debugger's adapter, started with the setup `snello debug -setup` prints |
| `tree.js` | What a run of tests asks of each package and enqueues, and which tests leave the tree |
| `launch.js` | Where a launch configuration's program is, and the commands that run it, build it and debug it |
| `dap.js` | The Debug Adapter Protocol's framing, and the two messages the relay changes |
| `processes.js` | The `snello` command started in a process group of its own, so that a stop ends it and all it started |
| `trust.js` | Nothing runs in Restricted Mode |
| `release/release.js` | What a release is: the version, the tag it must have, whether it is a pre-release, and its notes from `CHANGELOG.md` |
| `CHANGELOG.md` | Each release's notes, its heading saying whether it is a pre-release |
| `test/` | The tests of `events.js`, `tree.js`, `processes.js`, `launch.js`, `dap.js`, `release/release.js` and the manifest's colours, under Node's own runner: `npm test` |
| `language-configuration.json` | Comments, brackets, auto-closing pairs and indentation |
| `language-configuration.mod.json` | The line comment of `snello.mod` |
| `syntaxes/snello.tmLanguage.json` | The TextMate grammar behind the highlighting |
| `syntaxes/snello.mod.tmLanguage.json` | The grammar of `snello.mod` |
| `syntaxes/snello.lock.tmLanguage.json` | The grammar of `snello.lock` |
| `images/snello-file.svg`, `images/snello-mod.svg` | The icons of `.snello` files, and of `snello.mod` and `snello.lock` |

To see the scopes the grammar gives any token, and the server's semantic token on a name, run **Developer: Inspect Editor Tokens and Scopes** from the Command Palette.

## License

BSD 3-Clause, the same as Snello. See [LICENSE](LICENSE).
