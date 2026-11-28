// Load content/content.json into Firestore (profile, skills, projects,
// experience). Uses your existing `firebase login` session, like
// `firebase deploy` does; the token is never printed or saved.
// Admin access bypasses the security rules, so this works even though
// the website itself cannot write content.
//
// Usage (from the project root):
//   node scripts/load-content.mjs            # write + remove stale docs
//   node scripts/load-content.mjs --dry-run  # only show what would change
//
// The `messages` collection is never touched.
import { readFileSync } from 'node:fs';
import { createRequire } from 'node:module';
import { execSync } from 'node:child_process';
import path from 'node:path';

const PROJECT = 'ratha-portfolio';
const COLLECTIONS = ['profile', 'skills', 'projects', 'experience'];
const DRY = process.argv.includes('--dry-run');
const BASE = `https://firestore.googleapis.com/v1/projects/${PROJECT}/databases/(default)/documents`;

// ---- auth via the globally installed firebase-tools login ----
const globalRoot = execSync('npm root -g').toString().trim();
const require = createRequire(path.join(globalRoot, 'firebase-tools', 'package.json'));
const auth = require('./lib/auth.js');
const account = auth.getGlobalDefaultAccount();
if (!account?.tokens?.refresh_token) {
  console.error('Not logged in. Run: firebase login');
  process.exit(1);
}
const { access_token: token } = await auth.getAccessToken(
  account.tokens.refresh_token,
  ['https://www.googleapis.com/auth/cloud-platform'],
);
const headers = { Authorization: `Bearer ${token}`, 'Content-Type': 'application/json' };

// ---- JSON -> Firestore value ----
function toValue(v) {
  if (v === null) return { nullValue: null };
  if (typeof v === 'string') return { stringValue: v };
  if (typeof v === 'boolean') return { booleanValue: v };
  if (Number.isInteger(v)) return { integerValue: String(v) };
  if (typeof v === 'number') return { doubleValue: v };
  if (Array.isArray(v)) return { arrayValue: { values: v.map(toValue) } };
  return { mapValue: { fields: toFields(v) } };
}
const toFields = (o) => Object.fromEntries(Object.entries(o).map(([k, v]) => [k, toValue(v)]));

async function api(url, init = {}) {
  const res = await fetch(url, { ...init, headers });
  const body = await res.json().catch(() => ({}));
  if (!res.ok) throw new Error(`${res.status} ${body.error?.message ?? ''}`);
  return body;
}

async function listIds(col) {
  const ids = [];
  let pageToken = '';
  do {
    const r = await api(`${BASE}/${col}?pageSize=300&mask.fieldPaths=__name__${pageToken ? `&pageToken=${pageToken}` : ''}`);
    for (const d of r.documents ?? []) ids.push(d.name.split('/').pop());
    pageToken = r.nextPageToken ?? '';
  } while (pageToken);
  return ids;
}

// ---- build one atomic commit ----
const content = JSON.parse(readFileSync(new URL('../content/content.json', import.meta.url), 'utf8'));
const dbName = `projects/${PROJECT}/databases/(default)/documents`;
const writes = [];
for (const col of COLLECTIONS) {
  const docs = content[col] ?? {};
  const existing = await listIds(col);
  for (const [id, data] of Object.entries(docs)) {
    writes.push({ update: { name: `${dbName}/${col}/${id}`, fields: toFields(data) } });
    console.log(`  set    ${col}/${id}`);
  }
  for (const id of existing.filter((id) => !(id in docs))) {
    writes.push({ delete: `${dbName}/${col}/${id}` });
    console.log(`  delete ${col}/${id} (not in content.json)`);
  }
}

if (DRY) {
  console.log(`\nDry run: ${writes.length} writes, nothing changed.`);
} else {
  await api(`${BASE}:commit`, { method: 'POST', body: JSON.stringify({ writes }) });
  console.log(`\nDone: ${writes.length} writes committed to ${PROJECT}.`);
}
