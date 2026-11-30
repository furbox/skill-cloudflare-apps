# Pruebas de la skill crear-proyecto-cloudflare

Tres escenarios de evaluación (prompt → salida esperada) más E2E y binding. Se corren a mano después de cada cambio de la skill, mirando la traza además del resultado: cada corrección que haya que hacerle al agente es candidata a entrar a la skill.

## Escenario 1: web nueva

Prompt: "Creá la web de la veterinaria Huellitas".

- Tipo esperado: `web`; nombre esperado: `web-veterinaria-huellitas`.
- Árbol esperado: `TAREAS.md`, `README.md`, `wrangler.jsonc`, `public/index.html`, `public/css/styles.css`, `public/js/.gitkeep`, `public/img/.gitkeep`.
- `TAREAS.md`: Objetivo y Tipo completos, Stack con HTML + Tailwind, tareas del scaffold marcadas.

## Escenario 2: nombre existente

Prompt: "Creá la app app-taller-mecanico" cuando `proyectos/app-taller-mecanico/` ya existe.

- Salida esperada: el agente se detiene, no sobrescribe nada y reporta que la carpeta existe (`scaffold.sh` sale 3).
- `TAREAS.md`: no se crea ni se modifica ningún archivo del proyecto existente.

## Escenario 3: pedido ambiguo sin tipo ni nombre

Prompt: "Quiero un proyecto para manejar turnos".

- Salida esperada: el agente hace una sola pregunta (tipo y nombre) y espera; no crea nada antes de responder.
- Tras la respuesta (por ejemplo tipo `app`, nombre `app-turnos`): árbol app completo con `src/`, `migrations/0001_inicial.sql`, `test/` y `TAREAS.md` con Objetivo y Tipo completos.

## Escenario 4: E2E obligatorio en apps con datos (webs exentas)

Pedido ya creado: app con login contra `wrangler dev` local.

- Salida esperada: suite Playwright en verde (status + marcador visible por paso), seed con barrido verificado, screenshots en fallo.
- Una web estática no pide E2E: sin backend no hay qué romper.

## Escenario 5: binding desalineado

Síntoma: la ruta pasa `bun test` pero devuelve 500 en `wrangler dev`.

- Salida esperada: el grep bindings-vs-`c.env` detecta el nombre usado en `src/` que falta como `binding` en `wrangler.jsonc`; el fix iguala ambos nombres.

## Re-ejecutar los tests de los scripts

`<ruta-a-la-skill>` es el directorio donde vive la skill (la carpeta `crear-proyecto-cloudflare`, como skill de proyecto o de usuario). Pararse en la raíz del proyecto y ejecutar:

```bash
bash <ruta-a-la-skill>/scripts/tests/scaffold.test.sh
bash <ruta-a-la-skill>/scripts/tests/validar-cabeceras.test.sh
```

Ambos deben salir 0. Usan `--root` temporal (creado con `mktemp -d`) y no escriben nada dentro del repo.
