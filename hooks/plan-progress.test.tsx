import { expect, mock, test } from 'claude-code/testing'

import { buildPlan, isClosedPlanMd, parseStateLink } from './plan-progress'

const PLAN = `# Skills genéricas

## Status

- **Status:** In progress
- **Type:** CHANGE
- **Risk:** Moderate
- **Mode:** Staged

## Acceptance criteria

- [x] **AC01 — Uno**
  - **Tested in:** x
- [x] **AC02 — Dos**
- [ ] **AC03 — Tres**

## Stages

- [x] **S01 — Datos**
  - **Review:** round 1 · \`2300c91\` · no blockers → [review](review.md#s01) · Claude Code · opus · low · 2 min · 102k; round 2 · \`f7376a8\` · ok · 1 min · 68k
  - [x] [T01 — Primera](tasks/T01-a.md)
  - [x] [T02 — Segunda](tasks/T02-b.md)

- [ ] **S02 — Logs**
  - [ ] [T03 — Tercera](tasks/T03-c.md)
`

const T01 = `# T01

- **Estimate:** 95-120k · \`x.md\`

## Implemented

Claude Code · sonnet · \`5bdfe73\` · 1 min · 82k · locations: 0 outside
`
const T02 = `- **Estimate:** 80-100k → 60-70k · otra

## Implemented

Claude Code · sonnet · \`abc\` · 3 min · 90k · locations: 0
`
const T03 = `- **Estimate:** 70-90k · z

## Implemented

Pending
`

test('the parser reads stages, tasks, estimates and actuals', () => {
  const view = buildPlan('2026-12-05-generic-skills', PLAN, {
    'tasks/T01-a.md': T01,
    'tasks/T02-b.md': T02,
    'tasks/T03-c.md': T03,
  })

  expect(view.criteriaDone).toBe(2)
  expect(view.criteriaTotal).toBe(3)
  expect(view.stages.map(s => [s.id, s.isDone])).toEqual([
    ['S01', true],
    ['S02', false],
  ])
  const [t1, t2] = view.stages[0]?.tasks ?? []
  expect(t1?.estimate).toEqual([95000, 120000])
  expect(t1?.actual).toBe(82000)
  expect(t2?.estimate).toEqual([60000, 70000])
  expect(t2?.actual).toBe(90000)
  expect(view.stages[1]?.tasks[0]?.actual).toBeNull()
  expect(view.actual).toBe(172000)
  expect(view.estimate).toEqual([225000, 280000])
})

const NEW_PLAN = `# Plan nuevo

## Status

- **Status:** In progress
- **Type · Risk · Mode:** CHANGE · Moderate · Staged
- **Created · Approved · Closed · Updated:** 2026-12-09 · 2026-12-09 — chat · — · 2026-12-09

## Stages

### S01 — Primero ✓

- **Review:** round 1 · no blockers → [review](review.md#s01--round-1)

- [x] **AC01 — Uno**
  When X → the system does Y.
  Tested in the endpoint · Evidence: \`t\` · commit \`abc1234\`

- [x] [T01 — Primera](tasks/T01-a.md) · 108k / 115-140k

### S02 — Segundo

- [ ] **AC02 — Dos**
  If it fails → the system says so.
- [x] **AC03 — Tres**
  Done already.

- [x] [T02 — Segunda](tasks/T02-b.md)
- [ ] [T03 — Tercera](tasks/T03-c.md)
`

const NEW_T01 = `# T01

- **Estimate:** 115-140k

## Implemented

- **Tokens:** 108k
`
const NEW_T02 = `# T02

- **Estimate:** 70-90k · correction 30-40k

## Implemented

- **Executor:** Claude Code · sonnet
- **Tokens:** 95k
`
const NEW_T03 = `# T03

- **Estimate:** 70-90k → 120-150k (after T02)

## Implemented

—
`

