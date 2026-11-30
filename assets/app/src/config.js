// Configuración de la app: constantes y lectura del entorno del Worker.
// Lo usan index.js y los controladores para obtener valores como el nombre.
// Depende de los bindings definidos en wrangler.jsonc (DB) y las vars de entorno.

/**
 * Bindings disponibles en el entorno del Worker.
 * @typedef {object} Bindings
 * @property {D1Database} DB - Base de datos D1 de la app.
 * @property {string} [tenant] - Identificador del tenant actual.
 */

/**
 * Devuelve la configuración de la app a partir del entorno.
 * @param {Bindings} env - Entorno del Worker (bindings y variables).
 * @returns {{ appName: string }} Constantes de la app.
 */
export function getConfig(env) {
  return {
    appName: env?.APP_NAME ?? "<nombre>",
  };
}
