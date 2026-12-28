'use strict';

const vscode = require('vscode');

/**
 * Activates the extension.
 * @param {vscode.ExtensionContext} context
 */
function activate(context) {
	const disposable = vscode.commands.registerCommand('submenuitem.EditorTitleRun', async () => {
		try {
			// Delegate to Positron's built-in Execute Code command. It runs the
			// current selection, or the current statement/line when there is no
			// selection, and advances the cursor like Ctrl+Enter.
			await vscode.commands.executeCommand('workbench.action.positronConsole.executeCode');
		} catch (error) {
			const message = error instanceof Error ? error.message : String(error);
			vscode.window.showErrorMessage(`Run failed: ${message}`);
		}
	});

	context.subscriptions.push(disposable);
}

/**
 * Deactivates the extension.
 */
function deactivate() {
}

module.exports = {
	activate,
	deactivate
};
