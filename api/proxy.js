// Allowlisted proxy for link-shortener provider APIs (Bitly, TinyURL,
// Short.io). Browsers cannot reliably call these APIs cross-origin, so the
// page posts { provider, path, method, headers, body } here and this
// function forwards server-side. Only the three provider hosts below are
// reachable, only under their API path prefixes. The visitor's API key is
// passed through per-request in the Authorization header and is never
// stored or logged here.
const PROVIDERS = {
  bitly: { host: "https://api-ssl.bitly.com", prefix: "/v4/" },
  tinyurl: { host: "https://api.tinyurl.com", prefix: "/" },
  shortio: { host: "https://api.short.io", prefix: "/" },
};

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
  const path = typeof payload.path === "string" ? payload.path : "";
  // Path must be a plain API path under the provider prefix: no scheme,
  // no host, no traversal, no backslashes or whitespace.
  if (
    !path.startsWith(provider.prefix) ||
    path.includes("..") ||
    path.includes("\\") ||
    /\s/.test(path) ||
    /^[a-zA-Z][a-zA-Z0-9+.-]*:/.test(path)
  ) {
    return res.status(400).json({ error: "path_not_allowed" });
  }
  const method = payload.method === "GET" ? "GET" : "POST";
  const auth =
    payload.headers && typeof payload.headers.Authorization === "string"
      ? payload.headers.Authorization
      : "";
  if (!auth) {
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
