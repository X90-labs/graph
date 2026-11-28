import { afterAll, beforeAll, describe, expect, test } from 'bun:test';
import type { NestFastifyApplication } from '@nestjs/platform-fastify';
import { createApp } from '../src/app';
import { loadConfig } from '../src/config';

describe('health routes', () => {
	let app: NestFastifyApplication;

	beforeAll(async () => {
		app = await createApp(false);
		await app.init();
		await app.getHttpAdapter().getInstance().ready();
	});
	afterAll(async () => {
		await app.close();
	});

	test.each(['/health', '/api/v1/health'])('GET %s reports ok', async (url) => {
		const response = await app.inject({ method: 'GET', url });
		expect(response.statusCode).toBe(200);
		const body = response.json();
		expect(body.service).toBe('graph-api');
		expect(body.status).toBe('ok');
		expect(Number.isNaN(Date.parse(body.timestamp))).toBe(false);
	});

	test('GET / identifies the service', async () => {
		const response = await app.inject({ method: 'GET', url: '/' });
		expect(response.json()).toEqual({ service: 'graph-api' });
	});

	test('runs on Bun with the Fastify adapter', () => {
		expect(typeof Bun.version).toBe('string');
		expect(app.getHttpAdapter().getType()).toBe('fastify');
	});
});

describe('loadConfig', () => {
	test('uses loopback defaults', () => {
		expect(loadConfig({})).toEqual({ environment: 'development', host: '127.0.0.1', port: 8080 });
	});
	test('rejects an invalid port', () => {
		expect(() => loadConfig({ API_PORT: '70000' })).toThrow('API_PORT');
	});
});