test('the parser reads the new plan format', () => {
  const view = buildPlan('2026-12-09-new', NEW_PLAN, {
    'tasks/T01-a.md': NEW_T01,
    'tasks/T02-b.md': NEW_T02,
    'tasks/T03-c.md': NEW_T03,
  })

  expect(view.criteriaDone).toBe(2)
  expect(view.criteriaTotal).toBe(3)
  expect(view.stages.map(s => [s.id, s.title, s.isDone])).toEqual([
    ['S01', 'Primero', true],
    ['S02', 'Segundo', false],
  ])
  const [t1] = view.stages[0]?.tasks ?? []
  const [t2, t3] = view.stages[1]?.tasks ?? []
  expect(t1?.actual).toBe(108000)
  expect(t1?.estimate).toEqual([115000, 140000])
  expect(t2?.actual).toBe(95000)
  expect(t2?.estimate).toEqual([70000, 90000])
  expect(t3?.actual).toBeNull()
  expect(t3?.estimate).toEqual([120000, 150000])
  expect(view.actual).toBe(203000)
})

test('the real cost of a done task comes from its index line when the file has none', () => {
  const md = '# P\n\n## Stages\n\n### S01 — A ✓\n\n- [x] [T01 — a](tasks/T01-a.md) · 108k / 115-140k\n'
  const view = buildPlan('x', md, {})

  expect(view.stages[0]?.tasks[0]?.actual).toBe(108000)
})

test('a thousands separator in the real cost, the estimate and Tokens is read', () => {
  const md = '# P\n\n## Stages\n\n### S01 — A\n\n- [x] [T01 — a](tasks/T01-a.md) · 1.200k / 1,100-1.400k\n- [x] [T02 — b](tasks/T02-b.md)\n'
  const view = buildPlan('x', md, {
    'tasks/T02-b.md': '- **Estimate:** 1.100-1,400k\n\n## Implemented\n\n- **Tokens:** 1.250k\n',
  })
  const [t1, t2] = view.stages[0]?.tasks ?? []

  expect(t1?.actual).toBe(1200000)
  expect(t2?.actual).toBe(1250000)
  expect(t2?.estimate).toEqual([1100000, 1400000])
})

test('a chained re-estimate is read as its last range', () => {
  const view = buildPlan('x', '# P\n\n## Stages\n\n### S01 — A\n\n- [ ] [T01 — a](tasks/T01-a.md)\n', {
    'tasks/T01-a.md':
      '- **Estimate:** 40-60k → 70-90k (after T01) → 90-110k (after T03) · correction 10-20k\n\n## Implemented\n\n—\n',
  })

  expect(view.stages[0]?.tasks[0]?.estimate).toEqual([90000, 110000])
})

test('a plan with no task links shows its stages alone', () => {
  const view = buildPlan('x', '# Mini\n\n## Stages\n\n- [ ] **S01 — Solo**\n', {})

  expect(view.stages).toHaveLength(1)
  expect(view.stages[0]?.tasks).toEqual([])
  expect(view.estimate).toBeNull()
})

test('state.md links tell an active plan from a closed one', () => {
  expect(parseStateLink('- **Plan:** [a](../docs/plans/2026-01-01-a/plan.md) in progress'))
    .toEqual({ folder: '2026-01-01-a', isClosed: false })
  expect(parseStateLink('- **Plan:** none; last closed [a](../docs/plans/2026-01-01-a/summary.md)'))
    .toEqual({ folder: '2026-01-01-a', isClosed: true })
  expect(parseStateLink('- **Plan:** `docs/plans/2026-01-01-b/plan.md` (Staged, S03 in progress)'))
    .toEqual({ folder: '2026-01-01-b', isClosed: false })
  expect(parseStateLink('- **Plan:** none; last closed `docs/plans/2026-01-01-a/summary.md`'))
    .toEqual({ folder: '2026-01-01-a', isClosed: true })
  expect(parseStateLink('- **Plan:** none')).toBeNull()
})

