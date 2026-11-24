#!/usr/bin/env node
// Deterministic content catalog generator.
// Reads src/data/*.json (+ literal tables parsed out of src/engine/RunLayout.ts and bosses.ts)
// and writes Markdown into docs/game/catalog/. No dependencies.
//   node tools/generate_catalog.mjs

import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const DATA = path.join(ROOT, 'src', 'data');
const OUT = path.join(ROOT, 'docs', 'game', 'catalog');
fs.mkdirSync(OUT, { recursive: true });

const readJson = (n) => JSON.parse(fs.readFileSync(path.join(DATA, n + '.json'), 'utf8'));
const readSrc = (p) => fs.readFileSync(path.join(ROOT, p), 'utf8');

// ---------------------------------------------------------------- load data
const items = readJson('items');
const enemies = readJson('enemies');
const companions = readJson('companions');
const companionQuests = readJson('companionQuests');
const eventsFile = readJson('events');
const events = eventsFile.events;
const eventPools = eventsFile.eventPoolsByType;
const locFile = readJson('locations');
const locations = locFile.locations;
const regions = locFile.regions;
const shops = readJson('shops');
const shortcutScenarios = readJson('shortcutScenarios');
const questPremises = readJson('questPremises');
const config = readJson('config');
const npcEncounters = readJson('npc_encounters');
const travelDialogues = readJson('travelDialogues');
const dialogues = readJson('dialogues');

// ---------------------------------------------------------------- parse TS literals
const bossesSrc = readSrc('src/engine/bosses.ts');
const layoutSrc = readSrc('src/engine/RunLayout.ts');

function extractLiteral(src, name) {
  const m = new RegExp('const\\s+' + name + '\\b[^=]*=\\s*').exec(src);
  if (!m) throw new Error('literal not found: ' + name);
  let i = m.index + m[0].length;
  while (src[i] !== '[' && src[i] !== '{') i++;
  const start = i;
  let depth = 0;
  let q = null;
  for (; i < src.length; i++) {
    const c = src[i];
    if (q) {
      if (c === '\\') i++;
      else if (c === q) q = null;
      continue;
    }
    if (c === '"' || c === "'" || c === '`') { q = c; continue; }
    if (c === '[' || c === '{') depth++;
    else if (c === ']' || c === '}') { depth--; if (depth === 0) { i++; break; } }
  }
  const text = src.slice(start, i).replace(/\s+as const/g, '');
  return new Function('return (' + text + ')')();
}

const BOSS_EVENT_MAP = extractLiteral(bossesSrc, 'BOSS_EVENT_MAP');
const ROAMING_ARCHETYPES = extractLiteral(layoutSrc, 'ROAMING_MERCHANT_ARCHETYPES');
const ROAMING_NAMES = extractLiteral(layoutSrc, 'ROAMING_MERCHANT_NAMES');
const DETOURS = extractLiteral(layoutSrc, 'DETOUR_CANDIDATES');
const SAGAS = extractLiteral(layoutSrc, 'SAGA_THREAD_CANDIDATES');
const NPC_CANDIDATES = extractLiteral(layoutSrc, 'npcCandidates');
const SHORTCUT_CANDIDATES = extractLiteral(layoutSrc, 'shortcutCandidates');
const ELITE_ENEMY_TYPES = extractLiteral(layoutSrc, 'enemyTypes');
const LAYOUT_BOSS_LOCS = extractLiteral(layoutSrc, 'bossLocs');
const layoutFormulas = [
  ...layoutSrc.matchAll(/^\s*const (num\w+|activeShortcuts|activeDetours|sagaThreads) = (.+);$/gm),
].map((m) => `${m[1]} = ${m[2]}`);
const layoutLoops = [...layoutSrc.matchAll(/for \(let loc = (\d+); loc <= (\d+); loc\+\+\)/g)].map(
  (m) => [Number(m[1]), Number(m[2])],
);

// ---------------------------------------------------------------- indexes
const itemById = new Map(items.map((x) => [x.id, x]));
const enemyById = new Map(enemies.map((x) => [x.id, x]));
const enemyByName = new Map(enemies.map((x) => [x.name, x]));
const compById = new Map(companions.map((x) => [x.id, x]));
const eventById = new Map(events.map((x) => [x.id, x]));
const locById = new Map(locations.map((x) => [x.id, x]));
const dlgById = new Map(dialogues.map((x) => [x.id, x]));
const shopByLoc = new Map(shops.map((x) => [x.locationId, x]));
const scenarioById = new Map(shortcutScenarios.map((x) => [x.id, x]));

// ---------------------------------------------------------------- md helpers
const esc = (s) => String(s ?? '').replace(/\|/g, '\\|').replace(/\r?\n/g, ' ');
const cell = (s) => (s === undefined || s === null || s === '' ? '—' : esc(s));
function table(headers, rows) {
  const out = ['| ' + headers.join(' | ') + ' |', '| ' + headers.map(() => '---').join(' | ') + ' |'];
  for (const r of rows) out.push('| ' + r.map(cell).join(' | ') + ' |');
  return out.join('\n');
}
const humanize = (k) => k.replace(/([A-Z])/g, ' $1').replace(/_/g, ' ').trim().replace(/^./, (c) => c.toUpperCase());
const signed = (n) => (typeof n === 'number' && n > 0 ? '+' + n : String(n));
function fmt(v) {
  if (v === null || v === undefined) return 'null';
  if (Array.isArray(v)) return v.map(fmt).join(', ');
  if (typeof v === 'object') return Object.entries(v).map(([k, x]) => `${k}=${fmt(x)}`).join('; ');
  return String(v);
}
function effectList(o) {
  if (!o) return '';
  return Object.entries(o)
    .map(([k, v]) => (v === true ? humanize(k) : typeof v === 'number' ? `${humanize(k)} ${signed(v)}` : `${humanize(k)}: ${fmt(v)}`))
    .join('; ');
}
const locName = (id) => (locById.has(id) ? `#${id} ${locById.get(id).name}` : `#${id} (unknown)`);
function ranges(ids) {
  const s = [...new Set(ids)].sort((a, b) => a - b);
  const out = [];
  for (let i = 0; i < s.length; ) {
    let j = i;
    while (j + 1 < s.length && s[j + 1] === s[j] + 1) j++;
    out.push(i === j ? `${s[i]}` : `${s[i]}-${s[j]}`);
    i = j + 1;
  }
  return out.join(', ');
}
const itemLabel = (id) => (itemById.has(id) ? `${itemById.get(id).name} (\`${id}\`)` : `\`${id}\` (MISSING)`);
const enemyLabel = (id) => (enemyById.has(id) ? `${enemyById.get(id).name} (\`${id}\`)` : `\`${id}\` (MISSING)`);
const dlgLabel = (id) => (dlgById.has(id) ? `\`${id}\`` : `\`${id}\` (MISSING)`);

const oddities = [];
const odd = (s) => oddities.push(s);
const files = {}; // name -> content
const counts = {};

// ---------------------------------------------------------------- derived: dialogue analysis
function dlgLocation(tc) {
  const parts = [];
  if (tc.locationId !== undefined) parts.push(locName(tc.locationId));
  if (tc.locationIds) parts.push(tc.locationIds.map(locName).join(', '));
  if (tc.minLocationId !== undefined || tc.maxLocationId !== undefined) {
    parts.push(`range ${tc.minLocationId ?? '*'}-${tc.maxLocationId ?? '*'}`);
  }
  if (tc.locationTypes) parts.push('types: ' + tc.locationTypes.join('/'));
  return parts.join('; ');
}
function dlgLocIds(tc) {
  const ids = [];
  if (tc.locationId !== undefined) ids.push(tc.locationId);
  if (tc.locationIds) ids.push(...tc.locationIds);
  return ids;
}
const LOC_KEYS = new Set(['locationId', 'locationIds', 'minLocationId', 'maxLocationId', 'locationTypes']);
const otherConds = (tc) =>
  fmt(Object.fromEntries(Object.entries(tc).filter(([k]) => !LOC_KEYS.has(k))));

