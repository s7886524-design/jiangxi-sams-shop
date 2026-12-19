PRAGMA foreign_keys = ON;
CREATE TABLE IF NOT EXISTS admins (
 id TEXT PRIMARY KEY, username TEXT NOT NULL UNIQUE, display_name TEXT NOT NULL,
 password_hash TEXT NOT NULL, role TEXT NOT NULL CHECK(role IN ('owner','manager','operator')),
 is_active INTEGER NOT NULL DEFAULT 1 CHECK(is_active IN (0,1)),
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS admin_sessions (
 id TEXT PRIMARY KEY, admin_id TEXT NOT NULL REFERENCES admins(id) ON DELETE CASCADE,
 token_hash TEXT NOT NULL UNIQUE, expires_at TEXT NOT NULL, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 last_seen_at TEXT
);
CREATE INDEX IF NOT EXISTS idx_admin_sessions_expiry ON admin_sessions(expires_at);
CREATE TABLE IF NOT EXISTS categories (
 id TEXT PRIMARY KEY, name TEXT NOT NULL UNIQUE, sort_order INTEGER NOT NULL DEFAULT 0,
 is_active INTEGER NOT NULL DEFAULT 1 CHECK(is_active IN (0,1))
);
CREATE TABLE IF NOT EXISTS products (
 id TEXT PRIMARY KEY, category_id TEXT REFERENCES categories(id) ON DELETE SET NULL,
 name TEXT NOT NULL, subtitle TEXT, description TEXT, image_url TEXT, sku TEXT UNIQUE,
 price_cents INTEGER NOT NULL CHECK(price_cents >= 0), compare_at_cents INTEGER,
 stock_total INTEGER NOT NULL DEFAULT 0 CHECK(stock_total >= 0),
 stock_reserved INTEGER NOT NULL DEFAULT 0 CHECK(stock_reserved >= 0 AND stock_reserved <= stock_total),
 is_active INTEGER NOT NULL DEFAULT 1 CHECK(is_active IN (0,1)), sort_order INTEGER NOT NULL DEFAULT 0,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_products_visible ON products(is_active, sort_order);
CREATE TABLE IF NOT EXISTS orders (
 id TEXT PRIMARY KEY, order_no TEXT NOT NULL UNIQUE,
 customer_name_enc TEXT NOT NULL, customer_phone_enc TEXT NOT NULL, province TEXT NOT NULL DEFAULT '江西省',
 city TEXT NOT NULL, district TEXT NOT NULL, address_enc TEXT NOT NULL, note_enc TEXT,
 subtotal_cents INTEGER NOT NULL, shipping_cents INTEGER NOT NULL DEFAULT 0, total_cents INTEGER NOT NULL,
 status TEXT NOT NULL CHECK(status IN ('pending_payment','paid','processing','shipped','completed','cancelled','expired')),
 payment_method TEXT, payment_reference TEXT, tracking_company TEXT, tracking_number TEXT,
 reservation_expires_at TEXT, paid_at TEXT, shipped_at TEXT,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_orders_status_created ON orders(status, created_at);
CREATE INDEX IF NOT EXISTS idx_orders_city_created ON orders(city, created_at);
CREATE TABLE IF NOT EXISTS order_items (
 id TEXT PRIMARY KEY, order_id TEXT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
 product_id TEXT REFERENCES products(id) ON DELETE SET NULL, product_name_snapshot TEXT NOT NULL,
 sku_snapshot TEXT, unit_price_cents INTEGER NOT NULL, quantity INTEGER NOT NULL, line_total_cents INTEGER NOT NULL
);
CREATE INDEX IF NOT EXISTS idx_order_items_order ON order_items(order_id);
CREATE TABLE IF NOT EXISTS inventory_events (
 id TEXT PRIMARY KEY, product_id TEXT NOT NULL REFERENCES products(id), order_id TEXT REFERENCES orders(id) ON DELETE SET NULL,
 event_type TEXT NOT NULL CHECK(event_type IN ('reserve','release','restock','adjust','fulfill')),
 quantity INTEGER NOT NULL, note TEXT, created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_inventory_events_product ON inventory_events(product_id, created_at);
CREATE TABLE IF NOT EXISTS store_settings (
 key TEXT PRIMARY KEY, value TEXT NOT NULL, updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
INSERT OR IGNORE INTO store_settings(key,value) VALUES
 ('store_name','江西山姆精选购'),('reservation_minutes','30'),
 ('shipping_notice','提交订单后请按订单页面提示完成付款，付款后等待管理员核实。'),
 ('payment_instructions','请联系商城客服获取付款方式。请勿向陌生个人账户转账。');
