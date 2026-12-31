<?php

declare(strict_types=1);

namespace App\Dto\Custody;

use ApiPlatform\Metadata\ApiResource;
use ApiPlatform\Metadata\Delete;
use ApiPlatform\Metadata\Get;
use ApiPlatform\Metadata\Post;
use ApiPlatform\Metadata\Put;
use App\State\Custody\HolidayPlanActionProcessor;
use App\State\Custody\HolidayPlanDraftProcessor;
use App\State\Custody\HolidayPlanProvider;

/**
 * Planning d'une période de vacances et, pour les deux parents du rythme, la discussion en cours
 * (spec planning-vacances §3–§4). Un envoi ou une clôture ne changent pas le planning en vigueur ;
 * seule l'acceptation l'applique.
 */
#[ApiResource(
    shortName: 'HolidayPlan',
    operations: [
        new Get(uriTemplate: '/holidays/{id}/plan', provider: HolidayPlanProvider::class),
        new Post(
            uriTemplate: '/holidays/{id}/plan/versions',
            status: 201,
            input: HolidayPlanVersionRequest::class,
            read: false,
            processor: HolidayPlanActionProcessor::class,
            name: 'holiday_plan_send',
        ),
        new Post(
            uriTemplate: '/holidays/{id}/plan/accept',
            status: 200,
            input: HolidayPlanAcceptRequest::class,
            read: false,
            processor: HolidayPlanActionProcessor::class,
            name: 'holiday_plan_accept',
        ),
        new Post(
            uriTemplate: '/holidays/{id}/plan/close',
            status: 200,
            input: false,
            read: false,
            processor: HolidayPlanActionProcessor::class,
            name: 'holiday_plan_close',
        ),
        new Put(
            uriTemplate: '/holidays/{id}/plan/draft',
            input: HolidayPlanVersionRequest::class,
            read: false,
            processor: HolidayPlanDraftProcessor::class,
            name: 'holiday_plan_draft_save',
        ),
        new Delete(
            uriTemplate: '/holidays/{id}/plan/draft',
            read: false,
            output: false,
            processor: HolidayPlanDraftProcessor::class,
            name: 'holiday_plan_draft_discard',
        ),
    ],
)]
class HolidayPlanResource
{
    /** Identifiant de la période. */
    public string $id = '';

    /** `to_plan`, `draft`, `awaiting_me`, `awaiting_other`, `planned` ou `past` — vu par l'appelant. */
    public string $state = 'to_plan';

    /** Genre de la règle en vigueur ; `null` si le rythme habituel s'applique. */
    public ?string $ruleKind = null;

    /**
     * Le planning en vigueur relu en passages ; `null` sans règle ou sans rythme.
     *
     * @var array{template: string, firstSlot: string, handovers: list<array{date: string, time: string|null}>}|null
     */
    public ?array $currentPlan = null;

    /** L'appelant est l'un des deux parents du rythme. */
    public bool $canNegotiate = false;

    /** L'autre parent peut recevoir une proposition (membre actif). */
    public bool $canPropose = false;

    /**
     * Discussion ouverte — `null` s'il n'y en a pas, ou si l'appelant n'est pas parent du rythme.
     * `changes` compare chaque version à la précédente (la première, au planning en vigueur).
     *
     * @var array{id: string, versions: list<array{number: int, authorMembershipId: string|null, authorSlot: string|null, plan: array<string, mixed>, note: string|null, sentAt: string, countA: int, countB: int, changes: list<array{startDate: string, endDate: string, fromSlot: string, toSlot: string}>}>}|null
     */
    public ?array $discussion = null;

    /**
     * Brouillon de l'appelant, privé — `null` s'il n'en a pas ou n'est pas parent du rythme.
     *
     * @var array{plan: array<string, mixed>, note: string|null, updatedAt: string}|null
     */
    public ?array $draft = null;
}
