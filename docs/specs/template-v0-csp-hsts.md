# Template V0: CSP efectiva y validación HTTPS/HSTS

- Módulo: template-v0
- Estado: borrador
- ID: SPEC-template-v0-csp-hsts
- Riesgo: alto (una CSP efectiva mal calibrada rompe el login de Clerk y toda la UI; HSTS queda recordado un año por el navegador; toca `proxy.ts`, que es ruta sensible)
- Ruta: SDD-ADVANCED (disparadores: autenticación/sesión vía `proxy.ts`, infraestructura y despliegue)
- Fase actual: Fase 1

## Objetivo

Origen, cita verbatim del pedido del usuario (sección 4, «Seguridad de aplicación»): «Preparar las specs correspondientes para: CSP efectiva. Validación HTTPS/HSTS.» Restricciones generales del mismo pedido: «No agregar infraestructura ni dependencias innecesarias al template.» «No incorporar credenciales, bases de datos provisionadas, usuarios reales ni mecanismos de bypass de autenticación.» «No declarar cerrada una prueba por razonamiento, por ausencia de errores reportados o por un CI que no la haya ejecutado realmente.»

Para el Template V0 y sus derivados: pasar de «CSP solo Report-Only medida con el preset de Clerk» y «HSTS nunca visto sobre HTTPS real» a un estado verificado con evidencia real, o a un riesgo cubierto por una excepción §8.

Esta spec NO reabre `security-sec-1` (sus 14 AC y decisiones D1 a D12 siguen vigentes) ni lo edita. Extiende solo sus pendientes, citados por slug y con su identificador:

- D4 / AC-05: recorrido D4 completo (sign-in con reto Cloudflare, aceptar invitación, `/dashboard`, `/dashboard/users` con invitar, editar y revocar, perfil, cambio de tema), en despliegue, con registro de violaciones y sin `'unsafe-inline'` en `script-src`. El paso «sign-up» de D4 se ejecuta como aceptación de una invitación de Clerk (ticket), porque el alta es solo por invitación con Clerk en modo Restricted (D2 del roadmap; `auth-clerk-neon` D8); `security-sec-1` no se edita.
- SEC-1-ADJ-01: sonda `Function("")` de zod, única violación observada.
- D12: endpoint de reportes (decisión pendiente).
- AC-01: `curl -I` sobre HTTPS real (`security-sec-1.md` l.47 y l.114; `docs/evidence/security-sec-1-uat.md` l.108).
- D9: HSTS sin `includeSubDomains` ni `preload` (decisión vigente; se reconfirma en Q1).

Dos fases, cada una entregable por sí misma:

- Fase 1: verificación y medición. Política candidata propia en Report-Only (sin enforcement), evidencia HTTPS/HSTS y decisión documentada. No bloquea nada.
- Fase 2: CSP efectiva, según la opción que el Tech Lead elija en Q2. Se concreta al abrir la fase (cambio de `Fase actual`, nueva aprobación y firma).

Dos autorizaciones distintas, sin mezcla (`docs/SETUP.md`, «Autorizaciones»): `apruebo docs/specs/template-v0-csp-hsts.md` más la firma `.sig` del usuario autoriza la fase actual y las rutas de `## Archivos sensibles`. Esta spec no lista rutas de gobierno, así que no requiere `autorizo gobierno`. Esa aprobación es del mecanismo SDD y no sustituye las aprobaciones del gobierno MENTEC (sección siguiente).

## Gobierno MENTEC, rama y PR

Referencia: `mentec-governance` v0.3 (`GOVERNANCE.md`, `standards/01`, `standards/03`, `standards/04`, `standards/06`).

