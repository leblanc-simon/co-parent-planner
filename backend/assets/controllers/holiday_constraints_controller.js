import { ApiController } from '../api_base.js';

/*
 * Contraintes d'une période de vacances (spec planning-vacances §2.4) : ajout et retrait par l'API.
 * La page est rechargée telle quelle après coup — l'URL porte la saisie de l'éditeur, qui n'est
 * donc pas perdue. Les libellés arrivent traduits par des attributs `data-`.
 */
export default class extends ApiController {
    static values = {
        createUrl: String,
        removeConfirm: String,
        added: String,
        removed: String,
    };

    add(event) {
        event.preventDefault();
        const form = event.currentTarget;
        const field = (name) => form.querySelector(`[name="${name}"]`);
        this._send('POST', this.createUrlValue, {
            label: field('label').value,
            kind: field('kind').value,
            childId: field('childId').value || null,
            startDate: field('startDate').value,
            endDate: field('endDate').value,
            needsCustody: field('needsCustody').checked,
        }, { event, notice: this.addedValue });
    }

    remove(event) {
        if (!window.confirm(this.removeConfirmValue)) return;
        this._send('DELETE', `/api/holiday-constraints/${event.currentTarget.dataset.id}`, null, {
            event,
            notice: this.removedValue,
        });
    }
}
