const base = process.env.API_BASE || "https://jiangxi-sams-shop-api.s7886524.workers.dev/api";
const assert = (condition, message) => { if (!condition) throw new Error(message); };
async function request(path, options) {
  const response = await fetch(base + path, options);
  const data = await response.json().catch(() => ({}));
  return { response, data };
}
const health = await request("/health");
assert(health.response.ok && health.data.ok === true, "API health check failed");
const store = await request("/store");
assert(store.response.ok && typeof store.data.name === "string", "Store settings endpoint failed");
assert(typeof store.data.paymentInstructions === "string" && typeof store.data.shippingNotice === "string", "Store instructions missing");
const products = await request("/products");
assert(products.response.ok && Array.isArray(products.data.items), "Public product endpoint failed");
const lookup = await request("/orders/lookup", {
  method: "POST",
  headers: { "content-type": "application/json" },
  body: JSON.stringify({})
});
assert(lookup.response.status === 400, "Order lookup validation did not return HTTP 400");
console.log("Smoke tests passed: health, store settings, product listing, order lookup validation.");
