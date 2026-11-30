-- Migración inicial: crea las tablas base con soporte multi-tenant.
-- La usa wrangler d1 migrations apply para preparar la base D1.
-- Depende de que exista la base creada con wrangler d1 create.

-- Tabla de tenants: un registro por cliente dentro de la cuenta compartida.
CREATE TABLE tenants (
  id TEXT PRIMARY KEY,
  nombre TEXT NOT NULL,
  dominio TEXT,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

-- Ejemplo del patrón tenant_id: toda tabla de datos lleva el tenant dueño.
CREATE TABLE usuarios (
  id TEXT PRIMARY KEY,
  tenant_id TEXT NOT NULL REFERENCES tenants (id),
  email TEXT NOT NULL,
  password_hash TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX idx_usuarios_tenant ON usuarios (tenant_id);
