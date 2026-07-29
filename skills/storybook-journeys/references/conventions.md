# Storybook Journey Conventions

Folder layout, naming, storyboard options, and discovery defaults. Read when placing or structuring journey stories.

## Discovery defaults

If unknown, assume React, CSF (`*.stories.tsx`), MSW via `parameters.msw.handlers`, and `play` with `userEvent` + canvas role/label queries. Ask only when Storybook framework, router, data client, or MSW setup is required to implement.

## Folder & naming

**Option A — dedicated journeys folder**

- `src/stories/journeys/<JourneyName>/<JourneyName>.stories.tsx`
- `src/stories/journeys/<JourneyName>/mocks.ts`
- `src/stories/journeys/<JourneyName>/fixtures.ts`

**Option B — co-locate with pages**

- `src/pages/<RouteOrPage>.journey.stories.tsx`
- `src/pages/<RouteOrPage>.mocks.ts`

Titles use product language: `Journeys/Auth/Signup`, `Journeys/Checkout/HappyPath`. Use `layout: 'fullscreen'` for page journeys unless requested otherwise.

## Storyboard presentation

When the user says "storyboard", implement at least one:

| Option | Shape |
|--------|-------|
| A) Multiple stories as steps | `Step1_EnterDetails`, `Step2_ConfirmEmail`, … |
| B) Docs page sequencing stories | MDX doc ordering steps (if repo uses docs) |
| C) One story, multiple play chapters | Only if a single mounted flow works; prefer A |

## Deliverables

1. Page-level story file(s) for the journey
2. MSW handlers per state (success / fail / edge)
3. `play` for at least the happy path
4. Journey harness (providers/router/query) if needed
5. Optional MDX storyboard and Test Runner CI wiring
