export type Range = [number, number]

export type TaskView = {
  id: string
  estimate: Range | null
  actual: number | null
}

export type StageView = {
  id: string
  title: string
  isDone: boolean
  tasks: TaskView[]
}

export type PlanView = {
  folder: string
  isClosed: boolean
  criteriaDone: number
  criteriaTotal: number
  stages: StageView[]
  actual: number
  estimate: Range | null
}

export type Run = {
  agentId: string
  unit: string
  role: string
  model: string
  startedAt: number
  tokens: number
  estimate: Range | null
}

declare module 'claude-code' {
  interface PluginState {
    'cazul-ai': {
      plan: Shaped<PlanView | null>
      runs: Shaped<Run[]>
      minute: number
    }
  }
}