function analyze(d) {
  const a = {
    nodes: Object.keys(d.nodes).length,
    choices: 0,
    recruits: new Set(), dismiss: new Set(), boost: new Set(), loss: new Set(),
    flags: new Set(), combats: new Set(), itemGains: new Set(), otherTriggers: new Set(),
    delta: {}, tones: {}, choiceConds: new Set(), speakers: new Set(), portraits: new Set(),
    terminalNodes: 0, autoAdvance: 0,
  };
  const add = (k, v) => {
    const e = (a.delta[k] ||= { min: Infinity, max: -Infinity });
    e.min = Math.min(e.min, v); e.max = Math.max(e.max, v);
  };
  for (const n of Object.values(d.nodes)) {
    a.speakers.add(n.speakerName);
    if (n.speakerPortraitId) a.portraits.add(n.speakerPortraitId);
    if (n.autoAdvance) a.autoAdvance++;
    if (!n.choices.length) a.terminalNodes++;
    for (const c of n.choices) {
      a.choices++;
      if (typeof c.text !== 'string' || !c.id) odd(`Dialogue \`${d.id}\` has a choice with missing id/text/tone (outcome only: ${fmt(c.outcome)}).`);
      a.tones[c.tone ?? 'none'] = (a.tones[c.tone ?? 'none'] || 0) + 1;
      if (c.conditions) a.choiceConds.add(fmt(c.conditions));
      const o = c.outcome;
      for (const [k, v] of Object.entries(o.resourceDelta || {})) add(k, v);
      for (const k of ['moraleDelta', 'reputationDelta', 'xpGained', 'foodDelta', 'healthDelta']) if (o[k] !== undefined) add(k, o[k]);
      const ce = o.companionEffect;
      if (ce) {
        if (ce.type === 'recruit') a.recruits.add(ce.companionId);
        else if (ce.type === 'dismiss') a.dismiss.add(ce.companionId);
        else if (ce.type === 'loyalty_boost') a.boost.add(`${ce.companionId}${ce.magnitude ? ' +' + ce.magnitude : ''}`);
        else if (ce.type === 'loyalty_loss') a.loss.add(`${ce.companionId}${ce.magnitude ? ' -' + ce.magnitude : ''}`);
        else a.otherTriggers.add('companionEffect:' + fmt(ce));
      }
      for (const f of o.flagsSet || []) a.flags.add(f);
      const et = o.eventTrigger;
      if (et) {
        if (et.type === 'combat') a.combats.add(et.payload);
        else if (et.type === 'item_gain') a.itemGains.add(et.payload);
        else a.otherTriggers.add(`${et.type}:${et.payload}`);
      }
    }
  }
  return a;
}
const dlgInfo = new Map(dialogues.map((d) => [d.id, analyze(d)]));
const deltaStr = (a) =>
  Object.entries(a.delta)
    .map(([k, e]) => (e.min === e.max ? `${k} ${signed(e.min)}` : `${k} ${signed(e.min)}..${signed(e.max)}`))
    .join('; ');

// ---------------------------------------------------------------- cross-ref: who obtains items
const shopsByItem = new Map();
for (const s of shops)
  for (const st of s.stock) {
    if (!shopsByItem.has(st.itemId)) shopsByItem.set(st.itemId, []);
    shopsByItem.get(st.itemId).push({ shop: s, qty: st.maxQuantity });
  }
const roamingByItem = new Map();
for (const a of ROAMING_ARCHETYPES)
  for (const st of a.stock) {
    if (!roamingByItem.has(st.itemId)) roamingByItem.set(st.itemId, []);
    roamingByItem.get(st.itemId).push({ archetype: a.id, qty: st.maxQuantity });
  }
const bossLootByItem = new Map();
for (const e of enemies)
  for (const id of e.bossLoot || []) {
    if (!bossLootByItem.has(id)) bossLootByItem.set(id, []);
    bossLootByItem.get(id).push(e);
  }
const dialogueItemGains = new Map();
for (const d of dialogues) {
  const a = dlgInfo.get(d.id);
  for (const p of a.itemGains) {
    if (!dialogueItemGains.has(p)) dialogueItemGains.set(p, []);
    dialogueItemGains.get(p).push(d.id);
  }
}

// =============================================================== items.md
{
  const L = [];
  L.push('# Items', '', `${items.length} items. Generated from \`src/data/items.json\`, \`shops.json\`, \`enemies.json\`, \`dialogues.json\` and \`src/engine/RunLayout.ts\`.`, '');
  const byCat = {};
  for (const it of items) byCat[it.category] = (byCat[it.category] || 0) + 1;
  L.push('Counts by category: ' + Object.entries(byCat).map(([k, v]) => `${k} ${v}`).join(', '), '');
  const byRar = {};
  for (const it of items) byRar[it.rarity] = (byRar[it.rarity] || 0) + 1;
  L.push('Counts by rarity: ' + Object.entries(byRar).map(([k, v]) => `${k} ${v}`).join(', '), '');

  L.push('## Overview', '');
  L.push(table(
    ['id', 'name', 'category', 'slot', 'rarity', 'price', 'stack', 'passive effects', 'active effects', 'flags'],
    items.map((it) => [
      '`' + it.id + '`', it.name, it.category, it.slot, it.rarity,
      it.shopPrice === undefined ? 'not sold' : it.shopPrice, it.maxStack,
      effectList(it.passiveEffect), effectList(it.activeEffect),
      [
        it.usableOnRoad ? 'road' : null, it.usableInCombat ? 'combat' : null,
        it.isConsumable ? 'consumable' : null, it.stealable ? 'stealable' : null,
      ].filter(Boolean).join(', '),
    ]),
  ), '');

  L.push('## Detail and sources', '');
  for (const it of items) {
    L.push(`### ${it.name} (\`${it.id}\`)`, '');
    L.push(`> ${it.description}`, '');
    L.push(`- Category / slot / rarity: ${it.category} / ${it.slot} / ${it.rarity}`);
    L.push(`- Shop price: ${it.shopPrice ?? 'none'}; max stack: ${it.maxStack}; icon: \`${it.iconId}\``);
    L.push(`- Flags: usableOnRoad=${it.usableOnRoad}, usableInCombat=${it.usableInCombat}, isConsumable=${it.isConsumable}, stealable=${it.stealable}, combatUsesPerBattle=${it.combatUsesPerBattle ?? 'null'}`);
    if (it.passiveEffect) L.push(`- Passive: ${effectList(it.passiveEffect)}  (raw: \`${JSON.stringify(it.passiveEffect)}\`)`);
    if (it.activeEffect) L.push(`- Active: ${effectList(it.activeEffect)}  (raw: \`${JSON.stringify(it.activeEffect)}\`)`);
    L.push(`- foundInRegions: ${it.foundInRegions ? it.foundInRegions.join(', ') : '—'}`);
    const known = new Set(['id', 'name', 'description', 'category', 'slot', 'activeEffect', 'passiveEffect', 'isConsumable', 'shopPrice', 'foundInRegions', 'maxStack', 'iconId', 'rarity', 'combatUsesPerBattle', 'usableInCombat', 'usableOnRoad', 'stealable', 'dropSources']);
    const extra = Object.entries(it).filter(([k]) => !known.has(k));
    if (extra.length) L.push(`- Other fields: ${fmt(Object.fromEntries(extra))}`);
    const src = [];
    for (const s of shopsByItem.get(it.id) || []) src.push(`shop \`${s.shop.id}\` @ ${locName(s.shop.locationId)} (${s.shop.merchantName}, max ${s.qty}, price ${it.shopPrice ?? 'n/a'})`);
    for (const r of roamingByItem.get(it.id) || []) src.push(`roaming merchant archetype \`${r.archetype}\` (max ${r.qty})`);
    for (const e of bossLootByItem.get(it.id) || []) src.push(`boss loot: ${e.name} (\`${e.id}\`)`);
    for (const e of it.dropSources || []) src.push(`enemy drop: ${enemyLabel(e)}`);
    for (const d of dialogueItemGains.get(it.id) || []) src.push(`dialogue item_gain: ${dlgLabel(d)}`);
    if (it.stealable) src.push('stealable from merchants/NPCs (stealable=true)');
    if (it.foundInRegions?.length) src.push('regional find table: ' + it.foundInRegions.join(', '));
    L.push(`- Where obtainable: ${src.length ? '' : 'NONE FOUND IN DATA'}`);
    for (const s of src) L.push(`  - ${s}`);
    if (!shopsByItem.has(it.id) && !roamingByItem.has(it.id) && !bossLootByItem.has(it.id) && !(it.dropSources || []).length && !dialogueItemGains.has(it.id)) {
      odd(`Item \`${it.id}\` has no shop, roaming-merchant, boss-loot, enemy-drop or dialogue source (foundInRegions: ${(it.foundInRegions || []).join('/') || 'none'}).`);
    }
    if (it.shopPrice === undefined && shopsByItem.has(it.id)) odd(`Item \`${it.id}\` is stocked in a shop but has no shopPrice.`);
    for (const e of it.dropSources || []) if (!enemyById.has(e)) odd(`Item \`${it.id}\` dropSources references unknown enemy \`${e}\`.`);
    L.push('');
  }
  files['items.md'] = L.join('\n');
  counts['items.md'] = `${items.length} items`;
}

