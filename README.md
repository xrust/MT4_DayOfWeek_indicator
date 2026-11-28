# MT4_DayOfWeek_indicator

An MT4 indicator that shows the **days of the week on the chart**: a filled strip at the bottom edge, one per day from 00:00 to 24:00 of the server time, with the day name (Mon, Tue ...) above it. Saturday and Sunday have their own color, each weekday too. Handy to see at a glance which day a bar belongs to, to spot the Monday gap, the Friday close, and so on.

The strips follow the scroll, the zoom and the price scale; only the visible part of the history is drawn.

## Install

1. **No compiling needed:** put the ready-made `WhatTheDayOfWeek.ex4` from this repository into `MQL4\Indicators\` of your terminal (*File - Open Data Folder*), then refresh the Navigator. Or build it yourself: put `WhatTheDayOfWeek.mq4` there and compile it in MetaEditor.
2. Drag the indicator from the Navigator onto a chart.

## Inputs

| Input | Meaning |
|---|---|
| `WeekendColor` | Saturday and Sunday color. |
| `ShowWeekdays` | Draw Monday - Friday too (`false` - the weekend only). |
| `MondayColor` ... `FridayColor` | A color for each weekday. |
| `ShowLabels` | Show the day names above the strips (not drawn when the chart shows more than 45 days). |
| `LabelSize` | Label font size. |
| `ShowHours` | On timeframes below H1, draw a vertical line at each full hour, as high as the strip, with the hour number above it (on a small scale only every 2nd, 4th, 6th or 12th hour; the midnight has no number while the day names are shown). |
| `HourColor` | Color of the hour lines (white by default). |
| `HeightPct` | Strip height, % of the visible price range (0 - 50). |

## Notes

- Days are cut by the **server time** of your broker (00:00 - 24:00).
- The time axis of an MT4 chart has no gaps for bars that do not exist, so on a symbol that does not trade at the weekend (forex) there is nothing to fill on Saturday and Sunday: the weekdays are drawn, the weekend strips show up on symbols that have weekend bars (crypto, some CFDs).
- The indicator draws with chart objects (prefix `TZP_WE_`) and removes them when it is deleted.

GPL-3.0, see `LICENSE`.
