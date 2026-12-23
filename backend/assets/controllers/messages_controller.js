import { ApiController } from '../api_base.js';

/*
 * Écran Messages (refonte messagerie, `specs/refonte-messagerie-2026-12.md` §8.3) : composeur
 * (mot ou sujet), réponse, « Bien noté », « Passer à suivre », et, sur le détail d'un sujet, dates,
 * réglé et réouverture. Mutations par l'API REST (scope X-Family-Id), puis relecture de la page ;
 * le temps réel Mercure rafraîchit les autres membres.
 *
 * Aucun texte n'est écrit ici : les libellés arrivent traduits dans les attributs `data-*-label-value`.
 * Le repli des fils (`<details>`) et l'affichage des champs d'un sujet (`:has()`) se passent de JS.
 */
export default class extends ApiController {
    static targets = ['composer', 'follow', 'promoteDialog', 'promoteId', 'promoteQuote'];
    static values = {
        unreadIds: Array,
        sentLabel: String,
        topicLabel: String,
        repliedLabel: String,
        acknowledgedLabel: String,
        promotedLabel: String,
        doneLabel: String,
        reopenedLabel: String,
        datesLabel: String,
        networkErrorLabel: String,
        genericErrorLabel: String,
    };

    connect() {
        super.connect();
        this.markDisplayedRead();
    }

    /**
     * Marque lus les mots (ou le sujet) affichés et encore non lus.
     *
     * Un POST du navigateur, jamais un effet de bord du GET : un préchargement au survol ferait sinon
     * tomber les marqueurs sans que rien n'ait été lu (X5). Silencieux : marquer lu est la
     * conséquence d'un regard, pas un geste ; un échec ne coûte qu'un « Nouveau » de plus.
     * Le marqueur reste affiché sur la page en cours : c'est elle qui l'annonce.
     */
    async markDisplayedRead() {
        for (const id of this.unreadIdsValue) {
            const url = `/api/exchanges/${id}/read`;
            try {
                let response = await this._fetch('POST', url, {}, null);
                if (401 === response.status && (await this._refreshSession())) {
                    await this._fetch('POST', url, {}, null);
                }
            } catch (e) {
                return;
            }
        }
    }

    // ---- Composeur ----

    /** « Sujet » (colonne À suivre) : le composeur passe en mode sujet, le titre prend le focus. */
    startTopic() {
        if (!this.hasComposerTarget) return;
        if (this.hasFollowTarget) this.followTarget.checked = true;
        this.composerTarget.scrollIntoView({ block: 'center', behavior: 'smooth' });
        this.composerTarget.querySelector('[name="title"]')?.focus({ preventScroll: true });
    }

    compose(event) {
        event.preventDefault();
        const f = event.currentTarget;
        const topic = this._isTopic(f);
        const body = this._val(f, 'body').trim();
        const childId = f.querySelector('[name="childId"]:checked')?.value || null;
        const payload = topic
            ? { nature: 'topic', ...this._topicFields(f), body: body || null, childId }
            : { nature: 'memo', body, childId };
        if (!topic && !body) {
            // Message natif du navigateur, posé seulement pour un mot (un sujet a son titre).
            const text = f.querySelector('[name="body"]');
            text.required = true;
            text.reportValidity();
            text.required = false;
            return;
        }
        if (topic && !payload.title) {
            f.querySelector('[name="title"]')?.focus();
            f.querySelector('[name="title"]')?.reportValidity?.();
            return;
        }
        this._send('POST', `/api/families/${this.familyIdValue}/exchanges`, payload, {
            event,
            notice: topic ? this.topicLabelValue : this.sentLabelValue,
            idempotent: true,
        });
    }

    addOption(event) {
        event.preventDefault();
        const rows = event.currentTarget.closest('fieldset')?.querySelector('.topic-fields__option-rows');
        const first = rows?.querySelector('.topic-fields__option');
        if (!rows || !first) return;
        const row = first.cloneNode(true);
        row.querySelectorAll('input').forEach((input) => {
            input.value = '';
        });
        rows.appendChild(row);
    }

