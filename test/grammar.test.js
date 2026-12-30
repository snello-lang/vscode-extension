// Copyright 2026 The Snello Programming Language. All rights reserved.
// Use of this source code is governed by a BSD-style
// license that can be found in the LICENSE file.

// The grammar's names of the language's own, tested under Node's own
// runner.

"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const grammar = require("../syntaxes/snello.tmLanguage.json");

// The traits the language declares, in the order of its compiler's list.
const standardTraits = [
	"Copy", "NoCopy", "Clone", "Eq", "Ord", "Hash", "Drop", "Error",
	"Add", "Sub", "Mul", "Div", "Rem", "Neg", "Send", "Word", "Reflect", "Opaque", "Attribute",
	"FieldAttribute", "VariantAttribute", "TypeAttribute",
	"Index", "IndexMut", "Lookup", "LookupMut",
];

// rulesOf returns the rules of the grammar that give the scope name.
function rulesOf(node, name) {
	if (!node || typeof node !== "object") {
		return [];
	}

	const inside = Object.values(node).flatMap((n) => rulesOf(n, name));
	return node.name === name && node.match ? [node, ...inside] : inside;
}

// traitsIn returns the words of line the grammar's rule for the standard
// traits matches.
function traitsIn(line) {
	const [rule, ...others] = rulesOf(grammar, "support.type.trait.snello");
	assert.equal(others.length, 0, "one rule names the standard traits");
	return line.match(new RegExp(rule.match, "g")) ?? [];
}

test("every standard trait is coloured where a type lists it", () => {
	for (const name of standardTraits) {
		assert.deepEqual(traitsIn(`struct Row impl ${name} { n int }`), [name]);
	}

	assert.deepEqual(traitsIn("struct AES impl Copy, Opaque {}"), ["Copy", "Opaque"]);
});

test("a name that only looks like a trait is not coloured as one", () => {
	assert.deepEqual(traitsIn("func Index(n int) int { return n }"), []); // a function of the program's own
	assert.deepEqual(traitsIn("at := row.Index"), []); // a member
	assert.deepEqual(traitsIn("var o OpaqueRow"), []); // a longer name
});
