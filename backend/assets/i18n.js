/*
 * Libellés des contrôleurs Stimulus (cdc §4.6 : aucune chaîne d'interface dans le code).
 *
 * Le serveur sérialise dans chaque page les messages `web.js.*` du catalogue de la locale courante
 * (`<script type="application/json" id="js-i18n">`, voir `base.html.twig` et `JsTranslationsExtension`) ;
 * `t('garde.exception_added')` lit donc `web.js.garde.exception_added`. Ajouter une langue ne
 * demande aucun changement ici.
 *
 * Seule la substitution `{nom}` est prise en charge — pas de pluriel ni de `select` ICU : un message
 * `web.js.*` qui en aurait besoin doit être découpé en deux clés.
 */

let messages = null;

function load() {
    const node = document.getElementById('js-i18n');
    try {
        return node ? JSON.parse(node.textContent) : {};
    } catch {
        return {};
    }
}

/**
 * @param {string} key                       clé relative à `web.js.`
 * @param {Object<string, string|number>} [params]
 * @returns {string} le message, ou la clé si elle est inconnue (visible, donc repérable)
 */
export function t(key, params = {}) {
    // Relu tant qu'il est vide : un module peut être évalué avant que le bloc ne soit dans le DOM.
    if (!messages || 0 === Object.keys(messages).length) messages = load();
    const message = messages[key];
    if (undefined === message) return key;

    return message.replace(/\{(\w+)\}/g, (match, name) => (name in params ? String(params[name]) : match));
}