// =============================================================== enemies.md
{
  const spawnMap = new Map();
  for (const loc of locations)
    for (const m of loc.mobs) {
      if (!spawnMap.has(m.enemyId)) spawnMap.set(m.enemyId, []);
      spawnMap.get(m.enemyId).push({ id: loc.id, aggro: m.aggroPct, comp: !!m.isCompanion });
      if (!enemyById.has(m.enemyId)) odd(`Location ${locName(loc.id)} references unknown enemy \`${m.enemyId}\`.`);
    }
  const L = [];
  const bosses = enemies.filter((e) => e.isBoss);
  L.push('# Enemies and Bosses', '', `${enemies.length} definitions (${bosses.length} bosses, ${enemies.length - bosses.length} regular). Generated from \`enemies.json\`, \`locations.json\`, \`items.json\`, \`bosses.ts\`.`, '');
  L.push('## Overview', '');
  L.push(table(
    ['id', 'name', 'boss', 'HP', 'ATK', 'DEF', 'SPD', 'behavior', 'minLoc', 'scale', 'phys.res', 'morale on sight', 'XP', 'gold', 'food', 'flags', 'tags'],
    enemies.map((e) => [
      '`' + e.id + '`', e.name, e.isBoss ? 'yes' : '', e.baseHP, e.baseAttack, e.baseDefense, e.baseSpeed, e.behavior,
      e.minLocationId, e.scaleFactor, e.physicalResistance, e.moraleDamageOnSight, e.xpReward, e.goldReward, e.foodReward,
      [e.immuneToNegotiate ? 'no-negotiate' : null, e.immuneToFlee ? 'no-flee' : null, e.fixedStats ? 'fixedStats' : null].filter(Boolean).join(', '),
      (e.tags || []).join(', '),
    ]),
  ), '');
  L.push('## Detail', '');
  for (const e of enemies) {
    L.push(`### ${e.name} (\`${e.id}\`)${e.isBoss ? ' — BOSS' : ''}`, '');
    L.push(`> ${e.description}`, '');
    L.push(`- Stats: HP ${e.baseHP}, ATK ${e.baseAttack}, DEF ${e.baseDefense}, SPD ${e.baseSpeed}; scaleFactor ${e.scaleFactor}; physicalResistance ${e.physicalResistance}`);
    L.push(`- Behavior: ${e.behavior}; minLocationId ${e.minLocationId}; moraleDamageOnSight ${e.moraleDamageOnSight}`);
    L.push(`- Immunities: negotiate=${e.immuneToNegotiate}, flee=${e.immuneToFlee}; fixedStats=${e.fixedStats ?? 'unset'}`);
    L.push(`- Pack call: spawn ${e.packCallSpawnId ? enemyLabel(e.packCallSpawnId) : 'none'}, max per combat ${e.packCallSpawnMaxPerCombat ?? 'none'}`);
    L.push(`- Rewards: ${e.xpReward} XP, ${e.goldReward} gold, ${e.foodReward} food`);
    L.push(`- Boss loot: ${e.bossLoot ? e.bossLoot.map(itemLabel).join(', ') : '—'}`);
    const drops = items.filter((i) => (i.dropSources || []).includes(e.id));
    L.push(`- Item drops (items.dropSources): ${drops.length ? drops.map((i) => itemLabel(i.id)).join(', ') : '—'}`);
    L.push(`- Tags: ${(e.tags || []).join(', ') || '—'}`);
    L.push(`- Abilities:${e.abilities.length ? '' : ' none'}`);
    for (const a of e.abilities)
      L.push(`  - ${a.name} (\`${a.id}\`): p=${a.probability}, damage x${a.damageMultiplier}, effect ${a.specialEffect ?? 'none'}${a.effectMagnitude !== undefined ? ' magnitude ' + a.effectMagnitude : ''}`);
    const sp = spawnMap.get(e.id) || [];
    if (sp.length) {
      const byAggro = {};
      for (const s of sp) (byAggro[s.aggro] ||= []).push(s.id);
      L.push(`- Spawns at (${sp.length} locations): ` + Object.entries(byAggro).map(([ag, ids]) => `aggro ${ag}%: ${ranges(ids)}`).join(' | '));
      const comp = sp.filter((s) => s.comp);
      if (comp.length) L.push(`- isCompanion mob flag set at: ${comp.map((s) => s.id).join(', ')}`);
    } else L.push('- Spawns at: no location mob table');
    const bossLocs = Object.entries(BOSS_EVENT_MAP).filter(([, ev]) => ev.replace(/^boss_/, '') === e.id.replace(/^boss_/, ''));
    if (e.isBoss) L.push(`- Boss event/location (by id match): ${bossLocs.length ? bossLocs.map(([l, ev]) => `${locName(Number(l))} -> \`${ev}\``).join(', ') : 'no direct match in BOSS_EVENT_MAP'}`);
    if (ELITE_ENEMY_TYPES.includes(e.name)) L.push('- Eligible as per-run elite spawn (RunLayout enemyTypes, matched by name)');
    L.push('- Encounter texts:'); for (const t of e.encounterTexts) L.push(`  - ${t}`);
    L.push(`- Defeat text: ${e.defeatText}`);
    L.push(`- Victory text (player loses): ${e.victoryText}`);
    const known = new Set(['id', 'name', 'description', 'baseHP', 'baseAttack', 'baseDefense', 'baseSpeed', 'behavior', 'minLocationId', 'scaleFactor', 'abilities', 'packCallSpawnId', 'packCallSpawnMaxPerCombat', 'immuneToNegotiate', 'immuneToFlee', 'physicalResistance', 'moraleDamageOnSight', 'xpReward', 'goldReward', 'foodReward', 'encounterTexts', 'defeatText', 'victoryText', 'tags', 'isBoss', 'bossLoot', 'fixedStats']);
    const extra = Object.entries(e).filter(([k]) => !known.has(k));
    if (extra.length) L.push(`- Other fields: ${fmt(Object.fromEntries(extra))}`);
    if (!sp.length && !e.isBoss) odd(`Enemy \`${e.id}\` is not in any location mob table.`);
    if (e.packCallSpawnId && !enemyById.has(e.packCallSpawnId)) odd(`Enemy \`${e.id}\` packCallSpawnId \`${e.packCallSpawnId}\` unknown.`);
    for (const l of e.bossLoot || []) if (!itemById.has(l)) odd(`Enemy \`${e.id}\` bossLoot item \`${l}\` unknown.`);
    L.push('');
  }
  L.push('## Elite spawn pool (RunLayout.ts `enemyTypes`)', '', 'Names used for per-run elite spawns (6-8 per run, locations 15-110). Matched against enemy `name`:', '');
  L.push(table(['name in RunLayout', 'matches enemy'], ELITE_ENEMY_TYPES.map((n) => [n, enemyByName.has(n) ? '`' + enemyByName.get(n).id + '`' : 'NO MATCH BY NAME'])), '');
  for (const n of ELITE_ENEMY_TYPES) if (!enemyByName.has(n)) odd(`RunLayout elite enemyTypes entry "${n}" does not match any enemy name (enemies.json ids/names differ).`);
  files['enemies.md'] = L.join('\n');
  counts['enemies.md'] = `${enemies.length} enemies (${bosses.length} bosses)`;
}

