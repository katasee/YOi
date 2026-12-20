import { clientIp } from './throttling';

const ip = '203.0.113.7';

describe('clientIp', () => {
  it("trusts the Worker's address when the secret matches", () => {
    const headers = {
      'x-proxy-secret': 'secret',
      'x-client-ip': '198.51.100.1',
    };

    expect(clientIp(headers, ip, 'secret')).toBe('198.51.100.1');
  });

  it.each([
    ['a wrong secret', { 'x-proxy-secret': 'guess' }, 'secret'],
    ['no secret', {}, 'secret'],
    ['a secret the server does not have', { 'x-proxy-secret': '' }, undefined],
    ['an empty server secret', { 'x-proxy-secret': '' }, ''],
  ])('uses the connection address with %s', (_name, headers, secret) => {
    const forged = { ...headers, 'x-client-ip': '198.51.100.1' };

    expect(clientIp(forged, ip, secret)).toBe(ip);
  });

  it('uses the connection address when the Worker sends none', () => {
    expect(clientIp({ 'x-proxy-secret': 'secret' }, ip, 'secret')).toBe(ip);
  });
});
