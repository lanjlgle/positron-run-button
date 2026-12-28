# Positron Run Button

A small Positron extension that adds a custom **Run** split-button (Run + dropdown chevron) at the far left of the editor action bar for R and Python files.

- **Run** (icon + text): executes the current line, selection, or statement — same as `Ctrl+Enter` / **Execute Code**. Delegates to Positron's built-in command:
  ```
  workbench.action.positronConsole.executeCode
  ```
- **Dropdown chevron** (`Run Menu`): keeps the original Run commands, e.g. for R:
  - `Source R File with Echo`
  - `Source R File`
  - `Execute Code`
  - for Python: Run Python File in Console / Run Selection in Console / Run Python File in Terminal / Debug Python File in Terminal.

## Why the unusual command id?

Positron's editor action bar always renders its built-in Run submenu (`submenuitem.EditorTitleRun`) before any extension action contributed to `editor/actions/left`. To place a standalone custom button *before* that built-in Run button, this extension contributes a command whose id is `submenuitem.EditorTitleRun` to `editor/title` with a lower order (`navigation@-2`). This takes the built-in Run slot and replaces the split Run button on matching files.

Because the native Run dropdown is replaced, a companion extension submenu (`positronRunButton.runMenu`) is contributed to `editor/actions/left` right after the custom Run button. It renders as the dropdown chevron and re-exposes the original Run commands via menu contributions.

For non-matching files (or without the extension active), the built-in Run menu is unchanged.

## Files

- `package.json` — manifest: command, icon (`$(play)`), action bar options, submenu and menu contributions.
- `extension.js` — command implementation delegating to `workbench.action.positronConsole.executeCode`.
- `scripts/build-vsix.ps1` — builds `dist/positron-run-button-0.0.3.vsix` without Node.js/npm.
- `dist/positron-run-button-0.0.3.vsix` — ready-to-install VSIX artifact.

## Build / install

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\build-vsix.ps1
& "$env:LOCALAPPDATA\Programs\Positron\bin\positron.cmd" --install-extension .\dist\positron-run-button-0.0.3.vsix
```

Reload the Positron window after installation.

## Development test without installing

```powershell
& "$env:LOCALAPPDATA\Programs\Positron\Positron.exe" `
  --user-data-dir="$env:TEMP\positron-run-button-dev\userdata" `
  --extensions-dir="$env:TEMP\positron-run-button-dev\extensions" `
  --extensionDevelopmentPath="$PWD" `
  --new-window "$PWD\sample.R"
```
