import './stimulus_bootstrap.js';
/*
 * Welcome to your app's main JavaScript file!
 *
 * This file will be included onto the page via the importmap() Twig function,
 * which should already be in your base.html.twig.
 */
// La feuille de style n'est PAS importée ici : AssetMapper remplace un import CSS par un module
// vide `data:application/javascript,`, que la CSP (script-src sans `data:`) bloque — et avec lui
// tout le graphe de modules. Elle est liée directement dans base.html.twig (revue 2026-12 M5).

console.log('This log comes from assets/app.js - welcome to AssetMapper! 🎉');
