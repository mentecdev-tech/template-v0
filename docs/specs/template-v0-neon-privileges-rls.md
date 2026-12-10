# Template V0: mínimo privilegio en PostgreSQL (demo en Neon) y evaluación de RLS

- Módulo: template-v0
- Estado: borrador
- ID: SPEC-template-v0-neon-privileges-rls
- Riesgo: alto (esquema, roles y privilegios de base de datos; un GRANT o REVOKE mal aplicado rompe la app o deja permisos de más; toca `db/`, `scripts/db-*`)
- Ruta: SDD-ADVANCED (disparadores: esquema de base de datos y migraciones, credenciales, autorización y permisos)
- Fase actual: Fase 1

## Objetivo

Origen, cita verbatim del pedido del usuario (sección 4, «Seguridad de aplicación»): «Preparar las specs correspondientes para: … Mínimo privilegio en Neon. Evaluación de RLS. …» Restricciones generales: «No agregar infraestructura ni dependencias innecesarias al template.» «No incorporar credenciales, bases de datos provisionadas, usuarios reales ni mecanismos de bypass de autenticación.» «No declarar cerrada una prueba por razonamiento, por ausencia de errores reportados o por un CI que no la haya ejecutado realmente.» Además, para esta spec: pruebas solo contra una base local o desechable, jamás contra una base compartida.

Para el template y sus derivados: hoy la app, las migraciones y el script de superadmin pueden usar la misma credencial con todos los privilegios, y no existe ningún `GRANT`, `REVOKE` ni RLS. Esta spec (1) decide un modelo de roles de PostgreSQL con mínimo privilegio, separando lo genérico de PostgreSQL de lo específico de Neon (base de DEMO del template), y (2) evalúa RLS y deja una decisión explícita: implementar (en spec aparte) o cubrir el riesgo con una excepción §8.

Relación con otras specs (por slug, sin reabrirlas): `auth-clerk-neon` (modelo `app_users`, matriz D37), `sync-3-webhooks` (migración `0005`; su AC-21, probar `0005` en base desechable, sigue sin marcar y se cierra solo en su propia spec), `template-v0-authz-api-webhooks` (autorización en capa de aplicación, que RLS duplicaría), `template-v0-rate-limiting` (una tabla de contadores necesitaría privilegios definidos aquí), `template-v0-audit-logs-secrets-deps` (su opción C de auditoría crearía una tabla de solo anexar).

Dos fases:

- Fase 1: evaluación y decisión (documentos; sin tocar ninguna base de datos ni script).
- Fase 2: implementación del mínimo privilegio si Q1 lo decide (esquema; se concreta y reaprueba al abrir la fase). **BLOQUEADA hasta fijar la clasificación R** (E0-06, D7): de R depende dónde vive la base (Neon para R1–R2, PostgreSQL propio en Proxmox para R3/R4) y qué respaldo se exige. RLS, si Q2 decide implementarla, va en una spec propia.

Autorizaciones (`docs/SETUP.md`, «Autorizaciones»): `apruebo docs/specs/template-v0-neon-privileges-rls.md` más la firma `.sig` del usuario autoriza la fase actual y las rutas de `## Archivos sensibles`. La Fase 1 no lista rutas sensibles ni de gobierno; no requiere `autorizo gobierno`. Ninguna aprobación de spec autoriza migrar, borrar datos ni tocar una base real (`docs/SETUP.md`: requiere orden expresa; en UAT y producción N3+/R3+, del Tech Lead, RN-10).

## Gobierno MENTEC, rama y PR

Referencia: `mentec-governance` v0.3 (`GOVERNANCE.md`, `standards/01`, `standards/03`, `standards/04`, `standards/06`).

