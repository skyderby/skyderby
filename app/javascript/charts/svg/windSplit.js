const detail = content => `<div class="ts-chart__tooltip-detail">${content}</div>`

const withoutWindText = (speed, labels) =>
  `${labels.t('charts.spd.tooltip.excl_wind')}: <b>${speed}</b>`

export const speedWithoutWindHtml = (speed, labels) =>
  detail(withoutWindText(speed, labels))

export const windSplitHtml = (speed, withoutWind, labels) => {
  const wind = speed - withoutWind
  const longest = Math.max(speed, withoutWind)
  const windPercent = longest > 0 ? Math.round((Math.abs(wind) / longest) * 100) : 0
  const windText = `${labels.t('charts.spd.tooltip.wind')}: <b>${wind > 0 ? '+' : ''}${wind}</b>`

  return detail(
    `${withoutWindText(withoutWind, labels)} | ${windText}` +
      '<div class="wind-effect-rail">' +
      `<div class="wind-effect-result-percent" style="width:${100 - windPercent}%"></div>` +
      `<div class="wind-effect-wind-percent" style="width:${windPercent}%"></div>` +
      '</div>'
  )
}
