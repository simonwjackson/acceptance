// Token reference: every leaf of shell-tokens.json and app-tokens.json, read
// when the page loads (no value is copied into this file). One row per path:
// the design-language theme's value and a swatch for
// colours. Mounts into #token-ref.
(function () {
  // The one theme the sheet documents; the default stays in the export only.
  const THEME = 'design-language';
  const SOURCES = [
    { file: 'shell-tokens.json', title: 'Shell', note: 'ShellDesignTokens, dumped by dart_shell/test/ui_sheet' },
    { file: 'app-tokens.json', title: 'Apps', note: 'denial_look::theme::THEMES and Settings\u2019 presets, dumped by nutus tools/ui-sheet' },
  ];

  // Tier, only where the export's own key names say it: `raw` values and
  // the spacing scale's `unit` and `steps` are primitives; `tiers`, spacing
  // `roles` and `scaled` radii are semantic; `surfaces` (home, lock,
  // notifications) and `shade` are one surface's own, so component. Every
  // other row has no tier: the export does not say.
  const TIER_RULES = [
    [/(^|\.)raw\./, 'primitive'],
    [/(^|\.)space\.(steps\.|unit$)/, 'primitive'],
    [/(^|\.)tiers\./, 'semantic'],
    [/(^|\.)space\.roles\./, 'semantic'],
    [/(^|\.)scaled\./, 'semantic'],
    [/^(surfaces|shade)\./, 'component'],
  ];
  const tierOf = (path) => (TIER_RULES.find(([re]) => re.test(path)) || [null, ''])[1];

  const isNumArray = (v) => Array.isArray(v) && v.length > 0 && v.every((x) => typeof x === 'number');
  const isColour = (v) => typeof v === 'string' && /^#[0-9a-f]{6}([0-9a-f]{2})?$/i.test(v);

  /** path -> value for every leaf; list items keyed by their name when they have one. */
  function flatten(value, prefix, out) {
    if (value !== null && typeof value === 'object' && !isNumArray(value) && !(Array.isArray(value) && value.every(isColour))) {
      const entries = Array.isArray(value)
        ? value.map((item, i) => [item && typeof item === 'object' && item.name ? item.name : String(i), item])
        : Object.entries(value);
      for (const [k, v] of entries) flatten(v, prefix ? `${prefix}.${k}` : k, out);
    } else {
      out.set(prefix, value);
    }
    return out;
  }

  /** CSS colour from an exported hex: #rrggbb(aa); `argb` keys are #aarrggbb. */
  function css(hex, path) {
    if (hex.length === 9 && /(^|\.)argb$/.test(path)) return `#${hex.slice(3)}${hex.slice(1, 3)}`;
    return hex;
  }

  const esc = (s) => String(s).replace(/[&<>"]/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' }[c]));

  function cell(value, path) {
    if (value === undefined) return '<span class="tv none">not in this theme</span>';
    if (value === null) return '<span class="tv null">null</span>';
    const sw = (h) => `<i class="tsw" style="background:${esc(css(h, path))}"></i>`;
    if (Array.isArray(value) && value.every(isColour)) return `<span class="tv">${value.map(sw).join('')}${esc(value.join(' \u2192 '))}</span>`;
    if (isNumArray(value)) return `<span class="tv list">[${esc(value.join(', '))}]</span>`;
    if (isColour(value)) return `<span class="tv">${sw(value)}${esc(value)}</span>`;
    if (value === '') return '<span class="tv null">empty</span>';
    return `<span class="tv">${esc(value)}</span>`;
  }

  // A key with no children (fontFamily, appZoom) joins one group of such keys.
  const groupOf = (path) => (path.includes('.') ? path.split('.')[0] : 'top level');
  const count = (n, one, many) => `${n} ${n === 1 ? one : many}`;

  /** Rows of one source: the shown theme's tokens, then the keys outside any theme. */
  function rowsOf(json) {
    const theme = (json.themes || []).find((t) => t.id === THEME);
    const rows = [];
    for (const [path, v] of flatten(theme || {}, '', new Map())) {
      if (path !== 'id') rows.push({ path, group: groupOf(path), tier: tierOf(path), v });
    }
    const outside = { ...json }; delete outside.themes;
    for (const [path, v] of flatten(outside, '', new Map())) {
      rows.push({ path, group: `${groupOf(path)}, outside the theme`, tier: tierOf(path), v });
    }
    return rows;
  }

  function rowHTML(r) {
    const tier = r.tier
      ? `<span class="tier t-${r.tier}">${r.tier}</span>`
      : '<span class="tier t-none">tier not exported</span>';
    const text = `${r.path} ${JSON.stringify(r.v)}`.toLowerCase();
    return `<div class="tr" data-text="${esc(text)}"><div class="tp"><code>${esc(r.path)}</code>${tier}</div><div class="tc">${cell(r.v, r.path)}</div></div>`;
  }

  function sourceHTML(src, rows, open) {
    const groups = new Map();
    for (const r of rows) (groups.get(r.group) || groups.set(r.group, []).get(r.group)).push(r);
    const body = [...groups].map(([g, rs]) => `
<details class="tgroup"${open ? ' open' : ''}><summary><span class="gname">${esc(g)}</span><span class="gcount">${count(rs.length, 'token', 'tokens')}</span></summary>
<div class="thead"><span>Token</span><span>Value</span></div>
${rs.map(rowHTML).join('')}</details>`).join('');
    return `<section class="tsource"><h3>${esc(src.title)} <code>${esc(src.file)}</code></h3><p class="tnote">${esc(src.note)}; ${count(rows.length, 'token', 'tokens')}.</p>${body}</section>`;
  }

  function applyFilter(root) {
    const q = root.querySelector('.tfilter').value.trim().toLowerCase();
    let shown = 0;
    for (const row of root.querySelectorAll('.tr')) {
      const hit = !q || row.dataset.text.includes(q);
      row.hidden = !hit; if (hit) shown++;
    }
    // Inside the sheet the groups start folded; a filter opens the ones it hits.
    for (const g of root.querySelectorAll('.tgroup')) {
      g.hidden = !g.querySelector('.tr:not([hidden])');
      if (q) g.open = !g.hidden;
      else if (root.dataset.folded !== undefined) g.open = false;
    }
    root.querySelector('.tshown').textContent = `${shown} shown`;
  }

  async function mount(root) {
    // The generator writes where the data lives (the Denial fork's CI output).
    const base = document.documentElement.dataset.base || '';
    const loaded = await Promise.all(SOURCES.map((s) => fetch(base + s.file).then((r) => r.ok ? r.json() : null).catch(() => null)));
    const parts = SOURCES.map((s, i) => loaded[i] ? sourceHTML(s, rowsOf(loaded[i]), root.dataset.folded === undefined) : `<p class="tnote">${esc(s.file)} did not load.</p>`);
    root.querySelector('.tbody').innerHTML = parts.join('');
    root.querySelector('.tfilter').addEventListener('input', () => applyFilter(root));
    applyFilter(root);
    root.dataset.ready = '1';
  }

  const root = document.getElementById('token-ref');
  if (root) mount(root);
})();
