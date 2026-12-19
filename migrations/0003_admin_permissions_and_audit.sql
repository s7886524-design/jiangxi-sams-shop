CREATE TABLE IF NOT EXISTS admin_permissions (
 admin_id TEXT NOT NULL REFERENCES admins(id) ON DELETE CASCADE,
 permission_key TEXT NOT NULL,
 allowed INTEGER NOT NULL DEFAULT 0 CHECK(allowed IN (0,1)),
 updated_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
 PRIMARY KEY(admin_id, permission_key)
);
CREATE INDEX IF NOT EXISTS idx_admin_permissions_admin ON admin_permissions(admin_id);
CREATE TABLE IF NOT EXISTS admin_audit_logs (
 id TEXT PRIMARY KEY,
 actor_admin_id TEXT REFERENCES admins(id) ON DELETE SET NULL,
 actor_username TEXT NOT NULL,
 action TEXT NOT NULL,
 target_type TEXT NOT NULL,
 target_id TEXT,
 details_json TEXT,
 created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_admin_audit_created ON admin_audit_logs(created_at);
CREATE INDEX IF NOT EXISTS idx_admin_audit_actor ON admin_audit_logs(actor_admin_id, created_at);
