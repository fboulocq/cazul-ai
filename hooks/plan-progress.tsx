import { atom, read, update } from 'claude-code'
import type { EngineInterface, Register } from 'claude-code'

import type { PlanView, Range, Run, StageView, TaskView } from '../types'

const CAP = 180000
const WARN_AT = 150000
const ERROR_AT = 170000
const DEBOUNCE_MS = 500
const WRITE_EVERY_TOKENS = 1000
const WRITE_EVERY_MS = 2000

// Change a tag when the shape of what it stores changes: an earlier version's
// value is then declined.
const plan = atom({ plugin: 'cazul-ai', key: 'plan' } as const, null, {
  shape: 'plan-2',
})
const runs = atom({ plugin: 'cazul-ai', key: 'runs' } as const, [], {
  shape: 'runs-1',
})
const minute = atom({ plugin: 'cazul-ai', key: 'minute' } as const, 0)

// ---------------------------------------------------------------- parsing

type TaskRef = {
  id: string
  path: string
  actual: number | null
}
type StageDraft = {
  id: string
  title: string
  isDone: boolean
  refs: TaskRef[]
}
export type PlanDraft = {
  criteriaDone: number
  criteriaTotal: number
  stages: StageDraft[]
}

// A number of thousands of tokens; `.` or `,` separate its thousands, as in the checker.
const NUM = '\\d+(?:[.,]\\d{3})*'
const thousands = (digits: string | undefined): number =>
  Number((digits ?? '0').replace(/[.,]/g, '')) * 1000

export function parsePlanMd(text: string): PlanDraft {
  const lines = text.split(/\r?\n/)
  const draft: PlanDraft = {
    criteriaDone: 0,
    criteriaTotal: 0,
    stages: [],
  }
  let inStages = false
  let stage: StageDraft | undefined
  for (const line of lines) {
    const criterion = /^\s*- \[( |x)\] \*\*AC\d+/.exec(line)
    if (criterion) {
      draft.criteriaTotal += 1
      if (criterion[1] === 'x') draft.criteriaDone += 1
    }
    if (/^## /.test(line)) {
      inStages = /^## Stages\b/.test(line)
      continue
    }
    if (!inStages) continue
    // Old: `- [x] **S01 — title**`; new: `### S01 — title ✓`.
    const oldStage = /^- \[( |x)\] \*\*(S\d+) — (.+?)\*\*/.exec(line)
    const newStage = /^### (S\d+) — (.+?)( ✓)?\s*$/.exec(line)
    if (oldStage || newStage) {
      const created: StageDraft = {
        id: (oldStage ? oldStage[2] : newStage?.[1]) ?? '',
        title: (oldStage ? oldStage[3] : newStage?.[2]) ?? '',
        isDone: oldStage ? oldStage[1] === 'x' : Boolean(newStage?.[3]),
        refs: [],
      }
      stage = created
      draft.stages.push(created)
      continue
    }
    if (!stage) continue
    const t = /^\s*- \[[ x]\] \[(T\d+) — .+?\]\(([^)]+)\)(.*)$/.exec(line)
    if (t) {
      const real = new RegExp(`·\\s*(${NUM})k\\s*\\/`).exec(t[3] ?? '')
      stage.refs.push({
        id: t[1] ?? '',
        path: t[2] ?? '',
        actual: real ? thousands(real[1]) : null,
      })
    }
  }
  return draft
}

