# Rendering, Layout, Accessibility, and Libraries

Tech thresholds, layout libraries, performance, a11y, and library picks. Read when implementing or diagnosing charts.

## Rendering technology

```
<1000 elements    → SVG (DOM events, ARIA, CSS)
1000–10000        → Canvas (batch render, manual hit testing)
>10000            → WebGL (Sigma.js, deck.gl, regl)
```

## Layout algorithms → libraries

Never implement from scratch.

| Problem | Algorithm | Library |
|---------|-----------|---------|
| Layered / DAG graphs | Sugiyama | dagre, ELK.js |
| Force-directed networks | Fruchterman-Reingold | d3-force |
| Tree layouts | Reingold-Tilford | d3-hierarchy |
| Treemaps | Squarified | d3-hierarchy |
| Sankey diagrams | — | d3-sankey |
| Large graphs (10k+) | WebGL + spatial index | Sigma.js, G6 |

## Performance patterns

| Pattern | When |
|---------|------|
| Web Workers | Layout computation off main thread |
| Spatial indexing | Hit detection with a quadtree |
| Level-of-detail | Simplify distant/small elements |
| Viewport culling | Only render what's visible |
| Debouncing | Expensive interactions |
| Aggregation | Too many points to render meaningfully |

## Implementation anti-patterns

| Anti-Pattern | Fix |
|--------------|-----|
| Custom graph layout | Use dagre/ELK |
| 5000 SVG nodes | Use Canvas |
| Layout on main thread | Use a Web Worker |
| No spatial indexing | Use a quadtree |
| Rendering off-screen | Viewport culling |

## Accessibility

```html
<svg role="img" aria-labelledby="chart-title chart-desc">
  <title id="chart-title">Monthly Sales 2024</title>
  <desc id="chart-desc">Bar chart showing sales increasing from $10M in January to $15M in December</desc>
</svg>
```

| Key | Action |
|-----|--------|
| Tab | Move between interactive elements |
| Arrow keys | Traverse data points |
| Enter / Space | Select |
| Escape | Cancel / close |

Provide a data table fallback and text summaries of key insights. Contrast: 4.5:1 normal text, 3:1 large text and UI components.

## Library selection

**Charts:** D3 (custom), Observable Plot (exploration), Recharts (React), ECharts (dashboards), Chart.js (simple).

**Graphs:** dagre (DAGs), d3-force (networks), Cytoscape.js (analysis), Sigma.js (10k+).

## External resources

| Resource | Use |
|----------|-----|
| data-to-viz.com | Chart selection decision tree |
| colorbrewer2.org | Accessible color palettes |
| D3 Gallery | Implementation patterns |

## Common rationalizations

| Rationalization | Reality |
|---|---|
| "A pie chart looks friendlier" | Readers can't compare angles — use bars when comparison matters. |
| "I'll write my own layout" | Edge-crossing minimization is a research problem — use dagre. |
| "Color is enough" | Not for 8% of men — add shape/pattern/labels. |
| "SVG is fine for thousands" | Past ~1000 nodes, move to Canvas. |
| "Non-zero baseline saves space" | It exaggerates differences — start bars at zero. |