// =============================================================== companions.md
{
  const recruitDlgs = new Map();
  const relatedDlgs = new Map();
  for (const d of dialogues) {
    const a = dlgInfo.get(d.id);
    for (const c of a.recruits) (recruitDlgs.get(c) || recruitDlgs.set(c, []).get(c)).push(d);
    const rel = new Set([...a.recruits, ...a.dismiss, ...[...a.boost, ...a.loss].map((x) => x.split(' ')[0])]);
    if (d.triggerConditions.requiredCompanionId) rel.add(d.triggerConditions.requiredCompanionId);
    for (const c of rel) (relatedDlgs.get(c) || relatedDlgs.set(c, []).get(c)).push(d);
  }
  const L = [];
  L.push('# Companions', '', `${companions.length} companions, ${companionQuests.length} companion quests. Generated from \`companions.json\`, \`companionQuests.json\`, \`dialogues.json\`.`, '');
  L.push('## Overview', '');
  L.push(table(
    ['id', 'name', 'archetype', 'start loyalty', 'deserts <', 'complains <', 'food/turn', 'combat power', 'preferred rep', 'recruit reqs', 'passive bonus'],
    companions.map((c) => [
      '`' + c.id + '`', c.name, c.archetype, c.loyalty.value, c.loyalty.desertsBelow, c.loyalty.complainsBelow, c.foodCostPerTurn, c.combatPower,
      c.preferredReputation ? `${c.preferredReputation.min ?? '*'}..${c.preferredReputation.max ?? '*'}` : '',
      fmt(c.recruitRequirements), effectList(c.passiveBonus),
    ]),
  ), '');
  L.push('## Detail', '');
  for (const c of companions) {
    L.push(`### ${c.name} (\`${c.id}\`) — ${c.archetype}`, '');
    L.push(`> ${c.description}`, '');
    L.push(`- Portrait: \`${c.portraitId}\`; level ${c.level.current} (xp ${c.level.xp}, next ${c.level.xpToNext})`);
    L.push(`- Loyalty: starts ${c.loyalty.value}; complains below ${c.loyalty.complainsBelow}; deserts below ${c.loyalty.desertsBelow}`);
    L.push(`- Food cost/turn ${c.foodCostPerTurn}; combat power ${c.combatPower}${c.guaranteedFleeAtLevel !== undefined ? `; guaranteedFleeAtLevel ${c.guaranteedFleeAtLevel}` : ''}`);
    L.push(`- Passive bonus: ${effectList(c.passiveBonus)}`);
    L.push(`- Loyalty gains: ${fmt(c.loyaltyGains)}`);
    L.push(`- Loyalty losses: ${fmt(c.loyaltyLosses)}`);
    L.push(`- Preferred reputation: ${c.preferredReputation ? fmt(c.preferredReputation) : 'none'}`);
    L.push(`- Recruit requirements: ${Object.keys(c.recruitRequirements || {}).length ? fmt(c.recruitRequirements) : 'none'}`);
    const known = new Set(['id', 'name', 'archetype', 'description', 'portraitId', 'level', 'loyalty', 'passiveBonus', 'foodCostPerTurn', 'combatPower', 'loyaltyGains', 'loyaltyLosses', 'recruitNarrative', 'departureNarrative', 'recruitRequirements', 'preferredReputation', 'guaranteedFleeAtLevel']);
    const extra = Object.entries(c).filter(([k]) => !known.has(k));
    if (extra.length) L.push(`- Other fields: ${fmt(Object.fromEntries(extra))}`);
    L.push(`- Recruit narrative: ${c.recruitNarrative}`);
    L.push(`- Departure narrative: ${c.departureNarrative}`);
    const rd = recruitDlgs.get(c.id) || [];
    L.push(`- Recruit source dialogues:${rd.length ? '' : ' NONE FOUND (no dialogue choice with companionEffect recruit)'}`);
    for (const d of rd) L.push(`  - \`${d.id}\` "${d.title}" — trigger ${d.triggerType}; ${dlgLocation(d.triggerConditions) || 'no location condition'}; other conds: ${otherConds(d.triggerConditions) || 'none'}`);
    if (!rd.length) odd(`Companion \`${c.id}\` has no recruit dialogue (companionEffect recruit) in dialogues.json.`);
    const rel = (relatedDlgs.get(c.id) || []).filter((d) => !rd.includes(d));
    if (rel.length) L.push(`- Other dialogues involving ${c.name}: ${rel.map((d) => `\`${d.id}\``).join(', ')}`);
    const qs = companionQuests.filter((q) => q.companionId === c.id);
    for (const q of qs) {
      L.push(`- Quest \`${q.id}\` "${q.title}" (stakes ${q.stakes.level})`);
      L.push(`  - Hint: ${q.recruitHint}`);
      L.push(`  - Completion flags: ${q.completionFlags.join(', ')}`);
      L.push(`  - On complete: ${fmt(q.stakes.onComplete)}; on step fail: ${fmt(q.stakes.onStepFail)}; on quest fail: ${fmt(q.stakes.onQuestFail)}`);
      L.push('  - Steps:');
      q.steps.forEach((s, i) => {
        const bits = Object.entries(s).filter(([k]) => !['type', 'locationId', 'maxLocationId'].includes(k)).map(([k, v]) => `${k}=${v}`).join(', ');
        L.push(`    ${i + 1}. ${s.type} @ locations ${s.locationId}-${s.maxLocationId} (${locById.get(s.locationId)?.name ?? '?'} .. ${locById.get(s.maxLocationId)?.name ?? '?'})${bits ? '; ' + bits : ''}`);
      });
    }
    L.push('');
  }
  L.push('## Quest variants (companionQuests.json)', '');
  for (const q of companionQuests) {
    L.push(`### ${q.title} (\`${q.id}\`) — ${q.companionId}`, '');
    L.push(`- Companion exists: ${compById.has(q.companionId) ? 'yes' : 'NO'}`);
    if (!compById.has(q.companionId)) odd(`companionQuest \`${q.id}\` companionId \`${q.companionId}\` not in companions.json.`);
    L.push(`- Recruit hint: ${q.recruitHint}`);
    L.push(`- Stakes: ${fmt(q.stakes)}`);
    L.push(`- Completion flags: ${q.completionFlags.join(', ')}`);
    L.push('- Steps:');
    q.steps.forEach((s, i) => {
      L.push(`  ${i + 1}. \`${s.type}\` locations ${s.locationId}-${s.maxLocationId}; ${fmt(Object.fromEntries(Object.entries(s).filter(([k]) => !['type', 'locationId', 'maxLocationId'].includes(k))))}`);
      for (const k of ['dialogueId', 'successDialogueId', 'failDialogueId', 'victoryDialogueId', 'defeatDialogueId']) if (s[k] && !dlgById.has(s[k])) odd(`companionQuest \`${q.id}\` step ${i + 1} ${k} \`${s[k]}\` not in dialogues.json.`);
      if (s.enemyId && !enemyById.has(s.enemyId)) odd(`companionQuest \`${q.id}\` enemyId \`${s.enemyId}\` unknown.`);
      if (s.eventId && !eventById.has(s.eventId)) odd(`companionQuest \`${q.id}\` step ${i + 1} eventId \`${s.eventId}\` not in events.json.`);
    });
    L.push(`- Epilogue (complete): ${q.epilogueComplete}`);
    if (q.epilogueFailedDeparted) L.push(`- Epilogue (failed, departed): ${q.epilogueFailedDeparted}`);
    const known = new Set(['id', 'companionId', 'title', 'recruitHint', 'stakes', 'steps', 'completionFlags', 'epilogueComplete', 'epilogueFailedDeparted']);
    const extra = Object.entries(q).filter(([k]) => !known.has(k));
    if (extra.length) L.push(`- Other fields: ${fmt(Object.fromEntries(extra))}`);
    L.push('');
  }
  files['companions.md'] = L.join('\n');
  counts['companions.md'] = `${companions.length} companions, ${companionQuests.length} quests`;
}

