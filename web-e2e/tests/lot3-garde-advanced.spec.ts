import { Browser, Page, expect, test } from '@playwright/test';

import {
  waitForInvitationToken,
  waitForVerificationToken,
} from '../helpers/mailpit';
import { waitForReload, waitForSaved } from '../helpers/page';

const PASSWORD = 'MotDePasseTresLong123';

async function signUpAndLogin(
  page: Page,
  request: import('@playwright/test').APIRequestContext,
  email: string,
  fullName: string,
): Promise<void> {
  await page.goto('/register');
  await page.fill('#fullName', fullName);
  await page.fill('#email', email);
  await page.fill('#password', PASSWORD);
  await page.click('button[type="submit"]');
  await expect(page.locator('[data-auth-form-target="notice"]')).toBeVisible();

  const token = await waitForVerificationToken(request, email);
  await page.goto(`/verify-email?token=${encodeURIComponent(token)}`);
  await expect(page.locator('[data-auth-form-target="notice"]')).toBeVisible();

  await page.goto('/login');
  await page.fill('#email', email);
  await page.fill('#password', PASSWORD);
  await page.click('button[type="submit"]');
  await page.waitForURL('**/onboarding', { timeout: 15_000 });
}

/** Famille séparée avec deux parents (A connecté sur `page`), positionnée sur /garde. */
async function setupTwoParentFamily(
  page: Page,
  request: import('@playwright/test').APIRequestContext,
  browser: Browser,
  stamp: number,
): Promise<void> {
  await signUpAndLogin(page, request, `e2e-adv-a-${stamp}@example.test`, 'Alice Adv');
  await page.fill('#name', 'Famille Garde Adv');
  await page.selectOption('#type', 'separated');
  await page.click('button[type="submit"]');
  await page.waitForURL((url) => !url.pathname.includes('/onboarding'), { timeout: 15_000 });

  const parentBEmail = `e2e-adv-b-${stamp}@example.test`;
  await page.goto('/settings?tab=famille');
  await page.fill('#i-email', parentBEmail);
  await page.selectOption('#i-role', 'parent');
  await page.locator('[data-settings-target="inviteForm"] button[type="submit"]').click();
  await waitForSaved(page);

  const inviteToken = await waitForInvitationToken(request, parentBEmail);
  const contextB = await browser.newContext();
  const pageB = await contextB.newPage();
  await signUpAndLogin(pageB, request, parentBEmail, 'Bob Adv');
  await pageB.goto(`/invitations/accept?token=${encodeURIComponent(inviteToken)}`);
  await pageB.click('button[type="submit"]');
  await pageB.waitForURL('**/invitations/accepted', { timeout: 15_000 });
  await contextB.close();
}

