-- Initial migration: creates the base tables with multi-tenant support.
-- Used by wrangler d1 migrations apply to prepare the D1 database.
-- Depends on the database created with wrangler d1 create.

-- Tenants table: one record per client inside the shared account.
CREATE TABLE tenants (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  domain TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Example of the tenant_id pattern: every data table carries its owning tenant.
CREATE TABLE users (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL REFERENCES tenants (id),
  email TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX idx_usuarios_tenant ON users (tenant_id);
