# Chart Selection and Encoding

Perceptual hierarchy, chart-by-question, volume guidance, and design anti-patterns. Read when choosing a chart type.

## Visual encoding hierarchy (Cleveland & McGill)

1. Position along a common scale (most accurate)
2. Position on non-aligned scales
3. Length
4. Angle / slope
5. Area
6. Volume
7. Color saturation / hue (least accurate)

**Implication:** Bar charts beat pie charts beat bubble charts when comparison matters.

## By question type

| Question | Chart | Why |
|----------|-------|-----|
| How do values compare? | Bar chart | Position encoding most accurate |
| How has this changed over time? | Line chart | Trends, many points |
| What's the distribution? | Histogram, box plot | Spread, outliers, shape |
| What's the relationship? | Scatter plot | Correlation, clusters |
| What's the part-to-whole? | Stacked bar, treemap | Composition |
| What are the connections? | Network graph, Sankey | Relationships, flows |
| What's the hierarchy? | Tree, treemap | Parent-child structure |

## By data volume

| Volume | Approach |
|--------|----------|
| <20 points | Simple charts, direct labeling |
| 20–500 | Standard visualization |
| 500–5000 | Consider aggregation |
| 5000+ | Aggregation mandatory, or Canvas/WebGL |

## Design anti-patterns

| Anti-Pattern | Why Wrong | Fix |
|--------------|-----------|-----|
| Pie chart >5 slices | Hard to compare angles | Use bar chart |
| 3D charts | Distorts perception | Use 2D |
| Dual unrelated axes | Implies false correlation | Separate charts |
| Non-zero baseline | Exaggerates differences | Start bars at zero |
| Rainbow colormap | Perceptually uneven | Use viridis |
| Color-only encoding | Excludes colorblind readers | Add shape/pattern/label |

## Color palettes

| Type | Use Case | Examples |
|------|----------|----------|
| Sequential | Low to high | Blues, viridis |
| Diverging | Midpoint divergence | RdBu, BrBG |
| Categorical | Distinct categories | Set2, Tableau10 |

Colorblind safety: never color alone; prefer viridis/cividis/plasma; test with Coblis or DevTools simulators.
