#!/usr/bin/env node
/**
 * Apna Mart - load the initial catalog into Cloud Firestore.
 *
 * Writes categories, products, coupons and banners from seed_data.json
 * (the same sample data the app used to have hard-coded) and creates the
 * order-number counter if it does not exist yet.
 *
 * Runs on YOUR computer with the Firebase Admin SDK, which bypasses the
 * security rules - so it must never be bundled with the app.
 *
 * Credentials (pick one, never commit the key file):
 *   a) Service account key:  Firebase console -> Project settings ->
 *      Service accounts -> Generate new private key, save it OUTSIDE the
 *      project folder, then
 *        export GOOGLE_APPLICATION_CREDENTIALS=/path/to/key.json      (macOS/Linux)
 *        $env:GOOGLE_APPLICATION_CREDENTIALS="C:\path\to\key.json"    (PowerShell)
 *   b) gcloud:  gcloud auth application-default login
 *
 * Usage (from tool/firebase):
 *   npm install
 *   node seed_firestore.js --project <your-project-id> --dry-run   # preview only
 *   node seed_firestore.js --project <your-project-id>             # write
 *   node seed_firestore.js --project demo-apna-mart --emulator     # local emulator
 *
 * Options:
 *   --only products,categories,coupons,banners   seed a subset
 *   --keep-stock                                 do not overwrite `stock` of existing products
 */
'use strict';

const fs = require('fs');
const path = require('path');

function parseArgs(argv) {
  const args = { dryRun: false, emulator: false, keepStock: false, project: null, only: null };
  for (let i = 0; i < argv.length; i++) {
    const a = argv[i];
    if (a === '--dry-run') args.dryRun = true;
    else if (a === '--emulator') args.emulator = true;
    else if (a === '--keep-stock') args.keepStock = true;
    else if (a === '--project') args.project = argv[++i];
    else if (a === '--only') args.only = new Set(String(argv[++i] || '').split(',').map((s) => s.trim()).filter(Boolean));
    else if (a === '--help' || a === '-h') args.help = true;
    else throw new Error(`Unknown option: ${a}`);
  }
  return args;
}

/** Turns ISO strings in date fields into Firestore Timestamps. */
function toFirestoreDates(obj, Timestamp, fields) {
  const out = { ...obj };
  for (const f of fields) {
    if (out[f] === undefined) continue;
    if (out[f] === null || out[f] === '') {
      out[f] = null;
    } else {
      const d = new Date(out[f]);
      if (Number.isNaN(d.getTime())) throw new Error(`Invalid date in "${f}": ${out[f]}`);
      out[f] = Timestamp.fromDate(d);
    }
  }
  return out;
}

/** Builds the list of writes from seed_data.json. Pure - easy to check with --dry-run. */
function buildWrites(data, opts, Timestamp) {
  const want = (name) => !opts.only || opts.only.has(name);
  const writes = [];
  const strip = ({ id, code, ...rest }) => rest; // id lives in the document path

  if (want('categories')) {
    for (const c of data.categories) writes.push({ path: `categories/${c.id}`, data: strip(c) });
  }
  if (want('products')) {
    for (const p of data.products) {
      if (!Number.isInteger(p.price) || p.price <= 0) throw new Error(`Product ${p.id}: price must be a positive whole number`);
      writes.push({ path: `products/${p.id}`, data: strip(p), product: true });
    }
  }
  if (want('coupons')) {
    for (const c of data.coupons) {
      const code = String(c.code).toUpperCase();
      writes.push({ path: `coupons/${code}`, data: { ...toFirestoreDates(c, Timestamp, ['expiresAt']), code } });
    }
  }
  if (want('banners')) {
    for (const b of data.banners) {
      writes.push({ path: `banners/${b.id}`, data: strip(toFirestoreDates(b, Timestamp, ['startsAt', 'endsAt'])) });
    }
  }
  return writes;
}

async function main() {
  const opts = parseArgs(process.argv.slice(2));
  if (opts.help) {
    console.log(fs.readFileSync(__filename, 'utf8').split('*/')[0]);
    return;
  }
  const data = JSON.parse(fs.readFileSync(path.join(__dirname, 'seed_data.json'), 'utf8'));

  if (opts.dryRun) {
    // No credentials needed for a preview.
    const fakeTimestamp = { fromDate: (d) => ({ _timestamp: d.toISOString() }) };
    const writes = buildWrites(data, opts, fakeTimestamp);
    for (const w of writes) console.log(`would write ${w.path}`);
    console.log(`would create counters/orders {value: ${data.counters.orders.value}} if missing`);
    console.log(`\n${writes.length} documents. Dry run - nothing was written.`);
    return;
  }

  if (opts.emulator && !process.env.FIRESTORE_EMULATOR_HOST) {
    process.env.FIRESTORE_EMULATOR_HOST = '127.0.0.1:8080';
  }
  if (!opts.project) {
    throw new Error('Pass --project <your-firebase-project-id> (see .firebaserc or the Firebase console).');
  }

  const { initializeApp, applicationDefault } = require('firebase-admin/app');
  const { getFirestore, Timestamp, FieldValue } = require('firebase-admin/firestore');

  initializeApp(opts.emulator ? { projectId: opts.project } : { credential: applicationDefault(), projectId: opts.project });
  const db = getFirestore();

  const writes = buildWrites(data, opts, Timestamp);
  let batch = db.batch();
  let inBatch = 0;
  let written = 0;

  for (const w of writes) {
    const ref = db.doc(w.path);
    let doc = { ...w.data, updatedAt: FieldValue.serverTimestamp() };
    if (w.product && opts.keepStock) {
      const snap = await ref.get();
      if (snap.exists) delete doc.stock;
    }
    batch.set(ref, doc, { merge: true });
    inBatch++;
    written++;
    if (inBatch === 400) {
      await batch.commit();
      batch = db.batch();
      inBatch = 0;
    }
  }
  if (inBatch > 0) await batch.commit();

  // Never reset an existing order counter.
  const counterRef = db.doc('counters/orders');
  const created = await db.runTransaction(async (tx) => {
    const snap = await tx.get(counterRef);
    if (snap.exists) return false;
    tx.set(counterRef, { value: data.counters.orders.value });
    return true;
  });

  console.log(`Wrote ${written} catalog documents to project "${opts.project}"${opts.emulator ? ' (emulator)' : ''}.`);
  console.log(created ? 'Created counters/orders.' : 'counters/orders already existed - left unchanged.');
}

if (require.main === module) {
  main().catch((e) => {
    console.error(`\nSeeding failed: ${e.message}`);
    process.exit(1);
  });
}

module.exports = { buildWrites, parseArgs };
