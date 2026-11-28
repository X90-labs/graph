// Structural check of the OpenAPI contracts: the YAML parses, the version is
// 3.1, every operation has an id and a response, and every $ref resolves.
// This is not a full OpenAPI validator. Run a dedicated validator in CI once
// SDK generation is added.
import { readdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';

const directory = join(import.meta.dir, '../../packages/contracts/openapi');
const problems: string[] = [];

type Json = null | boolean | number | string | Json[] | { [key: string]: Json };

function resolve(document: Json, pointer: string): Json | undefined {
	if (!pointer.startsWith('#/')) return undefined;
	let node: Json | undefined = document;
	for (const part of pointer.slice(2).split('/')) {
		if (node === null || typeof node !== 'object' || Array.isArray(node)) return undefined;
		node = node[part.replaceAll('~1', '/').replaceAll('~0', '~')];
	}
	return node;
}

function walk(document: Json, node: Json, file: string): void {
	if (Array.isArray(node)) return node.forEach((child) => walk(document, child, file));
	if (node === null || typeof node !== 'object') return;
	const ref = node.$ref;
	if (typeof ref === 'string' && resolve(document, ref) === undefined) {
		problems.push(`${file}: unresolved $ref ${ref}`);
	}
	for (const child of Object.values(node)) walk(document, child, file);
}

const files = readdirSync(directory).filter((name) => /\.ya?ml$/.test(name));
if (files.length === 0) problems.push(`no OpenAPI files in ${directory}`);

for (const file of files) {
	const document = Bun.YAML.parse(readFileSync(join(directory, file), 'utf8')) as {
		[key: string]: Json;
	};
	if (typeof document.openapi !== 'string' || !document.openapi.startsWith('3.1')) {
		problems.push(`${file}: openapi must be 3.1.x`);
	}
	const paths = (document.paths ?? {}) as { [path: string]: { [method: string]: Json } };
	for (const [path, item] of Object.entries(paths)) {
		for (const [method, operation] of Object.entries(item)) {
			const op = operation as { [key: string]: Json };
			if (typeof op.operationId !== 'string') problems.push(`${file}: ${method} ${path} lacks operationId`);
			if (!op.responses) problems.push(`${file}: ${method} ${path} lacks responses`);
		}
	}
	walk(document, document, file);
	console.log(`${file}: ${Object.keys(paths).length} path(s) checked`);
}

if (problems.length > 0) {
	console.error(problems.join('\n'));
	process.exit(1);
}
console.log('contracts OK');
