const API_ORIGIN = 'https://api.getyoi.app';

export default {
  async fetch(request, env) {
    const { pathname, search } = new URL(request.url);
    const headers = new Headers(request.headers);
    headers.set('x-client-ip', request.headers.get('cf-connecting-ip') ?? '');
    headers.set('x-proxy-secret', env.PROXY_SECRET);

    return fetch(`${API_ORIGIN}${pathname}${search}`, {
      method: request.method,
      headers,
      body: request.body,
      redirect: 'manual',
    });
  },
};
