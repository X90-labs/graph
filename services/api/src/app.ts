import 'reflect-metadata';
import { NestFactory } from '@nestjs/core';
import { FastifyAdapter, type NestFastifyApplication } from '@nestjs/platform-fastify';
import { ConsoleLogger, type LoggerService } from '@nestjs/common';
import { AppModule } from './app.module';

/** Builds the application on the Fastify adapter. Shared by `main.ts` and the tests. */
export async function createApp(logger: LoggerService | false = new ConsoleLogger({ json: true })) {
	const app = await NestFactory.create<NestFastifyApplication>(AppModule, new FastifyAdapter(), {
		logger
	});
	app.enableShutdownHooks();
	return app;
}
