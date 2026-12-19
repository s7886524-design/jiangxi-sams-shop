-- Ensure that one order can consume inventory only once when marked shipped.
CREATE UNIQUE INDEX IF NOT EXISTS idx_inventory_fulfill_once
ON inventory_events(order_id, product_id, event_type)
WHERE event_type = 'fulfill' AND order_id IS NOT NULL;
