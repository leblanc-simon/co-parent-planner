import { Browser, Page, expect, test } from '@playwright/test';

import { waitForInvitationToken, waitForVerificationToken } from '../helpers/mailpit';
import { waitForSaved } from '../helpers/page';

/**
 * Écran Messages (refonte de la messagerie, `specs/refonte-messagerie-2026-12.md` §12) — remplace
 * le parcours de l'écran Échanges du Lot 6.
 *
 *  1. Deux parents : un mot écrit par l'un arrive chez l'autre EN TEMPS RÉEL, « Bien noté » revient à
 *     l'auteur, et une réponse non lue déplie le fil de l'auteur sans qu'il clique.
 *  2. Un parent seul : passer un mot à suivre le fait changer de colonne, un sujet se règle, une
 *     décision se vote depuis le détail.
 */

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

async function createSeparatedFamily(page: Page, name: string): Promise<void> {
  await page.fill('#name', name);
  await page.selectOption('#type', 'separated');
  await page.click('button[type="submit"]');
  await page.waitForURL((url) => !url.pathname.includes('/onboarding'), { timeout: 15_000 });
}

/** L'abonnement Mercure de l'écran est ouvert (`1` = `EventSource.OPEN`) : rien n'arrivera sinon. */
async function waitForLiveSubscription(page: Page): Promise<void> {
  await expect
    .poll(
      () =>
        page.evaluate(() => {
          const source = document.querySelector('turbo-mercure-stream-source');
          const es = (source as unknown as { es?: EventSource } | null)?.es;
          return es ? es.readyState : 'absent';
        }),
      { timeout: 15_000, message: "l'abonnement Mercure de /messages n'est jamais passé à OPEN" },
    )
    .toBe(1);
}

function memoCard(page: Page, text: string) {
  return page.locator('.memo-card', { hasText: text });
}

test('Messages à deux : mot en direct, « Bien noté », réponse non lue dépliée', async ({
  page,
  request,
  browser,
}: {
  page: Page;
  request: import('@playwright/test').APIRequestContext;
  browser: Browser;
}) => {
  const stamp = Date.now();
  const marcEmail = `e2e-msg-marc-${stamp}@example.test`;

  // ---- Claire : compte, famille, invitation de Marc comme parent ----
  await signUpAndLogin(page, request, `e2e-msg-claire-${stamp}@example.test`, 'Claire Messages');
  await createSeparatedFamily(page, 'Famille Messages E2E');
  await page.goto('/settings?tab=famille');
  await page.fill('#i-email', marcEmail);
  await page.selectOption('#i-role', 'parent');
  await page.locator('[data-settings-target="inviteForm"] button[type="submit"]').click();
  await waitForSaved(page);

  // Le jeton se lit AVANT l'inscription de Marc : l'e-mail de vérification serait sinon le plus récent.
  const token = await waitForInvitationToken(request, marcEmail);
  const contextB = await browser.newContext();
  const marc = await contextB.newPage();
  await signUpAndLogin(marc, request, marcEmail, 'Marc Messages');
  await marc.goto(`/invitations/accept?token=${encodeURIComponent(token)}`);
  await marc.click('button[type="submit"]');
  await marc.waitForURL('**/invitations/accepted', { timeout: 15_000 });

  // ---- Marc ouvre Messages et attend ----
  await marc.goto('/messages');
  await expect(marc.locator('.messages-feed')).toContainText('Aucun mot pour le moment');
  await waitForLiveSubscription(marc);

  // ---- Claire écrit un mot ----
  const text = `Pense aux devoirs de Jules dimanche ${stamp}`;
  await page.goto('/messages');
  await expect(page.locator('#memo-composer textarea')).toHaveAttribute('placeholder', /Marc Messages/);
  await page.fill('#memo-composer textarea[name="body"]', text);
  await page.locator('#memo-composer button[type="submit"]').click();
  await waitForSaved(page);
  await expect(memoCard(page, text)).toBeVisible();
  // Son propre mot : pas de « Bien noté » à donner.
  await expect(memoCard(page, text).locator('.memo-card__ack')).toHaveCount(0);

  // ---- Chez Marc, sans navigation : le mot arrive par le hub, marqué « Nouveau » ----
  await expect(memoCard(marc, text)).toBeVisible({ timeout: 15_000 });
  await expect(memoCard(marc, text).locator('.chip--new')).toBeVisible();

  // ---- Marc : « Bien noté » ----
  await memoCard(marc, text).locator('.memo-card__ack').click();
  await waitForSaved(marc);
  await expect(memoCard(marc, text).locator('.memo-card__acked')).toContainText('Bien noté par vous');

  // ---- Claire voit l'accusé (temps réel : elle n'a pas rechargé) ----
  await waitForLiveSubscription(page);
  await expect(memoCard(page, text).locator('.memo-card__acked')).toContainText('Bien noté par Marc Messages', {
    timeout: 15_000,
  });

  // ---- Marc répond ; chez Claire, la réponse non lue déplie le fil d'elle-même ----
  await memoCard(marc, text).locator('summary').click();
  await memoCard(marc, text).locator('.memo-card__reply input').fill('Il a fini ses fiches.');
  await memoCard(marc, text).locator('.memo-card__reply button[type="submit"]').click();
  await waitForSaved(marc);

  const replies = memoCard(page, text).locator('details.memo-card__replies');
  await expect(replies).toHaveAttribute('open', '', { timeout: 15_000 });
  await expect(replies.locator('summary')).toContainText('1 réponse · dernière de Marc Messages');
  await expect(replies).toContainText('Il a fini ses fiches.');

  // ---- Accueil : seul le mot encore à noter y figure, et « Bien noté » l'en retire ----
  const second = `Le doudou est resté à la maison ${stamp}`;
  await page.fill('#memo-composer textarea[name="body"]', second);
  await page.locator('#memo-composer button[type="submit"]').click();
  await waitForSaved(page);
  await marc.goto('/');
  await expect(marc.locator('.home-memos .memo-brief')).toHaveCount(1);
  await expect(marc.locator('.home-memos')).toContainText(second);
  await marc.locator('.home-memos .memo-brief__ack').click();
  await expect(marc.locator('.home-memos')).toHaveCount(0);

  await contextB.close();
});