test('a plan.md header with status Closed or Discarded is a closed plan, in both languages', () => {
  expect(isClosedPlanMd('# P\n\n## Status\n\n- **Status:** Closed\n')).toBe(true)
  expect(isClosedPlanMd('# P\n\n## Status\n\n- **Status:** Discarded\n')).toBe(true)
  expect(isClosedPlanMd('# P\n\n## Estado\n\n- **Estado:** Cerrada\n')).toBe(true)
  expect(isClosedPlanMd('# P\n\n## Estado\n\n- **Estado:** Descartada\r\n')).toBe(true)
})

test('a plan.md header with any other status stays open', () => {
  expect(isClosedPlanMd('# P\n\n- **Status:** In progress\n')).toBe(false)
  expect(isClosedPlanMd('# P\n\n- **Status:** Approved\n')).toBe(false)
  expect(isClosedPlanMd('# P\n\n- **Estado:** En curso\n')).toBe(false)
  expect(isClosedPlanMd('# P\n\nno status line, Closed in the text\n')).toBe(false)
})

const BAND = {
  plugin: 'cazul-ai',
  component: 'AbovePrompt',
  props: { hasSurvey: false, isCollapsed: false, isWorking: false },
} as const

test('the band leaves the row to the engine with no plan and no runs', async ($, on) => {
  on('ui.render', ($, e) => {
    const { Text } = $.ui.resolve(e)

    return <Text>engine</Text>
  })

  const ui = await $.ui.mount({ ...BAND, surface: 'desktop' } as never)

  expect((await ui.find({ type: 'Text', text: /engine/ }))?.text).toBe('engine')
  await ui.unmount()
})

test('the band names a run with no task id as a subagent, in English', async ($, on) => {
  mock.clock(on, { now: 1000 })
  on('agent.spawn', () => ({ agentId: 'a1', model: 'sonnet' }) as never)

  await $.agent.spawn({
    prompt: 'review the diff',
    description: 'review',
    subagentType: 'cazul-ai:reviewer',
    model: 'sonnet',
  } as never)
  const ui = await $.ui.mount({ ...BAND, surface: 'desktop' } as never)

  expect((await ui.find({ type: 'Text', text: /reviewer/ }))?.text).toBe('subagent · reviewer · sonnet ')
  await ui.unmount()
})

test('with a plan and no runs the band shows its stage and criteria in English', async ($, on) => {
  const clock = mock.clock(on, { now: 1000 })
  const files: Record<string, string> = {
    'state.md': '- **Plan:** [a](../docs/plans/2026-12-09-new/plan.md)\n',
    'plan.md': NEW_PLAN,
  }
  on('session.root', () => ({ value: '/repo' }) as never)
  on('fs.read', (_, e) => {
    const path = String((e as { path: string }).path).replace(/\\/g, '/')
    const name = path.slice(path.lastIndexOf('/') + 1)

    return { value: files[name] ?? null } as never
  })
  on('agent.spawn', () => ({ agentId: 'a1', model: 'sonnet' }) as never)
  on('agent.report', (_, e) => e as never)
  await $.agent.spawn({ prompt: 'x', description: 'x', subagentType: 'r' } as never)
  await $.agent.report({ agentId: 'a1', text: 'done' } as never)
  await clock.advance(1000)

  const ui = await $.ui.mount({ ...BAND, surface: 'desktop' } as never)

  expect((await ui.find({ type: 'Text', text: /S02/ }))?.text).toBe(
    'new · S02 Segundo · criteria 2/3 · 108k',
  )
  await ui.unmount()
})