// =============================================================== npcs.md
{
  const L = [];
  const npcDlgs = dialogues.filter((d) => d.displayName !== undefined);
  L.push('# NPCs', '', `${npcEncounters.length} road-NPC archetypes, ${npcDlgs.length} dialogues with a displayName (NPC dialogues), ${travelDialogues.length} travel dialogues.`, '');
  L.push('## npc_encounters.json archetypes', '');
  L.push(table(
    ['id', 'name', 'tags', 'region range (loc id)', 'base probability', 'dialogue pool'],
    npcEncounters.map((n) => [
      '`' + n.id + '`', n.name, n.tags.join(', '), `${n.regionRange[0]}-${n.regionRange[1]}`, n.baseProbability,
      n.dialoguePool.map((p) => (dlgById.has(p) ? '`' + p + '`' : '`' + p + '` (MISSING)')).join(', '),
    ]),
  ), '');
  for (const n of npcEncounters) {
    for (const p of n.dialoguePool) if (!dlgById.has(p)) odd(`npc_encounters \`${n.id}\` dialoguePool entry \`${p}\` not found in dialogues.json.`);
    const known = new Set(['id', 'name', 'tags', 'regionRange', 'baseProbability', 'dialoguePool']);
    const extra = Object.entries(n).filter(([k]) => !known.has(k));
    if (extra.length) L.push(`Extra fields on \`${n.id}\`: ${fmt(Object.fromEntries(extra))}`, '');
  }
  L.push('## NPC dialogues (dialogues with displayName)', '');
  L.push(table(
    ['dialogue id', 'displayName', 'title', 'trigger', 'location conditions', 'other conditions', 'repeatable', 'canSteal', 'nodes', 'choices', 'speakers', 'portraits'],
    npcDlgs.map((d) => {
      const a = dlgInfo.get(d.id);
      return ['`' + d.id + '`', d.displayName, d.title, d.triggerType, dlgLocation(d.triggerConditions), otherConds(d.triggerConditions), d.repeatable, d.canSteal, a.nodes, a.choices, [...a.speakers].join(', '), [...a.portraits].join(', ')];
    }),
  ), '');
  L.push('### Distinct NPC display names', '');
  const byName = {};
  for (const d of npcDlgs) (byName[d.displayName] ||= []).push(d.id);
  for (const [n, ids] of Object.entries(byName).sort()) L.push(`- **${n}** (${ids.length}): ${ids.map((i) => '`' + i + '`').join(', ')}`);
  L.push('');
  L.push('### Dialogues without a displayName (not NPC-labelled)', '');
  L.push(`${dialogues.length - npcDlgs.length} dialogues; see dialogues.md. Speaker names used across all dialogue nodes:`, '');
  const spk = {};
  for (const d of dialogues) for (const s of dlgInfo.get(d.id).speakers) (spk[s] ||= new Set()).add(d.id);
  L.push(table(['speaker', '# dialogues', 'dialogue ids'], Object.entries(spk).sort((a, b) => b[1].size - a[1].size || a[0].localeCompare(b[0])).map(([s, set]) => [s, set.size, [...set].map((i) => '`' + i + '`').join(', ')])), '');
  L.push('## Travel dialogues (travelDialogues.json)', '');
  L.push(table(
    ['id', 'speakerType', 'speakerName', 'speakerArchetype', 'weight', 'repeatable', 'tags', 'conditions', 'text'],
    travelDialogues.map((t) => ['`' + t.id + '`', t.speakerType, t.speakerName, t.speakerArchetype, t.weight, t.repeatable, (t.tags || []).join(', '), fmt(t.conditions), t.text]),
  ), '');
  const tdKnown = new Set(['id', 'speakerType', 'speakerName', 'speakerArchetype', 'text', 'conditions', 'weight', 'repeatable', 'tags']);
  for (const t of travelDialogues) { const ex = Object.keys(t).filter((k) => !tdKnown.has(k)); if (ex.length) L.push(`Extra fields on travel dialogue \`${t.id}\`: ${ex.join(', ')}`, ''); }
  L.push('## Run-layout NPC slots (RunLayout.ts `npcCandidates`)', '');
  L.push('Each run picks a random subset (see world.md) of these; arc stages are assigned per npcEventId by ascending location.', '');
  L.push(table(['npcEventId', 'min loc', 'max loc', 'matching dialogue', 'matching event'], NPC_CANDIDATES.map((n) => ['`' + n.npcEventId + '`', n.minLoc, n.maxLoc, dlgById.has(n.npcEventId) ? 'yes' : 'NO', eventById.has(n.npcEventId) ? 'yes' : 'no'])), '');
  for (const id of new Set(NPC_CANDIDATES.map((n) => n.npcEventId))) {
    if (!dlgById.has(id) && !eventById.has(id)) odd(`RunLayout npcEventId \`${id}\` matches neither a dialogue id nor an event id (engine may resolve it by staged ids such as \`${id}_stage_N\`).`);
  }
  files['npcs.md'] = L.join('\n');
  counts['npcs.md'] = `${npcEncounters.length} archetypes, ${npcDlgs.length} NPC dialogues, ${travelDialogues.length} travel dialogues`;
}

// =============================================================== dialogues.md + dialogue_graphs.md
{
  const L = [];
  const trig = {};
  for (const d of dialogues) trig[d.triggerType] = (trig[d.triggerType] || 0) + 1;
  const totalNodes = dialogues.reduce((s, d) => s + dlgInfo.get(d.id).nodes, 0);
  const totalChoices = dialogues.reduce((s, d) => s + dlgInfo.get(d.id).choices, 0);
  L.push('# Dialogues', '', `${dialogues.length} dialogues, ${totalNodes} nodes, ${totalChoices} choices. Trigger types: ${Object.entries(trig).map(([k, v]) => `${k} ${v}`).join(', ')}.`, '');
  L.push('Outcome summary columns: resource deltas are shown as min..max across all choices of the dialogue. Full node/choice graphs are in `dialogue_graphs.md`.', '');
  L.push('## Index', '');
  L.push(table(
    ['id', 'title', 'trigger', 'location', 'other conditions', 'repeat', 'chapter', 'tags', 'nodes', 'choices', 'recruits', 'loyalty +/-', 'flags set', 'combats', 'items', 'resource deltas'],
    dialogues.map((d) => {
      const a = dlgInfo.get(d.id);
      return [
        '`' + d.id + '`', d.title, d.triggerType, dlgLocation(d.triggerConditions), otherConds(d.triggerConditions), d.repeatable, d.chapterOrder,
        (d.tags || []).join(', '), a.nodes, a.choices, [...a.recruits].join(', '),
        [...[...a.boost].map((x) => '+' + x), ...[...a.loss].map((x) => '-' + x), ...[...a.dismiss].map((x) => 'dismiss ' + x)].join(', '),
        [...a.flags].join(', '), [...a.combats].join(', '), [...a.itemGains].join(', '), deltaStr(a),
      ];
    }),
  ), '');
  const known = new Set(['id', 'title', 'triggerType', 'triggerConditions', 'rootNodeId', 'repeatable', 'tags', 'nodes', 'displayName', 'canSteal', 'chapterOrder']);
  for (const d of dialogues) {
    const ex = Object.keys(d).filter((k) => !known.has(k));
    if (ex.length) L.push(`Extra fields on \`${d.id}\`: ${ex.join(', ')}`, '');
    if (!d.nodes[d.rootNodeId]) odd(`Dialogue \`${d.id}\` rootNodeId \`${d.rootNodeId}\` missing from nodes.`);
    // node link integrity + reachability
    const seen = new Set(); const stack = [d.rootNodeId];
    while (stack.length) {
      const id = stack.pop(); if (seen.has(id) || !d.nodes[id]) continue; seen.add(id);
      const n = d.nodes[id];
      if (n.autoAdvanceToId) stack.push(n.autoAdvanceToId);
      for (const c of n.choices) if (c.outcome.nextNodeId) stack.push(c.outcome.nextNodeId);
    }
    for (const [id, n] of Object.entries(d.nodes)) {
      if (n.id !== id) odd(`Dialogue \`${d.id}\` node key \`${id}\` != node.id \`${n.id}\`.`);
      if (n.autoAdvanceToId && !d.nodes[n.autoAdvanceToId]) odd(`Dialogue \`${d.id}\` node \`${id}\` autoAdvanceToId \`${n.autoAdvanceToId}\` missing.`);
      for (const c of n.choices) if (c.outcome.nextNodeId && !d.nodes[c.outcome.nextNodeId]) odd(`Dialogue \`${d.id}\` choice \`${c.id}\` nextNodeId \`${c.outcome.nextNodeId}\` missing.`);
      if (!seen.has(id)) odd(`Dialogue \`${d.id}\` node \`${id}\` unreachable from root.`);
    }
    const a = dlgInfo.get(d.id);
    for (const c of [...a.recruits, ...a.dismiss, ...[...a.boost, ...a.loss].map((x) => x.split(' ')[0])]) if (!compById.has(c)) odd(`Dialogue \`${d.id}\` companionEffect companionId \`${c}\` not in companions.json.`);
    for (const l of dlgLocIds(d.triggerConditions)) if (!locById.has(l)) odd(`Dialogue \`${d.id}\` trigger location #${l} not in locations.json.`);
    for (const p of a.itemGains) if (!itemById.has(p)) odd(`Dialogue \`${d.id}\` item_gain payload \`${p}\` unknown item.`);
    for (const p of a.combats) if (!enemyById.has(p) && !enemyByName.has(p)) odd(`Dialogue \`${d.id}\` combat eventTrigger payload \`${p}\` matches no enemy id/name.`);
  }
  const ids = dialogues.map((d) => d.id);
  if (new Set(ids).size !== ids.length) odd('Duplicate dialogue ids present.');
  L.push('## Per-dialogue extra detail', '');
  L.push('Tone distribution, choice-level conditions, speakers and portraits per dialogue.', '');
  L.push(table(
    ['id', 'tones', 'choice conditions', 'speakers', 'portraits', 'autoAdvance nodes', 'terminal nodes', 'root', 'other trigger/eventTrigger types'],
    dialogues.map((d) => {
      const a = dlgInfo.get(d.id);
      return ['`' + d.id + '`', fmt(a.tones), [...a.choiceConds].join(' | '), [...a.speakers].join(', '), [...a.portraits].join(', '), a.autoAdvance, a.terminalNodes, d.rootNodeId, [...a.otherTriggers].join(', ')];
    }),
  ), '');
  files['dialogues.md'] = L.join('\n');
  counts['dialogues.md'] = `${dialogues.length} dialogues, ${totalNodes} nodes, ${totalChoices} choices`;

  // graphs
  const G = ['# Dialogue graphs', '', 'Full node and choice listing for every dialogue. Node text is truncated to 120 characters; choice text is full. Generated from `dialogues.json`.', ''];
  for (const d of dialogues) {
    G.push(`## ${d.title} (\`${d.id}\`)`, '');
    G.push(`Trigger: ${d.triggerType}; conditions: ${fmt(d.triggerConditions)}; root \`${d.rootNodeId}\`; repeatable ${d.repeatable}${d.displayName !== undefined ? `; displayName ${d.displayName}; canSteal ${d.canSteal}` : ''}${d.chapterOrder !== undefined ? `; chapterOrder ${d.chapterOrder}` : ''}; tags ${(d.tags || []).join(', ')}`, '');
    for (const n of Object.values(d.nodes)) {
      const t = n.text.length > 120 ? n.text.slice(0, 117) + '...' : n.text;
      G.push(`- **\`${n.id}\`** [${n.speakerName}${n.speakerPortraitId ? ' / ' + n.speakerPortraitId : ''}]${n.autoAdvance ? ` autoAdvance -> \`${n.autoAdvanceToId ?? 'end'}\`${n.autoAdvanceDelayMs ? ' (' + n.autoAdvanceDelayMs + 'ms)' : ''}` : ''}: ${t.replace(/\n/g, ' ')}`);
      for (const c of n.choices) {
        const o = c.outcome;
        const rest = Object.fromEntries(Object.entries(o).filter(([k]) => k !== 'nextNodeId'));
        G.push(`  - (${c.tone ?? "no tone"}) \`${c.id}\` "${(c.text ?? "(NO TEXT)").replace(/\n/g, ' ')}"${c.conditions ? ' [if ' + fmt(c.conditions) + ']' : ''}${c.isHidden ? ' [hidden]' : ''} -> \`${o.nextNodeId ?? 'end'}\`${Object.keys(rest).length ? ' {' + fmt(rest) + '}' : ''}`);
      }
    }
    G.push('');
  }
  files['dialogue_graphs.md'] = G.join('\n');
  counts['dialogue_graphs.md'] = `${totalNodes} nodes`;
}

