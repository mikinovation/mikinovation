import { describe, expect, it } from 'vitest'

import {
  countGrillings,
  findGrilling,
  findGrillingProgress,
  hasGrilling,
} from '@/lib/grillings'

describe('grillings', () => {
  it('loads the grilling files under src/content/grillings', () => {
    expect(countGrillings()).toBeGreaterThan(0)
  })

  it('finds a grilling by its issue id', () => {
    const grilling = findGrilling('0001')

    expect(grilling).not.toBeNull()
    expect(grilling?.issueId).toBe('0001')
    expect(grilling?.questions.length).toBeGreaterThan(0)
  })

  it('reports no grilling for an unknown issue id', () => {
    expect(findGrilling('9999')).toBeNull()
    expect(hasGrilling('9999')).toBe(false)
    expect(findGrillingProgress('9999')).toBeNull()
  })

  it('counts the questions that have a decision', () => {
    const grilling = findGrilling('0001')
    const progress = findGrillingProgress('0001')

    expect(progress).not.toBeNull()
    expect(progress?.total).toBe(grilling?.questions.length)
    expect(progress?.decided).toBe(
      grilling?.questions.filter((question) => question.decision !== undefined)
        .length,
    )
  })
})
