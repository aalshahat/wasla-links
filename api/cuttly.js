// Proxy for the Cuttly Regular API.
// Cuttly does not send CORS headers, so browsers cannot call it directly
// from another origin. This serverless function forwards the request
// server-side and returns the JSON response. The visitor's API key is
// passed through per-request and is never stored or logged here.
const ALLOWED_ORIGINS = ["https://wasla-links.vercel.app"];

export default async function handler(req, res) {
  if (req.method !== "GET") {
    return res.status(405).json({ error: "method_not_allowed" });
  }
  const origin = req.headers && req.headers.origin;
  if (origin && !ALLOWED_ORIGINS.includes(origin) &&
      !/^http:\/\/(localhost|127\.0\.0\.1)(:\d+)?$/.test(origin)) {
    return res.status(403).json({ error: "origin_not_allowed" });
  }
  const allowed = ["key", "short", "name", "userDomain", "stats", "public", "noTitle"];
  const params = new URLSearchParams();
  for (const name of allowed) {
    const value = req.query[name];
    if (value !== undefined && value !== "") {
      const v = String(value);
      if (v.length > 2048) return res.status(400).json({ error: "param_too_long" });
      params.set(name, v);
    }
  }
  if (!params.get("key")) {
    return res.status(400).json({ error: "missing_key" });
  }
  try {
    const upstream = await fetch("https://cutt.ly/api/api.php?" + params.toString(), {
      headers: { "User-Agent": "cuttly-link-shortener/1.0" },
    });
    const text = await upstream.text();
    res.setHeader("Content-Type", "application/json; charset=utf-8");
    res.setHeader("Cache-Control", "no-store");
    return res.status(upstream.status).send(text);
  } catch (err) {
    return res.status(502).json({ error: "upstream_unreachable" });
  }
}
