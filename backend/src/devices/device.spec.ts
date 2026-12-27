import { BadRequestException } from '@nestjs/common';
import { parseDevice, parseToken } from './device';

const token = 'a1'.repeat(32);
const body = { environment: 'production', language: 'uk' };

function refusal(parse: () => unknown): unknown {
  try {
    parse();
  } catch (error) {
    return error instanceof BadRequestException ? error.getResponse() : error;
  }
  return undefined;
}

describe('parseDevice', () => {
  it('reads a phone', () => {
    expect(parseDevice(token, { ...body, extra: 1 })).toEqual({
      token,
      environment: 'production',
      language: 'uk',
    });
  });

  it.each([
    ['environment', { ...body, environment: 'staging' }],
    ['environment', { language: 'uk' }],
    ['language', { ...body, language: 'de' }],
    ['language', { ...body, language: 7 }],
    ['body', null],
  ])('refuses a wrong %s', (field, input) => {
    expect(refusal(() => parseDevice(token, input))).toEqual({
      code: 'invalid',
      field,
    });
  });
});

describe('parseToken', () => {
  it.each(['', 'abc', '..', 'g'.repeat(64), 'A1'.repeat(32), 'a'.repeat(201)])(
    'refuses "%s"',
    (value) => {
      expect(refusal(() => parseToken(value))).toEqual({
        code: 'invalid',
        field: 'token',
      });
    },
  );

  it('accepts a longer token than today', () => {
    expect(parseToken('a'.repeat(200))).toHaveLength(200);
  });
});
