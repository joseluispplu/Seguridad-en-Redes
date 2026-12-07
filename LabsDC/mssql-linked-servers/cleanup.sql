-- cleanup.sql  (SQL Server origen, como sysadmin) — deshace el lab.
EXEC sp_dropserver @server = 'SQL02', @droplogins = 'droplogins';
DROP USER IF EXISTS webapp;
DROP LOGIN webapp;
-- Buena practica: dejar xp_cmdshell deshabilitado en el destino
-- EXEC sp_configure 'xp_cmdshell', 0; RECONFIGURE;
