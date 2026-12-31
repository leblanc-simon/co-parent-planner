import { ApiController } from '../api_base.js';
import { t } from '../i18n.js';

/*
 * Mutations de l'écran Enfants (Lot 2) via l'API REST, scopées X-Family-Id. Le serveur reste
 * l'autorité (Voters). Succès → rechargement (l'état canonique, et les notes live Mercure, suivent).
 */
export default class extends ApiController {
    static targets = ['infoRows'];

    createChild(event) {
        event.preventDefault();
        const form = event.currentTarget;
        const body = {
            firstName: form.querySelector('[name="firstName"]').value,
        };
        const birth = form.querySelector('[name="birthDate"]').value;
        if (birth) body.birthDate = birth;
        this._send('POST', `/api/families/${this.familyIdValue}/children`, body, {
            event,
            notice: t('children.created'),
            idempotent: true,
        });
    }

    updateChild(event) {
        event.preventDefault();
        const form = event.currentTarget;
        const id = form.dataset.childId;
        const labels = [...form.querySelectorAll('[name="info_label[]"]')].map((i) => i.value);
        const values = [...form.querySelectorAll('[name="info_value[]"]')].map((i) => i.value);
        const info = labels.map((label, i) => ({ label, value: values[i] || '' })).filter((r) => r.label || r.value);
        const body = {
            firstName: form.querySelector('[name="firstName"]').value,
            color: form.querySelector('[name="color"]').value,
            birthDate: form.querySelector('[name="birthDate"]').value || null,
            schoolLabel: form.querySelector('[name="schoolLabel"]').value,
            info,
        };
        this._send('PATCH', `/api/children/${id}`, body, { event, notice: t('children.saved') });
    }

    addInfoRow(event) {
        event.preventDefault();
        const row = document.createElement('div');
        row.className = 'info-row';
        // Construit par le DOM, pas par `innerHTML` : un libellé traduit ne peut pas casser l'attribut.
        [['info_label[]', 'info_label_placeholder', 'info_label_aria'], ['info_value[]', 'info_value_placeholder', 'info_value_aria']].forEach(([name, placeholder, label]) => {
            const input = document.createElement('input');
            input.name = name;
            input.placeholder = t(`children.${placeholder}`);
            input.setAttribute('aria-label', t(`children.${label}`));
            row.appendChild(input);
        });
        this.infoRowsTarget.appendChild(row);
    }

    deleteChild(event) {
        if (!window.confirm(t('children.confirm_delete'))) return;
        this._send('DELETE', `/api/children/${event.currentTarget.dataset.childId}`, null, {
            event,
            notice: t('children.deleted'),
        });
    }

    addNote(event) {
        event.preventDefault();
        const form = event.currentTarget;
        const text = form.querySelector('[name="text"]').value;
        this._send('POST', `/api/children/${form.dataset.childId}/notes`, { text }, {
            event,
            notice: t('children.note_posted'),
            idempotent: true,
        });
    }

    /** La suppression revient à la liste ; une création/édition recharge en ciblant l'enfant concerné. */
    _onSuccess(data, method, url) {
        if ('DELETE' === method && url.includes('/children/')) {
            window.location.assign('/children');
            return;
        }
        const childId = data.id || data.childId;
        const targetsChild = childId && url.includes('/children') && !url.includes('/notes');
        window.location.assign(targetsChild ? `/children?child=${childId}` : window.location.href);
    }
}
