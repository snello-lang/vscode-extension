// Copyright 2026 The Snello Programming Language. All rights reserved.
// Use of this source code is governed by a BSD-style
// license that can be found in the LICENSE file.

// The counts over declarations, tested under Node's own runner.

"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const counts = require("../counts");
const manifest = require("../package.json");

const lenses = [{ data: { kind: "references" } }, { data: { kind: "implementations" } }, { data: { kind: "another" } }, {}];

test("a count is shown while its setting is on, and what is not a count always is", () => {
	assert.deepEqual(counts.shown(lenses, () => true), lenses);
	assert.deepEqual(counts.shown(lenses, (s) => s !== "codeLens.references"), lenses.slice(1));
	assert.deepEqual(counts.shown(lenses, () => false), lenses.slice(2));
});

test("the server is not asked when no count is shown", () => {
	assert.equal(counts.anyShown(() => false), false);
	assert.equal(counts.anyShown((s) => s === "codeLens.implementations"), true);
});

test("every setting is declared, and on", () => {
	const declared = manifest.contributes.configuration.properties;
	for (const { setting } of counts.COUNTS) {
		const found = declared[`snello.${setting}`];
		assert.ok(found, `snello.${setting} is not declared`);
		assert.equal(found.type, "boolean");
		assert.equal(found.default, true);
	}
});

test("the list asked for is of what was counted", () => {
	const at = { line: 3, character: 5 };
	const [references, implementations] = counts.COUNTS.map((c) => counts.request(c, "file:///a.snello", at));
	assert.deepEqual(references, {
		method: "textDocument/references",
		params: { context: { includeDeclaration: false }, textDocument: { uri: "file:///a.snello" }, position: at },
	});
	assert.deepEqual(implementations, {
		method: "textDocument/implementation",
		params: { textDocument: { uri: "file:///a.snello" }, position: at },
	});
	assert.deepEqual(counts.commands(), ["snello.showReferences", "snello.showImplementations"]);
});