export function parseTaskFile(text: string): {
  estimate: Range | null
  actual: number | null
} {
  // `· correction <lo>-<hi>k` is a later round, not the estimate; `→ <lo>-<hi>k`
  // is a re-estimate and replaces the original.
  const estLine = /^- \*\*Estimate:\*\*[ \t]*(.+)$/m.exec(text)?.[1] ?? ''
  const estimateText = estLine.split(/·\s*correction/i)[0] ?? ''
  const ranges = [
    ...estimateText.matchAll(new RegExp(`(${NUM})\\s*-\\s*(${NUM})k`, 'g')),
  ]
  const last = ranges[ranges.length - 1]
  const estimate: Range | null = last
    ? [thousands(last[1]), thousands(last[2])]
    : null
  const lines = text.split(/\r?\n/)
  const at = lines.findIndex(l => /^## Implemented\b/.test(l))
  const body = at < 0 ? [] : lines.slice(at + 1)
  const end = body.findIndex(l => /^## /.test(l))
  const implemented = end < 0 ? body : body.slice(0, end)
  // New: `- **Tokens:** 82k`; old: the first line, `... · 82k · ...`.
  const tokens = new RegExp(`^- \\*\\*Tokens:\\*\\*\\s*(${NUM})k\\b`, 'm').exec(
    implemented.join('\n'),
  )
  const first = implemented.find(l => l.trim() !== '')
  const legacy =
    first && !/Pending/i.test(first)
      ? new RegExp(`·\\s*(${NUM})k\\b`).exec(first)
      : null
  const found = tokens ?? legacy
  const actual = found ? thousands(found[1]) : null
  return { estimate, actual }
}

export function buildPlan(
  folder: string,
  md: string,
  taskTexts: Record<string, string>,
  isClosed = false,
): PlanView {
  const draft = parsePlanMd(md)
  let actual = 0
  let lo = 0
  let hi = 0
  let hasEstimate = false
  const stages: StageView[] = draft.stages.map(s => ({
    id: s.id,
    title: s.title,
    isDone: s.isDone,
    tasks: s.refs.map((ref): TaskView => {
      const text = taskTexts[ref.path]
      const parsed = text
        ? parseTaskFile(text)
        : { estimate: null, actual: null }
      const real = parsed.actual ?? ref.actual
      if (real !== null) actual += real
      if (parsed.estimate) {
        hasEstimate = true
        lo += parsed.estimate[0]
        hi += parsed.estimate[1]
      }
      return {
        id: ref.id,
        estimate: parsed.estimate,
        actual: real,
      }
    }),
  }))
  return {
    folder,
    isClosed,
    criteriaDone: draft.criteriaDone,
    criteriaTotal: draft.criteriaTotal,
    stages,
    actual,
    estimate: hasEstimate ? [lo, hi] : null,
  }
}

/** The plan link of the `- **Plan:**` line of state.md. */
export function parseStateLink(
  state: string,
): { folder: string; isClosed: boolean } | null {
  const line = state.split(/\r?\n/).find(l => l.startsWith('- **Plan:**'))
  if (!line) return null
  const m = /(?:\.\.\/)?docs\/plans\/([^/)`\s]+)\/(plan|summary)\.md/.exec(line)
  return m ? { folder: m[1] ?? '', isClosed: m[2] === 'summary' } : null
}

/** The plan.md header says the plan is Closed or Discarded (legacy Spanish: Cerrada, Descartada). */
export function isClosedPlanMd(md: string): boolean {
  return /^- \*\*(?:Status|Estado):\*\*[ \t]*(?:Closed|Discarded|Cerrada|Descartada)\b/m.test(md)
}

// ---------------------------------------------------------------- formatting

const k = (n: number): string => `${Math.round(n / 1000)}k`
const rangeText = (r: Range): string =>
  `${Math.round(r[0] / 1000)}-${Math.round(r[1] / 1000)}k`
const shortName = (folder: string): string =>
  folder.replace(/^\d{4}-\d{2}-\d{2}-/, '')

const currentStage = (p: PlanView): StageView | undefined =>
  p.stages.find(s => !s.isDone)

const stageLabel = (s: StageView | undefined): string =>
  s ? `${s.id} ${s.title}` : 'no stages'

const barColor = (tokens: number): 'success' | 'warning' | 'error' =>
  tokens > ERROR_AT ? 'error' : tokens > WARN_AT ? 'warning' : 'success'

const unitOf = (...texts: (string | undefined)[]): string => {
  for (const t of texts) {
    const m = t ? /\b(T\d\d|S\d\d)\b/.exec(t) : null
    if (m) return m[1] ?? 'subagent'
  }
  return 'subagent'
}

// ---------------------------------------------------------------- the mod

type Tracked = {
  writtenTokens: number
  writtenAt: number
}

type Timer = { cancel: () => void }

const tracked = new Map<string, Tracked>()
let pending: Timer | null = null
let ticker: Timer | null = null

const readText = async ($: EngineInterface, path: string): Promise<string | null> => {
  try {
    const text: unknown = await $.fs.read(path)
    return typeof text === 'string' ? text : null
  } catch {
    return null
  }
}

const rootOf = async ($: EngineInterface): Promise<string> => {
  try {
    return await $.session.root()
  } catch {
    return await $.session.cwd()
  }
}

const loadPlan = async ($: EngineInterface): Promise<PlanView | null> => {
  const root = await rootOf($)
  const state = await readText($, `${root}/.cazul/state.md`)
  const link = state ? parseStateLink(state) : null
  if (!link) return null
  const dir = `${root}/docs/plans/${link.folder}`
  const md = await readText($, `${dir}/plan.md`)
  if (md === null) {
    return buildPlan(link.folder, '', {}, link.isClosed)
  }
  if (link.isClosed || isClosedPlanMd(md)) {
    const closed = buildPlan(link.folder, md, {}, true)
    return { ...closed, stages: [], actual: 0, estimate: null }
  }
  const refs = parsePlanMd(md).stages.flatMap(s => s.refs)
  const texts: Record<string, string> = {}
  await Promise.all(
    refs.map(async ref => {
      const text = await readText($, `${dir}/${ref.path}`)
      if (text !== null) texts[ref.path] = text
    }),
  )
  return buildPlan(link.folder, md, texts, false)
}

const reloadPlan = async ($: EngineInterface): Promise<void> => {
  try {
    const next = await loadPlan($)
    const current = await read($, plan)
    if (JSON.stringify(current) !== JSON.stringify(next)) {
      await update($, plan, () => next)
    }
  } catch {
    // A broken file never takes a hook down; the band keeps what it had.
  }
}

const schedule = ($: EngineInterface): void => {
  if (pending) return
  pending = $.clock.after(DEBOUNCE_MS, () => {
    pending = null
    void reloadPlan($)
  })
}



const stopTicker = (): void => {
  ticker?.cancel()
  ticker = null
}

const ENDED = ['completed', 'failed', 'killed']

// A run ends without `agent.report` when the agent is killed, fails or its report
// is refused: drop the runs whose agent left the engine's list or ended.
const reconcileRuns = async ($: EngineInterface): Promise<void> => {
  try {
    const list = await read($, runs)
    if (list.length === 0) return
    const infos = await $.agent.list()
    const live = new Set(
      infos.filter(a => !ENDED.includes(a.taskStatus)).map(a => a.id),
    )
    const gone = new Set(
      list.filter(r => !live.has(r.agentId)).map(r => r.agentId),
    )
    if (gone.size === 0) return
    for (const id of gone) tracked.delete(id)
    await update($, runs, l => l.filter(r => !gone.has(r.agentId)))
    if (list.length === gone.size) stopTicker()
  } catch {
    // Without the list the runs stay as they are.
  }
}

const PLAN_EDIT = /(^|[\\/])docs[\\/]plans[\\/]|(^|[\\/])\.cazul[\\/]state\.md$/
const GIT_MOVE = /git\s+(commit|checkout|switch|merge)\b/
const EDIT_TOOLS = ['Edit', 'Write', 'MultiEdit', 'NotebookEdit']

export const register: Register = (on, rawOptions) => {
  const options = rawOptions as Record<string, unknown>
  const flag = (name: string): boolean => options[name] !== false

  const isPlanEdit = (e: any): boolean => {
    if (EDIT_TOOLS.includes(e.tool)) {
      const path = String(e.file_path ?? e.notebook_path ?? '')
      return PLAN_EDIT.test(path)
    }
    return e.tool === 'Bash' && GIT_MOVE.test(String(e.command ?? ''))
  }

  on('session.start', async ($, e, next) => {
    tracked.clear()
    await update($, runs, () => [])
    await reloadPlan($)

    return next(e)
  })

  on('tool.call', async ($, e, next) => {
    const result = await next(e)
    if (isPlanEdit(e)) schedule($)

    return result
  })

  on('turn.complete', async ($, e, next) => {
    if (!(e as { agentId?: string }).agentId) {
      schedule($)
      await reconcileRuns($)
    }

    return next(e)
  })

  on('agent.spawn', async ($, e, next) => {
    const r = await next(e)
    if (r.agentId) {
      const unit = unitOf(e.description, e.prompt)
      const current = await read($, plan)
      const task = current?.stages
        .flatMap(s => s.tasks)
        .find(t => t.id === unit)
      const startedAt = await $.clock.now()
      const run: Run = {
        agentId: r.agentId,
        unit,
        role: e.subagentType.slice(e.subagentType.lastIndexOf(':') + 1),
        model: e.model ?? '?',
        startedAt,
        tokens: 0,
        estimate: task?.estimate ?? null,
      }
      tracked.set(r.agentId, {
        writtenTokens: 0,
        writtenAt: startedAt,
      })
      await update($, runs, list => [...list, run])
      if (!ticker) {
        ticker = $.clock.every(60000, () => {
          void update($, minute, n => n + 1)
          void reconcileRuns($)
        })
      }
    }

    return r
  })

  on('turn.step', async function* ($, e, next) {
    const t = e.agentId ? tracked.get(e.agentId) : undefined
    if (!e.agentId || !t) return yield* next(e)
    const res = yield* next(e)
    const u = res.usage
    if (!u) return res
    const total =
      u.input_tokens +
      u.cache_read_input_tokens +
      u.cache_creation_input_tokens +
      u.output_tokens
    const now = await $.clock.now()
    if (
      Math.abs(total - t.writtenTokens) >= WRITE_EVERY_TOKENS &&
      now - t.writtenAt >= WRITE_EVERY_MS
    ) {
      t.writtenTokens = total
      t.writtenAt = now
      const id = e.agentId
      await update($, runs, list =>
        list.map(r => (r.agentId === id ? { ...r, tokens: total } : r)),
      )
    }

    return res
  })

  on('agent.report', async ($, e, next) => {
    const t = tracked.get(e.agentId)
    if (t) {
      tracked.delete(e.agentId)
      await update($, runs, l => l.filter(r => r.agentId !== e.agentId))
      const left = await read($, runs)
      if (left.length === 0) stopTicker()
    }
    schedule($)

    return next(e)
  })

  on('ui.render', { component: 'AbovePrompt' }, async ($, e, next) => {
    if (e.props.hasSurvey || !flag('plan_band')) return next(e)
    const list = await read($, runs)
    const current = await read($, plan)
    const open = current && !current.isClosed ? current : null
    if (list.length === 0 && !open) return next(e)

    const { Box, Text, Progress } = $.ui.resolve(e)

    if (list.length === 0 && open) {
      const total = open.estimate
        ? `${k(open.actual)} / ${rangeText(open.estimate)}`
        : k(open.actual)

      return (
        <Text dimColor>
          {shortName(open.folder)} · {stageLabel(currentStage(open))} · criteria{' '}
          {open.criteriaDone}/{open.criteriaTotal} · {total}
        </Text>
      )
    }

    await read($, minute)
    const now = await $.clock.now()

    return (
      <Box flexDirection="column">
        {list.map(r => {
          const stage = open
            ? (open.stages.find(s => s.id === r.unit || s.tasks.some(x => x.id === r.unit)) ??
              currentStage(open))
            : undefined
          const max = r.estimate ? r.estimate[1] : CAP
          const figure = r.estimate
            ? `${k(r.tokens)} / ${rangeText(r.estimate)}`
            : `${k(r.tokens)} / ${k(CAP)}`
          const mins = Math.max(0, Math.floor((now - r.startedAt) / 60000))

          return (
            <Box key={r.agentId}>
              <Text color="success">● </Text>
              <Text dimColor>
                {open ? `${shortName(open.folder)} · ${stageLabel(stage)} · ` : ''}
              </Text>
              <Text>
                {r.unit} · {r.role} · {r.model}{' '}
              </Text>
              <Progress
                label={r.unit}
                value={r.tokens}
                max={max}
                valueText={figure}
                color={barColor(r.tokens)}
              />
              <Text dimColor> {figure} · {mins} min</Text>
            </Box>
          )
        })}
      </Box>
    )
  })
}
