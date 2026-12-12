// Copyright 2026 The Snello Programming Language. All rights reserved.
// Use of this source code is governed by a BSD-style
// license that can be found in the LICENSE file.

// The manifest's colours from the language server, tested under Node's
// own runner.

"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const manifest = require("../package.json");
const grammar = require("../syntaxes/snello.tmLanguage.json");

// scopesOf returns every scope name the grammar gives, in its rules and
// their captures.
function scopesOf(node, into = new Set()) {
	if (Array.isArray(node)) {
		node.forEach((n) => scopesOf(n, into));
	} else if (node && typeof node === "object") {
		if (typeof node.name === "string") {
			into.add(node.name);
		}

		Object.values(node).forEach((n) => scopesOf(n, into));
	}

	return into;
}

test("semantic highlighting is on for Snello files", () => {
	assert.equal(manifest.contributes.configurationDefaults["[snello]"]["editor.semanticHighlighting.enabled"], true);
});

test("the modifiers the server adds to the protocol's are declared", () => {
	const ids = manifest.contributes.semanticTokenModifiers.map((m) => m.id);
	assert.deepEqual(ids.sort(), ["controlFlow", "mutable"]);
});

test("every token is mapped to a scope the grammar gives, so a theme without semantic rules colours it as before", () => {
	const scopes = scopesOf(grammar);
	const [snello] = manifest.contributes.semanticTokenScopes;
	assert.equal(snello.language, "snello");
	assert.deepEqual(snello.scopes["keyword.controlFlow"], ["keyword.control.snello"]);
	// A plain keyword left unmapped falls back to keyword.control, the
	// colour of control flow; it takes the scope of func and struct.
	assert.deepEqual(snello.scopes.keyword, ["storage.type.snello"]);
	for (const [selector, mapped] of Object.entries(snello.scopes)) {
		for (const scope of mapped) {
			assert.ok(scopes.has(scope), `${selector} maps to ${scope}, which the grammar does not give`);
		}
	}
});
