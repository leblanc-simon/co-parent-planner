<?php

declare(strict_types=1);

namespace App\Controller;

use App\Entity\CustodyPattern;
use App\Entity\HolidayProposal;
use App\Entity\Membership;
use App\Entity\SchoolHoliday;
use App\Entity\User;
use App\Enum\HolidayRuleKind;
use App\Enum\RightDomain;
use App\Enum\RightLevel;
use App\Exception\CustodyInputException;
use App\Repository\ChildRepository;
use App\Repository\CustodyExceptionRepository;
use App\Repository\CustodyPatternRepository;
use App\Repository\HolidayConstraintRepository;
use App\Repository\HolidayProposalRepository;
use App\Repository\SchoolHolidayRepository;
use App\Security\Custody\CustodyAccess;
use App\Service\Custody\HolidayConstraintConflicts;
use App\Service\Custody\HolidayPlanNegotiation;
use App\Service\Custody\HolidayPlanPresenter;
use App\Service\Custody\HolidayPlanPreview;
use App\Service\Custody\HolidayPlanPreviewer;
use App\Service\Custody\HolidayPlanTemplates;
use App\Service\Custody\RuleValidator;
use App\Web\ActiveFamilyResolver;
use App\Web\HolidayPlanConstraints;
use App\Web\HolidayPlanForm;
use App\Web\HolidayPlanFrise;
use App\Web\MercureSubscription;
use App\Web\NextTarget;
use App\Web\ParentInitials;
use Psr\Clock\ClockInterface;
use Symfony\Bundle\FrameworkBundle\Controller\AbstractController;
use Symfony\Bundle\SecurityBundle\Security;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Mercure\HubInterface;
use Symfony\Component\Routing\Attribute\Route;
use Symfony\Contracts\Translation\TranslatorInterface;

/**
 * Planning des vacances (spec planning-vacances §8) en rendu serveur : liste des périodes, puis une
 * page par période — planning en vigueur en lecture, ou éditeur. L'éditeur est un formulaire `GET`
 * rechargé dans un `<turbo-frame>` ; rien n'est écrit ici, l'application passe par l'API (Stimulus
 * `holiday-plan`), comme toutes les mutations du front web.
 */
final class HolidayPlanController extends AbstractController
{
    public function __construct(
        private readonly Security $security,
        private readonly ActiveFamilyResolver $activeFamily,
        private readonly CustodyPatternRepository $patterns,
        private readonly SchoolHolidayRepository $holidays,
        private readonly CustodyExceptionRepository $exceptions,
        private readonly HolidayPlanPreviewer $previewer,
        private readonly HolidayPlanTemplates $templates,
        private readonly RuleValidator $validator,
        private readonly ParentInitials $parentInitials,
        private readonly HolidayConstraintRepository $constraints,
        private readonly HolidayConstraintConflicts $conflicts,
        private readonly ChildRepository $children,
        private readonly HolidayProposalRepository $proposals,
        private readonly HolidayPlanPresenter $presenter,
        private readonly HubInterface $hub,
        private readonly MercureSubscription $mercure,
        private readonly ClockInterface $clock,
        private readonly TranslatorInterface $translator,
    ) {
    }

    #[Route('/garde/vacances', name: 'app_holiday_plans', methods: ['GET'])]
    public function index(Request $request): Response
    {
        $access = $this->access($request);
        if ($access instanceof Response) {
            return $access;
        }
        [$active, $base] = $access;
        if (!$base['canView']) {
            return $this->render('app/holiday_plans.html.twig', $base);
        }

        $family = $active->getFamily();
        $pattern = $this->patterns->findOneByFamily($family);
        $today = $this->today($family->getTimezone());
        $upcoming = [];
        $past = [];
        // Les discussions ne se montrent qu'aux deux parents du rythme : pour tout autre membre,
        // la liste reste celle des plannings en vigueur.
        $open = null !== CustodyAccess::slotOf($pattern, $active) ? $this->proposals->findOpenByFamily($family) : [];
        foreach ($this->holidays->findByFamily($family) as $holiday) {
            $row = [
                'holiday' => $holiday,
                'plan' => null,
                'preview' => null,
                'state' => $this->presenter->state($holiday, $open[(string) $holiday->getId()] ?? null, $pattern, $active),
            ];
            if ($holiday->getEndDate()->format('Y-m-d') < $today) {
                $past[] = $row;
                continue;
            }
            if (null !== $pattern && null !== $holiday->getRule()) {
                $row['plan'] = $this->previewer->currentPlan($pattern, $holiday);
                $row['preview'] = null === $row['plan'] ? null : $this->previewer->preview($pattern, $holiday, $row['plan']);
            }
            $upcoming[] = $row;
        }

        return $this->render('app/holiday_plans.html.twig', $base + [
            'pattern' => $pattern,
            'upcoming' => $upcoming,
            'past' => array_reverse($past),
            'otherName' => self::name(HolidayPlanNegotiation::counterpart($pattern, $active)),
        ] + $this->parents($pattern));
    }

