// Cross-reference check of rendered Kubernetes manifests. It needs no cluster.
// It is not a schema validator: it checks that selectors, ports, ConfigMaps,
// Secrets, and Ingress backends agree, and that the security settings are present.
//   kustomize build --load-restrictor LoadRestrictionsNone infra/kubernetes/overlays/dev | bun scripts/verification/check-kubernetes.ts -
const input = process.argv[2];
if (!input) {
	console.error('Usage: check-kubernetes.ts <rendered.yaml | ->');
	process.exit(2);
}
const text = input === '-' ? await Bun.stdin.text() : await Bun.file(input).text();
const docs = (Bun.YAML.parse(text) as any[]).filter(Boolean);
const problems: string[] = [];
const by = (kind: string) => docs.filter((d) => d.kind === kind);
const name = (d: any) => `${d.kind}/${d.metadata.name}`;
const podTemplates = [...by('Deployment'), ...by('StatefulSet')];
const matches = (sel: Record<string, string>, labels: Record<string, string>) =>
	Object.entries(sel).every(([k, v]) => labels?.[k] === v);

for (const w of podTemplates) {
	const labels = w.spec.template.metadata.labels;
	if (!matches(w.spec.selector.matchLabels, labels)) problems.push(`${name(w)}: selector does not match template labels`);
	for (const c of w.spec.template.spec.containers) {
		const portNames = (c.ports ?? []).map((p: any) => p.name);
		for (const probe of ['startupProbe', 'readinessProbe', 'livenessProbe']) {
			const p = c[probe];
			const port = p?.httpGet?.port ?? p?.tcpSocket?.port;
			if (typeof port === 'string' && !portNames.includes(port)) problems.push(`${name(w)}: ${probe} port ${port} is not a container port`);
		}
		for (const e of c.envFrom ?? []) {
			const ref = e.configMapRef?.name;
			if (ref && !by('ConfigMap').some((m) => m.metadata.name === ref)) problems.push(`${name(w)}: missing ConfigMap ${ref}`);
		}
		for (const e of c.env ?? []) {
			const s = e.valueFrom?.secretKeyRef;
			if (s && !s.optional) {
				const secret = by('Secret').find((x) => x.metadata.name === s.name);
				if (!secret) problems.push(`${name(w)}: missing Secret ${s.name}`);
				else if (!(s.key in secret.data ?? {}) && !(s.key in (secret.stringData ?? {}))) problems.push(`${name(w)}: Secret ${s.name} lacks key ${s.key}`);
			}
		}
		if (!/:(dev|[0-9a-f]{7,})$/.test(c.image) && !c.image.startsWith('mysql:')) problems.push(`${name(w)}: image ${c.image} has no tag`);
		const sc = c.securityContext ?? {};
		if (sc.allowPrivilegeEscalation !== false) problems.push(`${name(w)}: allowPrivilegeEscalation not false`);
		if (JSON.stringify(sc.capabilities?.drop) !== '["ALL"]') problems.push(`${name(w)}: capabilities not dropped`);
	}
	if (w.spec.template.spec.securityContext?.runAsNonRoot !== true) problems.push(`${name(w)}: runAsNonRoot not true`);
}
for (const s of by('Service')) {
	const sel = s.spec.selector;
	const target = podTemplates.find((w) => matches(sel, w.spec.template.metadata.labels));
	if (!target) { problems.push(`${name(s)}: selector matches no pod`); continue; }
	const portNames = target.spec.template.spec.containers.flatMap((c: any) => (c.ports ?? []).map((p: any) => p.name));
	for (const p of s.spec.ports) if (typeof p.targetPort === 'string' && !portNames.includes(p.targetPort)) problems.push(`${name(s)}: targetPort ${p.targetPort} not on pod`);
}
for (const n of by('NetworkPolicy')) {
	const sel = n.spec.podSelector.matchLabels;
	if (!podTemplates.some((w) => matches(sel, w.spec.template.metadata.labels))) problems.push(`${name(n)}: selects no pod`);
}
for (const i of by('Ingress')) for (const r of i.spec.rules) for (const p of r.http.paths) {
	const svc = by('Service').find((s) => s.metadata.name === p.backend.service.name);
	if (!svc) problems.push(`${name(i)}: backend ${p.backend.service.name} missing`);
	else if (!svc.spec.ports.some((x: any) => x.name === p.backend.service.port.name)) problems.push(`${name(i)}: backend port ${p.backend.service.port.name} missing`);
}
const nsOk = docs.every((d) => d.kind === 'Namespace' || d.metadata.namespace === 'graph');
if (!nsOk) problems.push('some namespaced resource is not in namespace graph');
// Services the Compose file defines must exist with the same names and ports.
const expected: Record<string, number> = { api: 8080, engine: 8081, ai: 8000, web: 5173, mysql: 3306 };
for (const [n, port] of Object.entries(expected)) {
	const s = by('Service').find((x) => x.metadata.name === n);
	if (!s || s.spec.ports[0].port !== port) problems.push(`Service ${n}:${port} missing or on a different port`);
}
console.log(`${docs.length} documents, ${podTemplates.length} workloads, ${by('Service').length} services checked`);
if (problems.length) { console.error(problems.join('\n')); process.exit(1); }
console.log('manifest cross-references OK');
