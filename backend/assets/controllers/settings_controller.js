import { ApiController } from '../api_base.js';
import { t } from '../i18n.js';

/*
 * Pilote les mutations de l'écran Paramètres › Compte & Famille (Lot 1) en appelant l'API REST,
 * scopées par le header X-Family-Id (famille active). Le serveur reste l'autorité (Voters) ; en cas
 * de succès la page est rechargée pour refléter l'état canonique, sinon l'erreur localisée s'affiche.
 */
export default class extends ApiController {
    static targets = ['summary', 'inviteRole', 'inviteRights', 'shareCode', 'exportStatus', 'exportRefresh'];

    /** Clé de l'opération d'export en cours (constat 6.3, même piège que le mobile C52). */
    static EXPORT_KEY = 'cpp.rgpd.export';

    connect() {
        super.connect();
        // L'identifiant de l'opération survit au rechargement : l'API n'expose aucune liste des
        // opérations du sujet, et sans lui l'archive produite deviendrait inatteignable.
        const pending = this._storedExport();
        if (pending) this._renderExport({ id: pending, status: 'pending' });
    }

    // ---- Réglages famille ----
    saveFamily(event) {
        event.preventDefault();
        const data = new FormData(event.currentTarget);
        const body = {};
        // Champs requis/non effaçables : envoyés seulement si non vides.
        ['name', 'type', 'timezone'].forEach((f) => {
            const v = data.get(f);
            if (v !== null && v !== '') body[f] = v;
        });
        // Champs optionnels EFFACABLES : un champ vidé est envoyé à null pour effacer la valeur serveur.
        const academy = data.get('academy');
        body.academy = academy === '' || academy === null ? null : academy;
        const zone = data.get('schoolZone');
        body.schoolZone = zone === '' || zone === null ? null : zone;
        // `handoverWeekday`/`handoverTime` ne sont plus saisis ici (revue 6.9 : doublon inerte du
        // § Rythme de garde). Ils ne doivent SURTOUT pas rester dans le corps : le champ ayant
        // disparu du formulaire, `data.get()` renverrait `null` et le processor, qui n'écrit que les
        // clés reçues, effacerait alors la valeur enregistrée en base à chaque sauvegarde des
        // réglages de la famille.
        // Module Dépenses (Lot 10) : une case à cocher non cochée n'est PAS dans le FormData —
        // lire `data.get()` renverrait `null`, que le processor ignore, et le module ne pourrait
        // jamais être désactivé. On lit donc l'état de la case elle-même.
        const expenses = event.currentTarget.querySelector('[name="expensesEnabled"]');
        if (expenses) body.expensesEnabled = expenses.checked;

        this._send('PATCH', `/api/families/${this.familyIdValue}`, body, {
            event,
            notice: t('settings.family_saved'),
        });
    }

    // ---- Membres ----
    saveMember(event) {
        event.preventDefault();
        const form = event.currentTarget;
        const id = form.dataset.membershipId;
        // N'envoyer QUE les champs dont le contrôle est activé : un non-admin n'édite que sa couleur,
        // donc role/rights/isAdmin (désactivés) ne doivent pas figurer dans la requête (sinon 403).
        const body = {};
        const role = form.querySelector('[name="role"]');
        if (role && !role.disabled) body.role = role.value;
        const admin = form.querySelector('[name="isAdmin"]');
        if (admin && !admin.disabled) body.isAdmin = admin.checked;
        const color = form.querySelector('[name="displayColor"]');
        if (color && !color.disabled) body.displayColor = color.value;
        // Couple parent ↔ beau-parent (E1). La chaîne vide vaut « dissocier » : la clé doit être
        // PRÉSENTE dans le corps pour être appliquée — c'est ce qui distingue « je retire
        // l'association » de « je ne touche pas à ce champ » dans un PATCH partiel.
        const partner = form.querySelector('[name="partnerMembershipId"]');
        if (partner && !partner.disabled) body.partnerMembershipId = partner.value || null;
        const rights = this._rights(form);
        if (Object.keys(rights).length) body.rights = rights;
        this._send('PATCH', `/api/memberships/${id}`, body, { event, notice: t('settings.member_saved') });
    }

    removeMember(event) {
        const name = event.currentTarget.dataset.memberName;
        const question = name ? t('settings.confirm_remove_member_named', { name }) : t('settings.confirm_remove_member');
        if (!window.confirm(question)) return;
        this._send('DELETE', `/api/memberships/${event.currentTarget.dataset.membershipId}`, null, {
            event,
            notice: t('settings.member_removed'),
        });
    }

