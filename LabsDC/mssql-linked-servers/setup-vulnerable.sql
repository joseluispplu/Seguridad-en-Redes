-- setup-vulnerable.sql  (ejecutar en el SQL Server ORIGEN como sysadmin)
-- Crea un enlace (linked server) hacia un segundo SQL Server con RPC OUT habilitado y una
-- cadena de confianza explotable. MITRE T1210 / abuso de linked servers. Solo lab AISLADO.

-- 1) login SQL de bajo privilegio (punto de partida del atacante)
CREATE LOGIN webapp WITH PASSWORD = 'Passw0rd!';
CREATE USER webapp FOR LOGIN webapp;

-- 2) linked server hacia el SQL destino (p. ej. el del DC o SQL02)
EXEC sp_addlinkedserver   @server = 'SQL02', @srvproduct = '', @provider = 'SQLNCLI',
                          @datasrc = 'SQL02.lab.local';

-- 3) credencial usada al saltar por el enlace: mapea con una cuenta con privilegios en destino
EXEC sp_addlinkedsrvlogin @rmtsrvname = 'SQL02', @useself = 'FALSE',
                          @locallogin = NULL, @rmtuser = 'sa', @rmtpassword = 'Sa_Passw0rd!';

-- 4) habilitar RPC OUT en el enlace (permite EXEC ... AT SQL02)
EXEC sp_serveroption 'SQL02', 'rpc out', 'true';

-- Verificacion:  SELECT * FROM master..sysservers;
