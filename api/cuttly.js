// Proxy for the Cuttly Regular API.
// Cuttly does not send CORS headers, so browsers cannot call it directly
// from another origin. This serverless function forwards the request
// server-side and returns the JSON response. The visitor's API key is
// passed through per-request and is never stored or logged here.
export default async function handler(req, res) {
  const allowed = ["key", "short", "name", "userDomain", "stats", "public", "noTitle"];
  const params = new URLSearchParams();
  for (const name of allowed) {
    const value = req.query[name];
    if (value !== undefined && value !== "") params.set(name, String(value));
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