    // ---- Invitations ----
    invite(event) {
        event.preventDefault();
        const form = event.currentTarget;
        const body = {
            email: form.querySelector('[name="email"]').value,
            role: form.querySelector('[name="role"]').value,
            rights: this._rights(form),
        };
        this._send('POST', `/api/families/${this.familyIdValue}/invitations`, body, {
            event,
            notice: t('settings.invitation_sent'),
            idempotent: true,
        });
    }

    revokeInvitation(event) {
        const email = event.currentTarget.dataset.invitationEmail;
        const question = email ? t('settings.confirm_revoke_invitation_named', { email }) : t('settings.confirm_revoke_invitation');
        if (!window.confirm(question)) return;
        this._send('DELETE', `/api/invitations/${event.currentTarget.dataset.invitationId}`, null, {
            event,
            notice: t('settings.invitation_revoked'),
        });
    }

    // ---- Liens entre familles ----
    /**
     * Copie le code de partage de la famille. Le lien entre deux familles se propose
     * par ce code : sans moyen de le lire, le formulaire réclamait une valeur
     * introuvable (constat 6.6).
     */
    async copyShareCode(event) {
        const field = this.shareCodeTarget;
        field.select();
        try {
            await navigator.clipboard.writeText(field.value);
        } catch {
            // Presse-papiers refusé (contexte non sécurisé, permission) : le code
            // reste sélectionné, un Ctrl+C suffit.
            document.execCommand?.('copy');
        }
        const button = event.currentTarget;
        const label = button.textContent;
        button.textContent = t('settings.copied');
        setTimeout(() => { button.textContent = label; }, 1500);
    }

    // ---- Mon compte (US-SET-1) ----
    saveProfile(event) {
        event.preventDefault();
        const form = event.currentTarget;
        // Champs effaçables : un champ vidé part à `null` pour effacer la valeur enregistrée.
        const value = (name) => {
            const v = form.querySelector(`[name="${name}"]`).value.trim();

            return '' === v ? null : v;
        };
        this._send('PATCH', '/api/me', { fullName: value('fullName'), phone: value('phone') }, {
            event,
            notice: t('settings.profile_saved'),
        });
    }

    /**
     * Le contrat n'expose pas de changement de mot de passe authentifié : le parcours existant est
     * l'envoi d'un lien de réinitialisation, qui révoque au passage toutes les sessions.
     */
    requestPasswordReset(event) {
        this._send('POST', '/api/auth/password/forgot', { email: this.element.dataset.settingsUserEmail }, {
            event,
            notice: t('settings.password_link_sent'),
            onSuccess: () => {},
        });
    }

    // ---- Confidentialité & données (US-SET-4 / US-SET-4b) ----
    requestExport(event) {
        this._send('POST', '/api/me/export', {}, {
            event,
            notice: t('settings.export_requested'),
            onSuccess: (data) => {
                this._storeExport(data.id);
                this._renderExport(data);
            },
        });
    }

    refreshExport(event) {
        const id = this._storedExport();
        if (!id) return;
        this._send('GET', `/api/me/export/${id}`, null, {
            event,
            onSuccess: (data) => {
                if ('done' === data.status) this._storeExport(null);
                this._renderExport(data);
            },
        });
    }

    deleteAccount(event) {
        if (!window.confirm(t('settings.confirm_delete_account'))) return;
        this._send('DELETE', '/api/me', null, {
            event,
            onSuccess: () => {
                // Le compte est anonymisé mais les cookies JWT restent valides : il faut fermer la
                // session, sinon l'écran suivant s'ouvrirait encore sous cette identité.
                const logout = document.querySelector('form[action="/logout"]');
                if (logout) logout.submit();
                else window.location.assign('/login');
            },
        });
    }

    _renderExport(data) {
        if (!this.hasExportStatusTarget) return;
        const target = this.exportStatusTarget;
        target.hidden = false;
        if ('done' === data.status && data.downloadUrl) {
            target.innerHTML = '';
            const link = document.createElement('a');
            link.href = data.downloadUrl;
            link.textContent = t('settings.export_download');
            link.setAttribute('data-settings-target', 'exportLink');
            target.append(t('settings.export_ready'), link);
            if (this.hasExportRefreshTarget) this.exportRefreshTarget.hidden = true;
            return;
        }
        target.textContent = t('settings.export_pending');
        if (this.hasExportRefreshTarget) this.exportRefreshTarget.hidden = false;
    }