    #[Route('/garde/vacances/{id}', name: 'app_holiday_plan', requirements: ['id' => '[0-9a-fA-F-]{36}'], methods: ['GET'])]
    public function show(Request $request, string $id): Response
    {
        $access = $this->access($request);
        if ($access instanceof Response) {
            return $access;
        }
        [$active, $base] = $access;
        if (!$base['canView']) {
            return $this->render('app/holiday_plans.html.twig', $base);
        }

        $family = $active->getFamily();
        // Identifiant inconnu ou d'une autre famille : même réponse, sans rien révéler.
        $holiday = $this->holidays->findInFamily($id, $family) ?? throw $this->createNotFoundException();
        $pattern = $this->patterns->findOneByFamily($family);
        $isPast = $holiday->getEndDate()->format('Y-m-d') < $this->today($family->getTimezone());
        $common = $base + [
            'holiday' => $holiday,
            'pattern' => $pattern,
            'isPast' => $isPast,
            'today' => $this->today($family->getTimezone()),
        ] + $this->parents($pattern);

        if (null === $pattern) {
            return $this->render('app/holiday_plan.html.twig', $common + ['mode' => 'no_pattern']);
        }

        $current = $this->previewer->currentPlan($pattern, $holiday);
        // La discussion n'existe que pour les deux parents du rythme (spec V-5) ; `$other` est
        // l'autre parent s'il peut répondre — sans lui, reste l'application directe.
        $mySlot = CustodyAccess::slotOf($pattern, $active);
        $other = HolidayPlanNegotiation::counterpart($pattern, $active);
        $open = null !== $mySlot ? $this->proposals->findOpen($holiday) : null;
        $common += [
            'canPropose' => null !== $other && !$isPast,
            'otherName' => self::name($other),
            'discussion' => null === $open ? null : $this->discussion($pattern, $open, $active),
        ];

        $editing = $base['canEdit'] && !$isPast
            && (null !== $open ? $request->query->has('edit') : (null === $current || $request->query->has('edit')));
        if (!$editing) {
            $preview = null === $current ? null : $this->previewer->preview($pattern, $holiday, $current);
            // Hors édition, la page suit en direct ce que fait l'autre parent (signal sans contenu).
            $topic = \sprintf('/families/%s/custody', $family->getId());
            $response = $this->render('app/holiday_plan.html.twig', $common + [
                'mode' => 'read',
                'plan' => $current,
                'preview' => $preview,
                'frise' => null === $preview ? null : $this->frise($holiday, $preview),
                'rows' => self::rows($current),
                'mercureHub' => $this->hub->getPublicUrl(),
                'custodyTopic' => $topic,
            ] + $this->constraints($holiday, $pattern, $active, $preview, $isPast));
            $this->mercure->attach($response, [$topic]);

            return $response;
        }

        // Une réponse part de la dernière version reçue, pas du planning en vigueur.
        $seed = $open?->lastVersion()?->getPlan();
        $form = HolidayPlanForm::fromQuery(
            $request->query->all(),
            $holiday,
            $pattern,
            $this->templates,
            null === $seed ? $current : HolidayPlanPreviewer::normalize($seed),
        );
        $preview = null;
        $error = null;
        if (null !== $form->plan) {
            try {
                $this->validator->validate(HolidayRuleKind::Planned, $form->plan, $holiday->getStartDate(), $holiday->getEndDate());
                $preview = $this->previewer->preview($pattern, $holiday, $form->plan);
            } catch (CustodyInputException $e) {
                // La saisie reste affichée telle quelle ; le message dit ce qui ne va pas.
                $error = $e->detailKey();
            }
        }

        return $this->render('app/holiday_plan.html.twig', $common + [
            'mode' => 'edit',
            'form' => $form,
            'plan' => $form->plan,
            'preview' => $preview,
            'frise' => null === $preview ? null : $this->frise($holiday, $preview),
            'rows' => self::rows($form->plan),
            'error' => $error,
            'hasCurrent' => null !== $current || null !== $open,
            'templates' => RuleValidator::TEMPLATES,
        ] + $this->constraints($holiday, $pattern, $active, $preview, false));
    }

    /**
     * Le fil d'une discussion pour l'écran : une entrée par version, avec sa frise, et à qui est
     * le tour. Le mot d'accompagnement est déchiffré ici, pour les deux parents seulement.
     *
     * @return array{turnIsMine: bool, lastNumber: int, entries: list<array<string, mixed>>}
     */
    private function discussion(CustodyPattern $pattern, HolidayProposal $proposal, Membership $viewer): array
    {
        $entries = [];
        foreach ($this->presenter->thread($pattern, $proposal) as $entry) {
            $version = $entry['version'];
            $entries[] = [
                'number' => $version->getNumber(),
                'authorSlot' => $entry['authorSlot'],
                'mine' => true === $version->getAuthorMembership()?->getId()->equals($viewer->getId()),
                'note' => $version->getNote(),
                'sentAt' => $version->getSentAt(),
                'preview' => $entry['preview'],
                'changes' => $entry['changes'],
                'frise' => HolidayPlanFrise::build($proposal->getSchoolHoliday(), $entry['preview'], []),
            ];
        }
        $last = $entries[\count($entries) - 1] ?? null;

        return [
            'turnIsMine' => null !== $last && !$last['mine'],
            'lastNumber' => (int) ($last['number'] ?? 0),
            'entries' => $entries,
        ];
    }

