import { ApiController } from '../api_base.js';

/*
 * Vote d'une décision, dans le détail d'un sujet à suivre (refonte messagerie : l'écran Échanges du
 * Lot 6 est devenu Messages, dont les autres gestes vivent dans `messages_controller.js`). La logique
 * de vote n'existe qu'ici. Libellés traduits par le gabarit, transmis en attributs `data-`.
 */
export default class extends ApiController {
    static targets = ['option', 'submitVote'];
    static values = {
        savedLabel: String,
        settledLabel: String,
        confirmVoteLabel: String,
        confirmSettleLabel: String,
        chooseFirstLabel: String,
    };

    /**
     * Sélection d'une option — **locale**, rien ne part au serveur (X1).
     *
     * `DecisionEngine` ne tranche qu'une fois TOUS les électeurs ayant voté : un bouton par option
     * rendait le même geste tantôt brouillon, tantôt signature. On sépare donc choix et engagement.
     */
    chooseOption(event) {
        const option = event.currentTarget;
        this.optionTargets.forEach((el) => {
            const chosen = el === option;
            el.classList.toggle('is-chosen', chosen);
            el.setAttribute('aria-checked', chosen ? 'true' : 'false');
        });
        if (this.hasSubmitVoteTarget) {
            this.submitVoteTarget.disabled = false;
            this.submitVoteTarget.dataset.optionId = option.dataset.optionId;
        }
    }

    /** Engagement du vote : c'est ce bouton-ci qui écrit, et lui seul. */
    submitVote(event) {
        const el = event.currentTarget;
        const optionId = el.dataset.optionId;
        if (!optionId) return;
        // Confirmation UNIQUEMENT quand le vote peut trancher : la réclamer à chaque fois apprendrait
        // à passer outre, et la plupart des votes sont modifiables.
        if ('true' === el.dataset.maySettle && !window.confirm(this.confirmVoteLabelValue)) return;
        this._send('POST', `/api/exchanges/${el.dataset.exchangeId}/decide`, { optionId }, {
            event,
            notice: this.savedLabelValue,
        });
    }

    /** Trancher une décision que personne ne vote (X2) : le serveur clôt en forçant l'option retenue. */
    settleDecision(event) {
        const el = event.currentTarget;
        const optionId = this.hasSubmitVoteTarget ? this.submitVoteTarget.dataset.optionId : null;
        if (!optionId) {
            this._showError(this.chooseFirstLabelValue);
            return;
        }
        if (!window.confirm(this.confirmSettleLabelValue)) return;
        this._send('PATCH', `/api/exchanges/${el.dataset.exchangeId}`, { decidedOptionId: optionId }, {
            event,
            notice: this.settledLabelValue,
        });
    }
}
