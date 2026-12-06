#!/usr/bin/env node
/**
 * Apna Mart - give (or remove) admin rights for an existing account.
 *
 * Admins can edit products, categories, banners, coupons and order status
 * in Firestore (firestore.rules checks the `admin: true` custom claim).
 * Customers never get this claim, and the app has no way to set it.
 *
 * Uses the same credentials as seed_firestore.js (see that file).
 *
 * Usage (from tool/firebase):
 *   node set_admin.js --project <id> owner@example.com          # grant
 *   node set_admin.js --project <id> owner@example.com --remove # revoke
 *
 * The user must log out and in again (or wait up to 1 hour) for it to apply.
 */
'use strict';

async function main() {
  const argv = process.argv.slice(2);
  let project = null;
  let remove = false;
  const rest = [];
  for (let i = 0; i < argv.length; i++) {
    if (argv[i] === '--project') project = argv[++i];
    else if (argv[i] === '--remove') remove = true;
    else rest.push(argv[i]);
  }
  const email = rest[0];
  if (!project || !email) {
    throw new Error('Usage: node set_admin.js --project <your-project-id> <email> [--remove]');
  }

  const { initializeApp, applicationDefault } = require('firebase-admin/app');
  const { getAuth } = require('firebase-admin/auth');
  initializeApp({ credential: applicationDefault(), projectId: project });

  const user = await getAuth().getUserByEmail(email);
  const claims = { ...(user.customClaims || {}) };
  if (remove) delete claims.admin;
  else claims.admin = true;
  await getAuth().setCustomUserClaims(user.uid, claims);
  console.log(`${remove ? 'Removed admin from' : 'Granted admin to'} ${email} (uid ${user.uid}).`);
}

main().catch((e) => {
  console.error(`\nFailed: ${e.message}`);
  process.exit(1);
});
