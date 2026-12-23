# Changelog

## 0.1.0

The first release of the extension. It brings the [Snello programming language](https://github.com/snello-lang/snello) to VS Code, holds everything its pre-releases did, and needs Snello 0.1.0 or later and VS Code 1.91 or later.

### Editing

- **Errors as you type**: every error the compiler reports, the borrow checker's included, on the word it names, saved or not.
- **Hover**: a name's declaration with its doc comment, and an expression's type.
- **Completion**: the members after a dot, the names visible where you type, and the packages in an import.
- **Formatting**: **Format Document** and every save lay a file out as `snello fmt` does. Only the lines that change are edited, and a file that does not parse is left as it is.
- **Colors**: names are colored by what the language server says they are, over a grammar for `.snello` files, `snello.mod` and `snello.lock`.
- **Module files**: in `snello.mod`, a word that is wrong for its place is marked, such as an unknown directive or a malformed version.
- **File icons** for `.snello` files, `snello.mod` and `snello.lock`.

### Navigation

- **Go to definition**, in the module, a module it requires or the standard library.
- **Go to implementations**, from a trait to the types that implement it, and from its method to theirs.
- **Find references and rename** across the module. A rename the program would not compile after, or would mean something else after, is refused.
- **Outline and symbols**: a file's declarations as a tree, and every declaration of the module by a few of its letters.
- **Counts over declarations**: how many names refer to each, and how many types implement each trait and its methods. A click opens the list.

### Tests, runs and debugging

- **Tests in the Testing view**: every package's tests, benchmarks and examples, each with a run button, subtests as they run, and a failed check at its line as a diff of what it got and wanted. A continuous run repeats a package's tests on each save.
- **Run** and **Debug** above every `func main`, and a `snello` launch configuration for its arguments, environment and directory.
- **Debugging** of a program or a test, with breakpoints, stepping, the call stack and the variables, through `lldb-dap` on macOS and gdb 14 or later on Linux.
- **Restricted Mode**: in a folder you have not trusted, no program, test or debugger runs, and the folder cannot choose the `snello` command.
- **Snello: Restart Language Server** starts the server again, after a new `snello` is installed for instance.

### Installing

- **One line installs or upgrades it** on Linux, macOS and Windows; the [README](https://github.com/snello-lang/vscode-extension#installation) has it. The script checks the download against the release's `SHA256SUMS`.
- **Provenance**: `gh attestation verify snello.vsix --repo snello-lang/vscode-extension` checks that the file is the one this repository's release workflow built.

### Known issues

- Debugging on Windows starts `lldb-dap` from LLVM, which is not tested yet; `snello debug`, which runs `cdb`, is the tested way to debug there.
- The extension is not on the Marketplace yet.

### Since rc.1

- **Fixed**: with the setting `snello.backend` or a launch configuration's `backend` set, every run, test and debug build failed, since Snello builds through one backend and takes no flag for it. Both are gone, and one still set is ignored.

## 0.1.0-rc.1

- **Formatting**: **Format Document** and every save lay a file out as `snello fmt` does, through the language server; only the lines that change are edited, and a file that does not parse is left as it is.
- **Colors from the language server**: names are colored by what they are, from the server's semantic tokens, and `keep` and the predeclared names added to the language are colored as the language's own.
- **Counts over declarations**: over each function, type, trait and method, and each constant and variable of a package, how many names refer to it, and over a trait and its methods how many implement them; a click opens the list beside the code. They need Snello 0.1.0-rc.1 or later.
- **Go to implementations**: from a trait to the types that implement it, and from its method to theirs. It needs Snello 0.1.0-rc.1 or later.
- **One line installs the extension**: `release/install.sh` on Linux and macOS and `release/install.ps1` on Windows download `snello.vsix` from the newest release, refuse a file its `SHA256SUMS` does not vouch for, check its provenance when the GitHub CLI is signed in, and install it with VS Code's command.

## 0.1.0-alpha.2

- **File icons**: `.snello` files, `snello.mod` and `snello.lock` show Snello's icons in the Explorer and on the editor's tabs, under any file icon theme that has no icon of its own for them, such as the default, Seti; a theme with its own icon for them shows that one, and Minimal and None show none.
- **One download**: a release holds the extension once, as `snello.vsix`, with its `SHA256SUMS` and provenance; the copy under the version's name is gone, since VS Code reads the version from the file.

## 0.1.0-alpha.1

The extension's first download. It needs Snello 0.1.0-alpha.2 or later: an older `snello` still checks as you type, but has no tests, runs or debugging to offer.

- **Errors as you type, hover, go to definition, references, rename, symbols and completion**, from Snello's language server, `snello lsp`.
- **Tests in the Testing view**, from the server's runnables: a run button beside each test, subtests as they run, a failed check at its line as a diff of what it got and wanted, and a continuous run on save.
- **Run and Debug** above every `func main`, a `snello` launch configuration for F5 and Run Without Debugging, and debugging of a program or a test through `lldb-dap` on macOS and gdb on Linux.
- **Snello: Restart Language Server**, and the highlighting of `.snello` files, `snello.mod` and `snello.lock`.