test('the band hides a plan linked from state.md whose plan.md status is Closed', async ($, on) => {
  const clock = mock.clock(on, { now: 1000 })
  const files: Record<string, string> = {
    'state.md': '- **Plan:** [a](../docs/plans/2026-12-09-new/plan.md)\n',
    'plan.md': `# Plan\n\n## Status\n\n- **Status:** Closed\n\n${NEW_PLAN}`,
  }
  on('session.root', () => ({ value: '/repo' }) as never)
  on('fs.read', (_, e) => {
    const path = String((e as { path: string }).path).replace(/\\/g, '/')
    const name = path.slice(path.lastIndexOf('/') + 1)

    return { value: files[name] ?? null } as never
  })
  on('ui.render', ($, e) => {
    const { Text } = $.ui.resolve(e)

    return <Text>engine</Text>
  })
  on('agent.spawn', () => ({ agentId: 'a1', model: 'sonnet' }) as never)
  on('agent.report', (_, e) => e as never)
  await $.agent.spawn({ prompt: 'x', description: 'x', subagentType: 'r' } as never)
  await $.agent.report({ agentId: 'a1', text: 'done' } as never)
  await clock.advance(1000)

  const ui = await $.ui.mount({ ...BAND, surface: 'desktop' } as never)

  expect(await ui.find({ type: 'Text', text: /S02/ })).toBeUndefined()
  await ui.unmount()
})

test('two usages 500 tokens apart make one write',async ($, on) => {
  const clock = mock.clock(on, { now: 1000 })
  let writes = 0
  on('state.set', (_, e, next) => {
    if ((e as { key?: string }).key === 'runs') writes += 1

    return next(e)
  })
  on('agent.spawn', () => ({ agentId: 'a1', model: 'sonnet' }) as never)
  on('turn.step', async function* (_, e) {
    const tokens = (e as { index: number }).index === 0 ? 10000 : 10500

    return {
      turnId: 't',
      index: (e as { index: number }).index,
      answer: '',
      toolUses: [],
      stopReason: 'end_turn',
      usage: {
        input_tokens: tokens,
        output_tokens: 0,
        cache_read_input_tokens: 0,
        cache_creation_input_tokens: 0,
        model: 'm',
      },
    } as never
  })

  await $.agent.spawn({
    prompt: 'do T04',
    description: 'T04 implement',
    subagentType: 'cazul-ai:implementer',
  } as never)
  const afterSpawn = writes
  await clock.advance(3000)
  const step = async (index: number) => {
    const stream = $.turn.step({
      turnId: 't',
      index,
      model: 'm',
      messageCount: 1,
      agentId: 'a1',
    } as never)
    for await (const chunk of stream) void chunk
    await stream.result
  }
  await step(0)
  await step(1)

  expect(writes - afterSpawn).toBe(1)
})

const agentInfo = (id: string, taskStatus: string) => ({ id, taskStatus }) as never

const spawnRun = async ($: any, on: any, list: () => unknown[] | Error) => {
  const clock = mock.clock(on, { now: 1000 })
  on('agent.spawn', () => ({ agentId: 'a1', model: 'sonnet' }) as never)
  on('agent.list', () => {
    const l = list()
    if (l instanceof Error) throw l

    return { value: l } as never
  })
  await $.agent.spawn({ prompt: 'x', description: 'x', subagentType: 'r' } as never)

  return clock
}

const hasRow = async ($: any): Promise<boolean> => {
  const ui = await $.ui.mount({ ...BAND, surface: 'desktop' } as never)
  const found = await ui.find({ type: 'Text', text: /subagent/ })
  await ui.unmount()

  return Boolean(found)
}

test('the band drops a run whose agent completed without a report', async ($, on) => {
  const clock = await spawnRun($, on, () => [agentInfo('a1', 'completed')])

  await clock.advance(60000)

  expect(await hasRow($)).toBe(false)
})

test('the band keeps a run while its agent is running', async ($, on) => {
  const clock = await spawnRun($, on, () => [agentInfo('a1', 'running')])

  await clock.advance(60000)

  expect(await hasRow($)).toBe(true)
})

test('the band drops a run whose agent is gone from the list', async ($, on) => {
  const clock = await spawnRun($, on, () => [])

  await clock.advance(60000)

  expect(await hasRow($)).toBe(false)
})
