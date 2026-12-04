ALTER USER 'root'@'%' IDENTIFIED BY '123456';
-- Staging (TiDB Cloud v7.5.6) values that differ from the v7.5.6 defaults.
SET GLOBAL tidb_enable_noop_functions = ON;
SET GLOBAL max_allowed_packet = 134217728;
