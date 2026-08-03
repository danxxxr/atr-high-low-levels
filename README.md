# ATR High-Low Levels

An indicator for MetaTrader 4 and MetaTrader 5 that plots two daily levels derived from the current day's range and the previous day's ATR(20). Both lines turn red together as soon as price breaks out of the range.

## Features

- Upper and lower levels based on today's low/high offset by the previous day's ATR(20)
- Lines drawn from the start of the current day, extending to the right edge of the chart
- Both lines switch color live (Orange ↔ Red) depending on whether price is currently inside or outside the range
- Price and ATR labels attached to each line, offset a few bars ahead of the current bar
- Only draws on H1 and lower timeframes (configurable)
- Available for both MT4 (`ATR High-Low Levels.mq4`) and MT5 (`ATR High-Low Levels.mq5`)

## Preview

![screenshot](Screenshot.png)

## How It Works

| Level | Formula |
|---|---|
| Upper line | Today's Low + ATR(20) of the previous day |
| Lower line | Today's High − ATR(20) of the previous day |

The ATR(20) value is taken from the last **fully closed** daily bar and stays fixed for the whole current day.

Both lines are Orange while price is between the two levels. As soon as price touches or crosses either level, both lines turn Red — and switch back to Orange if price returns inside the range.

Each line carries a label in the form:

```
0.7060  (D ATR: 44)
```

The first value is the level's price (4 decimal places); `D ATR` is the previous day's ATR(20) in points, adjusted for 3/5-digit quotes. Labels start 5 bars ahead of the current bar and extend to the right from there.

## Inputs

| Input | Default | Description |
|---|---|---|
| `ATRPeriod` | 20 | ATR period |
| `NormalColor` | Orange | Line color while price is inside the range |
| `CrossedColor` | Red | Line color while price is outside the range |
| `MaxPeriodToDisplay` | H1 | Highest timeframe the indicator draws on |
| `LabelFont` | Arial | Label font |
| `LabelFontSize` | 8 | Label font size |
| `DATRLabelText` | "D ATR:" | Text shown before the ATR value in the label |
| `LineStyle` | STYLE_DOT | Line style |

## Installation

**MT4**
1. Copy `ATR High-Low Levels.mq4` into the `MQL4/Indicators` folder of your MetaTrader 4 terminal.
2. Restart the terminal, or right-click **Indicators** in the Navigator and select **Refresh**.
3. Drag the indicator onto a chart.

**MT5**
1. Copy `ATR High-Low Levels.mq5` into the `MQL5/Indicators` folder of your MetaTrader 5 terminal.
2. Restart the terminal, or right-click **Indicators** in the Navigator and select **Refresh**.
3. Drag the indicator onto a chart.

## License

See [LICENSE](LICENSE).