# Regla 04: Control de Versiones en Git y GitHub (Gestión Exclusivamente Manual)

Toda la gestión del repositorio Git y la sincronización con GitHub para **MatApp** (`https://github.com/darvulia/GitMatApp.git`) está reservada para el control manual del usuario/desarrollador.

---

## 1. Política Estricta de Automatización de Git
- **PROHIBIDO el Commit Automático**: Los agentes, skills y workflows **NO deben** ejecutar automáticamente `git commit` tras realizar cambios en el código, crear pantallas o corregir errores.
- **PROHIBIDO el Push Automático**: Los agentes **NO deben** ejecutar automáticamente `git push` hacia repositorios remotos (GitHub / `origin`).
- **Excepción Única**: Sólo se ejecutarán comandos de `git commit` o `git push` cuando el usuario lo ordene de manera explícita y directa en un mensaje puntual (e.g. *"haz commit y push de estos cambios"*).

---

## 2. Rol del Agente ante el Control de Versiones
1. **Inspección Pasiva**: El agente puede consultar `git status` o `git diff` de manera informativa para verificar qué archivos han sido modificados o creados.
2. **Sugerencia Informativa**: Al finalizar una tarea, el agente puede indicar de forma concisa qué archivos fueron modificados para que el usuario proceda con su flujo manual de versionado si así lo desea.
3. **Respeto a la Rama de Trabajo**: No alterar configuraciones de `.git`, remotos, ramas ni descartar cambios con `git checkout` o `git reset` sin autorización previa.
