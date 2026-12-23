// Allowlisted proxy for link-shortener provider APIs (Bitly, TinyURL,
// Short.io). Browsers cannot reliably call these APIs cross-origin, so the
// page posts { provider, path, method, headers, body } here and this
// function forwards server-side. Only the three provider hosts below are
// reachable, only under their API path prefixes. The visitor's API key is
// passed through per-request in the Authorization header and is never
// stored or logged here.
// Exact endpoints the web app uses — nothing else is proxied, so this
// cannot be used as a general-purpose proxy to the provider APIs.
const PROVIDERS = {
  bitly: {
    host: "https://api-ssl.bitly.com",
    routes: [
      { method: "POST", re: /^\/v4\/(shorten|bitlinks)$/ },
      // Bitly ids look like "bit.ly/abc123" (domain/keyword).
      { method: "GET", re: /^\/v4\/bitlinks\/[A-Za-z0-9._~-]+(\/[A-Za-z0-9._~-]+)?\/clicks\/summary$/ },
    ],
  },
  tinyurl: { host: "https://api.tinyurl.com", routes: [{ method: "POST", re: /^\/create$/ }] },
  shortio: { host: "https://api.short.io", routes: [{ method: "POST", re: /^\/links$/ }] },
};
const ALLOWED_ORIGINS = ["https://wasla-links.vercel.app"];

export default async function handler(req, res) {
  res.setHeader("Cache-Control", "no-store");
  if (req.method !== "POST") {
    return res.status(405).json({ error: "method_not_allowed" });
  }
  let payload = req.body;
  if (typeof payload === "string") {
    try { payload = JSON.parse(payload); } catch (e) { payload = null; }
  }
  if (!payload || typeof payload !== "object") {
    return res.status(400).json({ error: "invalid_body" });
  }
  const provider = PROVIDERS[payload.provider];
  if (!provider) {
    return res.status(400).json({ error: "provider_not_allowed" });
  }
  // Browsers from other sites may not use this proxy (curl can spoof
  // Origin, but this stops drive-by use from other web pages).
  const origin = req.headers && req.headers.origin;
  if (origin && !ALLOWED_ORIGINS.includes(origin) &&
      !/^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin)) {
    return res.status(403).json({ error: "origin_not_allowed" });
  }
  const path = typeof payload.path === "string" ? payload.path : "";
  const method = payload.method === "GET" ? "GET" : "POST";
  // Path must match an exact allowlisted endpoint: no traversal (raw or
  // percent-encoded), no backslashes, whitespace, scheme or query string.
  if (
    path.length > 300 ||
    /[\s\\?#%]/.test(path) ||
    !provider.routes.some((r) => r.method === method && r.re.test(path))
  ) {
    return res.status(400).json({ error: "path_not_allowed" });
  }
  const auth =
    payload.headers && typeof payload.headers.Authorization === "string"
      ? payload.headers.Authorization
      : "";
  if (!auth || auth.length > 512 || /[\r\n]/.test(auth)) {
    return res.status(400).json({ error: "missing_authorization" });
  }
  const init = {
    method,
    headers: {
      Authorization: auth,
      "Content-Type": "application/json",
      "User-Agent": "wasla-links/2.0",
    },
  };
  if (method === "POST" && payload.body !== undefined) {
    init.body = JSON.stringify(payload.body);
    if (init.body.length > 16384) {
      return res.status(413).json({ error: "body_too_large" });
    }
  }
  try {
    const upstream = await fetch(provider.host + path, init);
    const text = await upstream.text();
    res.setHeader("Content-Type", "application/json; charset=utf-8");
    return res.status(upstream.status).send(text);
  } catch (err) {
    return res.status(502).json({ error: "upstream_unreachable" });
  }
}
