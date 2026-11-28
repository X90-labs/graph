import { Controller, Get } from '@nestjs/common';

const SERVICE = 'graph-api';

@Controller()
export class HealthController {
	@Get()
	index() {
		return { service: SERVICE };
	}

	/** `/health` is the technical liveness probe; `/api/v1/health` is the public route. */
	@Get(['health', 'api/v1/health'])
	health() {
		return { service: SERVICE, status: 'ok', timestamp: new Date().toISOString() };
	}
}
