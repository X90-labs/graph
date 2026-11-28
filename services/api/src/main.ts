import { createApp } from './app';
import { loadConfig } from './config';

const config = loadConfig();
const app = await createApp();
await app.listen(config.port, config.host);
console.log(
	JSON.stringify({
		level: 'info',
		message: 'api listening',
		address: `${config.host}:${config.port}`,
		environment: config.environment,
		runtime: `bun ${Bun.version}`
	})
);
