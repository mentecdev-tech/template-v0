# Template V0: autorización de rutas API y server actions, y seguridad de webhooks

- Módulo: template-v0
- Estado: borrador
- ID: SPEC-template-v0-authz-api-webhooks
- Riesgo: alto (autorización y permisos, webhooks, sesión; un hueco en una acción o ruta expone datos o mutaciones)
- Ruta: SDD-ADVANCED (disparadores: autenticación, sesión, autorización, roles y permisos, webhooks)
- Fase actual: Fase 1
- Gobierno: MENTEC v0.3 (`mentec-governance`: `GOVERNANCE.md`, `standards/01`, `03`, `04`, `06`)
- Clasificación: evaluada contra la columna N3 y R3; plantilla base N2 que aplica los controles de N3 y deja resuelto el camino de R3 (`GOVERNANCE.md` §3, «Plantillas»)

## Objetivo

Origen, cita verbatim del pedido del usuario (sección 4, «Seguridad de aplicación»): «Preparar las specs correspondientes para: … Autorización de rutas API y server actions. … Seguridad de webhooks. …» Restricciones generales: «No agregar infraestructura ni dependencias innecesarias al template.» «No incorporar credenciales, bases de datos provisionadas, usuarios reales ni mecanismos de bypass de autenticación.» «No declarar cerrada una prueba por razonamiento, por ausencia de errores reportados o por un CI que no la haya ejecutado realmente.»

Decisión del usuario ya tomada (D2, roadmap): política de alta solo por invitación, con Clerk en modo Restricted («para demo»); `users-access-request` no se porta al template.

Para el Tech Lead y los derivados: hoy `proxy.ts` solo protege `/dashboard` con `auth.protect()` y todo lo demás (`/api/*`, server actions) depende de que cada handler llame a su guard. Esta spec entrega (1) el inventario completo y verificable de cada ruta y acción con su guard, (2) una prueba negativa por cada una, (3) pruebas propias de la seguridad del webhook de Clerk (ventana de timestamp, repetición, idempotencia) y (4) el endurecimiento que S12 exige a los derivados N3/N4: denegar por defecto `/api/*` y guard propio en las lecturas de gestión.

Relación con otras specs (por slug, sin reabrirlas): `auth-clerk-neon` (modelo de roles y matriz D37), `users-admin-edit`, `users-hard-delete` y `security-sec-1` (AC-06 a AC-10, pruebas negativas de las acciones de usuarios, sobre 7 acciones), `sync-3-webhooks` (el webhook y su idempotencia: AC-02 a AC-13, ya implementados) y `template-v0-rate-limiting` (límites; reutiliza el registro de esta spec). Esta spec extiende solo lo que esas specs dejaron sin prueba, listado en el diagnóstico.

Plataforma (decisión del usuario, 2026-12-10): Neon queda como base de demo del template; esta spec se escribe sobre PostgreSQL genérico. Los derivados N3/N4 despliegan con Docker y Dokploy sobre Proxmox y los R3/R4 usan PostgreSQL propio en Proxmox (`standards/04`, `standards/06`); Vercel solo aplica a derivados N1–N2. No se migra código ahora.

Dos fases:

- Fase 1: inventario y pruebas negativas faltantes (documentos y tests; sin cambios en código de producción), más la verificación del modo Restricted por una persona.
- Fase 2: endurecimiento obligatorio (RN-09): denegación por defecto de `/api/*` y guard propio de `getClerkActivity` (esquema; se concreta y reaprueba al abrir la fase).

Autorizaciones (`docs/SETUP.md`, «Autorizaciones»): `apruebo docs/specs/template-v0-authz-api-webhooks.md` más firma `.sig` autoriza la fase actual y las rutas de `## Archivos sensibles`. La Fase 1 no lista rutas sensibles (ningún archivo del plan lleva `auth` en su nombre ni es `proxy.*`) ni de gobierno; no requiere `autorizo gobierno`.

## Alcance y reglas

