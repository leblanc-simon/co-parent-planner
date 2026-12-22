<?php

declare(strict_types=1);

namespace App\Controller;

use App\Dto\Exchange\ExchangeResource;
use App\Entity\Family;
use App\Entity\Membership;
use App\Entity\User;
use App\Enum\ExchangeStatus;
use App\Enum\MembershipRole;
use App\Enum\RightDomain;
use App\Enum\RightLevel;
use App\Repository\ChildRepository;
use App\Repository\ExchangeRepository;
use App\Repository\MembershipRepository;
use App\Security\Exchanges\ExchangeAccess;
use App\Service\Exchange\ExchangeAssembler;
use App\Service\Exchange\TopicHorizonClassifier;
use App\Web\ActiveFamilyResolver;
use App\Web\MercureSubscription;
use App\Web\NextTarget;
use Psr\Clock\ClockInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Bundle\SecurityBundle\Security;
use Symfony\Component\HttpFoundation\RedirectResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Mercure\HubInterface;
use Symfony\Component\Routing\Attribute\Route;
use Symfony\Component\Uid\Uuid;

/**
 * Écran Messages (refonte messagerie, `specs/refonte-messagerie-2026-12.md` §8).
 *
 * Deux colonnes, parce que deux usages : *Au quotidien*, le flux des **mots** (« pense aux devoirs
 * de Jules ») qui se lisent comme des notes et s'archivent d'eux-mêmes ; *À suivre*, les **sujets**
 * qui engagent les mois à venir, rangés par date et non par dernier message. Le détail d'un sujet a
 * sa propre page. Les mutations passent par l'API (Stimulus `messages`), scope X-Family-Id ; le
 * temps réel par Mercure (refresh Turbo).
 *
 * L'ancien écran `/echanges` (Lot 6) redirige ici, y compris ses liens d'e-mail `?exchange=`.
 */
final class ExchangeController extends AbstractController
{
    /** Sur mobile, la colonne *À suivre* passe en tête, réduite aux prochains sujets. */
    private const int TOPICS_PREVIEW = 3;
    /** « Réglés récemment » : sujets clos depuis moins de… */
    private const string SETTLED_WINDOW = '-30 days';

    public function __construct(
        private readonly Security $security,
        private readonly ActiveFamilyResolver $activeFamily,
        private readonly ExchangeRepository $exchanges,
        private readonly ExchangeAssembler $assembler,
        private readonly ExchangeAccess $access,
        private readonly ChildRepository $children,
        private readonly MembershipRepository $memberships,
        private readonly HubInterface $hub,
        private readonly MercureSubscription $mercure,
        private readonly ClockInterface $clock,
    ) {
    }

    /** Lot 6 → refonte : l'écran et les liens d'e-mail déjà envoyés mènent au bon endroit. */
    #[Route('/echanges', name: 'app_echanges', methods: ['GET'])]
    public function legacy(Request $request): RedirectResponse
    {
        $id = (string) $request->query->get('exchange', '');
        // La famille du lien suit la redirection : hors session, elle n'est appliquée qu'après la
        // connexion, sur la page finale (`FamilyQuerySelector`).
        $family = (string) $request->query->get('family', '');
        $params = Uuid::isValid($family) ? ['family' => $family] : [];

        return Uuid::isValid($id)
            ? $this->redirectToRoute('app_messages_topic', ['id' => $id] + $params, Response::HTTP_MOVED_PERMANENTLY)
            : $this->redirectToRoute('app_messages', $params, Response::HTTP_MOVED_PERMANENTLY);
    }