- **Clasificación:** se evalúa contra la columna N3 y R3. Plantilla base: N2 que aplica los controles de N3 y deja resuelto el camino de R3 (`GOVERNANCE.md` §3, «Plantillas»).
- **Cabeceras de seguridad:** el gobierno las tiene como PROPUESTO, no vigente. Esta spec las trata como regla propia del template (`security-sec-1`), no como control vigente del gobierno.
- **Roles:** las decisiones técnicas y de seguridad (Q1 a Q3) y las excepciones son del Tech Lead; un cambio de alcance es del Project Owner (`GOVERNANCE.md` §2, §7). El despliegue a producción requiere autorización del Tech Lead (S7, `standards/04`). El usuario aprueba y firma la spec en el mecanismo SDD.
- **Derivados R3/R4:** un cambio de esta spec aplicado en un derivado R3/R4 necesita reviewer independiente más visto bueno del Tech Lead (si el Tech Lead es el autor, otra persona) (`GOVERNANCE.md` §7).
- **Rama y PR:** una fase = una tarea = una rama = un PR (`standards/01`). Ramas: Fase 1 `security/e2-06-f1-csp-report-only-hsts`; Fase 2 `security/e2-06-f2-csp-efectiva`. Título `[E2-06] Descripción`. Cuerpo con 3 secciones: qué cambia · cómo se probó · riesgos o pendientes.
- **Revisión:** además del veredicto del agente reviewer, el PR requiere la aprobación de un reviewer humano distinto del autor (U3, B3). Quién es: Ronald, de forma excepcional bajo EXC-005 (issue #13 de `mentec-governance`, vence el 2027-01-05).
- **Evidencia:** un PASS exige comando, fecha y salida. Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.
- **Riesgo aceptado:** todo riesgo aceptado (seguir en Report-Only, `style-src 'unsafe-inline'`, opción transitoria, SEC-1-ADJ-01) va por una excepción §8: issue con la etiqueta `excepcion` en `mentec-governance`, evaluada y aprobada por el Tech Lead, con vencimiento. Esta spec no crea registros propios.
- **Git y acciones remotas:** ningún agente ejecuta git ni `gh` que modifique nada, ni despliega, ni accede a un despliegue; esos pasos están en `## Comandos exactos del usuario` y los ejecuta una persona. Una reversión (volver a Report-Only) la commitea una persona. Un agente solo ejecuta lectura: git `status`, `log`, `diff`, `show`, `rev-parse`; `gh pr view|list|diff`, `issue view|list`, `run view|list` y `gh api` solo con GET (`standards/01`, «Ejecución de Git»).
- **Plataforma:** Neon y Vercel son la base y el despliegue de DEMO del template (decisión del usuario del 2026-12-10). La evidencia sobre un preview de Vercel vale solo para N1–N2. Los derivados N3/N4 despliegan con Docker y Dokploy sobre Proxmox y repiten AC-01 a AC-05 y AC-19 en su UAT sobre Dokploy; los R3/R4 usan PostgreSQL propio en Proxmox (`standards/04`, `standards/06`). No se migra código ahora.

## Alcance y reglas

- Incluye (Fase 1): política candidata en Report-Only definida por nosotros (no el preset de Clerk); evidencia HTTPS/HSTS en despliegue real; recorrido D4 completo con registro de violaciones; negativo de registro público; documento de decisión (opciones, hallazgos, endpoint de reportes, zod).
- Incluye (Fase 2, esquema): activación de CSP efectiva según Q2, cierre de SEC-1-ADJ-01 si procede, repetición del recorrido sobre la política efectiva.
- No incluye: rate limiting, authz, webhooks, logs, dependencias, privilegios de base de datos y RLS (specs hermanas `template-v0-*`); cambios en `.github/`, `.claude/`, `docs/SETUP.md`; despliegues a producción (`docs/INSTALACION.md` l.110: no desplegar sobre PROD como verificación; producción requiere al Tech Lead); `includeSubDomains`/`preload` (D9, salvo decisión en Q1); migrar a render dinámico global sin decisión (SEC-1 D8); nuevas dependencias; configurar Traefik o Dokploy.
- RN-01: la CSP efectiva (`Content-Security-Policy`) solo se activa si se cumplen los criterios D4 de `security-sec-1` con evidencia real de un despliegue (preview o equivalente), registrada en `docs/evidence/template-v0-csp-hsts.md`. Sin eso sigue Report-Only o se cubre con una excepción §8.
- RN-02: la política efectiva no lleva `'unsafe-inline'` ni `https:`/`http:` en `script-src`, salvo excepción §8 (Q2, opción transitoria). `style-src 'unsafe-inline'` queda como riesgo a cubrir con excepción §8 (lo exige el preset de Clerk según SEC-1 «Hechos verificados»).
- RN-03: ninguna ruta pasa de estática a dinámica por esta spec sin decisión explícita (SEC-1 D8). Nonce solo si el Tech Lead asume render dinámico global.
- RN-04: HSTS se valida con `curl -I` sobre HTTPS real. `NODE_ENV=production` con `npm run start` local sirve HTTP y no cuenta. El valor sigue siendo `max-age=31536000` (D9).
- RN-05: si se crea un endpoint de reportes es público y sin autenticación: tamaño máximo del cuerpo, respuesta 204, sin persistir datos personales y con rate limit (spec `template-v0-rate-limiting`) y entrada en el inventario de `template-v0-authz-api-webhooks`. Sin esas dos referencias resueltas no se crea.
- RN-06: la política efectiva no puede bloquear el login de Clerk, incluido el reto de Cloudflare. Una violación propia o de Clerk sin directiva probada impide activar.
- RN-07: una prueba solo es PASS con comando, entorno, fecha y salida registrados. CI (`checks`, `audit`) no ejecuta navegador ni toca un despliegue: no sirve como evidencia de CSP ni de HSTS. Sin ejecución real el estado es NO EJECUTADO.
- RN-08: el recorrido usa solo cuentas sintéticas de un entorno de pruebas aislado (`docs/SETUP.md`, «Seguridad de DEV Beta»), invitadas por un admin sintético; sin credenciales reales ni bypass de autenticación; las evidencias no incluyen tokens, tickets de invitación, cookies ni correos reales.
- RN-09: toda activación es reversible con un cambio de una línea (volver a Report-Only); esa reversión se documenta, la commitea una persona y se prueba en el entorno de pruebas.
- RN-10 (plataforma): la evidencia de AC-01 a AC-05 y AC-19 sobre un preview de Vercel vale solo para N1–N2. Un derivado N3/N4 la repite en su UAT sobre Dokploy antes de Producción. Si Traefik o Dokploy también emiten HSTS, o redirigen HTTP a HTTPS, es NO VERIFICADO: se registra el valor efectivo y quién lo emite, sin asumirlo.
- RN-11 (alta restringida): el alta es solo por invitación, con la instancia de Clerk en modo Restricted (D2, «para demo»). Un registro público sin invitación debe ser rechazado; la verificación la hace una persona sobre el despliegue.

## Actores y matriz de acceso

| Actor o rol | Recurso o acción | Permitido | Condición |
|---|---|---|---|
| Tech Lead | Decidir Q1 a Q3; evaluar y aprobar excepciones §8; autorizar despliegue a producción | Sí | `GOVERNANCE.md` §2, §7, §8; S7 |
| Persona del equipo | Ejecutar `curl -I`, el recorrido D4 y el negativo de registro en el entorno de pruebas; git y `gh`; commitear una reversión | Sí | Con cuentas sintéticas; puede guiarla el agente `product` en modo asistido; ningún agente accede al despliegue |
| Reviewer humano | Aprobar el PR de cada fase | Sí | Distinto del autor (U3, B3); quién: Ronald, de forma excepcional bajo EXC-005 (#13) |
| Developer (agente) | Editar `proxy.ts`, `next.config.ts` y sus tests | Sí | Spec aprobada y firmada, solo la fase actual |
| Developer (agente) | Desplegar, tocar Vercel, Dokploy, Traefik o Cloudflare, usar credenciales, git o `gh` que modifique | No | Fuera de alcance; `standards/01` |
| Reviewer (agente) | Editar archivos | No | Verifica diff real, ejecuta las pruebas locales y exige evidencia manual |
| Cualquier agente | Declarar PASS de una prueba manual no ejecutada | No | RN-07 |

## Diagnóstico verificado (AS-IS, 2026-12-10, commit `c2eae70`)

Verificado leyendo el código y las dependencias instaladas. Lo que no se pudo ejecutar figura como tal.

| # | Hallazgo | Evidencia | Estado |
|---|---|---|---|
| A1 | La CSP es solo Report-Only, vía opción `contentSecurityPolicy` de `clerkMiddleware`, con tres directivas propias | `proxy.ts:13-20`, `proxy.ts:28` (`reportOnly: true`); `proxy.test.ts:19-32` | Parcial: mide, no bloquea |
| A2 | El preset de Clerk en modo no estricto emite `script-src 'self' 'unsafe-inline' https: http: …` más orígenes de Stripe y Google Maps que la app no usa. Aun activada, esa política no restringe scripts por origen ni inline | `node_modules/@clerk/nextjs/dist/esm/server/content-security-policy.js:79-89` | Hallazgo nuevo, leído en código, no ejecutado |
| A3 | Las `directives` propias solo se SUMAN al preset (unión de valores); no pueden quitar `'unsafe-inline'`, `https:` ni `http:`. Solo `strict: true` quita `https:`/`http:` y exige nonce (render dinámico) | `content-security-policy.js:143-145` (strict), `:156` (`handleExistingDirective`, unión) | Hallazgo nuevo, leído en código |
| A4 | Clerk soporta `reportTo` (cabeceras `Reporting-Endpoints` y `report-to`), no usado hoy | `content-security-policy.js:172-174`; `@clerk/nextjs/dist/types/server/content-security-policy.d.ts` (opción `reportTo`) | Sin endpoint de reportes (D12) |
| A5 | El matcher del proxy cubre páginas y `/(api|trpc)`, así que la CSP del preset se aplica también a respuestas de API | `proxy.ts:31-35` | Observación |
| A6 | Cabeceras estáticas en `next.config.ts`: `X-Content-Type-Options`, `Referrer-Policy`, `X-Frame-Options`, `Permissions-Policy`; HSTS solo con `NODE_ENV=production`, `max-age=31536000`, sin `includeSubDomains` ni `preload`, sobre `/(.*)` | `next.config.ts:5-22` (HSTS l.15-20), `next.config.ts:24-28`; `next.config.test.ts:22-37` prueban solo la lógica por `NODE_ENV` | Parcial: sin verificación sobre HTTPS real |
| A7 | HSTS nunca se verificó con `curl -I` en HTTPS real | `docs/specs/security-sec-1.md:47` y `:114` (AC-01 sin marcar); `docs/evidence/security-sec-1-uat.md:108`; `docs/INSTALACION.md:110` | Pendiente obligatorio previo a RELEASE-1 |
| A8 | Script inline del tema en `<head>` (constante en tiempo de build) | `app/layout.tsx:20`; `modules/account/utils/uiPreferences.ts:54` | Observación: hash viable |
| A9 | La sonda `new Function("")` de zod (`allowsEval`) se omite si `globalConfig.jitless` es verdadero | `node_modules/zod/v4/core/util.js:218-222`; `node_modules/zod/v4/core/schemas.js:1194-1196` | Hipótesis a probar: `z.config({ jitless: true })` elimina SEC-1-ADJ-01 sin `'unsafe-eval'`. Leído, no ejecutado |
| A10 | Next documenta SRI experimental como alternativa a nonce, manteniendo render estático, con limitación «Build-time only» | `node_modules/next/dist/docs/01-app/02-guides/content-security-policy.md:456-541` | Si cubre scripts inline de Next en páginas estáticas: no verificado |
| A11 | Línea base de pruebas locales reportada en la sesión de redacción: `npx vitest run proxy.test.ts next.config.test.ts app/api/webhooks/clerk/route.test.ts modules/users/actions modules/account/actions lib/auth.test.ts lib/roles.test.ts modules/users/services/identitySignals.service.test.ts` (8 archivos, 350 pruebas) | Sin salida adjunta | NO EJECUTADO como evidencia; no prueba CSP ni HSTS reales |
| A12 | El alta sin invitación depende de que la instancia de Clerk esté en modo Restricted, configuración remota no verificable desde el repo | `docs/specs/auth-clerk-neon.md:108` (D8), `:666` (CA-8b sin marcar) | NO VERIFICADO |
| A13 | Si Traefik o Dokploy añaden HSTS o la redirección HTTP→HTTPS en un derivado N3/N4 | Sin evidencia | NO VERIFICADO |

## Diseño y dependencias

Sin dependencias nuevas, sin UI.

Fase 1:

- `next.config.ts` (existente, ruta no protegida por el hook pero de seguridad): añadir `Content-Security-Policy-Report-Only` con la política candidata, construida por una función pura exportada (misma convención que `getSecurityHeaders`). Origen: `existente (next.config.ts)`.
- `proxy.ts` (existente, sensible): quitar la opción `contentSecurityPolicy` de Clerk para no emitir dos políticas distintas; `auth.protect()` en `/dashboard(.*)` queda intacto. Origen: `existente (proxy.ts)`.
- `proxy.test.ts`, `next.config.test.ts` (existentes): actualizar y ampliar.
- `docs/evidence/template-v0-csp-hsts.md` y `docs/security/csp-hsts-decision.md`: nuevos (no existen; evidencia y decisión de seguridad, carpeta `docs/security/` creada por la spec hermana `template-v0-repo-governance` o por esta, la que se ejecute primero).

Política candidata (Fase 1, solo Report-Only): `default-src 'self'`; `script-src` con `'self'`, el host FAPI de Clerk, `https://challenges.cloudflare.com`, `https://*.protect.clerk.com` y el hash sha256 de `THEME_INIT_SCRIPT`, sin `'unsafe-inline'` ni `https:`/`http:`; `connect-src` con `'self'`, host FAPI, `https://*.protect.clerk.com:*`, `https://img.clerk.com` y, si la medición lo exige, `https://clerk-telemetry.com`; `img-src 'self' https://img.clerk.com data:` según medición; `worker-src 'self' blob:`; `frame-src https://challenges.cloudflare.com https://*.protect.clerk.com`; `style-src 'self' 'unsafe-inline'` (transitorio); `object-src 'none'`; `base-uri 'self'`; `form-action 'self'`; `frame-ancestors 'none'`. Los orígenes salen de `content-security-policy.js:58-92` de Clerk; Stripe y Google Maps se omiten porque la app no los usa (se confirma midiendo). El host FAPI se deriva de `NEXT_PUBLIC_CLERK_PUBLISHABLE_KEY`; el método exacto se verifica en la documentación de Clerk durante T1 y no se asume aquí.

Contrato (funciones puras, sin I/O):

```ts
// next.config.ts
export function buildCspReportOnly(input: { clerkFrontendHost: string; themeScriptHash: string }): string
export function getSecurityHeaders(): { key: string; value: string }[] // añade el Report-Only; HSTS sin cambios
```

## Fallos, seguridad y recuperación

| Fallo o amenaza | Detección | Respuesta | Recuperación |
|---|---|---|---|
| La política candidata genera ruido y oculta violaciones reales | Registro D4 con origen, directiva y contexto | Perfil limpio del navegador, build de producción, no `npm run dev` | Repetir la medición |
| Clerk deja de cargar al activar la política efectiva (Fase 2) | AC-15 en el entorno de pruebas | Volver a Report-Only (RN-09) | Una persona revierte el commit o la línea de cabecera |
| HSTS duplicado o con otro valor porque la plataforma (Vercel, Traefik o Dokploy) también lo añade | AC-01: una sola cabecera con el valor esperado | Registrar el valor efectivo y quién lo emite; no asumirlo (RN-10) | Decisión del Tech Lead sobre quién lo fija |
| HSTS recordado un año tras un error de despliegue | n/a | Solo `max-age=31536000`, sin subdominios ni preload (D9) | Esperar el `max-age` o servir `max-age=0` por HTTPS |
| Registro público abierto por configuración de Clerk | AC-19 | FAIL; no se publica | Una persona pone la instancia en modo Restricted y repite AC-19 |
| Endpoint de reportes usado como vector de abuso o de datos personales | Revisión de RN-05 | No se crea sin rate limit y authz inventariados | Eliminar la ruta |
| Un agente declara PASS sin ejecutar | Reviewer exige comando, entorno, fecha y salida (RN-07) | BLOQUEADO | Reescribir la evidencia como NO EJECUTADO |

## Criterios de aceptación

### Fase 1

- [ ] AC-01 (RN-04, RN-10) Dado un despliegue HTTPS real de pruebas (preview de Vercel para la demo, válido solo N1–N2; UAT sobre Dokploy para N3/N4), cuando una persona ejecuta `curl -sI https://<HOST>/`, entonces la respuesta trae las cinco cabeceras de `security-sec-1` D1 con sus valores exactos, `Strict-Transport-Security: max-age=31536000` aparece una sola vez y sin `includeSubDomains` ni `preload`, y la evidencia registra el esquema `https`, la plataforma y quién emite HSTS. Negativo: la salida de `npm run start` local con HTTP no se acepta como evidencia.
- [ ] AC-02 (RN-04, negativo) Dado el mismo despliegue, cuando se repite `curl -sI` sobre `/`, `/sign-in`, `/dashboard` (sin sesión), `GET /api/webhooks/clerk`, un asset de `/_next/static/` y una ruta inexistente, entonces cada respuesta trae las cinco cabeceras; si alguna ruta no las trae, el resultado es FAIL con la ruta.
- [ ] AC-03 (RN-04, negativo) Dado `curl -sI http://<HOST>/`, entonces responde una redirección a HTTPS o se registra que la plataforma no la ofrece, sin servir contenido de la aplicación por HTTP.
- [ ] AC-04 (RN-01, RN-06, RN-08) Dado el recorrido D4 completo con la política candidata sobre el despliegue y cuentas sintéticas, cuando una persona anota las violaciones, entonces la evidencia lista cada una (origen, directiva, contexto, acción que la provocó) y cubre sign-in con reto Cloudflare, aceptar invitación (ticket de Clerk enviado a una cuenta sintética), `/dashboard`, `/dashboard/users` (invitar, editar, revocar), perfil y cambio de tema; un paso no ejecutado figura NO EJECUTADO con motivo, nunca omitido.
- [ ] AC-05 (RN-01) Dado cada violación del AC-04, entonces tiene una directiva propuesta y probada o queda abierta con motivo (D4 criterio 3); la evidencia declara si la medición se hizo sin `'unsafe-inline'` en `script-src` (D4 criterio 4).
- [ ] AC-06 (RN-02, negativo) Dado `buildCspReportOnly` y `getSecurityHeaders`, cuando se prueban, entonces la política candidata no contiene `'unsafe-inline'`, `https:` ni `http:` en `script-src`, contiene `frame-ancestors 'none'`, `object-src 'none'`, `base-uri 'self'` y `form-action 'self'`, y el hash coincide con el sha256 de `THEME_INIT_SCRIPT` calculado en la prueba.
- [ ] AC-07 (alcance, negativo) Dado `next.config.test.ts`, entonces para `production`, `development` y `test` no existe la cabecera `Content-Security-Policy` (enforcing) y existe `Content-Security-Policy-Report-Only`; dado `proxy.test.ts`, entonces `clerkMiddleware` ya no recibe `contentSecurityPolicy` y `/dashboard/users` sigue llamando a `auth.protect()` mientras `/` no.
- [ ] AC-08 (RN-03, negativo) Dado `npm run build` antes y después, entonces la tabla de rutas no cambia: ninguna ruta pasa de estática a dinámica.
- [ ] AC-09 (RN-05, D12) Dado `docs/security/csp-hsts-decision.md`, entonces registra la opción elegida para el endpoint de reportes (Q3) con sus riesgos; negativo: el diff de Fase 1 no crea ninguna ruta en `app/`.
- [ ] AC-10 (SEC-1-ADJ-01) Dado el documento de decisión, entonces cita `zod/v4/core/util.js:218-222` y `schemas.js:1194-1196`, describe dónde aplicaría `z.config({ jitless: true })` en el cliente y su efecto sobre el rendimiento, y deja la prueba real como NO EJECUTADO hasta Fase 2.
- [ ] AC-11 (RN-07, negativo) Dado `docs/evidence/template-v0-csp-hsts.md`, entonces ninguna fila está en PASS sin comando, entorno, fecha y salida enmascarada; ninguna cita un CI verde como evidencia de AC-01 a AC-05 ni de AC-19.
- [ ] AC-12 (alcance) Dado el diff de la fase, entonces solo toca los seis archivos del plan; no hay cambios en `.github/`, `.claude/`, `docs/SETUP.md`, `app/layout.tsx`, `package.json` ni `docs/specs/approvals.jsonl`.
- [ ] AC-13 (regresión) Dado `npx vitest run proxy.test.ts next.config.test.ts`, `npm run lint` y `npm run build`, entonces pasan, ejecutados por el reviewer, con comando, fecha y salida en la evidencia.
- [ ] AC-19 (RN-11, negativo; numerado al final para no renumerar) Dado el despliegue de pruebas con la instancia de Clerk en modo Restricted, cuando una persona intenta registrarse por `/sign-up` sin invitación con una cuenta sintética, entonces el registro se rechaza y no se crea la cuenta; la evidencia registra la fecha, el entorno y el mensaje mostrado. Sin ejecución real: NO EJECUTADO.

### Fase 2 (esquema; se concreta y reaprueba al abrir la fase)

- [ ] AC-14 (RN-01, RN-02) Dado Q2 resuelta y los criterios D4 cumplidos, cuando se activa la política, entonces se emite `Content-Security-Policy` en el entorno de pruebas con la opción elegida y el recorrido completo repetido sobre la política efectiva da 0 violaciones propias y 0 de Clerk.
- [ ] AC-15 (RN-06, negativo) Dado la política efectiva, cuando se completa el login incluido el reto de Cloudflare, entonces funciona; si no, una persona revierte la activación (RN-09).
- [ ] AC-16 (negativo) Dado la política efectiva en el entorno de pruebas, cuando se inserta desde la consola un `<script>` inline de prueba y un `<script src="https://example.com/x.js">`, entonces ambos se bloquean y se registra la violación (comprobación manual de una persona, sin datos reales).
- [ ] AC-17 (SEC-1-ADJ-01) Dado la política efectiva sin `'unsafe-eval'`, entonces la sonda de zod ya no aparece como violación, o queda cubierta por una excepción §8.
- [ ] AC-18 (RN-09) Dado la reversión a Report-Only, entonces una persona la commitea, se prueba en el entorno de pruebas y se registra el commit exacto.

## Trazabilidad

| RN | Contrato o tabla | AC | Prueba |
|---|---|---|---|
| RN-01 | Política candidata, D4 | AC-04, AC-05, AC-14 | Evidencia manual en el entorno de pruebas |
| RN-02 | `buildCspReportOnly` | AC-06, AC-16 | `next.config.test.ts`; manual |
| RN-03 | Tabla de rutas del build | AC-08 | `npm run build` |
| RN-04 | Cabeceras estáticas | AC-01, AC-02, AC-03 | `curl -sI` en el entorno de pruebas; `next.config.test.ts` solo la lógica |
| RN-05 | Endpoint de reportes | AC-09 | Revisión del reviewer |
| RN-06 | Política en Clerk | AC-04, AC-15 | Evidencia manual |
| RN-07 | Formato de evidencia | AC-11 | Revisión del reviewer |
| RN-08 | Cuentas sintéticas | AC-04, AC-11 | Revisión del reviewer |
| RN-09 | Reversión | AC-18 | Evidencia manual |
| RN-10 | Plataforma | AC-01 | Evidencia con plataforma y emisor de HSTS |
| RN-11 | Alta restringida | AC-19 | Evidencia manual |

## Matriz de pruebas

Estados permitidos: NO EJECUTADO, PASS, FAIL. Ninguna prueba manual pasa a PASS sin ejecución real (RN-07). Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.

| ID | Qué verifica | Comando o procedimiento | Entorno | Estado | Evidencia |
|---|---|---|---|---|---|
| P1 | Línea base local (A11) | `npx vitest run proxy.test.ts next.config.test.ts` | Local | NO EJECUTADO | Se reportó PASS en la sesión de redacción sin salida adjunta; se repite con salida en T1 |
| P2 | Unit de la política candidata y del Report-Only (AC-06, AC-07) | `npx vitest run proxy.test.ts next.config.test.ts` | Local | NO EJECUTADO | — |
| P3 | Tabla de rutas sin pasar a dinámica (AC-08) | `npm run build` antes y después | Local | NO EJECUTADO | — |
| P4 | HSTS y cinco cabeceras sobre HTTPS real (AC-01 a AC-03) | `curl -sI https://<HOST>/` y rutas del AC-02 | Preview de Vercel (N1–N2) o UAT en Dokploy (N3/N4), por una persona | NO EJECUTADO | — |
| P5 | Recorrido D4 completo con Report-Only candidata (AC-04, AC-05) | DevTools, cuentas sintéticas, aceptar invitación | Entorno de pruebas, por una persona | NO EJECUTADO | — |
| P6 | Sonda zod con `jitless` (AC-17) | DevTools antes y después | Entorno de pruebas | NO EJECUTADO | — |
| P7 | Bloqueo de script inline y externo (AC-16) | Consola del navegador | Entorno de pruebas, Fase 2 | NO EJECUTADO | — |
| P8 | Lint y build (AC-13) | `npm run lint`; `npm run build` | Local, reviewer | NO EJECUTADO | — |
| P9 | CI de PR (`checks`, `audit`) | Automático en GitHub | GitHub | NO EJECUTADO | No cuenta como evidencia de P4 a P7 ni de P10 (RN-07) |
| P10 | Registro público rechazado (AC-19) | `/sign-up` sin invitación con cuenta sintética | Entorno de pruebas, por una persona | NO EJECUTADO | — |

## Riesgos

- Medir con `unsafe-inline` subestima violaciones (SEC-1 «Riesgos»); la política candidata evita ese sesgo.
- El hash del script de tema cambia si cambia `THEME_INIT_SCRIPT`; la prueba del AC-06 lo calcula en cada ejecución para no desfasarse.
- Clerk puede cargar scripts o conexiones no listadas según su versión; cada actualización de `@clerk/nextjs` (Dependabot) exige repetir el recorrido. Hipótesis, no medida.
- Aceptar `style-src 'unsafe-inline'` deja inyección de estilos posible: riesgo bajo, a cubrir con excepción §8 según Q2.
- La evidencia sobre Vercel no vale para N3/N4: sin un UAT en Dokploy, un derivado N3/N4 no tiene HSTS ni CSP verificados (RN-10, Q6).
- Hasta Fase 2 (o excepción §8) la app sigue sin defensa CSP efectiva: bloquea RELEASE-1 según `security-sec-1` «Seguimiento».

## Archivos sensibles

Fase 1. `proxy.ts` y `proxy.test.ts` son rutas protegidas por el hook; `next.config.ts` y `next.config.test.ts` no lo son, pero se declaran por ser configuración de seguridad.

- `proxy.ts`
- `proxy.test.ts`
- `next.config.ts`
- `next.config.test.ts`

## Rutas sensibles por fase

Esta sección no la lee el hook (su título no es `## Archivos sensibles` y las rutas van en tabla). Al cambiar `Fase actual` se mueven las de la fase abierta a `## Archivos sensibles`.

| Fase | Archivo | Cambio |
|---|---|---|
| 1 | `proxy.ts`, `proxy.test.ts`, `next.config.ts`, `next.config.test.ts` | Política candidata Report-Only, sin preset de Clerk |
| 2 | `proxy.ts`, `proxy.test.ts`, `next.config.ts`, `next.config.test.ts` | Activación según Q2 |
| 2 (condicional) | `app/layout.tsx` y un punto de entrada cliente para `z.config` | Solo si Q2 elige nonce o `jitless`; ubicación a decidir al abrir la fase |

## Plan de tareas

### Fase 1
- [ ] T1 — Política candidata propia en Report-Only (función pura con hash del script de tema, orígenes de Clerk de A2), retirar la opción `contentSecurityPolicy` de `proxy.ts` y actualizar sus pruebas · archivos: `next.config.ts`, `next.config.test.ts`, `proxy.ts`, `proxy.test.ts` · depende de: — · secuencial (base)
- [ ] T2 — Plantilla de evidencia con procedimiento y comandos exactos de AC-01 a AC-05 y AC-19, todo en NO EJECUTADO; una persona ejecuta (puede guiarla el agente `product`) y el developer transcribe la salida real que la persona entrega · archivos: `docs/evidence/template-v0-csp-hsts.md` · depende de: — · paralelo (con T1 y T3)
- [ ] T3 — Documento de decisión: hallazgos A2, A3, A12 y A13, opciones de Fase 2 con tradeoffs, endpoint de reportes (Q3), zod `jitless` (AC-10) · archivos: `docs/security/csp-hsts-decision.md` · depende de: — · paralelo (con T1 y T2)

Fase 1: 3 tareas, 6 archivos, una rama y un PR (`security/e2-06-f1-csp-report-only-hsts`). T1, T2 y T3 son disjuntas. La ejecución real de P4, P5 y P10 la hace una persona sobre el entorno de pruebas; sin ella los AC-01 a AC-05 y AC-19 quedan NO EJECUTADO y la fase no se cierra.

### Fase 2 (esquema, a concretar al abrir la fase)
- [ ] T4 — Activar la política según Q2 (opción A, B o C) con pruebas · archivos: `next.config.ts`, `next.config.test.ts`, `proxy.ts`, `proxy.test.ts` · depende de: Fase 1 integrada y Q2 · secuencial
- [ ] T5 — Cierre de SEC-1-ADJ-01 (`jitless`) o excepción §8, y repetición del recorrido sobre la política efectiva · archivos: `docs/evidence/template-v0-csp-hsts.md` y, si aplica, el punto de entrada cliente · depende de: T4 · secuencial

Fase 2: una rama y un PR (`security/e2-06-f2-csp-efectiva`).

## Comandos exactos del usuario

Los escribe y ejecuta solo una persona, en su sesión y su terminal. Ningún agente los ejecuta ni los envía.

1. Aprobación funcional de la fase actual, en el chat (el usuario):

```
apruebo docs/specs/template-v0-csp-hsts.md
```

2. Firma externa, en Git Bash (no PowerShell), desde la raíz del repo:

```bash
s=$(mktemp) && echo {} | node.exe .claude/hooks/spec-approval.mjs statement docs/specs/template-v0-csp-hsts.md > "$s" && test -s "$s" && cat "$s" && ssh-keygen -Y sign -f ~/.ssh/spec_approval -n spec-approval "$s" && ssh-keygen -Y verify -f ~/.claude/spec-allowed-signers -I approver -n spec-approval -s "$s.sig" < "$s" && mv "$s.sig" docs/specs/template-v0-csp-hsts.md.sig && echo "Firma verificada: docs/specs/template-v0-csp-hsts.md.sig" || echo "ERROR: firma no creada; docs/specs/template-v0-csp-hsts.md.sig sin cambios" >&2; rm -f "$s" "$s.sig"
```

3. Verificación al iniciar y rama de la fase (`standards/01`; debe dar `0 0` y la cuenta activa de `gh` debe ser la dueña del repositorio, `mentecdev-tech`). Para Fase 2, sustituir el nombre de rama:

```bash
git rev-parse --show-toplevel
git remote -v
git branch --show-current
git fetch
git rev-list --left-right --count 'HEAD...@{upstream}'
git status -sb
gh auth status
git switch main
git pull --ff-only
git switch -c security/e2-06-f1-csp-report-only-hsts
```

4. Commit, push y PR tras el trabajo del developer y el veredicto del agente reviewer (archivos uno por uno). El cuerpo del PR tiene 3 secciones: qué cambia · cómo se probó · riesgos o pendientes. El merge lo hace una persona después de la aprobación del reviewer humano; en un derivado R3/R4, además, el visto bueno del Tech Lead:

```bash
git add next.config.ts next.config.test.ts proxy.ts proxy.test.ts docs/evidence/template-v0-csp-hsts.md docs/security/csp-hsts-decision.md
git commit -m "feat(security): politica CSP candidata en Report-Only"
git push -u origin security/e2-06-f1-csp-report-only-hsts
gh pr create --base main --title "[E2-06] Fase 1: CSP candidata en Report-Only y evidencia HSTS" --body-file <ruta-al-cuerpo-del-pr>
```

5. Verificación HTTPS/HSTS, ejecutada por una persona contra el entorno de pruebas (sustituir `<HOST>`; nunca producción):

```bash
curl -sI https://<HOST>/ | grep -iE '^(HTTP|strict-transport-security|x-content-type-options|referrer-policy|x-frame-options|permissions-policy|content-security-policy)'
curl -sI http://<HOST>/ | head -n 5
```

6. Despliegue a producción (fuera de esta spec): solo con autorización del Tech Lead (S7).
7. `autorizo gobierno docs/specs/template-v0-csp-hsts.md` y `.gov.sig`: no se necesitan (sin rutas de gobierno).
8. Para la Fase 2: cambiar `Fase actual` (agente `spec`, en borrador) y repetir los pasos 1 a 4 con la rama de la fase.

## Preguntas abiertas

- Q1. (Tech Lead) HSTS: ¿se mantiene D9 (`max-age=31536000`, sin `includeSubDomains` ni `preload`) también para los derivados, o cada derivado decide con su dominio? Sin respuesta se conserva D9 en el template.
- Q2. (Tech Lead) Estrategia de la CSP efectiva (Fase 2). A: política propia con hash del script de tema y `script-src` por orígenes, sin `unsafe-inline`, manteniendo render estático (viabilidad por medir, depende de los scripts inline de Next, A10). B: `strict: true` de Clerk con nonce, render dinámico global y sin PPR (SEC-1 D8). C: transitoria, `'unsafe-inline'` con `script-src` restringido a orígenes (quita `https:`/`http:`), con excepción §8. D: seguir en Report-Only con excepción §8. La Fase 1 mide A.
- Q3. (Tech Lead) Endpoint de reportes (D12): sin endpoint (evidencia manual), `reportTo` hacia un servicio externo que se designe (sin credenciales en el repo), o ruta propia (exige RN-05).
- Q4. ¿Qué entorno HTTPS de pruebas usa el template (preview de Vercel, válido solo N1–N2) y quién ejecuta el recorrido con cuentas sintéticas? Mientras no exista, P4, P5 y P10 quedan NO EJECUTADO.
- Q5. Reviewer humano: ¿quién aprueba los PR de esta spec (distinto del autor, U3)? RESUELTA 2026-12-10: Ronald, de forma excepcional bajo EXC-005 (#13 de `mentec-governance`).
- Q6. Dado que el template se evalúa contra N3, ¿necesita una verificación de referencia en un UAT sobre Dokploy (incluido si Traefik/Dokploy emiten HSTS, A13), o basta con exigirla a cada derivado N3/N4 en su checklist?

## Condiciones de aceptación de release (para este tema)

1. HSTS verificado en HTTPS real (AC-01 a AC-03 en PASS con comando, fecha y salida) o cubierto por una excepción §8; para N3/N4, repetido en UAT sobre Dokploy (RN-10).
2. CSP efectiva verificada (Fase 2, AC-14 a AC-18 en PASS) o excepción §8; Report-Only no basta sin ella (`security-sec-1` «Seguimiento»).
3. Recorrido D4 completo registrado, con aceptar invitación, y violaciones abiertas decididas.
4. Registro público rechazado (AC-19 en PASS).
5. SEC-1-ADJ-01 cerrado o cubierto por una excepción §8.
6. Decisión sobre endpoint de reportes registrada.
7. Ninguna evidencia en PASS por razonamiento o por CI.

## Definition of Done

Por fase: AC de la fase con evidencia (comando, fecha y salida) en el veredicto del agente reviewer; lo no ejecutado de la matriz figura como NO EJECUTADO con su motivo; PR con título `[E2-06] …` y las 3 secciones, y aprobado por un reviewer humano distinto del autor (U3, B3; quién: Q5). Fase 1: diff limitado a los seis archivos del plan. El PR no puede declarar «UAT no aplicable» si cambia cabeceras o política de seguridad visibles en el navegador; ante duda, el gate funcional es obligatorio (`docs/SETUP.md`, «Obligatoriedad y UAT no aplicable»).
