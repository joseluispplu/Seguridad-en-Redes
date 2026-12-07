# Tema 4.2 – Laboratorio IIS y WebDAV (intranet de WS02)

Intranet **deliberadamente vulnerable** para el ejercicio *IIS y WebDAV* del Tema 4.2 (Enumeración en
Active Directory). Se monta en **WS02**, el mismo equipo que el SQL Server Express del ejercicio de MSSQL.
Los pasos de instalación (IIS, grupo de aplicaciones con `CORP\svc_web`, alias `intranet.corp.local`,
carpeta WebDAV `/docs`) están en las diapositivas del tema.

> ⚠️ Solo para la red interna del laboratorio. No la publiques en ningún servidor accesible desde fuera.

## Ficheros

| Fichero | Va en WS02 en | Para qué |
|---|---|---|
| `rrhh/index.html` | `C:\inetpub\wwwroot\rrhh\` | Portada de la intranet de RR. HH. |
| `rrhh/perfil.aspx` | `C:\inetpub\wwwroot\rrhh\` | Formulario de subida de la foto de perfil. **Vulnerable**: solo comprueba el `Content-Type`. |
| `rrhh/web.config` | `C:\inetpub\wwwroot\rrhh\` | Configuración de la aplicación, con la cadena de conexión a MSSQL (`appuser`) en claro. |
| `rrhh/uploads/` | `C:\inetpub\wwwroot\rrhh\uploads\` | Donde quedan las fotos. Ejecuta ASP.NET (es parte del fallo). |
| `rrhh/exportaciones_nominas/` | `C:\inetpub\wwwroot\rrhh\exportaciones_nominas\` | Carpeta de nombre largo, para descubrirla por los nombres cortos 8.3 (la «tilde»). |

## Cómo copiarla a WS02

Descarga el repositorio (botón **Code → Download ZIP**) y copia la carpeta `rrhh` a
`C:\inetpub\wwwroot\rrhh` en WS02. Después sigue las diapositivas («Ejercicio — IIS y WebDAV (2/5)»).

## Qué se hace con ella

- **Tema 4.2:** solo se **enumera**: versión, dominio por NTLM, métodos HTTP y WebDAV, contenido, nombres 8.3
  y la cuenta de servicio con SPN.
- **Tema de explotación:** subida de una webshell, lectura de `web.config` y salto a MSSQL con `appuser`.