    #[Route('/messages', name: 'app_messages', methods: ['GET'])]
    public function index(Request $request): Response
    {
        [$memberships, $active, $redirect] = $this->context($request);
        if (null !== $redirect) {
            return $redirect;
        }
        $family = $active->getFamily();
        if (!$active->can(RightDomain::Exchanges, RightLevel::View)) {
            return $this->render('app/messages.html.twig', [
                'memberships' => $memberships, 'activeMembership' => $active, 'family' => $family, 'canView' => false,
            ]);
        }

        $tz = new \DateTimeZone($family->getTimezone());
        $now = $this->clock->now();
        $children = $this->children->findByFamily($family);
        $childId = (string) $request->query->get('child', '');
        $knownChild = array_filter($children, static fn ($c): bool => (string) $c->getId() === $childId);
        $childFilter = [] !== $knownChild ? $childId : null;
        $archived = '1' === $request->query->get('archived');
        $settled = '1' === $request->query->get('settled');

        // ---- Au quotidien : les mots (jamais pour le rôle enfant, M-3) ----
        $canSeeMemos = ExchangeAccess::canSeeMemos($active);
        $memos = [];
        $nextCursor = null;
        if ($canSeeMemos) {
            [$before, $beforeId] = $this->cursor($request);
            $page = $this->exchanges->listMemos($family, $childFilter, $archived, $now, $before, $beforeId);
            $memos = $this->assembler->feed($page, $tz, $active);
            if (ExchangeRepository::MEMO_PAGE_SIZE === \count($page)) {
                $last = end($memos);
                $nextCursor = false !== $last ? ['before' => $last->lastActivityAt, 'beforeId' => $last->id] : null;
            }
        }

        // ---- À suivre : les sujets ouverts, par horizon ----
        $open = $this->assembler->list(
            $this->exchanges->listTopics($family, [ExchangeStatus::Open], $childFilter, $now->setTimezone($tz)),
            $tz,
            $active,
        );
        $closed = $this->assembler->list(
            $this->exchanges->listTopics($family, [ExchangeStatus::Done, ExchangeStatus::Decided], $childFilter, $now->setTimezone($tz)),
            $tz,
            $active,
        );
        $settledSince = $now->modify(self::SETTLED_WINDOW);
        $recentlySettled = array_values(array_filter(
            $closed,
            static fn (ExchangeResource $t): bool => new \DateTimeImmutable($t->lastActivityAt) >= $settledSince,
        ));

        $listTopic = \sprintf('/families/%s/exchanges', $family->getId());
        $topics = [$listTopic];
        if ($canSeeMemos) {
            $topics[] = \sprintf('/families/%s/memos', $family->getId());
        }

        $response = $this->render('app/messages.html.twig', [
            'memberships' => $memberships,
            'activeMembership' => $active,
            'family' => $family,
            'canView' => true,
            'canEdit' => $active->can(RightDomain::Exchanges, RightLevel::Edit),
            'canSeeMemos' => $canSeeMemos,
            'timezone' => $family->getTimezone(),
            'children' => $children,
            'childFilter' => $childFilter,
            'archived' => $archived,
            'settled' => $settled,
            'showAllTopics' => '1' === $request->query->get('topics'),
            'topicsPreview' => self::TOPICS_PREVIEW,
            'memoDays' => $this->byDay($memos, $tz),
            'unreadMemoIds' => array_values(array_map(
                static fn (ExchangeResource $m): string => $m->id,
                array_filter($memos, static fn (ExchangeResource $m): bool => $m->hasUnread),
            )),
            'nextCursor' => $nextCursor,
            'horizons' => $this->byHorizon($open),
            'openCount' => \count($open),
            'recentlySettled' => $recentlySettled,
            'recipients' => $this->recipientNames($family, $active),
            'adults' => $this->adults($family),
            'mercureHub' => $this->hub->getPublicUrl(),
            'topics' => $topics,
        ]);
        $this->mercure->attach($response, $topics);

        return $response;
    }

    #[Route('/messages/sujets/{id}', name: 'app_messages_topic', methods: ['GET'])]
    public function topic(Request $request, string $id): Response
    {
        [$memberships, $active, $redirect] = $this->context($request);
        if (null !== $redirect) {
            return $redirect;
        }
        if (!$active->can(RightDomain::Exchanges, RightLevel::View)) {
            return $this->redirectToRoute('app_messages');
        }
        $family = $active->getFamily();
        // 404 non révélateur : autre famille, ou mot demandé par un enfant (M-3).
        $entity = $this->access->loadInFamily($id, $active);
        if ($entity->isMemo()) {
            // Un mot n'a pas de page : il se lit dans le flux.
            return $this->redirect($this->generateUrl('app_messages').'#memo-'.$entity->getId());
        }
        $tz = new \DateTimeZone($family->getTimezone());
        $topic = $this->assembler->detail($entity, $tz, $active);

        $topics = [
            \sprintf('/families/%s/exchanges', $family->getId()),
            \sprintf('/families/%s/exchanges/%s', $family->getId(), $topic->id),
        ];
        $response = $this->render('app/messages/topic.html.twig', [
            'memberships' => $memberships,
            'activeMembership' => $active,
            'family' => $family,
            'canEdit' => $active->can(RightDomain::Exchanges, RightLevel::Edit),
            'timezone' => $family->getTimezone(),
            'topic' => $topic,
            'horizonKey' => $topic->horizon,
            'referenceDate' => $topic->concernedStart ?? $topic->deadline,
            'adults' => $this->adults($family),
            'mercureHub' => $this->hub->getPublicUrl(),
            'topics' => $topics,
        ]);
        $this->mercure->attach($response, $topics);

        return $response;
    }

