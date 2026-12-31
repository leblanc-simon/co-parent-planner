import { ApiController } from '../api_base.js';

/*
 * Éditeur de planning de vacances (spec planning-vacances §8.2).
 *
 * Le formulaire est un `GET` rechargé dans son `<turbo-frame>` : le serveur recalcule la frise, le
 * décompte et les écarts à chaque geste. Ce contrôleur n'ajoute que du confort — soumission dès
 * qu'un champ change, glisser d'une limite sur la frise — et l'application du planning, qui passe
 * par l'API comme toute mutation du front web. Ses libellés lui arrivent traduits (`data-`).
 */
const DAY_MS = 86_400_000;

export default class extends ApiController {
    static targets = ['form', 'bar', 'date', 'note'];
    static values = {
        ruleUrl: String,
        doneUrl: String,
        start: String,
        total: Number,
        plan: Object,
        confirm: String,
        applied: String,
        versionsUrl: String,
        acceptUrl: String,
        closeUrl: String,
        sent: String,
        acceptConfirm: String,
        accepted: String,
        closeConfirm: String,
        closed: String,
    };

    refresh() {
        this.formTarget.requestSubmit();
    }

    apply(event) {
        if (!window.confirm(this.confirmValue)) return;
        this._send('PUT', this.ruleUrlValue, { kind: 'planned', params: this.planValue }, {
            event,
            notice: this.appliedValue,
        });
    }

    /*
     * Proposition à l'autre parent : le planning affiché part tel quel, avec un mot facultatif.
     * Rien n'est appliqué — seule l'acceptation de l'autre parent le fera. L'envoi est rejouable
     * sans doublon (`Idempotency-Key`).
     */
    propose(event) {
        this._send('POST', this.versionsUrlValue, {
            plan: this.planValue,
            note: this.hasNoteTarget ? this.noteTarget.value : null,
        }, { event, notice: this.sentValue, idempotent: true });
    }

    // Le numéro dit quelle version on a sous les yeux : si une plus récente existe, le serveur refuse.
    accept(event) {
        if (!window.confirm(this.acceptConfirmValue)) return;
        this._send('POST', this.acceptUrlValue, { number: Number(event.currentTarget.dataset.number) }, {
            event,
            notice: this.acceptedValue,
        });
    }

    close(event) {
        if (!window.confirm(this.closeConfirmValue)) return;
        this._send('POST', this.closeUrlValue, null, { event, notice: this.closedValue });
    }

    // Après application ou envoi, on quitte l'éditeur pour la page de la période.
    _onSuccess() {
        window.location.assign(this.doneUrlValue);
    }

    /*
     * Glisser une limite déplace le passage correspondant : la poignée `i` suit le champ date `i`.
     * Le champ reste la source de vérité — on y écrit la nouvelle date, puis le serveur redessine.
     */
    dragStart(event) {
        const handle = event.currentTarget;
        const index = Number(handle.dataset.index);
        const input = this.dateTargets[index];
        if (!input || input.readOnly || !this.totalValue) return;

        event.preventDefault();
        handle.setPointerCapture(event.pointerId);
        const rect = this.barTarget.getBoundingClientRect();
        // Un passage ne dépasse ni ses voisins, ni l'avant-dernier jour de la période.
        const previous = this.dateTargets[index - 1];
        const next = this.dateTargets[index + 1];
        const min = previous ? this._offset(previous.value) + 1 : 0;
        const max = next ? this._offset(next.value) - 1 : this.totalValue - 2;
        let offset = this._offset(input.value);

        const move = (e) => {
            const days = Math.round(((e.clientX - rect.left) / rect.width) * this.totalValue);
            offset = Math.min(max, Math.max(min, days - 1));
            handle.style.left = `${((offset + 1) / this.totalValue) * 100}%`;
        };
        const up = () => {
            handle.removeEventListener('pointermove', move);
            handle.removeEventListener('pointerup', up);
            handle.removeEventListener('pointercancel', up);
            const date = this._date(offset);
            if (date !== input.value) {
                input.value = date;
                this.refresh();
            }
        };
        handle.addEventListener('pointermove', move);
        handle.addEventListener('pointerup', up);
        handle.addEventListener('pointercancel', up);
    }

    // Rang du jour dans la période (0 = premier jour), en jours calendaires.
    _offset(ymd) {
        return Math.round((Date.parse(`${ymd}T00:00:00Z`) - Date.parse(`${this.startValue}T00:00:00Z`)) / DAY_MS);
    }

    _date(offset) {
        return new Date(Date.parse(`${this.startValue}T00:00:00Z`) + offset * DAY_MS).toISOString().slice(0, 10);
    }
}
