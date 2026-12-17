// Copyright 2026 The Snello Programming Language. All rights reserved.
// Use of this source code is governed by a BSD-style
// license that can be found in the LICENSE file.

// The counts over declarations: the language server makes each lens and
// counts, and this shows the ones the settings ask for, and opens the
// list when one is chosen, asked for again then, so that it is of the
// text as it is.

"use strict";

const vscode = require("vscode");
const command = require("./command");
const counts = require("./counts");

const lensMethod = "textDocument/codeLens";
const peek = "editor.action.showReferences"; // the editor's own list of places, beside the code

// isOn reports whether a setting of the counts' is on.
function isOn(setting) {
	return vscode.workspace.getConfiguration(command.section).get(setting, true);
}

// activate registers the commands the server's lenses run, with running
// giving the client of the server that runs, or undefined, and asks for
// the lenses again when their settings change.
function activate(context, running) {
	for (const count of counts.COUNTS) {
		context.subscriptions.push(
			vscode.commands.registerCommand(count.command, (uri, position) => show(running(), count, uri, position)),
		);
	}

	context.subscriptions.push(
		vscode.workspace.onDidChangeConfiguration((event) => {
			if (counts.COUNTS.some((c) => event.affectsConfiguration(`${command.section}.${c.setting}`))) {
				refresh(running());
			}
		}),
	);
}

// show lists what a lens counted, at the name it is over. The command
// is the lenses' alone: run with no place, it does nothing.
async function show(client, count, uri, position) {
	if (client === undefined || uri === undefined || position === undefined) {
		return;
	}

	const { method, params } = counts.request(count, uri, position);
	const places = (await client.sendRequest(method, params)) || [];
	await vscode.commands.executeCommand(
		peek,
		vscode.Uri.parse(uri),
		new vscode.Position(position.line, position.character),
		places.map((place) => client.protocol2CodeConverter.asLocation(place)),
	);
}

// refresh has the editor ask for the lenses of every document it shows
// again.
function refresh(client) {
	if (client === undefined) {
		return;
	}

	for (const provider of client.getFeature(lensMethod).getAllProviders()) {
		provider.onDidChangeCodeLensEmitter.fire();
	}
}

// middleware asks the server for the lenses the settings show, and drops
// the others.
const middleware = {
	async provideCodeLenses(document, token, next) {
		if (!counts.anyShown(isOn)) {
			return [];
		}

		return counts.shown((await next(document, token)) || [], isOn);
	},
};

// feature tells the server, as it starts, which commands a lens may run:
// to an editor that does not say so it gives a count that opens nothing.
const feature = {
	fillClientCapabilities(capabilities) {
		capabilities.experimental = { ...capabilities.experimental, commands: counts.commands() };
	},
	initialize() {},
	getState() {
		return { kind: "static" };
	},
	clear() {},
};

module.exports = { activate, middleware, feature };