    _storedExport() {
        try {
            return window.sessionStorage.getItem(this.constructor.EXPORT_KEY);
        } catch (e) {
            return null;
        }
    }

    _storeExport(id) {
        try {
            if (id) window.sessionStorage.setItem(this.constructor.EXPORT_KEY, id);
            else window.sessionStorage.removeItem(this.constructor.EXPORT_KEY);
        } catch (e) {
            /* stockage indisponible : l'export reste demandable, seul le suivi est perdu */
        }
    }

    createLink(event) {
        event.preventDefault();
        const linkedFamilyId = event.currentTarget.querySelector('[name="linkedFamilyId"]').value;
        this._send('POST', `/api/families/${this.familyIdValue}/links`, { linkedFamilyId }, {
            event,
            notice: t('settings.link_proposed'),
        });
    }

    activateLink(event) {
        this._send('POST', `/api/families/${this.familyIdValue}/links/${event.currentTarget.dataset.linkId}/activate`, null, {
            event,
            notice: t('settings.link_activated'),
        });
    }

    removeLink(event) {
        if (!window.confirm(t('settings.confirm_delete_link'))) return;
        this._send('DELETE', `/api/families/${this.familyIdValue}/links/${event.currentTarget.dataset.linkId}`, null, {
            event,
            notice: t('settings.link_deleted'),
        });
    }

    // ---- Récapitulatif des droits avant envoi (CA §3.8) ----
    refreshSummary() {
        if (!this.hasSummaryTarget) return;
        const role = this.hasInviteRoleTarget ? this.inviteRoleTarget.value : 'step_parent';
        if (role === 'parent') {
            this.summaryTarget.textContent = t('settings.rights.parent_all');
            return;
        }
        const parts = [];
        this.inviteRightsTarget.querySelectorAll('select').forEach((sel) => {
            const domain = sel.name.replace(/^rights\[(.+)\]$/, '$1');
            if (sel.value !== 'none') parts.push(t('settings.rights.item', { domain: t(`settings.rights.domain.${domain}`), level: t(`settings.rights.level.${sel.value}`) }));
        });
        this.summaryTarget.textContent = parts.length ? t('settings.rights.summary', { rights: parts.join(t('settings.rights.separator')) }) : t('settings.rights.none');
    }

    /**
     * Recopie dans les sélecteurs de droits du formulaire courant ceux d'un parent du foyer (E2) :
     * depuis le `<select>` « Reprendre les droits de » du formulaire d'invitation, ou depuis le
     * bouton de la ligne d'un beau-parent associé.
     *
     * PROPOSITION DE SAISIE, jamais une autorisation : rien n'est accordé tant que le formulaire
     * n'est pas soumis, et le serveur normalise ensuite selon le rôle (`RightsNormalizer`) — un
     * beau-parent n'obtiendra pas `family_settings` parce qu'un parent l'a.
     */
    copyRights(event) {
        const source = event.currentTarget;
        // `<select>` : les droits sont portés par l'option choisie ; `<button>` : par lui-même.
        const holder = 'SELECT' === source.tagName ? source.selectedOptions[0] : source;
        let rights;
        try {
            rights = JSON.parse(holder?.dataset.rights ?? '');
        } catch {
            return; // « — partir de zéro — » (option sans droits) : ne rien toucher.
        }
        const form = source.closest('form');
        if (!form || !rights) return;
        form.querySelectorAll('select[name^="rights["]').forEach((sel) => {
            if (sel.disabled) return;
            const domain = sel.name.replace(/^rights\[(.+)\]$/, '$1');
            const level = rights[domain];
            // Un niveau absent du catalogue de ce sélecteur (domaine non éditable ici) est ignoré
            // plutôt que d'y écrire une valeur que le `<select>` n'offre pas.
            if (level && [...sel.options].some((o) => o.value === level)) sel.value = level;
        });
        this.refreshSummary();
    }

    // ---- Helpers ----
    _rights(form) {
        const rights = {};
        form.querySelectorAll('select[name^="rights["]').forEach((sel) => {
            if (sel.disabled) return;
            const domain = sel.name.replace(/^rights\[(.+)\]$/, '$1');
            rights[domain] = sel.value;
        });
        return rights;
    }
}
