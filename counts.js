// Copyright 2026 The Snello Programming Language. All rights reserved.
// Use of this source code is governed by a BSD-style
// license that can be found in the LICENSE file.

// The counts the language server writes over declarations, "4 references"
// and "2 implementations", with no editor in them, so that npm test tests
// them: what each kind is called, the setting that shows it, the command
// the server has its lens run and the request that lists what it counted.

"use strict";

const COUNTS = [
	{
		kind: "references", // as the server names it in a lens's data
		setting: "codeLens.references",
		command: "snello.showReferences",
		method: "textDocument/references",
		params: { context: { includeDeclaration: false } }, // the server counts the uses alone
	},
	{
		kind: "implementations",
		setting: "codeLens.implementations",
		command: "snello.showImplementations",
		method: "textDocument/implementation",
		params: {},
	},
];

// commands are the commands the server may have a lens run, which it is
// told of as it starts.
function commands() {
	return COUNTS.map((c) => c.command);
}

// shown returns the lenses whose setting is on, isOn saying whether one
// is; a lens of a kind this extension does not know is shown.
function shown(lenses, isOn) {
	const off = COUNTS.filter((c) => !isOn(c.setting)).map((c) => c.kind);
	return lenses.filter((lens) => !off.includes(lens.data && lens.data.kind));
}

// anyShown reports whether a setting is on, so that the server is not
// asked for what nothing would show.
function anyShown(isOn) {
	return COUNTS.some((c) => isOn(c.setting));
}

// request is what the server is asked for, to list what the lens of
// count over the name at position in the document uri counted.
function request(count, uri, position) {
	return { method: count.method, params: { ...count.params, textDocument: { uri }, position } };
}

module.exports = { COUNTS, commands, shown, anyShown, request };
