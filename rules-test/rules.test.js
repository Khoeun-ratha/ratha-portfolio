// Tests for ../firestore.rules against the local Firestore emulator.
// Run from the project root:
//   firebase emulators:exec --only firestore "npm --prefix rules-test test"
import { after, before, beforeEach, test } from 'node:test';
import { readFileSync } from 'node:fs';
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  addDoc, collection, deleteDoc, doc, getDoc, getDocs, orderBy, query,
  serverTimestamp, setDoc, Timestamp, updateDoc,
} from 'firebase/firestore';

let env;
let db; // a visitor (not signed in)

before(async () => {
  env = await initializeTestEnvironment({
    projectId: 'demo-portfolio-rules',
    firestore: {
      rules: readFileSync(new URL('../firestore.rules', import.meta.url), 'utf8'),
    },
  });
});
after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const a = ctx.firestore();
    await setDoc(doc(a, 'profile/main'), { name: 'Test' });
    await setDoc(doc(a, 'skills/dart'), { name: 'Dart', order: 1 });
    await setDoc(doc(a, 'projects/p1'), { title: 'P1', order: 1 });
    await setDoc(doc(a, 'experience/e1'), { role: 'Dev', order: 1 });
    await setDoc(doc(a, 'messages/old'), { name: 'x' });
    await setDoc(doc(a, 'secret/x'), { v: 1 });
  });
  db = env.unauthenticatedContext().firestore();
});

const valid = () => ({
  name: 'Dara',
  email: 'dara@example.com',
  message: 'Hello, I would like to talk.',
  createdAt: serverTimestamp(),
});

// ---- Public content ----
test('visitors can read all public content (incl. ordered lists)', async () => {
  await assertSucceeds(getDoc(doc(db, 'profile/main')));
  for (const c of ['skills', 'projects', 'experience']) {
    await assertSucceeds(getDocs(query(collection(db, c), orderBy('order'))));
  }
});

test('visitors cannot write public content', async () => {
  await assertFails(setDoc(doc(db, 'profile/main'), { name: 'Hacked' }));
  await assertFails(updateDoc(doc(db, 'projects/p1'), { title: 'Hacked' }));
  await assertFails(deleteDoc(doc(db, 'skills/dart')));
  await assertFails(addDoc(collection(db, 'experience'), { role: 'x' }));
});

test('unknown collections are denied', async () => {
  await assertFails(getDoc(doc(db, 'secret/x')));
  await assertFails(setDoc(doc(db, 'secret/y'), { v: 1 }));
});

// ---- Messages ----
test('a valid message can be created (what the form sends)', async () => {
  await assertSucceeds(addDoc(collection(db, 'messages'), valid()));
});

test('messages cannot be read, listed, edited or deleted', async () => {
  await assertFails(getDoc(doc(db, 'messages/old')));
  await assertFails(getDocs(collection(db, 'messages')));
  await assertFails(updateDoc(doc(db, 'messages/old'), { name: 'y' }));
  await assertFails(deleteDoc(doc(db, 'messages/old')));
});

test('extra or missing fields are rejected', async () => {
  await assertFails(addDoc(collection(db, 'messages'), { ...valid(), admin: true }));
  const { email, ...noEmail } = valid();
  await assertFails(addDoc(collection(db, 'messages'), noEmail));
});

test('wrong types, empty and too-long values are rejected', async () => {
  const bad = [
    { name: 123 },
    { name: '' },
    { name: 'a'.repeat(100) },
    { email: 'not-an-email' },
    { email: `${'a'.repeat(190)}@example.com` },
    { message: 'short' },
    { message: 'a'.repeat(2000) },
    { message: ['not', 'a', 'string'] },
  ];
  for (const b of bad) {
    await assertFails(addDoc(collection(db, 'messages'), { ...valid(), ...b }));
  }
});

test('limits at the edge are accepted', async () => {
  await assertSucceeds(addDoc(collection(db, 'messages'), {
    ...valid(), name: 'a'.repeat(99), message: 'a'.repeat(1999),
  }));
});

test('a fake or backdated createdAt is rejected', async () => {
  await assertFails(addDoc(collection(db, 'messages'), {
    ...valid(), createdAt: Timestamp.fromDate(new Date('2020-01-01')),
  }));
  await assertFails(addDoc(collection(db, 'messages'), { ...valid(), createdAt: 'now' }));
});