    /**
     * @return array{0: list<Membership>, 1: Membership, 2: null}|array{0: list<Membership>, 1: null, 2: Response}
     */
    private function context(Request $request): array
    {
        if (!$this->security->getUser() instanceof User) {
            // La page demandée est conservée : un lien d'e-mail ouvert hors session ramenait à
            // l'accueil, jamais à la notification (constat 6.8).
            return [[], null, $this->redirectToRoute('app_login', NextTarget::loginParams($request))];
        }
        $memberships = $this->activeFamily->memberships();
        $active = $this->activeFamily->active($memberships);
        if (null === $active) {
            return [$memberships, null, $this->redirectToRoute('app_onboarding')];
        }

        return [$memberships, $active, null];
    }

    /** @return array{0: ?\DateTimeImmutable, 1: ?string} curseur « mots plus anciens » */
    private function cursor(Request $request): array
    {
        $raw = (string) $request->query->get('before', '');
        $id = (string) $request->query->get('beforeId', '');
        $before = '' !== $raw ? \DateTimeImmutable::createFromFormat(\DateTimeInterface::ATOM, $raw) : false;
        if (false === $before || !Uuid::isValid($id)) {
            return [null, null];
        }

        return [$before->setTimezone(new \DateTimeZone('UTC')), $id];
    }

    /**
     * Intercalaires du flux : jour de la **dernière activité** (l'ordre du flux), dans le fuseau de
     * la famille.
     *
     * @param list<ExchangeResource> $memos
     *
     * @return list<array{at: string, memos: list<ExchangeResource>}>
     */
    private function byDay(array $memos, \DateTimeZone $tz): array
    {
        $days = [];
        foreach ($memos as $memo) {
            $key = (new \DateTimeImmutable($memo->lastActivityAt))->setTimezone($tz)->format('Y-m-d');
            $days[$key] ??= ['at' => $memo->lastActivityAt, 'memos' => []];
            $days[$key]['memos'][] = $memo;
        }

        return array_values($days);
    }

    /**
     * Groupes de la colonne *À suivre*, dans l'ordre des horizons (la liste arrive déjà triée).
     *
     * @param list<ExchangeResource> $open
     *
     * @return list<array{key: string, items: list<ExchangeResource>}>
     */
    private function byHorizon(array $open): array
    {
        $order = [
            TopicHorizonClassifier::OVERDUE,
            TopicHorizonClassifier::THIS_WEEK,
            TopicHorizonClassifier::NEXT_3_MONTHS,
            TopicHorizonClassifier::LATER,
            TopicHorizonClassifier::UNDATED,
        ];
        $groups = array_fill_keys($order, []);
        foreach ($open as $topic) {
            $groups[$topic->horizon ?? TopicHorizonClassifier::UNDATED][] = $topic;
        }
        $result = [];
        foreach ($groups as $key => $items) {
            if ([] !== $items) {
                $result[] = ['key' => $key, 'items' => $items];
            }
        }

        return $result;
    }

    /** Les autres adultes de la famille : à qui s'adresse un mot (« Un mot pour Marc… »). */
    private function recipientNames(Family $family, Membership $me): string
    {
        $names = [];
        foreach ($this->adults($family) as $adult) {
            if ($adult['id'] !== (string) $me->getId()) {
                $names[] = $adult['name'];
            }
        }

        return implode(', ', $names);
    }

    /**
     * Parents et beaux-parents actifs : les seuls qui puissent être responsables d'un sujet.
     *
     * @return list<array{id: string, name: string}>
     */
    private function adults(Family $family): array
    {
        $adults = [];
        foreach ($this->memberships->findActiveByFamily($family) as $m) {
            if (MembershipRole::Child === $m->getRole()) {
                continue;
            }
            $adults[] = ['id' => (string) $m->getId(), 'name' => $m->getUser()->getFullName() ?: $m->getUser()->getEmail()];
        }

        return $adults;
    }
}
