import { ThrottlerModuleOptions } from '@nestjs/throttler';
import type { Request } from 'express';
import { timingSafeEqual } from 'node:crypto';
import type { IncomingHttpHeaders } from 'node:http';

export const PAGE_REQUESTS_PER_MINUTE = 60;

export const BOOKING_LIMIT = { default: { ttl: 10 * 60_000, limit: 30 } };

export function proxySecret(env: NodeJS.ProcessEnv): string | undefined {
  const secret = env.PROXY_SECRET;

  if (secret) {
    return secret;
  }
  if (env.RAILWAY_ENVIRONMENT_NAME) {
    throw new Error('PROXY_SECRET is required on Railway');
  }
  return undefined;
}

export function throttlerOptions(
  proxySecret: string | undefined,
): ThrottlerModuleOptions {
  return {
    throttlers: [{ ttl: 60_000, limit: PAGE_REQUESTS_PER_MINUTE }],
    getTracker: (request) => {
      const { headers, ip } = request as Request;
      return clientIp(headers, ip ?? '', proxySecret);
    },
  };
}

export function clientIp(
  headers: IncomingHttpHeaders,
  ip: string,
  proxySecret: string | undefined,
): string {
  const forwarded = headers['x-client-ip'];

  if (!isFromProxy(headers['x-proxy-secret'], proxySecret)) {
    return ip;
  }
  return typeof forwarded === 'string' && forwarded.length > 0 ? forwarded : ip;
}

function isFromProxy(
  sent: string | string[] | undefined,
  proxySecret: string | undefined,
): boolean {
  if (typeof sent !== 'string' || !proxySecret) {
    return false;
  }
  const expected = Buffer.from(proxySecret);
  const actual = Buffer.from(sent);

  return actual.length === expected.length && timingSafeEqual(actual, expected);
}
