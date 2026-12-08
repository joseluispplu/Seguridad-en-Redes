# Laboratorio — Unquoted Service Path

Lab para practicar la escalada de privilegios por **Unquoted Service Path** en una
VM de Windows **aislada** (Windows 10/11 o Server). Solo con fines educativos.

## Técnica
Un servicio con `binPath` **sin comillas** y con **espacios** hace que Windows pruebe a
ejecutar, en orden:

```
binPath = C:\Program Files\Unquoted Path Service\Common Files\service.exe
1) C:\Program.exe
2) C:\Program Files\Unquoted.exe
3) C:\Program Files\Unquoted Path.exe
4) C:\Program Files\Unquoted Path Service\Common.exe   <-- aqui atacamos
5) C:\Program Files\Unquoted Path Service\Common Files\service.exe  (el legitimo)
```

Si un usuario sin privilegios puede **escribir** en `C:\Program Files\Unquoted Path Service\`,
deja ahi `Common.exe`. Al arrancar el servicio (como LocalSystem), ejecuta ese binario -> SYSTEM.

## Uso
1. `setup-vulnerable.ps1`  — como **Administrador**. Crea el servicio vulnerable, los permisos
   débiles y (opcional) el usuario `lowpriv` / `Lab12345!`.
2. `exploit.ps1`           — como **lowpriv**. Compila el payload, lo coloca y dispara el servicio.
   Resultado: usuario `pwned` / `P@ssw0rd123!` en el grupo de administradores.
3. `cleanup.ps1`           — como **Administrador**. Elimina servicio, carpeta y usuarios.

> El servicio dará error 1053 al arrancar (el payload no es un servicio real), pero el binario
> se ejecuta igualmente antes de fallar: basta para crear el admin.

## Defensa / detección
- Entrecomillar el binPath:
  `sc config <svc> binPath= "\"C:\ruta con espacios\bin.exe\""`
- Revisar ACLs de carpetas en `C:\Program Files`.
- Localizar servicios vulnerables:
  ```cmd
  wmic service get name,displayname,pathname,startmode | findstr /i "auto" | findstr /i /v "c:\windows\\" | findstr /i /v """
  ```