// =============================================================== events.md
{
  const L = [];
  const types = {};
  for (const e of events) types[e.type] = (types[e.type] || 0) + 1;
  L.push('# Events', '', `${events.length} events. Types: ${Object.entries(types).map(([k, v]) => `${k} ${v}`).join(', ')}. Generated from \`events.json\`.`, '');
  const pooled = new Map();
  for (const [t, ids] of Object.entries(eventPools)) for (const id of ids) (pooled.get(id) || pooled.set(id, []).get(id)).push(t);
  L.push('## Event table', '');
  L.push(table(
    ['id', 'name', 'type', 'resolution', 'handler', 'conditions', 'passive outcome', 'repeatable', 'tags', 'pools'],
    events.map((e) => [
      '`' + e.id + '`', e.name, e.type, e.resolutionType, e.interactiveHandlerId, fmt(e.conditions), fmt(e.passiveOutcome), e.repeatable, (e.tags || []).join(', '), (pooled.get(e.id) || []).join(', '),
    ]),
  ), '');
  L.push('## Descriptions', '');
  for (const e of events) L.push(`- \`${e.id}\` — ${e.description}`);
  L.push('', '## Event pools by location type (eventPoolsByType)', '');
  for (const [t, ids] of Object.entries(eventPools)) {
    L.push(`### ${t} (${ids.length})`, '');
    for (const id of ids) {
      L.push(`- \`${id}\`${eventById.has(id) ? ' — ' + eventById.get(id).name : ' — MISSING FROM events.json'}`);
      if (!eventById.has(id)) odd(`eventPoolsByType.${t} references unknown event \`${id}\`.`);
    }
    L.push('');
  }
  const known = new Set(['id', 'type', 'resolutionType', 'name', 'description', 'conditions', 'passiveOutcome', 'interactiveHandlerId', 'repeatable', 'tags']);
  for (const e of events) {
    const ex = Object.keys(e).filter((k) => !known.has(k));
    if (ex.length) L.push(`Extra fields on \`${e.id}\`: ${ex.join(', ')}`, '');
    if (!pooled.has(e.id)) odd(`Event \`${e.id}\` is in no eventPoolsByType pool (may be triggered by engine/layout/boss map).`);
    if (e.resolutionType === 'interactive' && !e.interactiveHandlerId) odd(`Interactive event \`${e.id}\` has no handler.`);
  }
  files['events.md'] = L.join('\n');
  counts['events.md'] = `${events.length} events, ${Object.values(eventPools).flat().length} pool entries`;
}

// =============================================================== locations.md
{
  const L = [];
  const shortcutsFrom = (id) => SHORTCUT_CANDIDATES.filter((s) => s.from === id || s.to === id);
  const detoursAt = (id) => DETOURS.filter((d) => d.forkAt === id || d.rejoinAt === id);
  const dlgsAt = new Map();
  for (const d of dialogues) for (const l of dlgLocIds(d.triggerConditions)) (dlgsAt.get(l) || dlgsAt.set(l, []).get(l)).push(d.id);
  const types = {};
  for (const l of locations) types[l.type] = (types[l.type] || 0) + 1;
  L.push('# Locations', '', `${locations.length} locations in ${regions.length} regions. Types: ${Object.entries(types).map(([k, v]) => `${k} ${v}`).join(', ')}. Generated from \`locations.json\`.`, '');
  L.push('Note: locations.json has no "inn" field; rest availability is `actions.restQuality` (null = cannot rest). Boss flag = `actions.hasBossFight` / `bossLevel`; BOSS_EVENT_MAP marks engine boss checkpoints.', '');
  L.push('Columns: rest = restQuality, hunt = huntYield, travel = travelDifficulty, steal = canSteal.', '');
  const ids = locations.map((l) => l.id);
  if (new Set(ids).size !== ids.length) odd('Duplicate location ids.');
  ids.forEach((id, i) => { if (id !== i + 1) odd(`Location ids not contiguous at index ${i} (id ${id}).`); });
  for (const r of regions) {
    const inRegion = locations.filter((l) => l.region === r.name);
    const [lo, hi] = r.locationRange;
    L.push(`## ${r.name} (#${lo}-${hi}, danger ${r.dangerLevel})`, '', r.description, '');
    const outside = inRegion.filter((l) => l.id < lo || l.id > hi);
    if (outside.length) odd(`Region "${r.name}" has locations outside its locationRange: ${outside.map((l) => l.id).join(', ')}.`);
    const missing = locations.filter((l) => l.id >= lo && l.id <= hi && l.region !== r.name);
    if (missing.length) odd(`Locations in range of "${r.name}" but tagged with other region: ${missing.map((l) => l.id).join(', ')}.`);
    L.push(table(
      ['id', 'name', 'type', 'town', 'shop', 'boss', 'steal', 'hunt', 'rest', 'travel', 'bossLvl', 'mobs (aggro%)', 'extra'],
      inRegion.map((l) => {
        const extra = [];
        const sh = shopByLoc.get(l.id); if (sh) extra.push(`shop \`${sh.id}\``);
        if (BOSS_EVENT_MAP[l.id]) extra.push(`boss event \`${BOSS_EVENT_MAP[l.id]}\``);
        for (const s of shortcutsFrom(l.id)) extra.push(`shortcut ${s.from}->${s.to} candidate`);
        for (const d of detoursAt(l.id)) extra.push(`detour \`${d.threadId}\` ${d.forkAt === l.id ? 'fork' : 'rejoin'}`);
        if (dlgsAt.has(l.id)) extra.push('dialogues: ' + dlgsAt.get(l.id).map((x) => '`' + x + '`').join(' '));
        if (l.eventPool) extra.push('eventPool: ' + l.eventPool.join(','));
        return [l.id, l.name, l.type, l.isTown ? 'Y' : '', l.hasShop ? 'Y' : '', l.actions.hasBossFight ? 'Y' : '', l.actions.canSteal ? 'Y' : '', l.actions.huntYield, l.actions.restQuality, l.actions.travelDifficulty, l.bossLevel, l.mobs.map((m) => `${m.enemyId} ${m.aggroPct}${m.isCompanion ? ' (isCompanion)' : ''}`).join(', '), extra.join('; ')];
      }),
    ), '');
    L.push('<details><summary>Location text</summary>', '');
    for (const l of inRegion) {
      L.push(`- **#${l.id} ${l.name}**: ${l.locationText ?? '(no locationText)'}`);
      for (const t of l.randomTexts) L.push(`  - random: ${t}`);
    }
    L.push('', '</details>', '');
  }
  const known = new Set(['id', 'name', 'type', 'region', 'isTown', 'hasShop', 'mobs', 'actions', 'bossLevel', 'locationText', 'randomTexts', 'eventPool']);
  const knownA = new Set(['canSteal', 'huntYield', 'restQuality', 'travelDifficulty', 'hasBossFight']);
  for (const l of locations) {
    const ex = Object.keys(l).filter((k) => !known.has(k)); if (ex.length) L.push(`Extra fields on #${l.id}: ${ex.join(', ')}`);
    const exa = Object.keys(l.actions).filter((k) => !knownA.has(k)); if (exa.length) L.push(`Extra action fields on #${l.id}: ${exa.join(', ')}`);
    if (l.hasShop !== shopByLoc.has(l.id)) odd(`Location ${locName(l.id)} hasShop=${l.hasShop} but shops.json ${shopByLoc.has(l.id) ? 'has' : 'has no'} a shop there.`);
    if (l.actions.hasBossFight !== !!BOSS_EVENT_MAP[l.id]) odd(`Location ${locName(l.id)} hasBossFight=${l.actions.hasBossFight} but BOSS_EVENT_MAP ${BOSS_EVENT_MAP[l.id] ? 'has' : 'has no'} entry.`);
    if ((l.bossLevel !== null) !== l.actions.hasBossFight) odd(`Location ${locName(l.id)} bossLevel=${l.bossLevel} vs hasBossFight=${l.actions.hasBossFight}.`);
    if (l.isTown !== (l.type === 'town')) odd(`Location ${locName(l.id)} isTown=${l.isTown} vs type=${l.type}.`);
  }
  files['locations.md'] = L.join('\n');
  counts['locations.md'] = `${locations.length} locations, ${regions.length} regions`;
}

