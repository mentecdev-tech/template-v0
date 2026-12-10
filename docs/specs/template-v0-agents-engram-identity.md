# Template V0: reglas para agentes e identidad de Engram (E0-04)

- Módulo: template-v0
- Estado: aprobado
- ID: SPEC-template-v0-agents-engram-identity
- Riesgo: bajo (solo texto y configuración; no cambia código de la aplicación). Toca `AGENTS.md`, que es archivo de gobierno del repositorio.
- Ruta: SDD-LITE (un archivo de gobierno, un archivo de configuración nuevo y una nota fuera del repositorio)
- Fase actual: Fase 1

## Objetivo

Origen: roadmap `docs/ROADMAP-template-v0.md`, E0-04: «Crear `.engram/config.json` con `project_name` y registrar `project_id` en `AGENTS.md` e `Inicio.md` (Obsidian)». Checkpoint 07 del usuario: «Localizar Inicio.md de template-v0 en Obsidian. Verificar el project_id existente y su correspondencia con Engram. No crear identidades duplicadas. Preparar los cambios necesarios en .engram/config.json, AGENTS.md e Inicio.md.»

Cerrar las brechas U6 (todo agente lee las mismas reglas) y U8 (identidad de Engram igual a la del proyecto en Obsidian) del dictamen AUD-001 (`mentec-governance#11`) para template-v0.

Dos autorizaciones distintas (`docs/SETUP.md`, «Autorizaciones»): `apruebo docs/specs/template-v0-agents-engram-identity.md` más la firma `.sig` autoriza la fase y `.engram/config.json`; `autorizo gobierno docs/specs/template-v0-agents-engram-identity.md` más la firma de gobierno autoriza `AGENTS.md`, listado en `## Cambios de gobierno`.

## Gobierno MENTEC, rama y PR

- **Clasificación:** plantilla base N2 que aplica los controles de N3 y deja resuelto el camino de R3 (`GOVERNANCE.md` §3, «Plantillas»).
- **Roles:** el Tech Lead autoriza el cambio de gobierno; el usuario aprueba y firma la spec en el mecanismo SDD.
- **Rama y PR:** una tarea = una rama = un PR (`standards/01`). Rama `docs/e0-04-agents-engram-identity`. Título `[E0-04] Reglas para agentes e identidad de Engram`. Cuerpo con 3 secciones: qué cambia · cómo se probó · riesgos o pendientes.
- **Revisión:** veredicto del agente reviewer y aprobación del reviewer humano `oztacen`, distinto del autor (U3, B3).
- **Evidencia:** un PASS exige comando, fecha y salida (`GOVERNANCE.md` §9: PASS completo = CONFIRMADO; incompleto = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO).
- **Git:** lo que modifica estado lo ejecuta una persona; el agente prepara los comandos y solo ejecuta lectura (`standards/01`, «Ejecución de Git»).

## Diagnóstico verificado (AS-IS, 2026-12-10, `main` en `08de91c`)

- `AGENTS.md` contiene solo el bloque de Next.js («This is NOT the Next.js you know»), que `next dev` escribe y vuelve a agregar (`node_modules/next/dist/server/lib/generate-agent-files.js`). No tiene las reglas del gobierno: Codex y OpenCode no las ven (U6).
- No existe `.engram/config.json` en el repositorio.
- Engram (`mem_list_projects`, 2026-12-10): existe un único proyecto `template-v0`, asociado al directorio de este repositorio. No hay otro proyecto para este repositorio. `next-js-template-v2` es el de Template V2 PRO y `next-js-template` pertenece a un worktree de otro proyecto (AppMADRE); ninguno es template-v0.
- Obsidian: vault de conocimiento de MENTEC (raíz `Knowledge-Hub`). Solo hay dos `Inicio.md`: el general (`00 - Inicio/Inicio.md`) y el de Lansier (`02 - Proyectos/mentec/Lansier/03 Gestión de laboratorio/Inicio.md`). **No existe `Inicio.md` de template-v0** y ninguna nota del vault menciona template-v0.
- Modelo vigente: Lansier tiene `.engram/config.json` con `"project_name": "lansier-lab"` en la carpeta del proyecto en el vault y en su repositorio (`standards/02`: identidad en la raíz del vault de proyecto y del repositorio).
- Hallazgo relacionado (fuera de alcance): `package.json` tiene `"name": "next-js-template"`, que coincide con el nombre de otra identidad de Engram. No cambia la identidad de Engram de este repositorio, que se define por `.engram/config.json`.

## Alcance y reglas