- Incluye (Fase 1): inventario con guard y pruebas por cada ruta y acción; pruebas negativas de `recoverUserAccessAction` y `updateProfileFieldAction`; pruebas de guard por página de `/dashboard`; pruebas de ventana de timestamp y de repetición del webhook; prueba de completitud del inventario; verificación del modo Restricted de Clerk hecha por una persona (RN-10); reglas para webhooks de pago de derivados (RN-11).
- Incluye (Fase 2, esquema): denegación por defecto de `/api/*` en `proxy.ts` con lista de excepciones y guard propio de `getClerkActivity` (RN-09).
- No incluye: cambiar el modelo de roles o la matriz D37; rate limiting (`template-v0-rate-limiting`); RLS (`template-v0-neon-privileges-rls`); logs (`template-v0-audit-logs-secrets-deps`); credenciales, usuarios reales o cualquier mecanismo de bypass de autenticación; cambios en `.github/`, `.claude/`, `docs/SETUP.md`; dedupe por `svix-id` persistido (descartado por `sync-3-webhooks.md:106`, se reevalúa solo bajo la condición de RN-07); portar `users-access-request` o cualquier ruta o acción de solicitud de acceso (D2); implementar pagos o webhooks de Culqi (RN-11 solo fija la regla para el derivado que cobre); que un agente ejecute git, `gh`, push, PR, despliegues o peticiones a un despliegue (RN-12).
- RN-01: toda ruta y toda server action tiene una fila en el inventario con su guard y su prueba negativa, o una excepción escrita (por ejemplo, ruta pública por diseño). Una ruta o acción nueva sin fila hace fallar la prueba de completitud (AC-12).
- RN-02: el guard real es de servidor y por petición: `requirePermission` (páginas) y `getActor` más `can` más schema estricto (acciones). `proxy.ts` es una comprobación optimista y nunca la única (`proxy.ts:3-4`).
- RN-03: las pruebas no introducen ni dejan en producción ningún mecanismo de bypass; la sesión simulada existe solo dentro de `vi.mock` en los tests (hoy no hay banderas de bypass: búsqueda sin resultados en `app/`, `lib/`, `modules/`, `proxy.ts`, `next.config.ts`, `scripts/`).
- RN-04: cada prueba negativa de guard afirma tres cosas: el resultado rechazado, que no se llama al servicio o a la lectura de datos, y que no hay efectos (`revalidatePath`, escritura).
- RN-05: el webhook solo actúa tras `verifyWebhook` con el secreto presente; sin firma válida no hay acceso a la base (`route.ts:14-22`). Una entrega válida repetida dentro de la ventana de tolerancia es una no-operación por la idempotencia de la sentencia SQL (`identitySignals.service.ts:6-13`), no por deduplicación de evento.
- RN-06: la ventana de tolerancia de timestamp es la de la librería (`standardwebhooks`, 5 minutos: `node_modules/standardwebhooks/dist/index.js:7`, `:106`, `:109`; la importa `@clerk/backend/dist/webhooks.mjs:8`). Una actualización de dependencias que la cambie debe romper una prueba (AC-08).
- RN-07: si algún día el webhook procesa un evento no idempotente (por ejemplo, crear registros), primero se añade deduplicación por `svix-id`; esa condición queda escrita aquí y en el inventario.
- RN-08: PASS solo con ejecución real: comando, fecha y salida adjuntos. Las pruebas de CI no sustituyen la comprobación en un despliegue real (por ejemplo, el 405 por método o el rechazo de `Origin` ajeno en acciones) (RN del pedido). Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.
- RN-09: denegar por defecto `/api/*` en `proxy.ts`, con una lista explícita de excepciones (hoy solo el webhook), y el guard propio de `getClerkActivity` son requisito obligatorio para derivados N3/N4 (`standards/03`, S12: «Control de acceso en la aplicación: denegar por defecto y mínimo privilegio», ● RBAC en N3 y N4). Como el template se evalúa contra la columna N3 y sus derivados lo heredan, ambos se implementan en el template en la Fase 2, que deja de ser condicional.
- RN-10: la instancia de Clerk del template (demo) y la de cada derivado operan en modo Restricted: el alta es solo por invitación (D2). El repositorio no puede comprobarlo; lo verifica una persona en el panel de Clerk y con un intento de registro sin invitación, y deja comando o captura, fecha, entorno y quién verificó. Sin esa evidencia, el control figura NO EJECUTADO. Para derivados, el paso entra en el checklist de derivación (E3-02 del roadmap).
- RN-11: cuando un derivado cobre (R4 por `GOVERNANCE.md` §3), sus webhooks de pago (Culqi) se verifican y se procesan una sola vez, deduplicando por el identificador de evento (`standards/03`, PG4); la idempotencia por sentencia de RN-05 no basta para pagos. El template no implementa pagos; la regla queda escrita aquí y en el inventario.
- RN-12: git, `gh`, push, PR y las peticiones a un despliegue (`curl` de P7, ráfagas) los ejecuta una persona; el agente prepara los comandos y lee la salida (`standards/01`, «Ejecución de Git»). Un agente solo ejecuta lectura: git `status`, `log`, `diff`, `show`, `rev-parse`; `gh pr view|list|diff`, `issue view|list`, `run view|list` y `gh api` solo con GET (`standards/01`, «Ejecución de Git»). Las comprobaciones en despliegue se hacen en desarrollo o UAT: Dokploy para N3/N4; preview de Vercel solo para N1–N2; nunca en producción.

## Actores y matriz de acceso

