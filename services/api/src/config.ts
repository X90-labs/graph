export interface Config {
	environment: string;
	host: string;
	port: number;
}

/** Reads process environment values. Nothing here opens a connection. */
export function loadConfig(env: Record<string, string | undefined> = process.env): Config {
	const port = Number(env.API_PORT ?? '8080');
	if (!Number.isInteger(port) || port < 1 || port > 65535) {
		throw new Error('API_PORT must be an integer from 1 to 65535');
	}
	return {
		environment: env.APP_ENV || 'development',
		host: env.API_HOST || '127.0.0.1',
		port
	};
}