- **Clasificación:** se evalúa contra la columna N3 y R3. Plantilla base: N2 que aplica los controles de N3 y deja resuelto el camino de R3 (`GOVERNANCE.md` §3, «Plantillas»).
- **Roles:** las decisiones técnicas y de datos (Q1 a Q6) y las excepciones son del Tech Lead; un cambio de alcance es del Project Owner (`GOVERNANCE.md` §2, §7). Acceso a producción y migraciones en producción: solo el Tech Lead, por PR revisado (S7). En R3/R4, cada cambio necesita reviewer independiente más visto bueno del Tech Lead (§7). El usuario aprueba y firma la spec en el mecanismo SDD.
- **Rama y PR:** una fase = una tarea = una rama = un PR (`standards/01`). Ramas: Fase 1 `docs/e2-07-f1-privilegios-rls-decision`; Fase 2 `security/e2-07-f2-minimo-privilegio`. Título `[E2-07] Descripción`. Cuerpo con 3 secciones: qué cambia · cómo se probó · riesgos o pendientes.
- **Revisión:** además del veredicto del agente reviewer, el PR requiere la aprobación de un reviewer humano distinto del autor (U3, B3). Quién es: Ronald, de forma excepcional bajo EXC-005 (issue #13 de `mentec-governance`, vence el 2027-01-05).
- **Evidencia:** un PASS exige comando, fecha y salida. Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.
- **Riesgo aceptado:** no implementar mínimo privilegio o RLS, o cualquier otro riesgo aceptado, va por una excepción §8: issue con la etiqueta `excepcion` en `mentec-governance` (qué no se cumple · por qué · mitigación · hasta cuándo), evaluada y aprobada por el Tech Lead, con vencimiento. Esta spec no crea registros propios.
- **Git y acciones remotas:** ningún agente ejecuta git ni `gh` que modifique nada, ni se conecta a una base, ni crea roles; esos pasos están en `## Comandos exactos del usuario` y los ejecuta una persona. Un agente solo ejecuta lectura: git `status`, `log`, `diff`, `show`, `rev-parse`; `gh pr view|list|diff`, `issue view|list`, `run view|list` y `gh api` solo con GET (`standards/01`, «Ejecución de Git»).
- **Plataforma:** Neon y Vercel son la base y el despliegue de DEMO del template (decisión del usuario del 2026-12-10). El modelo de roles se escribe sobre PostgreSQL genérico. Derivados R3/R4: PostgreSQL propio en Proxmox con respaldo diario y restauración probada mensual (`standards/04`); N3/N4: Docker y Dokploy sobre Proxmox (`standards/06`). Vercel solo N1–N2. No se migra código ahora.

## Alcance y reglas

- Incluye (Fase 1): inventario de privilegios derivado del código; modelo de roles PostgreSQL genérico y su aplicación en Neon (demo) y en PostgreSQL propio (R3/R4); evaluación de RLS con decisión del Tech Lead; procedimiento de base desechable; entornos y respaldo exigidos; plantilla de evidencia.
- Incluye (Fase 2, esquema): migración de privilegios, endurecimiento de los scripts, verificador de privilegios para base desechable, documentación de instalación para derivados.
- No incluye: crear roles o contraseñas en el repositorio; aplicar nada en una base compartida, de UAT o de producción; implementar RLS (spec propia si Q2 lo decide); cambiar el modelo de autorización de la app; Neon Authorize u otro servicio; nuevas dependencias; cambiar `lib/db.ts` ni el driver `@neondatabase/serverless` (no se migra código ahora; BD12).
- RN-01: la app en runtime usa un rol con solo `SELECT`, `INSERT`, `UPDATE`, `DELETE` sobre las tablas que realmente toca y sin DDL ni acceso a `schema_migrations`. El rol de migración es otro y nunca se usa en runtime.
- RN-02: las migraciones no contienen credenciales ni contraseñas ni crean roles con contraseña. Los roles los crea el operador (en Neon, por consola, API o SQL; en PostgreSQL propio, por SQL) y la migración solo concede o revoca privilegios, de forma idempotente y reversible.
- RN-03: `DATABASE_URL` (pooled en Neon) es la del rol runtime; `DATABASE_URL_UNPOOLED` es la del rol de migración. Hoy los scripts caen silenciosamente a `DATABASE_URL` si falta la segunda (`db-migrate.mjs:10`, `db-grant-superadmin.mjs:20`); ese fallback es una decisión del Tech Lead (Q3), no un comportamiento asumido.
- RN-04: ninguna prueba toca una base compartida. Las pruebas de privilegios y de migración corren en una base local o desechable que el operador provee y confirma por escrito; sin ella son NO EJECUTADO.
- RN-05: la evaluación de RLS termina en una decisión escrita del Tech Lead; si no se implementa, el riesgo va por una excepción §8 con sus compensaciones y su vencimiento.
- RN-06: PASS solo con ejecución real (comando, entorno, fecha, salida enmascarada). Un razonamiento sobre permisos de PostgreSQL o un CI verde no cierran una prueba de privilegios (el CI no tiene base de datos: `.github/workflows/ci.yml:11-25`).
- RN-07: ninguna evidencia incluye cadenas de conexión reales, hosts de proyectos reales, contraseñas ni datos de usuarios reales.
- RN-08: toda afirmación sobre comportamiento de Neon cita documentación vigente con URL y fecha o figura NO VERIFICADO. Lo específico de Neon solo aplica a la demo y a derivados R1–R2.
- RN-09 (S8, B5): antes de aplicar la migración de privilegios sobre una base con datos (UAT o producción), existe un respaldo verificado de esa base: `pg_dump` cifrado y una restauración probada registrada con comando, fecha y salida (`standards/04`). Sin eso no se aplica.
- RN-10 (S7): en derivados N3+ o R3+, quien aplica la migración y crea los roles en UAT y producción es el Tech Lead, después de un PR revisado. En desarrollo, el operador del derivado.
- RN-11 (S6): los derivados N3/N4 tienen entornos de desarrollo, UAT y producción separados, cada uno con su base y sus roles (`standards/04`); no se usan datos reales en desarrollo ni en UAT sin anonimizar, y nunca sin autorización registrada del Project Owner (S2).
- RN-12 (S1): las contraseñas de `app_migrator` y `app_runtime` viven en Bitwarden y, en despliegues Dokploy, en sus variables de entorno; nunca en el repositorio, en evidencias ni en prompts de agentes.
- RN-13 (S3): las cuentas de trabajo del proveedor de base de datos (Neon en la demo; acceso a Proxmox para PostgreSQL propio, con credenciales individuales según S9) tienen 2FA.

## Actores y matriz de acceso

| Actor o rol | Recurso o acción | Permitido | Condición |
|---|---|---|---|
| `app_runtime` (rol de base de datos propuesto; `DATABASE_URL`) | `SELECT/INSERT/UPDATE/DELETE` sobre las tablas del inventario | Sí | Solo lo que el código usa |
| `app_runtime` | DDL, `TRUNCATE`, `schema_migrations`, crear roles | No | RN-01 |
| `app_migrator` (rol de base de datos propuesto; `DATABASE_URL_UNPOOLED`) | DDL y `schema_migrations`; dueño (owner) de las tablas | Sí | Solo `db:migrate` y operación manual |
| `app_migrator` | Uso desde la app en runtime | No | RN-03 |
| Tech Lead | Decidir Q1 a Q6; aprobar excepciones §8; crear roles y aplicar la migración en UAT y producción N3+/R3+ | Sí | Tras PR revisado (S7, RN-10) y respaldo verificado (RN-09) |
| Operador del derivado | Crear roles y URLs en desarrollo; confirmar la base desechable | Sí | En su consola o por SQL; nunca en el repo |
| Persona del equipo | git y `gh`; ejecutar las pruebas sobre la base desechable | Sí | `standards/01`; ningún agente |
| Reviewer humano | Aprobar el PR de cada fase | Sí | Distinto del autor (U3, B3); quién: Ronald, de forma excepcional bajo EXC-005 (#13) |
| Developer (agente) | Crear roles, contraseñas, aplicar SQL en una base, git o `gh` que modifique | No | RN-02, RN-04, `standards/01` |
| Reviewer (agente) | Editar archivos | No | Verifica diff y evidencia |

## Diagnóstico verificado (AS-IS, 2026-12-10, commit `c2eae70`)

Los identificadores usan el prefijo BD para no confundirse con la naturaleza N1–N4 del gobierno.

| # | Hallazgo | Evidencia | Estado |
|---|---|---|---|
| BD1 | La app se conecta con `DATABASE_URL` mediante el cliente HTTP `neon()` | `lib/db.ts:18-24` | Una sola credencial de runtime |
| BD2 | Los scripts usan `DATABASE_URL_UNPOOLED \|\| DATABASE_URL`: si falta la directa usan la del runtime | `scripts/db-migrate.mjs:10`; `scripts/db-grant-superadmin.mjs:20`; advertencia en `docs/INSTALACION.md:55` | Fallback silencioso |
| BD3 | `.env.example` define las dos URL con el mismo marcador `USER`: la plantilla no distingue roles | `.env.example` (líneas de `DATABASE_URL` y `DATABASE_URL_UNPOOLED`) | La plantilla no impone roles distintos |
| BD4 | Ninguna migración contiene `GRANT`, `REVOKE`, `CREATE ROLE`, `POLICY` ni `ENABLE ROW LEVEL SECURITY` | `db/migrations/0001_app_users.sql` a `0005_app_users_clerk_deleted_user_id.sql` (búsqueda sin resultados salvo el valor `'revoked'` de un `check`) | Pendiente |
| BD5 | `db-migrate.mjs` crea `schema_migrations` por sí mismo y aplica cada archivo en una transacción | `scripts/db-migrate.mjs:26-28`, `:41-45` | El rol de migración necesita `CREATE` |
| BD6 | El runtime nunca ejecuta DDL ni toca `schema_migrations` | Búsqueda de `schema_migrations` solo en `scripts/db-migrate.mjs`; sentencias del runtime en la tabla siguiente | Base del mínimo privilegio |
| BD7 | `db-grant-superadmin.mjs` solo hace `insert … on conflict do update` sobre `app_users` | `scripts/db-grant-superadmin.mjs:30-40` | Operación de operador, no de runtime |
| BD8 | Autorización solo en capa de aplicación: el rol sale de `app_users` en cada petición; la base ve un único usuario | `lib/auth.ts:18-26`, `:58-72`; `lib/roles.ts` | Sin defensa en profundidad en BD |
| BD9 | Hay SQL compuesto con `sql.unsafe`: `ORDER_BY[query.sort]` (clave validada por `z.enum(...).catch("name")`) y la constante `LAST_SUPERADMIN` | `modules/users/services/users.service.ts:150`, `:417`, `:537`, `:624`; `modules/users/schemas/users.schema.ts:20` | Superficie de inyección acotada por enum y constantes (a cubrir con prueba negativa) |
| BD10 | Sin base de datos de pruebas en el repositorio ni en CI; la prueba de `0005` sigue pendiente | `.github/workflows/ci.yml:11-25`; `docs/specs/sync-3-webhooks.md:224` (AC-21 sin marcar) | Sin infraestructura de BD desechable |
| BD11 | `checkDatabaseConnection()` devuelve `current_user`: permite verificar el rol efectivo sin código nuevo | `lib/db.ts:26-32` | Reutilizable |
| BD12 | La app (HTTP) y los scripts (WebSocket `Client`) usan `@neondatabase/serverless`; contra PostgreSQL propio en Proxmox necesitan un proxy compatible o un cambio de driver | `lib/db.ts`; `scripts/db-migrate.mjs:4-8`; `package.json:20` | Viabilidad en R3/R4: NO VERIFICADO; cambiar el driver queda fuera de alcance (otra spec) |

Inventario de privilegios que el runtime necesita (derivado del código; se re-verifica con Grep en T1):

| Tabla | SELECT | INSERT | UPDATE | DELETE | Evidencia |
|---|---|---|---|---|---|
| `app_users` | Sí | Sí | Sí | Sí | `lib/auth.ts:23-26`, `:42`, `:102`, `:120`; `users.service.ts:383` (insert), `:410`, `:470`, `:531`, `:618`, `:649`, `:715` (update), `:588` (delete); `identitySignals.service.ts:8` |
| `user_profiles` | Sí | Sí (con `on conflict … do update`) | Sí (vía upsert) | No directo; solo por `on delete cascade` desde `app_users` | `profile.service.ts:48-69`, `:76-77`; `db/migrations/0002_user_profiles.sql` |
| `user_profile_custom_fields` | Sí | Sí | Sí | Sí | `profile.service.ts:109`, `:150`, `:170`, `:185-186`, `:211` |
| `schema_migrations` | No | No | No | No | BD6 |
| Contadores de rate limiting (condicional) | Según el diseño | Según el diseño | Según el diseño | Según el diseño | Solo si `template-v0-rate-limiting` elige un almacén en PostgreSQL; hoy no existe |
| Tabla de auditoría (condicional) | No (salvo decisión) | Sí | No | No | Solo si `template-v0-audit-logs-secrets-deps` elige la opción C (solo anexar); hoy no existe |
| Secuencias | No aplica (claves `uuid` con `gen_random_uuid()`) | | | | `0001_app_users.sql:2`, `0004_user_profile_custom_fields.sql` |

## Modelo de roles PostgreSQL genérico (decisión pendiente, Q1 y Q4)

Válido para cualquier PostgreSQL (Neon en la demo y R1–R2; PostgreSQL propio en Proxmox para R3/R4).

| Rol | Variable | Quién la usa | Privilegios |
|---|---|---|---|
| `app_migrator` | `DATABASE_URL_UNPOOLED` | `npm run db:migrate`; `npm run db:grant-superadmin` (Q4) | Dueño (owner) de las tablas; DDL; `schema_migrations` |
| `app_runtime` | `DATABASE_URL` | La app (`lib/db.ts`) | DML sobre las tablas del inventario; nada más |

- Roles de inicio de sesión distintos por URL (`CREATE ROLE … LOGIN` lo ejecuta el operador fuera del repo); `GRANT` y `REVOKE` en la migración; `ALTER DEFAULT PRIVILEGES` del rol que crea los objetos para las tablas futuras; `REVOKE` de `CREATE` sobre el esquema para `app_runtime`.
- Un juego de roles y contraseñas por entorno (desarrollo, UAT, producción; RN-11), guardadas en Bitwarden y en las variables de Dokploy (RN-12).
- RLS, si se decide, se monta sobre este modelo (`ENABLE ROW LEVEL SECURITY` y `POLICY` por tabla) y se especifica en otra spec.

## Específico de Neon (demo del template y derivados R1–R2)

Hipótesis a verificar contra la documentación vigente antes de la Fase 2 (no consultada por este agente, RN-08): (H1) el rol por defecto es el dueño de la base y es el que traen ambas URL; (H2) los roles adicionales se crean por consola, API o SQL y no son superusuarios; (H3) la conexión pooled funciona en modo transacción, por lo que `SET ROLE` por sesión no es fiable y conviene un rol de inicio de sesión distinto por URL; (H4) `ALTER DEFAULT PRIVILEGES` aplica al rol que crea los objetos; (H5) en bases existentes con tablas de otro dueño, cambiar el dueño es una operación aparte y con riesgo (Q6). H4 y H5 son comportamiento genérico de PostgreSQL y se verifican también en la documentación de PostgreSQL.

## PostgreSQL propio en Proxmox (derivados R3/R4)

- Roles creados por SQL por el Tech Lead en UAT y producción (RN-10), con contraseñas en Bitwarden y Dokploy (RN-12).
- Respaldo diario con `pg_dump` antes del respaldo de la máquina virtual y restauración probada mensual (`standards/04`); RN-09 antes de aplicar privilegios.
- Conectividad del driver actual (BD12): NO VERIFICADO; si exige cambio de driver, va en otra spec.

## Evaluación de RLS (decisión pendiente, Q2)

| Alternativa | Qué implica | Beneficio | Coste y riesgo |
|---|---|---|---|
| A. Cubrir el riesgo con una excepción §8 | Mantener autorización en la app más mínimo privilegio, consultas parametrizadas y pruebas IDOR | Sin cambios de arquitectura | Un fallo de la capa de aplicación (IDOR, inyección) no tiene red de seguridad en BD |
| B. RLS completo | Políticas por tabla y contexto del actor por petición | Defensa en profundidad | El cliente `neon()` HTTP no mantiene sesión: el contexto exige `sql.transaction([...])` con `set_config(..., true)` en cada acceso (el método existe en `@neondatabase/serverless`, `index.d.ts:521`; uso no verificado); la matriz D37 de `userPermissions` se duplicaría en SQL (dos fuentes de verdad); las políticas solo se prueban con PostgreSQL real, que hoy no existe (BD10); refactor de todos los servicios |
| C. RLS parcial solo en `user_profiles` y `user_profile_custom_fields` | Políticas por `user_id` del actor | Cubre los datos más privados | Mismos costes de contexto; `app_users` queda sin red por ser administrable por otros |

Sugerencia del agente (no vinculante): A ahora, con el mínimo privilegio de Fase 2 como compensación, y condiciones de revisión escritas en la excepción (derivado multi-tenant, tablas nuevas con datos sensibles, aparición de base de pruebas real). Si el Tech Lead elige B o C, se redacta una spec propia con PostgreSQL real de pruebas como prerrequisito; esta spec no la implementa.

## Fallos, seguridad y recuperación

| Fallo o amenaza | Detección | Respuesta | Recuperación |
|---|---|---|---|
| El `REVOKE` rompe una operación de la app | Prueba positiva en base desechable (AC-11); `npx vitest run` no lo detecta (mocks) | No se aplica en bases reales hasta pasar P5 | Down documentado (AC-17); `GRANT` de vuelta |
| La migración de privilegios daña una base con datos | AC-19 (respaldo previo verificado) | No se aplica sin respaldo (RN-09, B5) | Restaurar el respaldo |
| Se usa la URL del migrador en runtime | `current_user` vía `checkDatabaseConnection()` (BD11) | Rechazar en revisión de variables | Corregir las variables del entorno del derivado |
| Una prueba apunta a una base compartida | Guardia del verificador (AC-14); revisión | BLOQUEADO; no ejecutar | Si se expuso una credencial: issue `incidente` (S11) y rotación por una persona |
| Migración con roles inexistentes | AC-13 | Comportamiento definido en Q4, nunca silencioso | Crear los roles y reaplicar |
| Credenciales en evidencia o diff | AC-15 | Retirar; issue `incidente` (S11) y rotación | Reescribir la evidencia |
| Declarar PASS sin base desechable | Reviewer (RN-06) | BLOQUEADO | NO EJECUTADO con motivo |

## Criterios de aceptación

### Fase 1

- [ ] AC-01 (RN-01, RN-06) Dado `docs/security/neon-privileges-decision.md`, cuando se reproduce la búsqueda de sentencias SQL de runtime (comando registrado en el documento), entonces el inventario de privilegios por tabla y verbo coincide con ella y cada celda cita ruta:línea, e incluye como filas condicionales los contadores de rate limiting y la tabla de auditoría (opción C). Negativo: una tabla o verbo usado por el código y ausente del inventario es FAIL.
- [ ] AC-02 (RN-01, RN-03, RN-08) Dado el documento, entonces define los roles `app_migrator` y `app_runtime` como modelo PostgreSQL genérico, separa en secciones distintas lo específico de Neon (demo, R1–R2) y lo de PostgreSQL propio en Proxmox (R3/R4), indica qué URL usa cada script y la app, y presenta el fallback BD2 como decisión del Tech Lead (Q3) con sus consecuencias en derivados con una sola URL.
- [ ] AC-03 (RN-02, RN-07, RN-12, negativo) Dado el documento y la plantilla de evidencia, entonces no contienen contraseñas, hosts reales, cadenas de conexión reales ni correos reales; solo marcadores como los de `.env.example`; las contraseñas se remiten a Bitwarden y a las variables de Dokploy.
- [ ] AC-04 (RN-05) Dado la sección de RLS, entonces compara al menos las alternativas A, B y C con coste y beneficio, incluye la duplicación de la matriz D37 y la limitación del cliente HTTP, y contiene la decisión del Tech Lead como casillas sin preseleccionar («implementar en spec aparte», «excepción §8», «parcial»). Negativo: no se declara RLS innecesaria sin esa decisión escrita.
- [ ] AC-05 (RN-08) Dado el documento, entonces cada afirmación sobre Neon (H1 a H5) cita documentación vigente con URL y fecha o figura NO VERIFICADO.
- [ ] AC-06 (RN-04) Dado el procedimiento de base desechable, entonces define al menos un mecanismo (PostgreSQL local con proxy WebSocket compatible con el driver, rama desechable propia del derivado en Neon, o ninguno), prohíbe bases compartidas y lista las pruebas negativas de Fase 2; sin mecanismo, todas figuran NO EJECUTADO.
- [ ] AC-07 (BD9) Dado el documento, entonces lista las cuatro composiciones con `sql.unsafe`, el origen de cada valor (enum validado o constante) y la prueba negativa pendiente (clave de orden fuera del enum).
- [ ] AC-08 (RN-06) Dado `docs/evidence/template-v0-neon-privileges-rls.md`, entonces todas las pruebas figuran NO EJECUTADO con su comando; ninguna en PASS sin comando, entorno, fecha y salida.
- [ ] AC-09 (alcance, negativo) Dado el diff de la fase, entonces solo toca los dos documentos del plan; no hay migraciones, scripts, `.env*`, `lib/db.ts`, `package.json`, `.github/` ni `.claude/`.

### Fase 2 (esquema; solo si Q1 decide implementar y con R fijada; se concreta al abrir la fase)

- [ ] AC-10 (RN-01, RN-02) Dado una base desechable con los dos roles creados por el operador, cuando se aplica `npm run db:migrate` con la URL del migrador, entonces imprime `OK 0006_…` y una segunda ejecución `SKIP`; la migración no contiene `CREATE ROLE`, contraseñas ni `ALTER … OWNER`.
- [ ] AC-11 (RN-01) Dado la URL del runtime, cuando se ejecutan las operaciones representativas de la app (select, insert, update y delete sobre las tres tablas y el borrado en cascada desde `app_users`), entonces funcionan.
- [ ] AC-12 (RN-01, negativo) Dado la URL del runtime, cuando se intenta `create table`, `alter table app_users`, `drop table app_users`, `truncate app_users`, `select` y `insert` sobre `schema_migrations`, entonces cada intento falla con SQLSTATE `42501` y no deja efectos (cada intento dentro de una transacción con rollback).
- [ ] AC-13 (RN-02) Dado una base sin los roles, cuando se aplica la migración, entonces el comportamiento es el decidido en Q4 y nunca silencioso.
- [ ] AC-14 (RN-04, negativo) Dado el verificador, cuando se ejecuta sin `DISPOSABLE_DB_CONFIRM` igual al host de la URL o con el host de una base no confirmada, entonces se niega y sale con código distinto de cero antes de conectar (prueba unitaria de la guardia).
- [ ] AC-15 (RN-07, negativo) Dado el diff y la evidencia, cuando se busca `postgres(ql)?://[^:@\s]+:[^@\s]+@`, entonces solo aparecen los marcadores de `.env.example`.
- [ ] AC-16 (RN-03) Dado `db-migrate.mjs` sin `DATABASE_URL_UNPOOLED`, entonces se comporta según Q3 (rechazo o aviso explícito) con prueba.
- [ ] AC-17 (recuperación) Dado el down documentado, cuando se aplica en la base desechable, entonces restaura los privilegios previos y `schema_migrations` queda coherente.
- [ ] AC-18 (regresión) Dado `npx vitest run`, `npm run lint` y `npm run build`, entonces pasan, ejecutados por el reviewer, con comando, fecha y salida en la evidencia.
- [ ] AC-19 (RN-09, S8, B5, negativo) Dado `docs/INSTALACION.md`, entonces exige, antes de aplicar `0006` sobre una base con datos, un respaldo cifrado con `pg_dump` y una restauración probada con comando, fecha y salida registrados; negativo: el procedimiento no permite aplicar `0006` en UAT o producción sin ese registro.
- [ ] AC-20 (RN-10, S7) Dado `docs/INSTALACION.md`, entonces indica que en derivados N3+ o R3+ los roles y la migración en UAT y producción los aplica el Tech Lead después de un PR revisado, y que en desarrollo lo hace el operador del derivado.
- [ ] AC-21 (RN-11, RN-12, RN-13) Dado `docs/INSTALACION.md`, entonces declara entornos de desarrollo, UAT y producción separados con roles propios para N3/N4, la anonimización de datos fuera de producción, las contraseñas en Bitwarden y en las variables de Dokploy, y 2FA en las cuentas del proveedor de base de datos.

## Trazabilidad

| RN | Contrato o tabla | AC | Prueba |
|---|---|---|---|
| RN-01 | Inventario y roles | AC-01, AC-02, AC-11, AC-12 | Base desechable (P4, P5) |
| RN-02 | Migración | AC-03, AC-10, AC-13 | Revisión; base desechable |
| RN-03 | URLs y fallback | AC-02, AC-16 | Prueba del script |
| RN-04 | Base desechable | AC-06, AC-14 | Unit de la guardia |
| RN-05 | Evaluación RLS | AC-04 | Revisión del reviewer |
| RN-06 | Evidencia | AC-01, AC-08 | Revisión del reviewer |
| RN-07 | Privacidad | AC-03, AC-15 | Búsqueda en el diff |
| RN-08 | Neon | AC-02, AC-05 | Revisión del reviewer |
| RN-09 | Respaldo previo | AC-19 | Revisión; evidencia de restauración de una persona |
| RN-10 | Operador en UAT y producción | AC-20 | Revisión del reviewer |
| RN-11, RN-12, RN-13 | Entornos, secretos y 2FA | AC-03, AC-21 | Revisión del reviewer |

## Matriz de pruebas

Estados permitidos: NO EJECUTADO, PASS, FAIL. Equivalencia con estados de evidencia (`GOVERNANCE.md` §9, «Resultados de prueba»): PASS con comando, fecha y salida = CONFIRMADO; PASS sin alguno de esos datos = REPORTADO; FAIL = hallazgo CONFIRMADO; NO EJECUTADO = NO VERIFICADO.

| ID | Qué verifica | Comando o procedimiento | Entorno | Estado | Evidencia |
|---|---|---|---|---|---|
| P1 | Reproducción del inventario de SQL (AC-01) | Búsqueda con Grep de `insert into`, `update`, `delete from`, `select` sobre `lib/`, `modules/`, `app/` | Local | NO EJECUTADO | La del AS-IS se hizo al redactar; debe repetirse en T1 |
| P2 | Línea base unit de servicios y acciones | `npx vitest run modules/users modules/account lib/auth.test.ts` | Local | NO EJECUTADO | Los mocks no prueban privilegios |
| P3 | Guardia del verificador (AC-14) | `npx vitest run scripts` (nombre propuesto) | Local, Fase 2 | NO EJECUTADO | — |
| P4 | Migración `0006` y re-ejecución (AC-10, AC-13) | `npm run db:migrate` dos veces | Base desechable, por una persona | NO EJECUTADO | Sin base desechable disponible |
| P5 | Operaciones positivas y negativas con la URL del runtime (AC-11, AC-12) | Verificador de privilegios | Base desechable, por una persona | NO EJECUTADO | — |
| P6 | Down y restauración (AC-17) | Down manual documentado | Base desechable, por una persona | NO EJECUTADO | — |
| P7 | Prueba negativa de `sort` fuera del enum (AC-07) | `npx vitest run modules/users/schemas/users.schema.test.ts` | Local | NO EJECUTADO | No se afirma que exista hoy |
| P8 | Lint, build, CI | `npm run lint`; `npm run build`; CI | Local y GitHub | NO EJECUTADO | El CI no tiene base de datos (RN-06) |
| P9 | Respaldo y restauración previos a `0006` sobre una base con datos (AC-19) | `pg_dump` cifrado y restauración en una base aparte | UAT o producción del derivado, por el Tech Lead | NO EJECUTADO | Fuera del template; lo ejecuta cada derivado |

## Riesgos

- Aplicar privilegios sin base desechable es el riesgo principal: por eso Fase 2 no se cierra sin P4 y P5.
- Aplicar `0006` sobre una base con datos sin respaldo verificado es B5 en N3–N4 o R3–R4: RN-09.
- Los derivados con datos y tablas propiedad del rol por defecto no se migran de forma automática (Q6).
- El driver de Neon puede no servir contra PostgreSQL propio sin un proxy (BD12): un derivado R3/R4 puede necesitar una spec de cambio de driver antes de aplicar esta Fase 2.
- RLS mal calibrada rompe la app de forma silenciosa si el contexto del actor no llega a la consulta.

## Rutas sensibles por fase

Esta sección no la lee el hook. Fase 1 solo escribe documentos, por lo que `## Archivos sensibles` se omite. Al abrir la Fase 2 se mueven las rutas a esa sección.

| Fase | Archivo | Cambio |
|---|---|---|
| 2 | `db/migrations/0006_runtime_privileges.sql` | `GRANT` y `REVOKE` idempotentes y reversibles, sin roles ni contraseñas |
| 2 | `scripts/db-migrate.mjs` | Tratamiento del fallback (Q3) |
| 2 | `scripts/db-grant-superadmin.mjs` | Solo si Q4 cambia su rol |
| 2 | `scripts/db-verify-privileges.mjs` | Nuevo; guardia de base desechable |
| 2 | `docs/INSTALACION.md` | Pasos de roles, respaldo previo, operador, entornos, secretos y 2FA para derivados (no sensible) |

## Plan de tareas

### Fase 1
- [ ] T1 — Documento de decisión: inventario reproducible (con filas condicionales), modelo de roles PostgreSQL genérico, secciones de Neon (demo) y de PostgreSQL propio (R3/R4), evaluación de RLS con casillas del Tech Lead, hipótesis de Neon con fuentes, procedimiento de base desechable, entornos y respaldo exigidos, composiciones con `sql.unsafe` · archivos: `docs/security/neon-privileges-decision.md` · depende de: — · secuencial
- [ ] T2 — Plantilla de evidencia con todas las pruebas en NO EJECUTADO · archivos: `docs/evidence/template-v0-neon-privileges-rls.md` · depende de: — · paralelo (archivos disjuntos de T1)

Fase 1: 2 tareas, 2 archivos, una rama y un PR (`docs/e2-07-f1-privilegios-rls-decision`). Sin cambios de código ni de base de datos.

### Fase 2 (esquema, a concretar al abrir la fase; BLOQUEADA hasta fijar R)
- [ ] T3 — Migración de privilegios con down documentado · archivos: `db/migrations/0006_runtime_privileges.sql` · depende de: Fase 1 integrada, Q1 y clasificación R fijada · secuencial (base)
- [ ] T4 — Endurecer `db-migrate.mjs` según Q3 y añadir el verificador con su guardia y prueba · archivos: `scripts/db-migrate.mjs`, `scripts/db-verify-privileges.mjs`, `scripts/db-verify-privileges.test.mjs` · depende de: T3 · secuencial
- [ ] T5 — Documentación para derivados (roles, respaldo previo, operador, entornos, secretos, 2FA) y evidencia ejecutada por una persona en base desechable · archivos: `docs/INSTALACION.md`, `docs/evidence/template-v0-neon-privileges-rls.md` · depende de: T4 · secuencial

Fase 2: una rama y un PR (`security/e2-07-f2-minimo-privilegio`).

## Comandos exactos del usuario

Los escribe y ejecuta solo una persona, en su sesión y su terminal. Ningún agente los ejecuta ni los envía.

1. Aprobación funcional de la fase actual, en el chat (el usuario):

```
apruebo docs/specs/template-v0-neon-privileges-rls.md
```

2. Firma externa, en Git Bash (no PowerShell), desde la raíz del repo:

```bash
s=$(mktemp) && echo {} | node.exe .claude/hooks/spec-approval.mjs statement docs/specs/template-v0-neon-privileges-rls.md > "$s" && test -s "$s" && cat "$s" && ssh-keygen -Y sign -f ~/.ssh/spec_approval -n spec-approval "$s" && ssh-keygen -Y verify -f ~/.claude/spec-allowed-signers -I approver -n spec-approval -s "$s.sig" < "$s" && mv "$s.sig" docs/specs/template-v0-neon-privileges-rls.md.sig && echo "Firma verificada: docs/specs/template-v0-neon-privileges-rls.md.sig" || echo "ERROR: firma no creada; docs/specs/template-v0-neon-privileges-rls.md.sig sin cambios" >&2; rm -f "$s" "$s.sig"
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
git switch -c docs/e2-07-f1-privilegios-rls-decision
```

4. Commit, push y PR tras el trabajo del developer y el veredicto del agente reviewer. El cuerpo del PR tiene 3 secciones: qué cambia · cómo se probó · riesgos o pendientes. El merge lo hace una persona después de la aprobación del reviewer humano:

```bash
git add docs/security/neon-privileges-decision.md docs/evidence/template-v0-neon-privileges-rls.md
git commit -m "docs(security): decision de minimo privilegio y RLS"
git push -u origin docs/e2-07-f1-privilegios-rls-decision
gh pr create --base main --title "[E2-07] Fase 1: decisión de mínimo privilegio y RLS" --body-file <ruta-al-cuerpo-del-pr>
```

5. Pruebas de Fase 2, solo sobre una base desechable que el operador confirme; nunca sobre una base compartida, de UAT ni de producción (el valor de `DISPOSABLE_DB_CONFIRM` es el host de esa base):

```bash
DISPOSABLE_DB_CONFIRM=<host-de-la-base-desechable> DATABASE_URL=<url-del-rol-runtime> node scripts/db-verify-privileges.mjs
```

6. Aplicación en UAT o producción de un derivado N3+/R3+ (fuera de esta spec): solo el Tech Lead, tras PR revisado y con respaldo verificado (RN-09, RN-10).
7. `autorizo gobierno docs/specs/template-v0-neon-privileges-rls.md` y `.gov.sig`: no se necesitan (sin rutas de gobierno).
8. Para la Fase 2: cambiar `Fase actual` (agente `spec`, en borrador) y repetir los pasos 1 a 4 con la rama de la fase.

## Preguntas abiertas

- Q1. (Tech Lead) Mínimo privilegio: ¿se implementa (Fase 2) o se cubre el estado actual con una excepción §8 para la release?
- Q2. (Tech Lead) RLS: ¿se implementa en spec aparte, se cubre con una excepción §8 o se hace parcial? Si es excepción, ¿con qué vencimiento y condición de revisión?
- Q3. (Tech Lead) Fallback `DATABASE_URL_UNPOOLED || DATABASE_URL`: ¿se elimina (rompe derivados con una sola URL) o se mantiene con aviso explícito?
- Q4. (Tech Lead) Nombres de roles, quién los crea en desarrollo, qué rol usa `db:grant-superadmin` y si la migración falla o avisa cuando los roles no existen.
- Q5. ¿Qué mecanismo de base desechable se usa (PostgreSQL local con proxy WebSocket compatible, rama desechable propia del derivado en Neon, o ninguno)? Sin mecanismo, P4 a P6 quedan NO EJECUTADO.
- Q6. (Tech Lead) Derivados con datos existentes: ¿política para cambiar el dueño de las tablas, o solo `GRANT` sobre las actuales?
- Q7. Reviewer humano: ¿quién aprueba los PR de esta spec (distinto del autor, U3)? RESUELTA 2026-12-10: Ronald, de forma excepcional bajo EXC-005 (#13 de `mentec-governance`).
- Q8. Clasificación R del template (E0-06, D7): mientras no se fije, la Fase 2 queda bloqueada.

## Condiciones de aceptación de release (para este tema)

1. Decisión escrita del Tech Lead sobre Q1 y Q2.
2. Si se implementa mínimo privilegio: AC-10 a AC-21 en PASS con ejecución real en base desechable; si no, excepción §8 con vencimiento.
3. Inventario de privilegios reproducible y sin huecos (AC-01).
4. Ninguna credencial, host real ni dato real en repo ni evidencia (AC-03, AC-15).
5. AC-21 de `sync-3-webhooks` tratado en su propia spec (esta no lo marca).
6. Ninguna prueba en PASS por razonamiento o por CI.

## Definition of Done

Por fase: AC de la fase con evidencia (comando, fecha y salida) en el veredicto del agente reviewer; lo no ejecutado figura como NO EJECUTADO con su motivo; PR con título `[E2-07] …` y las 3 secciones, y aprobado por un reviewer humano distinto del autor (U3, B3; quién: Q7). Fase 1: diff limitado a los dos documentos. Fase 2: diff limitado a los archivos de su plan, sin aplicar migraciones a una base real (en UAT y producción N3+/R3+, solo el Tech Lead tras PR revisado y respaldo verificado). «UAT no aplicable» solo si el PR no cambia comportamiento observable ni permisos de la aplicación; ante duda, el gate funcional es obligatorio.