    private static function name(?Membership $member): string
    {
        return null === $member ? '' : ($member->getUser()->getFullName() ?: $member->getUser()->getEmail());
    }

    /**
     * Contraintes de la période et leurs conflits avec le planning affiché. **Rien** pour le rôle
     * enfant (spec V-8) : ni la liste, ni les couloirs, ni les conflits.
     *
     * @return array{constraints: array<string, mixed>|null}
     */
    private function constraints(SchoolHoliday $holiday, CustodyPattern $pattern, Membership $active, ?HolidayPlanPreview $preview, bool $isPast): array
    {
        if ($active->getRole()->isChild()) {
            return ['constraints' => null];
        }
        $list = $this->constraints->findByHoliday($holiday);
        $canWrite = !$isPast && null !== CustodyAccess::slotOf($pattern, $active);

        return ['constraints' => HolidayPlanConstraints::build(
            $holiday,
            $list,
            null === $preview ? [] : $this->conflicts->find($pattern, $list, $preview->days),
            $pattern,
            $active,
            $active->can(RightDomain::ChildrenNotes, RightLevel::View),
        ) + [
            'canWrite' => $canWrite,
            'children' => $canWrite ? HolidayPlanConstraints::childOptions($this->children->findByFamily($holiday->getFamily())) : [],
        ]];
    }

    /**
     * Garde commune aux deux pages : session, famille active, type de famille, droit `custody`.
     * Sans droit de lecture, **aucune** donnée de garde n'est calculée (même règle que `/garde`).
     *
     * @return Response|array{Membership, array<string, mixed>}
     */
    private function access(Request $request): Response|array
    {
        if (!$this->security->getUser() instanceof User) {
            return $this->redirectToRoute('app_login', NextTarget::loginParams($request));
        }
        $memberships = $this->activeFamily->memberships();
        $active = $this->activeFamily->active($memberships);
        if (null === $active) {
            return $this->redirectToRoute('app_onboarding');
        }
        $family = $active->getFamily();
        $intact = !$family->getType()->hasCustody();

        return [$active, [
            'memberships' => $memberships,
            'activeMembership' => $active,
            'family' => $family,
            'intact' => $intact,
            'canView' => !$intact && $active->can(RightDomain::Custody, RightLevel::View),
            'canEdit' => !$intact && $active->can(RightDomain::Custody, RightLevel::Edit),
        ]];
    }

    /**
     * Noms et initiales des deux parents du rythme, résolus au même endroit que sur `/garde`.
     *
     * @return array{parentNames: array{A: string, B: string}, initials: array{A: string, B: string}}
     */
    private function parents(?CustodyPattern $pattern): array
    {
        $name = static fn (?Membership $parent): string => null === $parent ? '' : ($parent->getUser()->getFullName() ?: $parent->getUser()->getEmail());
        $names = [
            'A' => $name($pattern?->getParentA()) ?: $this->translator->trans('web.garde.parent_fallback.a'),
            'B' => $name($pattern?->getParentB()) ?: $this->translator->trans('web.garde.parent_fallback.b'),
        ];

        return ['parentNames' => $names, 'initials' => $this->parentInitials->pair($names['A'], $names['B'])];
    }

    /**
     * @return array<string, mixed>
     */
    private function frise(SchoolHoliday $holiday, HolidayPlanPreview $preview): array
    {
        return HolidayPlanFrise::build(
            $holiday,
            $preview,
            $this->exceptions->findOverlapping($holiday->getFamily(), $holiday->getStartDate(), $holiday->getEndDate()),
        );
    }

    /**
     * Lignes de passage : chaque passage bascule du parent courant vers l'autre.
     *
     * @param array{firstSlot: string, handovers: list<array{date: string, time: ?string}>}|null $plan
     *
     * @return list<array{date: string, time: ?string, from: string, to: string}>
     */
    private static function rows(?array $plan): array
    {
        $rows = [];
        $slot = $plan['firstSlot'] ?? 'A';
        foreach ($plan['handovers'] ?? [] as $handover) {
            $next = 'A' === $slot ? 'B' : 'A';
            $rows[] = $handover + ['from' => $slot, 'to' => $next];
            $slot = $next;
        }

        return $rows;
    }

    private function today(string $timezone): string
    {
        return $this->clock->now()->setTimezone(new \DateTimeZone($timezone))->format('Y-m-d');
    }
}
