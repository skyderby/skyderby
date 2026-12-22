import { describe, it, expect } from 'vitest'
import Labels from '../../utils/labels'
import { speedWithoutWindHtml, windSplitHtml } from './windSplit'

const labels = new Labels({
  'charts.spd.tooltip.excl_wind': 'Excl. wind',
  'charts.spd.tooltip.wind': 'Wind'
})

const parse = html => ({
  text: html.replace(/<[^>]+>/g, ''),
  widths: [...html.matchAll(/width:(\d+)%/g)].map(match => Number(match[1]))
})

describe('windSplitHtml', () => {
  it('shows a tailwind as part of the ground speed', () => {
    expect(parse(windSplitHtml(310, 256, labels))).toEqual({
      text: 'Excl. wind: 256 | Wind: +54',
      widths: [83, 17]
    })
  })

  it('shows a headwind as the part of the airspeed it took away', () => {
    expect(parse(windSplitHtml(200, 250, labels))).toEqual({
      text: 'Excl. wind: 250 | Wind: -50',
      widths: [80, 20]
    })
  })

  it('leaves the wind share empty when standing still', () => {
    expect(parse(windSplitHtml(0, 0, labels)).widths).toEqual([100, 0])
  })
})

describe('speedWithoutWindHtml', () => {
  it('shows only the speed without wind', () => {
    expect(parse(speedWithoutWindHtml(390, labels)).text).toBe('Excl. wind: 390')
  })
})
