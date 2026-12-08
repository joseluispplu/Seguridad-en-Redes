# Laboratorio — SeManageVolumePrivilege

PoC de escalada **LOCAL** por abuso de **SeManageVolumePrivilege**, en una VM de Windows **aislada**.
Solo educativo.

> **Windows puro, NO Active Directory:** privilegio del token local; el abuso es en la propia máquina.

## Técnica
`SeManageVolumePrivilege` es para tareas de **gestión de volumen** (desfragmentar, etc.), pero un
exploit público lo abusa para terminar **fijando una DACL permisiva sobre `C:\Windows`** (control total
para `Users`). Con escritura en `C:\Windows`:

1. `SeManageVolumeExploit.exe` → `Users` obtiene control total sobre `C:\Windows`.
2. Sueltas una **DLL fantasma** que un proceso `SYSTEM` carga por orden de búsqueda (**DLL hijack**),
   p. ej. `WptsExtensions.dll` (la carga el **Programador de tareas** al arrancar).
3. Al dispararse (reinicio / el proceso SYSTEM correspondiente) → tu código corre como **SYSTEM**.

## Uso
1. `setup-vulnerable.ps1` — (Admin) crea `lowpriv` / `Lab12345!` y le concede **SeManageVolumePrivilege**.
2. *(cerrar sesión y reentrar como `lowpriv`)*
3. `enumerate.ps1`        — (lowpriv) confirma el privilegio y la ACL actual de `C:\Windows`.
4. `exploit.ps1`         — (lowpriv) guía: `SeManageVolumeExploit` → DLL hijack (`WptsExtensions.dll`) → SYSTEM.
5. `cleanup.ps1`        — (Admin) revoca el privilegio, **revierte la DACL de `C:\Windows`**, borra la
   DLL y el usuario.

## Herramientas (las aporta el alumno, NO se empaquetan)
- **SeManageVolumeExploit.exe** — github.com/CsEnox/SeManageVolumeExploit
- **msfvenom** para la DLL del *hijack* (o una DLL propia).

## Detección / defensa
- Quitar **SeManageVolumePrivilege** a usuarios no-admin.
- Vigilar cambios de DACL en `C:\Windows` y aparición de DLL fantasma (`WptsExtensions.dll`, etc.).
- winPEAS / PrivescCheck marcan el privilegio y las DLL hijack en rutas de SYSTEM.