// =============================================================== shops.md
{
  const L = [];
  L.push('# Shops', '', `${shops.length} permanent shops (shops.json) and ${ROAMING_ARCHETYPES.length} roaming-merchant archetypes (RunLayout.ts).`, '');
  for (const s of shops) {
    L.push(`## ${s.merchantName} — \`${s.id}\` @ ${locName(s.locationId)}`, '');
    L.push(`- goldFindMultiplier: ${s.goldFindMultiplier}; locationId ${s.locationId}; hasShop on location: ${locById.get(s.locationId)?.hasShop}`);
    const known = new Set(['id', 'locationId', 'merchantName', 'stock', 'goldFindMultiplier']);
    const ex = Object.entries(s).filter(([k]) => !known.has(k)); if (ex.length) L.push(`- Other fields: ${fmt(Object.fromEntries(ex))}`);
    L.push('');
    L.push(table(['item', 'name', 'category', 'rarity', 'price', 'max qty'], s.stock.map((st) => {
      const it = itemById.get(st.itemId);
      if (!it) odd(`Shop \`${s.id}\` stocks unknown item \`${st.itemId}\`.`);
      return ['`' + st.itemId + '`', it?.name ?? 'MISSING', it?.category, it?.rarity, it?.shopPrice, st.maxQuantity];
    })), '');
  }
  L.push('## Roaming merchants (per-run; RunLayout.ts)', '');
  L.push(`Names pool: ${ROAMING_NAMES.join('; ')}.`, '');
  for (const a of ROAMING_ARCHETYPES) {
    L.push(`### Archetype \`${a.id}\``, '');
    L.push(table(['item', 'name', 'price', 'max qty'], a.stock.map((st) => {
      const it = itemById.get(st.itemId);
      if (!it) odd(`Roaming archetype \`${a.id}\` stocks unknown item \`${st.itemId}\`.`);
      return ['`' + st.itemId + '`', it?.name ?? 'MISSING', it?.shopPrice, st.maxQuantity];
    })), '');
  }
  files['shops.md'] = L.join('\n');
  counts['shops.md'] = `${shops.length} shops (${shops.reduce((s, x) => s + x.stock.length, 0)} stock lines), ${ROAMING_ARCHETYPES.length} roaming archetypes`;
}

// =============================================================== world.md
{
  const L = [];
  L.push('# World', '', 'Regions, boss checkpoints, shortcuts, detours, saga threads, quest premises, run-layout generation and config. Generated from `locations.json`, `config.json`, `shortcutScenarios.json`, `questPremises.json`, `src/engine/bosses.ts`, `src/engine/RunLayout.ts`.', '');
  L.push('## Regions', '');
  L.push(table(['region', 'location range', 'danger', 'locations', 'description'], regions.map((r) => [r.name, `${r.locationRange[0]}-${r.locationRange[1]}`, r.dangerLevel, locations.filter((l) => l.region === r.name).length, r.description])), '');
  L.push('## Boss checkpoints (bosses.ts BOSS_EVENT_MAP)', '');
  L.push(table(['location', 'event id', 'event exists', 'event name', 'location bossLevel', 'hasBossFight', 'boss enemy def'], Object.entries(BOSS_EVENT_MAP).map(([l, ev]) => {
    const loc = locById.get(Number(l)); const e = eventById.get(ev);
    const enemy = enemyById.get(ev.replace(/^boss_/, ''));
    if (!e) odd(`BOSS_EVENT_MAP event \`${ev}\` missing from events.json.`);
    return [locName(Number(l)), '`' + ev + '`', e ? 'yes' : 'NO', e?.name, loc?.bossLevel, loc?.actions.hasBossFight, enemy ? '`' + enemy.id + '` (' + enemy.name + ')' : 'no id match'];
  })), '');
  L.push(`RunLayout.ts \`bossLocs\` (elite-spawn exclusions): ${LAYOUT_BOSS_LOCS.join(', ')}`, '');
  if (JSON.stringify(LAYOUT_BOSS_LOCS) !== JSON.stringify(Object.keys(BOSS_EVENT_MAP).map(Number))) odd('RunLayout bossLocs differs from BOSS_EVENT_MAP keys.');
  const bossEnemies = enemies.filter((e) => e.isBoss);
  L.push('Boss enemy definitions (isBoss): ' + bossEnemies.map((e) => `\`${e.id}\``).join(', '), '');
  L.push('## Config (config.json)', '');
  L.push('```json', JSON.stringify(config, null, 2), '```', '');
  L.push(`XP thresholds (level 1..${config.xpThresholds.length}): ${config.xpThresholds.join(', ')}`, '');
  L.push(table(['id', 'label', 'stat', 'bonus'], config.levelUpChoices.map((c) => [c.id, c.label, c.stat, c.bonus])), '');
  L.push('## Shortcut scenarios (shortcutScenarios.json)', '');
  L.push(table(['id', 'food', 'morale', 'health', 'gold', 'used by RunLayout candidate', 'narrative'], shortcutScenarios.map((s) => [
    '`' + s.id + '`', s.foodDelta, s.moraleDelta, s.healthDelta, s.goldDelta,
    SHORTCUT_CANDIDATES.filter((c) => c.scenarioId === s.id).map((c) => `${c.from}->${c.to}`).join(', ') || 'none', s.narrative,
  ])), '');
  const kn = new Set(['id', 'narrative', 'foodDelta', 'moraleDelta', 'healthDelta', 'goldDelta']);
  for (const s of shortcutScenarios) { const ex = Object.keys(s).filter((k) => !kn.has(k)); if (ex.length) L.push(`Extra fields on scenario \`${s.id}\`: ${ex.join(', ')}`, ''); if (!SHORTCUT_CANDIDATES.some((c) => c.scenarioId === s.id)) odd(`shortcutScenario \`${s.id}\` is not referenced by any RunLayout shortcut candidate.`); }
  L.push('## Shortcut candidates (RunLayout.ts)', '');
  L.push(table(['from', 'to', 'label', 'perception threshold', 'scenarioId', 'scenario defined'], SHORTCUT_CANDIDATES.map((s) => {
    if (s.scenarioId && !scenarioById.has(s.scenarioId)) odd(`RunLayout shortcut ${s.from}->${s.to} scenarioId \`${s.scenarioId}\` not in shortcutScenarios.json.`);
    return [locName(s.from), locName(s.to), s.label, s.perceptionThreshold, s.scenarioId, s.scenarioId ? (scenarioById.has(s.scenarioId) ? 'yes' : 'NO') : 'no id'];
  })), '');
  L.push('## Detour candidates (RunLayout.ts)', '');
  L.push(table(['threadId', 'label', 'fork', 'rejoin', 'dialogue', 'storyFlag', 'morale', 'food', 'rumor'], DETOURS.map((d) => {
    if (!dlgById.has(d.dialogueId)) odd(`Detour \`${d.threadId}\` dialogueId \`${d.dialogueId}\` not in dialogues.json.`);
    return [d.threadId, d.label, locName(d.forkAt), locName(d.rejoinAt), dlgLabel(d.dialogueId), d.storyFlag, d.moraleDelta, d.foodDelta, d.rumor];
  })), '');
  L.push('## Saga threads (RunLayout.ts)', '');
  for (const s of SAGAS) {
    L.push(`### ${s.label} (\`${s.threadId}\`)`, '');
    L.push(table(['beat event', 'min loc', 'max loc', 'requiredFlag', 'forbiddenFlag', 'event exists'], s.beats.map((b) => {
      if (!eventById.has(b.eventId)) odd(`Saga beat event \`${b.eventId}\` missing from events.json.`);
      return ['`' + b.eventId + '`', b.minLoc, b.maxLoc, b.requiredFlag, b.forbiddenFlag, eventById.has(b.eventId) ? 'yes' : 'NO'];
    })), '');
  }
  L.push('## Quest premises (questPremises.json)', '');
  for (const q of questPremises) {
    L.push(`### ${q.title} (\`${q.id}\`)`, '', `- Hook: ${q.hook}`, `- Rumor: ${q.rumor}`, `- Epilogue (complete): ${q.epilogueComplete}`);
    const k2 = new Set(['id', 'title', 'hook', 'rumor', 'epilogueComplete']);
    const ex = Object.entries(q).filter(([k]) => !k2.has(k)); if (ex.length) L.push(`- Other fields: ${fmt(Object.fromEntries(ex))}`);
    L.push('');
  }
  L.push('## Run layout generation rules (parsed from RunLayout.ts)', '');
  L.push('Formula lines found in `generateRunLayout` (rng-based counts):', '');
  for (const f of layoutFormulas) L.push(`- \`${f}\``);
  L.push('', `Location scans: ${layoutLoops.map(([a, b]) => `${a}-${b}`).join(' (merchants/elites, in source order) and ')}. Merchant candidates exclude permanent shop locations (${shops.map((s) => s.locationId).join(', ')}); elite candidates additionally exclude roaming merchant and boss locations.`, '');
  L.push('NPC slot candidates (see npcs.md) are shuffled and the first N taken; each npcEventId gets arc stages 1..k by ascending location.', '');
  L.push('Elite enemy name pool: ' + ELITE_ENEMY_TYPES.join(', '), '');
  L.push(`Roaming merchant archetypes: ${ROAMING_ARCHETYPES.map((a) => a.id).join(', ')} (stock in shops.md).`, '');
  files['world.md'] = L.join('\n');
  counts['world.md'] = `${regions.length} regions, ${Object.keys(BOSS_EVENT_MAP).length} boss checkpoints, ${shortcutScenarios.length} scenarios, ${SHORTCUT_CANDIDATES.length} shortcut candidates, ${DETOURS.length} detours, ${SAGAS.length} sagas, ${questPremises.length} premises`;
}