    // ---- Mots ----

    reply(event) {
        event.preventDefault();
        const f = event.currentTarget;
        this._send('POST', `/api/exchanges/${f.dataset.exchangeId}/messages`, { text: this._val(f, 'text') }, {
            event,
            notice: this.repliedLabelValue,
            idempotent: true,
        });
    }

    acknowledge(event) {
        this._send('POST', `/api/exchanges/${event.currentTarget.dataset.exchangeId}/acknowledge`, {}, {
            event,
            notice: this.acknowledgedLabelValue,
        });
    }

    openPromote(event) {
        if (!this.hasPromoteDialogTarget) return;
        const id = event.currentTarget.dataset.exchangeId;
        this.promoteIdTarget.value = id;
        const text = document.querySelector(`#memo-${CSS.escape(id)} .memo-card__text`)?.textContent ?? '';
        if (this.hasPromoteQuoteTarget) this.promoteQuoteTarget.textContent = text;
        this.promoteDialogTarget.showModal();
        this.promoteDialogTarget.querySelector('[name="title"]')?.focus();
    }

    closePromote() {
        if (this.hasPromoteDialogTarget) this.promoteDialogTarget.close();
    }

    promote(event) {
        event.preventDefault();
        const f = event.currentTarget;
        const payload = this._topicFields(f);
        if (!payload.title) {
            f.querySelector('[name="title"]')?.reportValidity?.();
            return;
        }
        this._send('POST', `/api/exchanges/${this.promoteIdTarget.value}/promote`, payload, {
            event,
            notice: this.promotedLabelValue,
        });
    }

    // ---- Sujet (détail) ----

    updateDates(event) {
        event.preventDefault();
        const f = event.currentTarget;
        // `''` efface côté serveur, `null` laisserait inchangé : on renvoie toujours la valeur lue.
        const payload = {};
        ['concernedStart', 'concernedEnd', 'deadline', 'remindOn', 'assigneeMembershipId'].forEach((name) => {
            const el = f.querySelector(`[name="${name}"]`);
            if (el) payload[name] = el.value;
        });
        payload.expectedVersion = Number(f.dataset.version);
        this._send('PATCH', `/api/exchanges/${f.dataset.exchangeId}`, payload, {
            event,
            notice: this.datesLabelValue,
        });
    }

    markDone(event) {
        this._send('PATCH', `/api/exchanges/${event.currentTarget.dataset.exchangeId}`, { status: 'done' }, {
            event,
            notice: this.doneLabelValue,
        });
    }

    reopen(event) {
        this._send('PATCH', `/api/exchanges/${event.currentTarget.dataset.exchangeId}`, { status: 'open' }, {
            event,
            notice: this.reopenedLabelValue,
        });
    }

    // ---- Outils ----

    _isTopic(form) {
        const follow = form.querySelector('[name="follow"]');
        if (!follow) return false;

        return 'checkbox' === follow.type ? follow.checked : '1' === follow.value;
    }

    /** Champs d'un sujet (composeur ou boîte de promotion) ; les vides ne sont pas envoyés. */
    _topicFields(form) {
        const type = this._val(form, 'type');
        const fields = { type, title: this._val(form, 'title').trim() };
        ['concernedStart', 'deadline'].forEach((name) => {
            const value = this._val(form, name);
            if (value) fields[name] = value;
        });
        const assignee = this._val(form, 'assigneeMembershipId');
        if (assignee && ('todo' === type || 'appointment' === type)) fields.assigneeMembershipId = assignee;
        if ('decision' === type) {
            const labels = [...form.querySelectorAll('[name="optionLabel[]"]')];
            const subs = [...form.querySelectorAll('[name="optionSub[]"]')];
            fields.options = labels
                .map((el, i) => ({ label: el.value.trim(), sub: subs[i] ? subs[i].value.trim() || null : null }))
                .filter((o) => '' !== o.label);
        }

        return fields;
    }

    _val(form, name) {
        const el = form.querySelector(`[name="${name}"]`);

        return el ? el.value : '';
    }
}