test('Garde avancée : rythme custom 14 jours, vacances manuelle + règle, exception supprimée', async ({
  page,
  request,
  browser,
}: {
  page: Page;
  request: import('@playwright/test').APIRequestContext;
  browser: Browser;
}) => {
  // Les actions destructives demandent désormais confirmation (window.confirm) ; Playwright
  // rejette les dialogues par défaut, on les accepte donc explicitement.
  page.on('dialog', (d) => d.accept());
  const stamp = Date.now();
  await setupTwoParentFamily(page, request, browser, stamp);
  // L'édition du rythme, des vacances et des exceptions vit désormais dans Paramètres.
  await page.goto('/settings?tab=garde');

  // ---- Rythme personnalisé (14 nuits) : la grille de nuits cliquables apparaît et se sauvegarde ----
  await page.locator('.rhythm-card:has(input[value="custom"])').click();
  await page.fill('#g-anchor', '2026-06-21');
  await page.selectOption('#g-pa', { label: 'Alice Adv' });
  await page.selectOption('#g-pb', { label: 'Bob Adv' });
  const nights = page.locator('[data-garde-target="night"]');
  await expect(nights).toHaveCount(14);
  // Le motif par défaut alterne A/B ; on bascule une nuit d'un clic pour vérifier l'interaction,
  // le motif mixte produit les deux couleurs dans le calendrier généré.
  await nights.first().click();
  // Rechargement armé avant le clic : « Invitation envoyée. » (setup) est encore dans sa fenêtre
  // d'affichage et visible en tête de /settings — `waitForSaved` seul la prenait pour la
  // confirmation du rythme, et le `goto` suivant percutait le rechargement (ERR_ABORTED).
  const reloaded = waitForReload(page);
  await page.locator('.garde-config button[type="submit"]').click();
  await reloaded;
  await waitForSaved(page); // succès → rechargement de /settings

  // ---- Le calendrier généré se consulte sur l'écran Garde ----
  // Le mois suivant, entièrement généré : le moteur fige le passé, si bien qu'en fin de mois le mois
  // courant ne compte plus assez de jours pour montrer les deux parents.
  const now = new Date();
  const next = new Date(now.getFullYear(), now.getMonth() + 1, 1);
  await page.goto(`/garde?month=${next.getFullYear()}-${String(next.getMonth() + 1).padStart(2, '0')}`);
  await expect(page.locator('.garde-cal')).toBeVisible({ timeout: 15_000 });
  await expect(page.locator('.garde-day--a').first()).toBeVisible();
  await expect(page.locator('.garde-day--b').first()).toBeVisible();

  // ---- Retour dans Paramètres pour les vacances et exceptions ----
  await page.goto('/settings?tab=garde');

  // ---- Vacances saisie manuellement (pas d'import réseau) ----
  // Dates dynamiques dans le futur proche : les périodes révolues sont repliées à part et n'offrent
  // plus de formulaire de règle — une date en dur finit par y basculer et emporter le test avec.
  const isoDay = (offsetDays: number) => {
    const d = new Date(Date.now() + offsetDays * 86_400_000);
    // Composantes LOCALES : `toISOString()` bascule d'un jour dès que l'heure locale dépasse UTC.
    return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
  };
  const holidayForm = page.locator('form:has(input[name="label"])');
  await holidayForm.locator('[name="label"]').fill('Vacances test');
  await holidayForm.locator('[name="startDate"]').fill(isoDay(10));
  await holidayForm.locator('[name="endDate"]').fill(isoDay(17));
  await holidayForm.locator('button[type="submit"]').click();
  await expect(page.locator('.garde-list')).toContainText('Vacances test', { timeout: 15_000 });

  // ---- Règle « fixed_parent » (parent A) affectée à cette période ----
  // L'assertion porte sur le LIBELLÉ affiché, pas sur la valeur d'enum : l'écran exposait
  // « fixed_parent » tel quel, ce qui n'a aucun sens pour un parent qui lit son planning.
  const ruleForm = page.locator('.garde-rule-form').first();
  await ruleForm.locator('[name="kind"]').selectOption('fixed_parent');
  await ruleForm.locator('[name="parent"]').selectOption('A');
  await ruleForm.locator('button[type="submit"]').click();
  await expect(page.locator('.garde-list')).toContainText('Toujours chez le même parent', {
    timeout: 15_000,
  });
  // Le parent de départ figure désormais dans le résumé (il était invisible, et « Appliquer »
  // réinitialisait silencieusement le select sur A en régénérant la garde).
  await expect(page.locator('.garde-list')).toContainText('à partir de Alice Adv');

  // ---- Exception ajoutée puis supprimée via la liste ----
  // Date dynamique dans le futur proche : le moteur fige le passé, une date en dur finit par périmer.
  const excDate = isoDay(3);
  const excForm = page.locator('form:has(input[name="reason"])');
  await excForm.locator('[name="startDate"]').fill(excDate);
  await excForm.locator('[name="endDate"]').fill(excDate);
  await excForm.locator('[name="reason"]').fill('Rendez-vous');
  await excForm.locator('button[type="submit"]').click();
  // Deux listes .garde-list (exceptions + vacances) : cibler l'entrée précise, pas la classe.
  await expect(
    page.locator('.garde-list li', { hasText: 'Rendez-vous' }),
  ).toBeVisible({ timeout: 15_000 });

  // Supprimer l'exception (bouton dans son <li>).
  await page
    .locator('.garde-list li', { hasText: 'Rendez-vous' })
    .locator('button', { hasText: 'Supprimer' })
    .click();
  await expect(
    page.locator('.garde-list li', { hasText: 'Rendez-vous' }),
  ).toHaveCount(0, { timeout: 15_000 });

  // ---- Planning de vacances personnalisé (spec planning-vacances, étape 2) ----
  // La période porte déjà une règle « fixed_parent » : sa page s'ouvre donc en lecture.
  await page.goto('/garde/vacances');
  await expect(page.locator('.holiday-plans__row', { hasText: 'Vacances test' })).toContainText('Planifié');
  await page.locator('.holiday-plans__name', { hasText: 'Vacances test' }).click();
  await expect(page.locator('.holiday-plan')).toContainText('Planning en vigueur');
  await expect(page.locator('.holiday-plan__segment')).toHaveCount(1);

  // L'éditeur repart du planning en vigueur ; le modèle « Moitié-moitié » pose un passage.
  await page.locator('.holiday-plan__actions a', { hasText: 'Modifier le planning' }).click();
  await page.locator('.holiday-plan__templates button', { hasText: 'Moitié-moitié' }).click();
  await expect(page.locator('.holiday-plan__segment')).toHaveCount(2, { timeout: 15_000 });
  await expect(page.locator('input[name="d[]"]')).toHaveCount(1);
  await expect(page.locator('.holiday-plan__changes')).toBeVisible();

  // Une heure propre au passage : le champ soumet le formulaire, le serveur redessine le cadre.
  await page.locator('input[name="t[]"]').fill('14:00');
  await page.locator('input[name="t[]"]').dispatchEvent('change');
  await expect(page.locator('.holiday-plan__templates button[aria-pressed="true"]')).toContainText('Sur mesure', {
    timeout: 15_000,
  });

  // Application (confirmation acceptée par le gestionnaire de dialogues) : retour en lecture.
  // Deux parents actifs : l'éditeur offre de proposer, ou d'appliquer sans proposition.
  await page.locator('button', { hasText: 'Appliquer sans proposition' }).click();
  await waitForSaved(page);
  await expect(page.locator('.holiday-plan')).toContainText('Planning personnalisé');
  await expect(page.locator('.holiday-plan__segment')).toHaveCount(2);
  await expect(page.locator('.holiday-plan__row')).toContainText('14:00');

  // ---- Contraintes (étape 3) : noter un mariage, lire le conflit, le retirer ----
  // Moitié-moitié en partant d'Alice : la fin de période est chez Bob. Alice y souhaite les enfants.
  const constraintForm = page.locator('.holiday-constraints__form');
  await constraintForm.locator('[name="label"]').fill('Mariage de Léa');
  await constraintForm.locator('[name="startDate"]').fill(isoDay(16));
  await constraintForm.locator('[name="endDate"]').fill(isoDay(16));
  await constraintForm.locator('[name="needsCustody"]').check();
  await constraintForm.locator('button[type="submit"]').click();
  await waitForSaved(page);
  const constraintItem = page.locator('.holiday-constraints__item', { hasText: 'Mariage de Léa' });
  await expect(constraintItem).toContainText('noté par Alice Adv');
  await expect(constraintItem.locator('.holiday-constraints__conflict')).toContainText('chez Bob Adv');
  await expect(page.locator('.holiday-plan__constraint--conflict')).toHaveCount(1);

  await constraintItem.locator('button', { hasText: 'Retirer' }).click();
  await waitForSaved(page);
  await expect(page.locator('.holiday-constraints__item')).toHaveCount(0);
  await expect(page.locator('.holiday-plan__constraint')).toHaveCount(0);

  // ---- Proposition à l'autre parent (étape 4) : Alice propose, Bob accepte ----
  await page.locator('.holiday-plan__actions a', { hasText: 'Modifier le planning' }).click();
  await page.locator('select[name="first"]').selectOption({ label: 'Bob Adv' });
  await expect(page.locator('.holiday-plan__changes')).toBeVisible({ timeout: 15_000 });
  await page.locator('[data-holiday-plan-target="note"]').fill('On inverse cette année ?');
  await page.locator('button', { hasText: 'Proposer à Bob Adv' }).click();
  await waitForSaved(page);
  await expect(page.locator('.holiday-proposal')).toContainText('En attente de Bob Adv');
  await expect(page.locator('.holiday-proposal__note')).toHaveText('On inverse cette année ?');
  // Rien n'est appliqué : le planning en vigueur commence toujours chez Alice.
  await expect(page.locator('.holiday-proposal ~ .card .holiday-plan__segment').first()).toContainText('Alice Adv');
  // On n'accepte pas sa propre proposition.
  await expect(page.locator('button', { hasText: 'Accepter ce planning' })).toHaveCount(0);

  const contextB = await browser.newContext();
  const pageB = await contextB.newPage();
  pageB.on('dialog', (d) => d.accept());
  await pageB.goto('/login');
  await pageB.fill('#email', `e2e-adv-b-${stamp}@example.test`);
  await pageB.fill('#password', PASSWORD);
  await pageB.click('button[type="submit"]');
  await pageB.waitForURL((url) => !url.pathname.includes('/login'), { timeout: 15_000 });
  await pageB.goto('/garde/vacances');
  const pendingRow = pageB.locator('.holiday-plans__row', { hasText: 'Vacances test' });
  await expect(pendingRow).toContainText('Votre réponse est attendue');
  await pendingRow.locator('a', { hasText: 'Répondre' }).click();
  await expect(pageB.locator('.holiday-proposal__note')).toHaveText('On inverse cette année ?');
  await pageB.locator('button', { hasText: 'Accepter ce planning' }).click();
  await waitForSaved(pageB);
  await expect(pageB.locator('.holiday-proposal')).toHaveCount(0);
  await expect(pageB.locator('.holiday-plan__segment').first()).toContainText('Bob Adv');
  await contextB.close();

  // Chez Alice, la discussion est terminée et le planning accepté est en vigueur.
  await page.reload();
  await expect(page.locator('.holiday-proposal')).toHaveCount(0);
  await expect(page.locator('.holiday-plan__segment').first()).toContainText('Bob Adv');

  // Sur le calendrier, la période reste une période de vacances : aucune case n'est une exception.
  const holidayMonth = isoDay(13).slice(0, 7);
  await page.goto(`/garde?month=${holidayMonth}`);
  await expect(page.locator('.garde-cal')).toBeVisible({ timeout: 15_000 });
  await expect(page.locator('.garde-day--exception')).toHaveCount(0);
});