| Actor o rol | Recurso o acción | Permitido | Condición |
|---|---|---|---|
| Sin sesión | `/`, `/sign-in` | Sí | Públicas por diseño |
| Sin sesión | `/sign-up` | Solo con invitación | Clerk en modo Restricted (RN-10) |
| Sin sesión | `/dashboard/*` y server actions | No | Redirección a `/sign-in` o resultado genérico |
| Sesión sin fila `active` en `app_users` | `/dashboard/*` y acciones | No | `requirePermission` redirige a `/`; `getActor` devuelve `null` |
| Rol `user` | `/dashboard`, perfil, ajustes, acciones de perfil | Sí | `dashboard:view` |
| Rol `user` | `/dashboard/users` y las 8 acciones de usuarios | No | `users:manage`; la página muestra `UsersNoAccess` sin leer datos (`users/page.tsx:10-12`) |
| `admin` y `superadmin` | Gestión de usuarios | Sí | Matriz D37 en servicio |
| Emisor firmado (Svix) | `POST /api/webhooks/clerk` | Sí | Firma y timestamp válidos |
| Cualquier otro | `POST /api/webhooks/clerk` | No | 400 `invalid` |
| Persona ejecutora (usuario o Tech Lead) | Comprobaciones en despliegue (P7), verificación de Restricted (RN-10), git y `gh` | Sí | RN-12; cuentas sintéticas; nunca producción |
| Reviewer humano | Aprobar el PR de cada fase | Sí | Distinto del autor (U3, B3); quién: Ronald, de forma excepcional bajo EXC-005 (#13) |
| Developer | git, `gh`, `curl` contra despliegues | No | RN-12 |

## Diagnóstico verificado (AS-IS, 2026-12-10, commit `c2eae70`)

### Capa de proxy

| # | Hallazgo | Evidencia |
|---|---|---|
| P-1 | `auth.protect()` solo en `/dashboard(.*)` | `proxy.ts:5`, `:22-27`; prueba `proxy.test.ts:34-43` |
| P-2 | El matcher incluye `/(api\|trpc)(.*)` pero sin protección: cada handler decide; no hay `/trpc` en `app/` | `proxy.ts:31-35`; única ruta de API: `app/api/webhooks/clerk/route.ts` |
| P-3 | La app no tiene `serverActions.allowedOrigins`; la comprobación de `Origin` frente a `Host` de las acciones es la de Next por defecto (no verificada en ejecución) | `next.config.ts:24-28` (sin la clave) |

### Inventario de rutas (páginas y handlers)

| ID | Ruta | Archivo y guard | Pruebas existentes | Brecha |
|---|---|---|---|---|
| R1 | `/` | `app/page.tsx:9-12`: `auth()` y `getActor()`; pública por diseño | `app/page.test.tsx:39-66` (AC-01 a AC-05) | Ninguna |
| R2 | `/sign-in/[[...sign-in]]` | Componente de Clerk; pública | Ninguna (presentacional) | Excepción escrita |
| R3 | `/sign-up/[[...sign-up]]` | Componente de Clerk; el registro sin invitación queda cerrado solo si la instancia está en modo Restricted (RN-10, obligatorio; remoto, no verificable en el repo) | Ninguna; `auth-clerk-neon.md:666` (CA-8b) sin marcar | Verificación por una persona (AC-18): NO EJECUTADO |
| R4 | `/dashboard` (layout) | `app/dashboard/layout.tsx:11`: `requirePermission("dashboard:view")` | `lib/auth.test.ts:152-186` prueba el guard, no el layout | Sin prueba del layout |
| R5 | `/dashboard` | `app/dashboard/page.tsx:5` | Ninguna | Sin prueba |
| R6 | `/dashboard/profile` | `app/dashboard/profile/page.tsx:6`; lee solo con `actor.id` | Ninguna | Sin prueba |
| R7 | `/dashboard/settings` | `app/dashboard/settings/page.tsx:5` | Ninguna | Sin prueba |
| R8 | `/dashboard/sign-out` | `app/dashboard/sign-out/page.tsx:5` | Ninguna | Sin prueba |
| R9 | `/dashboard/users` | `app/dashboard/users/page.tsx:7` (`dashboard:view`) y `:10` (`users:manage`); `listUsers` repite `assertManager` (`users.service.ts:147`) | Ninguna de la página | Sin prueba de que `user` no lee datos |
| R10 | `app/error.tsx` | Sin guard; no renderiza el mensaje (comentario `error.tsx:7`) | Ninguna | `auth-clerk-neon.md:677` (CA-21) sin marcar |
| R11 | `POST /api/webhooks/clerk` | `route.ts:14-22`: secreto presente y `verifyWebhook`; solo exporta `POST` | `app/api/webhooks/clerk/route.test.ts:68-188` | Ver «Webhook» |

No hay ni se añade ninguna ruta o acción de solicitud de acceso (`users-access-request`, D2).

### Inventario de server actions (13)

Todas están en archivos `"use server"` y son endpoints públicos que el cliente puede invocar con cualquier entrada: por eso cada una repite sesión, permiso y schema estricto.

| ID | Acción | Archivo y guard | Servicio y guard propio | Pruebas negativas existentes | Brecha |
|---|---|---|---|---|---|
| A1 | `inviteUserAction` | `users.actions.ts:77`; `authorize` `:33-39` | `inviteUser` `users.service.ts:364-365` | `users.actions.test.ts` caso «invite» (`describe.each` de `:131`) | Ninguna |
| A2 | `updateUserAction` | `users.actions.ts:83` | `updateUser` `:493-494` | Casos «update (full mode)» y «(role-only mode)» | Ninguna |
| A3 | `revokeUserAction` | `users.actions.ts:87` | `revokeUser` `:517-518` | Caso «revoke» | Ninguna |
| A4 | `deleteUserAction` | `users.actions.ts:91` | `deleteUser` `:556-557` | Caso «delete» | Ninguna |
| A5 | `activateUserAction` | `users.actions.ts:95` | `activateUser` `:613-614` | Caso «activate» | Ninguna |
| A6 | `resendInvitationAction` | `users.actions.ts:99` | `resendInvitation` `:633-634` | Caso «resend» | Ninguna |
| A7 | `recoverUserAccessAction` | `users.actions.ts:106` | `recoverUserAccess` `:687-692` | Solo `users.service.test.ts:717` (servicio) y `RecoverUserDialog.test.tsx` (UI con la acción simulada); NINGUNA a nivel de acción | Sin prueba negativa de la acción |
| A8 | `getUserSessionsAction` | `users.actions.ts:113` | `countActiveSessions` `:346-347` | Caso «sessions» | Ninguna |
| A9 | `updateProfileFieldAction` | `profile.actions.ts:27-33`; `getActor` y `can(dashboard:view)` | `setOwnProfileField(actor.id, …)` | NINGUNA (`profile.actions.test.ts` solo importa las cuatro de campos personalizados, `:22-27`) | Sin prueba negativa |
| A10 a A13 | `add/update/delete/moveCustomFieldAction` | `profile.actions.ts:62-108`, `runCustomFieldAction` | `*OwnCustomField(actor.id, …)` | `profile.actions.test.ts:51-135` (sin sesión `:58`, sin permiso `:64`, claves extra `:71`, IDOR `:132`) | Ninguna |

Otras entradas de servidor que no son acciones pero reciben ids:

| ID | Función | Guard | Observación |
|---|---|---|---|
| S1 | `getClerkActivity` (`users.service.ts:251`, exportada por `modules/users/server.ts`) | Ninguno propio; depende de que la página lo llame solo tras `can(users:manage)` y `listUsers` | Guard por contrato del llamador, sin prueba; guard propio obligatorio en Fase 2 (RN-09) |
| S2 | `getOwnProfile`, `getOwnCustomFields` (`modules/account/server.ts:4`) | Ninguno propio; reciben el id que la página toma de `requirePermission` | Guard por contrato del llamador (Q2) |
| S3 | `recordClerkUserDeleted` (`identitySignals.service.ts:6`) | Ninguno propio; solo lo llama el webhook tras verificar firma | Exportada desde `modules/users/server.ts` |

### Webhook

| # | Hallazgo | Evidencia |
|---|---|---|
| W-1 | La verificación usa criptografía real en las pruebas (HMAC con `node:crypto`; `verifyWebhook` solo se espía) | `route.test.ts:1-13`, `:28-31` |
| W-2 | Ya existen: firma mala, secreto ajeno, cuerpo alterado, firmas múltiples, cabeceras ausentes, timestamp a ±400 s → 400 | `route.test.ts:88-117` (`:109` para ±400 s) |
| W-3 | Ya existe una entrega duplicada con mismo `svix-id` (`msg_1`) y cuerpo: ambas 200 y `record` llamado dos veces; la idempotencia real vive en el SQL, probada solo por el texto de la sentencia con la base simulada | `route.test.ts:141-145`; `identitySignals.service.test.ts:24-27` |
| W-4 | NO existe: prueba en el borde de la ventana (aceptado cerca del límite, rechazado justo después); el único punto probado es ±400 s, lejos del límite de 300 s | `route.test.ts:109`; tolerancia en `standardwebhooks/dist/index.js:7` |
| W-5 | NO existe: prueba de idempotencia contra una base real (la prueba del `0005` sigue sin ejecutar) | `sync-3-webhooks.md:224` (AC-21 sin marcar) |
| W-6 | NO existe: no hay deduplicación por `svix-id` por decisión escrita: la repetición dentro de 5 minutos de un mensaje válido capturado re-ejecuta una sentencia idempotente | `sync-3-webhooks.md:106` |
| W-7 | Solo se comprueba estructuralmente que exporta únicamente `POST`; el 405 real por método no se ha medido | `route.test.ts:185-188` |
| W-8 | El log solo lleva `code`, `step` y `status` | `route.ts:8-11`; `route.test.ts:159-176` |

Línea base: se reportó que `npx vitest run proxy.test.ts next.config.test.ts app/api/webhooks/clerk/route.test.ts modules/users/actions modules/account/actions lib/auth.test.ts lib/roles.test.ts modules/users/services/identitySignals.service.test.ts` da 8 archivos y 350 pruebas en PASS, pero sin salida adjunta. Estado: NO EJECUTADO hasta adjuntar comando, fecha y salida (P1). Aun con salida, prueba la lógica con mocks; no prueba comportamiento en un despliegue.

## Diseño y dependencias

Sin dependencias nuevas, sin UI, sin cambios en código de producción en Fase 1.

- `docs/security/authz-inventory.md` (nuevo): el inventario de arriba como documento vivo, con el comando reproducible que lo genera (Glob de `app/**/{page,layout,route}.tsx`, Grep de `"use server"` y de sus funciones exportadas), la condición de RN-07, la regla de pagos de RN-11 y la exclusión de `users-access-request` (D2).
- `docs/evidence/template-v0-authz-api-webhooks.md` (nuevo): comprobaciones en despliegue (P7) y verificación del modo Restricted (RN-10), todas en NO EJECUTADO hasta que una persona las ejecute.
- `app/route-guards.test.ts` (nuevo, junto a las rutas; sin `auth` en el nombre): prueba de completitud. Recorre `app/**/page.tsx`, `app/**/route.ts` y los archivos con `"use server"` y exige que cada ruta y acción esté en un registro explícito del propio test (id, guard esperado, excepción). Falla si aparece una ruta o acción sin registrar o si se elimina una registrada.
- Tests de página (nuevos, uno por archivo, con la técnica de SETUP: invocar el async Server Component y mockear `@/lib/auth` y los servicios): `app/dashboard/layout.test.tsx`, `app/dashboard/page.test.tsx`, `app/dashboard/profile/page.test.tsx`, `app/dashboard/settings/page.test.tsx`, `app/dashboard/sign-out/page.test.tsx`, `app/dashboard/users/page.test.tsx`.
- Tests de acciones (existentes, ampliados): `modules/users/actions/users.actions.test.ts` (A7) y `modules/account/actions/profile.actions.test.ts` (A9), con el patrón de los casos actuales (`CASES` de `users.actions.test.ts:66-112` y de `profile.actions.test.ts:39-44`).
- `app/api/webhooks/clerk/route.test.ts` (existente): añade las pruebas de borde y de repetición.
- Fase 2 (esquema): `proxy.ts` y `proxy.test.ts` (sensibles); `modules/users/services/users.service.ts` y su test para el guard propio de `getClerkActivity` (RN-09).

Contrato (Fase 1, solo en tests):

```ts
// Registro de completitud (en app/route-guards.test.ts)
type GuardEntry = {
  id: string; // R1..R11, A1..A13
  kind: "page" | "layout" | "route" | "action";
  guard: "requirePermission:dashboard:view" | "users:manage" | "dashboard:view" | "webhook-signature" | "public";
  exception?: string; // obligatorio cuando guard === "public"
};
```

## Fallos, seguridad y recuperación

| Fallo o amenaza | Detección | Respuesta | Recuperación |
|---|---|---|---|
| Se añade una página o acción sin guard | AC-12 (completitud) y reviewer | La prueba falla en CI y en local | Registrar y proteger la ruta |
| Una página olvida `requirePermission` | AC-02 (prueba por página) | Falla la prueba | Restaurar el guard |
| Un usuario `user` invoca una acción de gestión directamente | AC-03, AC-04 y las pruebas A1 a A8 | Resultado genérico sin llamar al servicio | Ninguna: no hay efectos |
| IDOR: un id ajeno en una acción de perfil | `profile.actions.test.ts:132` y AC-04 | La acción solo usa `actor.id` | Ninguna |
| Repetición de un mensaje válido capturado dentro de 5 minutos | AC-07 | No-operación por idempotencia (RN-05) | Ninguna; condición RN-07 si cambia el efecto |
| Una actualización de `standardwebhooks`/`@clerk/backend` cambia la tolerancia | AC-08 | La prueba de borde falla | Revisar la actualización |
| La instancia de Clerk queda en modo público y cualquiera se registra | AC-18 (verificación por una persona) | El control figura FAIL; bloquea la release del tema | Cambiar a Restricted; si hubo altas no invitadas, incidente S11 |
| Un derivado que cobra procesa dos veces un webhook de pago | RN-11 en su spec de pagos | B7 si afecta cobros (`standards/03`, «Incumplimientos») | Deduplicar por id de evento (PG4) |
| Una prueba se declara PASS sin ejecutar o sin salida | Reviewer (RN-08) | BLOQUEADO | Reescribir como NO EJECUTADO |
| Un handler futuro de `/api/*` sin guard | AC-12 y, en Fase 2, AC-15 | Denegación por defecto | Añadir excepción escrita |

## Criterios de aceptación

### Fase 1

La numeración se conserva; los AC añadidos llevan números nuevos al final (AC-18, AC-19).

- [ ] AC-01 (RN-01) Dado `docs/security/authz-inventory.md`, cuando se reproduce el comando de listado, entonces las 11 filas de rutas (R1 a R11), las 13 acciones (A1 a A13) y las tres entradas S1 a S3 coinciden con el repositorio; negativo: un archivo `page.tsx`, `route.ts` o función exportada de un archivo `"use server"` ausente del documento es FAIL, y una ruta o acción de solicitud de acceso (`users-access-request`) presente es FAIL (D2).
- [ ] AC-02 (RN-02, RN-04, negativo) Dado cada página de `/dashboard` (R4 a R9), cuando `requirePermission` redirige (sin sesión o sin permiso), entonces la prueba afirma que la redirección se propaga y que no se llama a ninguna lectura de datos (`getOwnProfile`, `getOwnCustomFields`, `listUsers`, `getClerkActivity`) ni se renderiza contenido; y con permiso la lectura se hace solo con el id del actor.
- [ ] AC-03 (RN-04, negativo) Dado `/dashboard/users`, cuando el actor tiene rol `user`, entonces se renderiza `UsersNoAccess` y `listUsers` y `getClerkActivity` no se llaman; con `admin` y `superadmin` se llama a `listUsers` con ese actor.
- [ ] AC-04 (RN-04, negativo) Dado `recoverUserAccessAction`, cuando `getActor()` devuelve `null`, o el actor no tiene `users:manage`, o el input trae claves extra, un id no uuid, `identityVerified` no booleano o `null`/string/`undefined`, o falta un `Origin` válido, entonces devuelve `{ ok: false, error: "No se pudo completar la acción. Inténtalo de nuevo." }` sin llamar a `recoverUserAccess` ni a `revalidatePath`; con actor admin e input válido el servicio recibe el actor de sesión, los datos parseados y la URL de registro derivada del `Origin`.
- [ ] AC-05 (RN-04, negativo) Dado `updateProfileFieldAction`, cuando no hay sesión, o el actor no tiene `dashboard:view`, o el input trae `userId`/`user_id` u otra clave extra, o un `field` desconocido, entonces devuelve el resultado genérico o `Datos no válidos.` sin llamar a `setOwnProfileField`; con input válido lo llama con `actor.id` y nunca con un id enviado por el cliente.
- [ ] AC-06 (RN-02) Dado el registro de completitud, cuando la función de comparación recibe una lista sintética que incluye una ruta, handler o acción no registrada (la prueba no crea archivos), entonces la reporta y el test real falla si el recorrido del repositorio encuentra una; y `R1`, `R2` y `R3` figuran con la excepción escrita «pública por diseño» (R3 con la nota «solo con invitación, RN-10»).
- [ ] AC-07 (RN-05, negativo) Dado el webhook, cuando se envía dos veces el mismo mensaje firmado válido (mismo `svix-id`, mismo timestamp) dentro de la ventana, entonces ambas respuestas son 200 y la prueba documenta que no hay deduplicación por evento y que la segunda es una no-operación solo por la sentencia idempotente; con la base simulada afirma que la sentencia emitida es la misma y de una sola sentencia.
- [ ] AC-08 (RN-06, negativo) Dado el webhook, cuando el timestamp se desvía −240 s o +240 s, entonces responde 200; cuando se desvía −360 s o +360 s, entonces 400 con `invalid_signature` y sin llamar a `recordClerkUserDeleted`; los márgenes evitan flakiness y detectan un cambio de la tolerancia de 300 s.
- [ ] AC-09 (negativo) Dado el webhook, cuando el timestamp no es numérico, está vacío o es negativo con firma calculada sobre ese valor, entonces 400 y sin escritura.
- [ ] AC-10 (RN-03, negativo) Dado una búsqueda de `skip_?auth|bypass|disable_?auth|dev_?user|fake_?user|impersonat` sobre `app/`, `lib/`, `modules/`, `proxy.ts`, `next.config.ts` y `scripts/` excluyendo `*.test.*`, entonces no hay resultados; y el diff de la fase no añade variables de entorno que alteren la autenticación.
- [ ] AC-11 (RN-08, RN-12) Dado `docs/evidence/template-v0-authz-api-webhooks.md`, entonces recoge las comprobaciones que exigen un despliegue real (405 por método sobre `/api/webhooks/clerk`, rechazo de acción con `Origin` ajeno, `auth.protect()` sobre `/dashboard` sin sesión) con su comando y entorno (Dokploy de desarrollo o UAT para N3/N4; preview de Vercel solo para N1–N2), todas en NO EJECUTADO hasta que una persona las ejecute; ninguna en PASS sin comando, entorno, fecha, salida y quién ejecutó.
- [ ] AC-12 (RN-01) Dado `npx vitest run app/route-guards.test.ts`, entonces pasa con el inventario actual y su salida enumera las rutas y acciones registradas.
- [ ] AC-13 (alcance, negativo) Dado el diff de la fase, entonces solo toca los archivos del plan; no hay cambios en código de producción, `proxy.ts`, `package.json`, `.github/`, `.claude/` ni `docs/SETUP.md`.
- [ ] AC-14 (regresión) Dado `npx vitest run`, `npm run lint` y `npm run build`, entonces pasan, ejecutados por el reviewer, con comando, fecha y salida adjuntos; la línea base P1 se reemplaza por esa salida.
- [ ] AC-18 (RN-10, negativo) Dado la instancia de Clerk de demo del template, cuando una persona revisa el modo de registro en el panel de Clerk (ruta exacta en el panel: NO VERIFICADO) e intenta registrarse en `/sign-up` del entorno de desarrollo con un correo sintético sin invitación, entonces el modo es Restricted y el registro es rechazado; la evidencia registra captura o salida, fecha, entorno y quién verificó. Un modo distinto de Restricted o un alta aceptada sin invitación es FAIL; sin la verificación, NO EJECUTADO.
- [ ] AC-19 (RN-07, RN-11) Dado `docs/security/authz-inventory.md`, entonces contiene, junto a R11, la condición de RN-07 (deduplicación por `svix-id` antes de procesar un evento no idempotente) y la regla de RN-11 (un derivado que cobre deduplica sus webhooks de pago de Culqi por identificador de evento, PG4, y no se apoya solo en la idempotencia de la sentencia).

### Fase 2 (esquema, obligatoria por RN-09; se concreta al abrir la fase)

- [ ] AC-15 (RN-09, S12, negativo) Dado `proxy.ts` con denegación por defecto de `/api/*`, cuando llega una petición sin sesión a una ruta de API que no está en la lista de excepciones, entonces se rechaza antes del handler; `POST /api/webhooks/clerk` sigue accesible sin sesión y su única barrera es la firma; `/dashboard` mantiene `auth.protect()`.
- [ ] AC-16 (RN-09, S12) Dado `getClerkActivity` con guard propio, cuando se llama con un actor sin `users:manage`, entonces rechaza sin llamar a Clerk; con `admin` o `superadmin` el comportamiento actual no cambia (pruebas existentes de `users.service.test.ts`).
- [ ] AC-17 (RN-08, RN-12) Dado el resultado de `auth.protect()` sobre rutas de API (código HTTP), entonces una persona lo verifica con una petición real en un despliegue de desarrollo o UAT; NO EJECUTADO hasta entonces.

## Trazabilidad

| RN | Contrato o tabla | AC | Prueba |
|---|---|---|---|
| RN-01 | Inventario y registro | AC-01, AC-06, AC-12 | `app/route-guards.test.ts` |
| RN-02 | Guards por capa | AC-02, AC-06 | Tests de página; completitud |
| RN-03 | Sin bypass | AC-10 | Búsqueda reproducible |
| RN-04 | Pruebas negativas | AC-02 a AC-05 | Tests de página y de acciones |
| RN-05 | Webhook, idempotencia | AC-07, AC-09 | `route.test.ts` |
| RN-06 | Ventana de timestamp | AC-08 | `route.test.ts` |
| RN-07 | Condición de deduplicación | AC-07, AC-19 | Revisión del reviewer |
| RN-08 | Evidencia real | AC-11, AC-14, AC-17 | Comprobación manual en despliegue; salida adjunta |
| RN-09 | Denegar por defecto y guard propio | AC-15, AC-16 | `proxy.test.ts`, `users.service.test.ts` (Fase 2) |
| RN-10 | Clerk Restricted | AC-06, AC-18 | Verificación por una persona |
| RN-11 | Webhooks de pago | AC-19 | Revisión del reviewer |
| RN-12 | Ejecución por personas | AC-11, AC-17 | Campo «quién ejecutó» de la evidencia |

## Matriz de pruebas

Estados permitidos: NO EJECUTADO, PASS, FAIL. Un PASS exige comando, fecha y salida. Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.

| ID | Qué verifica | Comando o procedimiento | Entorno | Estado | Evidencia |
|---|---|---|---|---|---|
| P1 | Línea base de acciones, auth, roles, webhook, proxy | `npx vitest run proxy.test.ts next.config.test.ts app/api/webhooks/clerk/route.test.ts modules/users/actions modules/account/actions lib/auth.test.ts lib/roles.test.ts modules/users/services/identitySignals.service.test.ts` | Local | NO EJECUTADO (se reportaron 8 archivos y 350 pruebas el 2026-12-10, sin salida adjunta) | Pendiente: comando, fecha y salida |
| P2 | Pruebas de página (AC-02, AC-03) | `npx vitest run app/dashboard` | Local | NO EJECUTADO | — |
| P3 | Acciones A7 y A9 (AC-04, AC-05) | `npx vitest run modules/users/actions modules/account/actions` | Local | NO EJECUTADO | — |
| P4 | Webhook: borde, repetición, timestamp inválido (AC-07 a AC-09) | `npx vitest run app/api/webhooks/clerk/route.test.ts` | Local | NO EJECUTADO | — |
| P5 | Completitud (AC-06, AC-12) | `npx vitest run app/route-guards.test.ts` | Local | NO EJECUTADO | — |
| P6 | Sin bypass (AC-10) | Búsqueda reproducible del AC-10 | Local | NO EJECUTADO | La búsqueda de redacción dio 0 resultados; debe repetirse sobre el diff |
| P7 | 405 por método, `Origin` ajeno, `auth.protect()` sin sesión (AC-11) | Comandos de la evidencia, ejecutados por una persona | Desarrollo o UAT: Dokploy (N3/N4) o preview de Vercel (N1–N2) | NO EJECUTADO | — |
| P8 | Idempotencia contra base real (W-5) | `npm run db:migrate` y reenvío de evento | PostgreSQL desechable (local o contenedor); nunca la base de demo compartida ni la de un derivado | NO EJECUTADO | Sin base desechable; ver `template-v0-neon-privileges-rls` |
| P9 | Lint, build, CI | `npm run lint`; `npm run build`; CI de PR | Local y GitHub | NO EJECUTADO | CI no sustituye a P7 ni P8 |
| P10 | Clerk en modo Restricted (AC-18) | Revisión del panel e intento de registro sin invitación, por una persona | Instancia de Clerk de demo, entorno de desarrollo | NO EJECUTADO | — |

## Riesgos

- Los tests de página usan mocks: prueban que la página llama al guard, no el comportamiento real de Clerk.
- `auth.protect()` en rutas de API puede responder con un código distinto del esperado (no verificado); por eso AC-17.
- Los guards S2 y S3 son «por contrato del llamador»; mientras no haya guard propio, un uso futuro desde otra página los saltaría (Q2). S1 recibe guard propio en Fase 2 (RN-09).
- El modo Restricted vive fuera del repositorio: un cambio en el panel de Clerk lo desactiva sin que ninguna prueba falle; solo la verificación periódica de una persona lo detecta (RN-10).

## Rutas sensibles por fase

Esta sección no la lee el hook. Fase 1 no modifica rutas sensibles ni de gobierno, por lo que `## Archivos sensibles` se omite. Al abrir la Fase 2 se mueven las rutas a esa sección.

| Fase | Archivo | Condición |
|---|---|---|
| 2 | `proxy.ts`, `proxy.test.ts` | RN-09 |
| 2 | `modules/users/services/users.service.ts`, `modules/users/services/users.service.test.ts` | RN-09 (no protegidas por el hook; riesgo de autorización) |

## Rama y PR

Cada fase es una tarea del roadmap (`docs/ROADMAP-template-v0.md`, E2-03): una fase = una tarea = una rama = un PR (`standards/01`). T1–T7 son subtareas dentro del PR de su fase. Si la tarea se carga en Linear con otro identificador, ese identificador reemplaza a `E2-03-F1`/`E2-03-F2`.

| Fase | Rama | Título del PR |
|---|---|---|
| 1 | `security/e2-03-f1-authz-api-webhooks` | `[E2-03-F1] Inventario de autorización, pruebas negativas y pruebas del webhook` |
| 2 | `security/e2-03-f2-authz-api-webhooks` | `[E2-03-F2] Denegación por defecto de /api/* y guard propio de getClerkActivity` |

- La rama nace de `main` actualizada después del merge de la anterior.
- Cuerpo del PR en 3 secciones: **qué cambia** · **cómo se probó** (comando, fecha y salida por prueba; P7 y P10 con quién ejecutó o NO EJECUTADO) · **riesgos o pendientes**.
- Merge solo con aprobación de un reviewer humano distinto del autor (U3, B3) y CI en verde. El veredicto del agente reviewer no sustituye esa aprobación. En R3/R4, además, visto bueno del Tech Lead (`GOVERNANCE.md` §7).

## Plan de tareas

### Fase 1
- [ ] T1 — Inventario vivo (con RN-07, RN-11 y la exclusión de `users-access-request`) y plantilla de evidencia de comprobaciones en despliegue y de Restricted (todo NO EJECUTADO) · archivos: `docs/security/authz-inventory.md`, `docs/evidence/template-v0-authz-api-webhooks.md` · depende de: — · paralelo (archivos disjuntos)
- [ ] T2 — Pruebas negativas de `recoverUserAccessAction` y `updateProfileFieldAction` · archivos: `modules/users/actions/users.actions.test.ts`, `modules/account/actions/profile.actions.test.ts` · depende de: — · paralelo
- [ ] T3 — Pruebas de guard por página de `/dashboard` y del layout · archivos: `app/dashboard/layout.test.tsx`, `app/dashboard/page.test.tsx`, `app/dashboard/profile/page.test.tsx`, `app/dashboard/settings/page.test.tsx`, `app/dashboard/sign-out/page.test.tsx`, `app/dashboard/users/page.test.tsx` · depende de: — · paralelo
- [ ] T4 — Pruebas del webhook: borde de la ventana, repetición del mismo mensaje, timestamp inválido · archivos: `app/api/webhooks/clerk/route.test.ts` · depende de: — · paralelo
- [ ] T5 — Prueba de completitud con el registro de rutas y acciones · archivos: `app/route-guards.test.ts` · depende de: T1 · secuencial (el registro refleja el inventario)

Fase 1: 5 subtareas, 12 archivos, una rama y un PR. T1 a T4 son disjuntas y paralelas; T5 va tras T1. La verificación de Restricted (AC-18) la hace una persona y su resultado se registra en el archivo de T1.

### Fase 2 (esquema, obligatoria por RN-09; a concretar al abrir la fase)
- [ ] T6 — Denegación por defecto de `/api/*` con excepciones y sus pruebas · archivos: `proxy.ts`, `proxy.test.ts` · depende de: Fase 1 cerrada · paralelo con T7 (archivos disjuntos)
- [ ] T7 — Guard propio de `getClerkActivity` y prueba · archivos: `modules/users/services/users.service.ts`, `modules/users/services/users.service.test.ts` · depende de: Fase 1 cerrada · paralelo con T6

## Comandos exactos del usuario

Los ejecuta solo una persona, en su sesión y su terminal. Ningún agente los ejecuta ni los envía; el agente los prepara y lee la salida que la persona le entrega.

1. Aprobación funcional de la fase actual, en el chat:

```
apruebo docs/specs/template-v0-authz-api-webhooks.md
```

2. Firma externa, en Git Bash (no PowerShell), desde la raíz del repo:

```bash
s=$(mktemp) && echo {} | node.exe .claude/hooks/spec-approval.mjs statement docs/specs/template-v0-authz-api-webhooks.md > "$s" && test -s "$s" && cat "$s" && ssh-keygen -Y sign -f ~/.ssh/spec_approval -n spec-approval "$s" && ssh-keygen -Y verify -f ~/.claude/spec-allowed-signers -I approver -n spec-approval -s "$s.sig" < "$s" && mv "$s.sig" docs/specs/template-v0-authz-api-webhooks.md.sig && echo "Firma verificada: docs/specs/template-v0-authz-api-webhooks.md.sig" || echo "ERROR: firma no creada; docs/specs/template-v0-authz-api-webhooks.md.sig sin cambios" >&2; rm -f "$s" "$s.sig"
```

3. Rama de la fase, tras verificar `0 0` (U7):

```bash
git switch main && git pull --ff-only && git switch -c security/e2-03-f1-authz-api-webhooks
```

4. Comprobaciones en un despliegue de desarrollo o UAT (P7): Dokploy para N3/N4, preview de Vercel solo para N1–N2; con cuentas sintéticas y nunca en producción:

```bash
date -u +%FT%TZ
curl -s -o /dev/null -w '%{http_code}\n' -X GET https://<HOST>/api/webhooks/clerk
curl -s -o /dev/null -w '%{http_code}\n' -X POST https://<HOST>/api/webhooks/clerk
curl -s -o /dev/null -w '%{http_code}\n' https://<HOST>/dashboard
```

5. Verificación del modo Restricted (P10, AC-18): en el panel de Clerk de la instancia de demo, comprobar el modo de registro; después, en `https://<HOST>/sign-up`, intentar registrarse con un correo sintético sin invitación. Entregar captura o texto del resultado, fecha y entorno.

6. `autorizo gobierno docs/specs/template-v0-authz-api-webhooks.md` y `.gov.sig`: no se necesitan (sin rutas de gobierno).

7. Commit, push y PR de la fase, con los archivos de la fase listados uno por uno (nunca `git add -A` ni `git add .`):

```bash
git add <archivos de la fase>
git commit -m "test(authz): add authorization inventory and negative guard tests"
git push -u origin security/e2-03-f1-authz-api-webhooks
gh pr create --base main --title "[E2-03-F1] Inventario de autorización, pruebas negativas y pruebas del webhook" --body-file <archivo con qué cambia · cómo se probó · riesgos o pendientes>
```

8. Para la Fase 2: cambiar `Fase actual` (agente `spec`, en borrador), repetir los pasos 1, 2, 3 y 7 con la rama y el título de la Fase 2 y, para `proxy.ts`, la aprobación cubre las rutas de `## Archivos sensibles` de esa fase.

## Preguntas abiertas

- Q1. Resuelta por RN-09: denegación por defecto de `/api/*` obligatoria para derivados N3/N4 (S12); se implementa en la Fase 2.
- Q2. Resuelta en parte por RN-09: `getClerkActivity` (S1) recibe guard propio en Fase 2. Sigue abierta: ¿las lecturas de cuenta (S2) también llevan guard propio, o se acepta el guard por contrato del llamador con la prueba de AC-02?
- Q3. ¿Se acepta que la comprobación de `Origin` de las acciones sea la de Next por defecto, o se fija `serverActions.allowedOrigins` por derivado? Verificable solo en despliegue (P7).
- Q4. ¿Se mantiene la decisión de no deduplicar por `svix-id` (`sync-3-webhooks.md:106`) ahora que el análisis de W-6 confirma que depende de la idempotencia de un único tipo de evento?
- Q5. Resuelta por RN-10 y D2: una persona verifica el modo Restricted y lo registra en la evidencia; en los derivados entra en el checklist de E3-02. Sigue abierta: ¿con qué frecuencia se repite la verificación (por ejemplo, en la auditoría mensual)?
- Q6. Reviewer humano: ¿quién aprueba el PR de cada fase (distinto del autor, U3)? RESUELTA 2026-12-10: Ronald, de forma excepcional bajo EXC-005 (#13 de `mentec-governance`, vence el 2027-01-05).

## Condiciones de aceptación de release (para este tema)

«Excepción §8» significa issue `excepcion` en `mentec-governance`, aprobado por el Tech Lead, con vencimiento.

1. Inventario completo y prueba de completitud en PASS con salida (AC-01, AC-12).
2. Una prueba negativa de guard por cada ruta y acción, incluidas A7 y A9 (AC-02 a AC-05).
3. Pruebas propias de ventana, repetición e idempotencia del webhook en PASS (AC-07 a AC-09) y la idempotencia contra base real ejecutada o con excepción §8 (W-5).
4. Comprobaciones de despliegue (AC-11) ejecutadas por una persona o con excepción §8.
5. Clerk en modo Restricted verificado por una persona (AC-18).
6. Denegación por defecto de `/api/*` y guard propio de `getClerkActivity` implementados (Fase 2, RN-09) o con excepción §8.
7. Sin mecanismos de bypass (AC-10).
8. Ninguna prueba en PASS por razonamiento, por ausencia de errores, por CI o sin comando, fecha y salida.

## Definition of Done

AC de la fase con evidencia en el veredicto del agente reviewer y PR aprobado por un reviewer humano distinto del autor (U3, B3); quién: Ronald, de forma excepcional bajo EXC-005 (#13). Lo no ejecutado figura como NO EJECUTADO con su motivo; un PASS exige comando, fecha y salida (Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.). Git, `gh` y las peticiones a despliegues las ejecutó una persona (RN-12). Rama y PR según `## Rama y PR`. Fase 1: diff limitado a los doce archivos del plan, sin cambios de código de producción. El PR de Fase 1 puede declarar «UAT no aplicable» solo si cumple `docs/SETUP.md` («Obligatoriedad y UAT no aplicable»): solo añade pruebas y documentos sin cambiar comportamiento; ante duda, el gate funcional es obligatorio. El PR de Fase 2 cambia comportamiento observable de `/api/*` y no declara «UAT no aplicable».
