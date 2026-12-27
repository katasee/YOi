import { Input, record, refuse, text } from '../booking/input';

const ENVIRONMENTS = ['sandbox', 'production'] as const;
const LANGUAGES = ['uk', 'pl', 'en'] as const;
const TOKEN = /^[0-9a-f]{64,200}$/;

export type PushEnvironment = (typeof ENVIRONMENTS)[number];
export type PushLanguage = (typeof LANGUAGES)[number];

export interface Device {
  token: string;
  environment: PushEnvironment;
  language: PushLanguage;
}

export function parseToken(token: string): string {
  return TOKEN.test(token) ? token : refuse('token');
}

export function parseDevice(token: string, body: unknown): Device {
  const input = record(body, 'body');

  return {
    token: parseToken(token),
    environment: oneOf(ENVIRONMENTS, input, 'environment'),
    language: oneOf(LANGUAGES, input, 'language'),
  };
}

function oneOf<Value extends string>(
  allowed: readonly Value[],
  input: Input,
  field: string,
): Value {
  const value = text(input, field);

  return allowed.find((candidate) => candidate === value) ?? refuse(field);
}