- Incluye: `.engram/config.json` en la raíz del repositorio; sección de reglas al inicio de `AGENTS.md` conservando el bloque de Next.js al final; nota `Inicio.md` de template-v0 y su `.engram/config.json` en el vault.
- No incluye: `CLAUDE.md`, `docs/SETUP.md`, `.claude/`, `package.json`, código de la aplicación. El nombre de `package.json` se evalúa en E3-01 (checkpoint 08).
- RN-01: la identidad es `template-v0`, la que ya usa Engram. No se crea otra (checkpoint 07: «No crear identidades duplicadas»).
- RN-02: el `project_id` es el mismo en `.engram/config.json` del repositorio, en `AGENTS.md`, en `Inicio.md` y en `.engram/config.json` del vault (U8, `standards/07`). No cambia una vez creado.
- RN-03: el bloque de Next.js de `AGENTS.md` se conserva sin cambios, al final del archivo.
- RN-04: el contenido de `AGENTS.md` sigue `templates/tecnica/AGENTS.md` de `mentec-governance`.
- RN-05: la identidad no contiene secretos ni rutas personales: `.engram/config.json` solo lleva `project_name`; `AGENTS.md` e `Inicio.md` usan rutas relativas y la URL pública del repositorio.
- RN-06: las reglas aplican a Claude Code, Codex y OpenCode por un único archivo: Codex y OpenCode leen `AGENTS.md` de la raíz; Claude Code lo carga porque `CLAUDE.md` lo importa en su línea 5 (`@AGENTS.md`).

## Diseño

### `.engram/config.json` (repositorio)

```json
{
  "project_name": "template-v0"
}
```

### `AGENTS.md` (se antepone; el bloque de Next.js queda al final sin cambios)

```markdown
# Instrucciones para agentes — template-v0

Punto de entrada común para todo agente que trabaje en este repositorio. Este proyecto sigue el gobierno de MENTEC: https://github.com/mentecdev-tech/mentec-governance

El estado técnico del proyecto está en `README.md`; el plan, en `docs/ROADMAP-template-v0.md`.

## Proyecto

| Campo | Valor |
|---|---|
| Naturaleza | N2 (plantilla base: aplica los controles de N3 y deja resuelto el camino de R3, `GOVERNANCE.md` §3) |
| Riesgo | R3 como camino heredado por los derivados |
| Identidad Engram (`project_id`) | template-v0 (igual a la del proyecto en Obsidian) |
| Datos de clientes | No |

## Reglas

- Git y `gh` que modifican estado los ejecuta una persona; el agente prepara esos comandos, revisa la salida y puede ejecutar comandos de solo lectura de Git y `gh` (`standards/01` del gobierno).
- Nunca trabajar en `main`. Una tarea = una rama = una sesión = un PR.
- Sin merge, despliegue, publicación ni acciones destructivas sin autorización humana.
- Sin secretos en el repositorio. Sin datos de clientes.
- Flujo SDD y aprobaciones: `docs/SETUP.md` y `CLAUDE.md`. Un commit o un PR no aprueba una spec.

## Sesión

1. **Al iniciar:** verificar sincronización (`0 0`) y recuperar contexto con `mem_current_project` y `mem_context`.
2. **Al cerrar:** sincronizar, registrar el resumen en Engram y dejar el estado técnico actualizado en `README.md`.

## Particularidades del proyecto

- Stack, comandos y convenciones: `CLAUDE.md` y `docs/SETUP.md`.
- Formato de objetos Git: SHA-256.
```

### Vault de Obsidian (fuera del repositorio; lo crea una persona)

Carpeta: `02 - Proyectos/mentec/Internos/template-v0/` (Q1, propuesta del usuario en el checkpoint 08, pendiente de validación humana con la aprobación de la spec).

`Inicio.md`, desde `templates/obsidian/Proyecto de software.md` del gobierno:

```markdown
---
tipo: proyecto-software
empresa: mentec
proyecto: "Template V0"
project_id: template-v0
estado: desarrollo
estado_valor: pendiente
naturaleza: N2
riesgo: R3
fecha_creacion: "2026-12-10"
proxima_revision:
crm:
repositorio: https://github.com/mentecdev-tech/template-v0
---

# Template V0

## Contexto

Plantilla base oficial de MENTEC para proyectos Next.js, Clerk y PostgreSQL, importada de Template V2 PRO con formato de objetos SHA-256. Proyecto interno, sin cliente.

## Objetivo

Plantilla segura, escalable y reutilizable alineada al gobierno MENTEC, de la que nacen los derivados.

## Estado actual

- Etapa: 0, alineamiento al gobierno (roadmap `docs/ROADMAP-template-v0.md` en el repositorio).
- Último avance: PR #4 a #14 mergeados con reviewer `oztacen`.
- Bloqueos: ninguno.

## Próximo paso

- [ ] Aprobar E2-01 `template-v0-sha256-ready`.

## Referencias

- Repositorio: https://github.com/mentecdev-tech/template-v0
- Dictamen: https://github.com/mentecdev-tech/mentec-governance/issues/11
```

`.engram/config.json` en la misma carpeta, con `"project_name": "template-v0"`.

## Criterios de aceptación

