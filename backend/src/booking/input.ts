import { BadRequestException } from '@nestjs/common';

export type Input = Record<string, unknown>;

export function record(value: unknown, field: string): Input {
  return typeof value === 'object' && value !== null && !Array.isArray(value)
    ? (value as Input)
    : refuse(field);
}

export function text(input: Input, field: string): string {
  const value = input[field];

  return typeof value === 'string' ? value : refuse(field);
}

export function requiredText(
  input: Input,
  field: string,
  maxLength: number,
): string {
  const value = text(input, field).trim();

  return value.length > 0 && value.length <= maxLength ? value : refuse(field);
}

export function flag(input: Input, field: string): boolean {
  const value = input[field];

  return typeof value === 'boolean' ? value : refuse(field);
}

export function refuse(field: string): never {
  throw new BadRequestException({ code: 'invalid', field });
}