// ---------------------------------------------------------------- global oddity checks
{
  const setFlags = new Set();
  for (const d of dialogues) for (const f of dlgInfo.get(d.id).flags) setFlags.add(f);
  for (const q of companionQuests) { for (const f of q.completionFlags) setFlags.add(f); for (const f of q.stakes.onComplete?.flags || []) setFlags.add(f); if (q.stakes.onQuestFail?.epilogueFlag) setFlags.add(q.stakes.onQuestFail.epilogueFlag); }
  for (const d of DETOURS) setFlags.add(d.storyFlag);
  const required = new Map();
  const req = (f, who) => (required.get(f) || required.set(f, []).get(f)).push(who);
  for (const d of dialogues) if (d.triggerConditions.requiredFlag) req(d.triggerConditions.requiredFlag, 'dialogue ' + d.id);
  for (const e of events) if (e.conditions.requiredFlag) req(e.conditions.requiredFlag, 'event ' + e.id);
  for (const s of SAGAS) for (const b of s.beats) { if (b.requiredFlag) req(b.requiredFlag, 'saga ' + b.eventId); }
  const unset = [...required.keys()].filter((f) => !setFlags.has(f));
  if (unset.length) odd(`Flags required but never set by any JSON flagsSet/quest/detour (may be set in engine code): ${unset.map((f) => `\`${f}\` (${required.get(f).slice(0, 2).join(', ')})`).join('; ')}.`);
  const reqConv = dialogues.filter((d) => d.triggerConditions.requiredConversationId).filter((d) => !dlgById.has(d.triggerConditions.requiredConversationId));
  for (const d of reqConv) odd(`Dialogue \`${d.id}\` requiredConversationId \`${d.triggerConditions.requiredConversationId}\` not found.`);
  const odd2 = dialogues.filter((d) => Object.values(dlgInfo.get(d.id).delta).length && ['foodDelta', 'healthDelta'].some((k) => dlgInfo.get(d.id).delta[k]));
  for (const d of odd2) odd(`Dialogue \`${d.id}\` uses top-level outcome foodDelta/healthDelta (other dialogues use outcome.resourceDelta.{food,health}); check the engine honors them.`);
  const nullRest = locations.filter((l) => l.actions.restQuality === null).length;
  const nullTrav = locations.filter((l) => l.actions.travelDifficulty === null).length;
  if (nullRest) odd(`${nullRest} locations have restQuality=null; ${nullTrav} have travelDifficulty=null.`);
  const unusedCompanionQuestComps = companions.filter((c) => !companionQuests.some((q) => q.companionId === c.id)).map((c) => c.id);
  if (unusedCompanionQuestComps.length) odd(`Companions without a companionQuests entry: ${unusedCompanionQuestComps.join(', ')}.`);
  for (const t of travelDialogues) if (t.speakerType === 'companion' && t.conditions?.requiredCompanionArchetype && !companions.some((c) => c.archetype === t.conditions.requiredCompanionArchetype)) odd(`Travel dialogue \`${t.id}\` requires archetype \`${t.conditions.requiredCompanionArchetype}\` that no companion has.`);
  for (const l of locations) for (const m of l.mobs) if (m.isCompanion) odd(`Location ${locName(l.id)} mob \`${m.enemyId}\` has isCompanion=true (only occurrence of that field).`);
}

// =============================================================== README.md
{
  const L = [];
  L.push('# Game Content Catalog', '', 'Generated by `node tools/generate_catalog.mjs` from `src/data/*.json` plus literal tables in `src/engine/RunLayout.ts` and `src/engine/bosses.ts`. Do not edit by hand; re-run the script.', '');
  L.push('| File | Contents | Count |', '| --- | --- | --- |');
  const desc = {
    'items.md': 'All items, effects, flags, sources', 'enemies.md': 'Enemies and bosses, stats, loot, spawn locations',
    'companions.md': 'Companions, loyalty, recruit sources, companion quests', 'npcs.md': 'NPC archetypes, NPC dialogues, travel dialogues, NPC slots',
    'dialogues.md': 'Index of every dialogue with outcome summaries', 'dialogue_graphs.md': 'Full node/choice listing for every dialogue',
    'events.md': 'Random/story events and pools', 'locations.md': 'All locations by region', 'shops.md': 'Permanent shops and roaming-merchant stock',
    'world.md': 'Regions, bosses, shortcuts, detours, sagas, premises, config, layout rules',
  };
  for (const f of Object.keys(desc)) L.push(`| [${f}](${f}) | ${desc[f]} | ${counts[f]} |`);
  L.push('', '## Coverage notes', '', '- Every JSON field appears in the catalogs (structured columns, or "Other fields" lines for any key the generator does not recognise).', '- Prose (node text) is truncated to 120 chars in `dialogue_graphs.md`; choice text is full.', '- Items from dialogues: only `eventTrigger.type = item_gain` payloads are counted; the data currently contains none.', '');
  L.push('## Data oddities detected by the generator', '');
  if (!oddities.length) L.push('None.');
  for (const o of oddities) L.push(`- ${o}`);
  L.push('');
  files['README.md'] = L.join('\n');
}

for (const [name, content] of Object.entries(files)) fs.writeFileSync(path.join(OUT, name), content.replace(/\r?\n/g, '\n'));
console.log('Wrote', Object.keys(files).length, 'files to', path.relative(ROOT, OUT));
for (const [k, v] of Object.entries(counts)) console.log(' ', k.padEnd(20), v);
console.log('Oddities:', oddities.length);