- [x] AC-01: `.engram/config.json` existe en la raíz del repositorio con exactamente `{"project_name": "template-v0"}` (verificable con `node -e` que lo parsea).
- [x] AC-02: `AGENTS.md` empieza con `# Instrucciones para agentes — template-v0` y contiene las secciones Proyecto, Reglas, Sesión y Particularidades.
- [x] AC-03: el bloque de Next.js de `AGENTS.md` está al final y es idéntico al de `main` en `08de91c` (verificable comparando esas líneas con `git show 08de91c:AGENTS.md`).
- [x] AC-04: `AGENTS.md` declara `template-v0` como `project_id`; el valor coincide con `.engram/config.json` (RN-02).
- [x] AC-05: `mem_current_project` desde la raíz del repositorio devuelve `template-v0` sin ambigüedad.
- [x] AC-06: existe `Inicio.md` de template-v0 en el vault con `project_id: template-v0` y `.engram/config.json` en su carpeta con el mismo valor (lo verifica una persona; evidencia: ruta y contenido).
- [x] AC-07: no existe otra identidad de Engram para este repositorio después del cambio (`mem_list_projects`).
- [x] AC-08: CI `checks` y `audit` en verde en el PR; Gitleaks sin hallazgos en el commit.
- [x] AC-09: `.engram/config.json`, `AGENTS.md` e `Inicio.md` no contienen secretos ni rutas absolutas de la estación (Gitleaks sin hallazgos y `grep -nE "[A-Za-z]:\\\\|/Users/|/c/Users" ` sin resultados) (RN-05).
- [x] AC-10: `CLAUDE.md` conserva `@AGENTS.md` (RN-06; verificación por lectura, sin editar `CLAUDE.md`).

## Matriz de pruebas

| ID | AC | Prueba | Estado |
|---|---|---|---|
| P1 | AC-01 | `node -e "console.log(JSON.parse(require('fs').readFileSync('.engram/config.json','utf8')).project_name)"` → `template-v0` | PASS 2026-12-10 (evidencia en PR #17 y PR de cierre) |
| P2 | AC-02, AC-04 | `grep -n "Instrucciones para agentes — template-v0\|template-v0 (igual" AGENTS.md` | PASS 2026-12-10 (evidencia en PR #17 y PR de cierre) |
| P3 | AC-03 | comparar las líneas del bloque Next.js contra `git show 08de91c:AGENTS.md` | PASS 2026-12-10 (evidencia en PR #17 y PR de cierre) |
| P4 | AC-05, AC-07 | `mem_current_project` y `mem_list_projects` | PASS 2026-12-10 (evidencia en PR #17 y PR de cierre) |
| P5 | AC-06 | lectura de la nota y del config en el vault (persona) | PASS 2026-12-10 (evidencia en PR #17 y PR de cierre) |
| P6 | AC-08 | `gh pr view <n> --json statusCheckRollup`; `gitleaks git --log-opts="main..HEAD"` | PASS 2026-12-10 (evidencia en PR #17 y PR de cierre) |
| P7 | AC-09, AC-10 | `gitleaks dir` sobre los tres archivos; `grep -nE "[A-Za-z]:\\\\|/Users/" .engram/config.json AGENTS.md` sin resultados; `grep -n "@AGENTS.md" CLAUDE.md` | PASS 2026-12-10 (evidencia en PR #17 y PR de cierre) |

## Riesgos

- `next dev` reescribe el bloque de Next.js de `AGENTS.md`: si lo vuelve a agregar duplicado, se pierde la limpieza del diff. Mitigación: AC-03 y revisión del diff antes del commit.
- Una identidad distinta en Obsidian rompería U8. Mitigación: RN-01, RN-02 y AC-07.

## Archivos sensibles

- `.engram/config.json`

## Cambios de gobierno

- `AGENTS.md`

## Plan de tareas

- [x] T1. Crear `.engram/config.json`. Archivos: `.engram/config.json`. Quién: developer, tras `apruebo` y firma.
- [x] T2. Anteponer las reglas en `AGENTS.md`. Archivos: `AGENTS.md`. Quién: developer, tras `autorizo gobierno` y firma de gobierno.
- [x] T3. Crear `Inicio.md` y `.engram/config.json` en el vault. Archivos: fuera del repositorio. Quién: usuario.
- [x] T4. Verificar P1 a P7 y entregar evidencia. Quién: reviewer y usuario.

## Comandos exactos del usuario

Git Bash, de a una línea, después de que el developer aplique T1 y T2 en una rama:

```bash
git switch -c docs/e0-04-agents-engram-identity main
gitleaks dir --no-banner --redact AGENTS.md
git add -- .engram/config.json AGENTS.md
git diff --cached --name-only
git commit -m "docs(agents): add mentec agent rules and engram identity"
gitleaks git --no-banner --redact -v --log-opts="main..HEAD" .
git push -u origin docs/e0-04-agents-engram-identity
```

El PR se crea con el título en una variable corta (`T=...`) para evitar cortes al pegar.

## Preguntas abiertas

- Q1. RESUELTA (checkpoint 08, a validar con la aprobación): `02 - Proyectos/mentec/Internos/template-v0/`.
- Q2. ¿`estado: desarrollo` es la etapa correcta para un proyecto interno ya en ejecución?

## Definition of Done

AC-01 a AC-10 con evidencia (comando, fecha y salida), veredicto del agente reviewer, aprobación de `oztacen` en el PR, CI en verde y merge ejecutado por una persona. Roadmap: E0-04 pasa a HECHO.
