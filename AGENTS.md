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

<!-- BEGIN:nextjs-agent-rules -->

## This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` (resolved from this file's directory; in monorepos the `next` package may not be visible from the repo root) before writing any code. Heed deprecation notices.

This block is written and re-added by `next dev` — verify at `node_modules/next/dist/server/lib/generate-agent-files.js`. Removing it from a diff only re-creates the uncommitted change; committing it with your work keeps the tree clean.

<!-- END:nextjs-agent-rules -->