test('Messages seul : passer un mot à suivre, régler un sujet, voter une décision', async ({
  page,
  request,
}: {
  page: Page;
  request: import('@playwright/test').APIRequestContext;
}) => {
  const stamp = Date.now();
  await signUpAndLogin(page, request, `e2e-msg-solo-${stamp}@example.test`, 'Alice Solo');
  await createSeparatedFamily(page, 'Famille Suivi E2E');

  // ---- Un mot… ----
  const text = `Inscriptions au stage de foot avant le 15 janvier ${stamp}`;
  await page.goto('/messages');
  await page.fill('#memo-composer textarea[name="body"]', text);
  await page.locator('#memo-composer button[type="submit"]').click();
  await waitForSaved(page);
  await expect(memoCard(page, text)).toBeVisible();

  // ---- …passé à suivre : il quitte le flux pour la colonne « À suivre » ----
  await memoCard(page, text).locator('.memo-card__promote').click();
  const dialog = page.locator('dialog.promote-dialog');
  await expect(dialog).toBeVisible();
  await expect(dialog.locator('.promote-dialog__quote')).toContainText(text);
  await dialog.locator('[name="title"]').fill('Stage de foot de février');
  await dialog.locator('[name="type"]').selectOption('todo');
  await dialog.locator('button[type="submit"]').click();
  await waitForSaved(page);
  await expect(memoCard(page, text)).toHaveCount(0);
  const card = page.locator('.messages-topics .topic-card', { hasText: 'Stage de foot de février' });
  await expect(card).toBeVisible();
  await expect(card).toContainText('À faire');

  // ---- Le sujet se règle depuis son détail, puis se retrouve parmi les « Réglés récemment » ----
  await card.click();
  await expect(page.locator('.topic-page__title')).toContainText('Stage de foot de février');
  await expect(page.locator('.topic-page__body')).toContainText(text);
  await page.locator('[data-action="messages#markDone"]').click();
  await waitForSaved(page);
  await expect(page.locator('.chip--settled')).toContainText('Réglé');
  await page.goto('/messages');
  await expect(page.locator('.messages-topics')).toContainText('Rien à suivre pour le moment');
  await page.locator('.messages-topics__link', { hasText: 'Réglés récemment (1)' }).click();
  await expect(page.locator('.messages-topics')).toContainText('Stage de foot de février');

  // ---- Une décision ouverte depuis le composeur, votée depuis son détail ----
  await page.goto('/messages');
  await page.locator('[data-action="messages#startTopic"]').click();
  await expect(page.locator('#memo-composer .memo-composer__topic')).toBeVisible();
  await page.fill('#memo-composer [name="title"]', 'Choix du centre aéré');
  await page.locator('#memo-composer [name="type"]').selectOption('decision');
  const labels = page.locator('#memo-composer [name="optionLabel[]"]');
  await labels.nth(0).fill('Centre A');
  await labels.nth(1).fill('Centre B');
  await page.locator('#memo-composer button[type="submit"]').click();
  await waitForSaved(page);

  await page.locator('.topic-card', { hasText: 'Choix du centre aéré' }).click();
  await expect(page.locator('.topic-page__title')).toContainText('Choix du centre aéré');
  await page.locator('[data-exchanges-target="option"]').first().click();
  await expect(page.locator('[data-exchanges-target="option"]').first()).toHaveClass(/is-chosen/);
  // Électorat de 1 : ce vote tranche, l'écran le dit et demande confirmation.
  page.once('dialog', (d) => d.accept());
  await page.locator('[data-exchanges-target="submitVote"]').click();
  await waitForSaved(page);
  await expect(page.locator('.exchange-decided-banner')).toBeVisible();
});
