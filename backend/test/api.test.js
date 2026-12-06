import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import path from "node:path";

process.env.DB_PATH = path.join(mkdtempSync(path.join(tmpdir(), "missions-test-")), "test.db");
process.env.NODE_ENV = "test";

const { createApp } = await import("../src/app.js");
const { weekKey } = await import("../src/lib/week.js");
const { db } = await import("../src/lib/db.js");

const app = createApp();
const server = await new Promise((resolve) => {
  const s = app.listen(0, "127.0.0.1", () => resolve(s));
});
const base = `http://127.0.0.1:${server.address().port}`;

let passed = 0;
let failed = 0;
function check(name, cond, extra) {
  if (cond) {
    passed++;
    console.log(`  ok - ${name}`);
  } else {
    failed++;
    console.error(`  FAIL - ${name}`, extra ?? "");
  }
}

async function api(method, url, { body, token } = {}) {
  const res = await fetch(base + url, {
    method,
    headers: {
      "content-type": "application/json",
      ...(token ? { authorization: `Bearer ${token}` } : {}),
    },
    body: body ? JSON.stringify(body) : undefined,
  });
  let data = null;
  if (res.status !== 204) {
    try {
      data = await res.json();
    } catch {}
  }
  return { status: res.status, data };
}

try {
  console.log("health");
  const health = await api("GET", "/health");
  check("GET /health -> 200", health.status === 200 && health.data.status === "ok");

  console.log("auth: register parent 1 (cree la famille)");
  const reg1 = await api("POST", "/api/auth/register", {
    body: { name: "Papa", email: "papa@test.fr", password: "motdepasse123" },
  });
  check("register -> 201", reg1.status === 201, reg1.data);
  check("tokens fournis", !!reg1.data?.accessToken && !!reg1.data?.refreshToken);
  const papa = reg1.data;
  check("code invitation 8 caracteres", typeof papa.family?.id === "number" && (await api("GET", "/api/family", { token: papa.accessToken })).data.inviteCode.length === 8);

  console.log("auth: register parent 2 avec le code invitation");
  const fam = await api("GET", "/api/family", { token: papa.accessToken });
  const invite = fam.data.inviteCode;
  const reg2 = await api("POST", "/api/auth/register", {
    body: { name: "Maman", email: "maman@test.fr", password: "motdepasse456", inviteCode: invite.toLowerCase() },
  });
  check("register avec invitation -> 201", reg2.status === 201, reg2.data);
  check("meme famille", reg2.data?.user.familyId === papa.user.familyId);
  const maman = reg2.data;

  console.log("auth: erreurs");
  const badLogin = await api("POST", "/api/auth/login", { body: { email: "papa@test.fr", password: "faux" } });
  check("mauvais mot de passe -> 401", badLogin.status === 401);
  const badInvite = await api("POST", "/api/auth/register", {
    body: { name: "X", email: "x@test.fr", password: "motdepasse789", inviteCode: "ZZZZZZZZ" },
  });
  check("invitation invalide -> 404", badInvite.status === 404);
  const noAuth = await api("GET", "/api/stats");
  check("sans token -> 401", noAuth.status === 401);
  const weakPwd = await api("POST", "/api/auth/register", { body: { name: "Y", email: "y@test.fr", password: "court" } });
  check("mot de passe trop court -> 400", weakPwd.status === 400);

  console.log("login + refresh");
  const login = await api("POST", "/api/auth/login", { body: { email: "papa@test.fr", password: "motdepasse123" } });
  check("login -> 200", login.status === 200 && !!login.data.accessToken);
  const refreshed = await api("POST", "/api/auth/refresh", { body: { refreshToken: papa.refreshToken } });
  check("refresh -> nouveaux tokens", refreshed.status === 200 && !!refreshed.data.accessToken);
  const reuseOld = await api("POST", "/api/auth/refresh", { body: { refreshToken: papa.refreshToken } });
  check("rejeu de l'ancien refresh refuse (rotation)", reuseOld.status === 401);
  papa.accessToken = refreshed.data.accessToken;

  console.log("famille: reglage du prenom et objectif");
  const upd = await api("PUT", "/api/family", { token: papa.accessToken, body: { kidName: "Léo" } });
  check("PUT family -> 200", upd.status === 200 && upd.data.kidName === "Léo");
  const fam2 = await api("GET", "/api/family", { token: maman.accessToken });
  check("maman voit 2 membres et le prenom", fam2.data.members.length === 2 && fam2.data.kidName === "Léo");

  console.log("semaines: semaine courante et missions");
  const weekStart = weekKey();
  const week = await api("GET", `/api/weeks/${weekStart}`, { token: papa.accessToken });
  check("GET week -> 7 missions", week.status === 200 && week.data.tasks.length === 7);
  check("missions conformes auCDC (lundi = mettre le couvert)", week.data.tasks[0].task === "Mettre le couvert" && week.data.tasks[6].task === "Ranger sa chambre");
  const badWeek = await api("GET", "/api/weeks/2025-02-04", { token: papa.accessToken });
  check("mardi comme weekStart -> 400", badWeek.status === 400);

  for (let i = 0; i < 6; i++) {
    const r = await api("PUT", `/api/weeks/${weekStart}/tasks/${i}`, { token: papa.accessToken, body: { done: true } });
    check(`mission ${i} cochee`, r.status === 200 && r.data.tasks[i].done === true);
  }
  const statsMid = await api("GET", "/api/stats", { token: papa.accessToken });
  check("6/7 -> pas encore de récompense", statsMid.data.totalEuros === 0 && statsMid.data.currentWeek.doneCount === 6);

  const last = await api("PUT", `/api/weeks/${weekStart}/tasks/6`, { token: papa.accessToken, body: { done: true } });
  check("7e mission -> justAwarded", last.status === 200 && last.data.justAwarded === true && last.data.doneCount === 7);

  console.log("stats: +1€ et objectif Switch");
  const stats = await api("GET", "/api/stats", { token: maman.accessToken });
  check("maman voit aussi totalEuros=1 (synchro famille)", stats.data.totalEuros === 1);
  check("aucune quête par défaut", Array.isArray(stats.data.quests) && stats.data.quests.length === 0);
  check("perfectWeeks=1", stats.data.perfectWeeks === 1);
  check("semaine courante parfaite", stats.data.currentWeek.perfect === true);

  const again = await api("PUT", `/api/weeks/${weekStart}/tasks/3`, { token: papa.accessToken, body: { done: false } });
  check("decocher une mission -> pas de double récompense", again.data.justAwarded === false);
  const statsAfter = await api("GET", "/api/stats", { token: papa.accessToken });
  check("decochage -> semaine recalculée, 1€ retiré", statsAfter.data.totalEuros === 0 && statsAfter.data.perfectWeeks === 0);
  await api("PUT", `/api/weeks/${weekStart}/tasks/3`, { token: papa.accessToken, body: { done: true } });

  console.log("grandes quêtes personnalisées");
  const q1 = await api("POST", "/api/quests", { token: papa.accessToken, body: { name: "Un vélo", goalWeeks: 2 } });
  check("création quête -> 201", q1.status === 201 && q1.data.name === "Un vélo" && q1.data.goalWeeks === 2);
  const qBad = await api("POST", "/api/quests", { token: papa.accessToken, body: { name: "", goalWeeks: 2 } });
  check("nom vide -> 400", qBad.status === 400);
  const qList = await api("GET", "/api/quests", { token: maman.accessToken });
  check("maman voit la quête perso", qList.status === 200 && qList.data.quests.length === 1);
  const statsQ = await api("GET", "/api/stats", { token: papa.accessToken });
  check("stats inclut la quête avec progression", statsQ.data.quests.length === 1 && statsQ.data.quests[0].perfectWeeks === statsQ.data.perfectWeeks);

  console.log("responsabilités personnalisables");
  const famT = await api("GET", "/api/family", { token: papa.accessToken });
  check("7 noms de responsabilités par défaut", famT.data.taskNames.length === 7 && famT.data.taskNames[0] === "Mettre le couvert");
  const custom = ["Mettre la table", "Débarrasser", "S'habiller", "Mettre la table", "Débarrasser", "Cuisiner", "Ranger"];
  const updT = await api("PUT", "/api/family", { token: papa.accessToken, body: { taskNames: custom } });
  check("PUT taskNames -> 200", updT.status === 200 && updT.data.taskNames[6] === "Ranger");
  const weekT = await api("GET", `/api/weeks/${weekStart}`, { token: papa.accessToken });
  check("la semaine affiche les noms personnalisés", weekT.data.tasks[6].task === "Ranger" && weekT.data.tasks[0].task === "Mettre la table");
  const badT = await api("PUT", "/api/family", { token: papa.accessToken, body: { taskNames: ["a", "b"] } });
  check("taskNames invalide (pas 7) -> 400", badT.status === 400);

  console.log("regression: une quête ne compte que depuis sa création");
  db.prepare("INSERT INTO rewards (family_id, week_start, amount) VALUES (?, '2020-01-06', 1)").run(papa.user.familyId);
  const qOld = await api("POST", "/api/quests", { token: papa.accessToken, body: { name: "Test départ", goalWeeks: 2 } });
  const statsOld = await api("GET", "/api/stats", { token: papa.accessToken });
  const qo = statsOld.data.quests.find((q) => q.name === "Test départ");
  check("2 semaines au total mais 1 seule depuis la création de la quête -> verrouillée", statsOld.data.perfectWeeks === 2 && qo.perfectWeeks === 1 && qo.unlocked === false);
  await api("DELETE", "/api/quests/" + qOld.data.id, { token: papa.accessToken });
  db.prepare("DELETE FROM rewards WHERE week_start = '2020-01-06'").run();

  console.log("reset de semaine");
  const reset = await api("POST", `/api/weeks/${weekStart}/reset`, { token: papa.accessToken });
  check("reset -> 0/7", reset.status === 200 && reset.data.doneCount === 0);
  const statsReset = await api("GET", "/api/stats", { token: papa.accessToken });
  check("reset supprime la récompense", statsReset.data.totalEuros === 0);
  check("quête repasse verrouillée après reset", statsReset.data.quests.every((q) => !q.unlocked));
  const qDel = await api("DELETE", "/api/quests/" + q1.data.id, { token: papa.accessToken });
  check("suppression quête -> 204", qDel.status === 204);

  console.log("historique des semaines");
  const hist = await api("GET", "/api/weeks", { token: papa.accessToken });
  check("GET /api/weeks liste la semaine", hist.status === 200 && hist.data.weeks.some((w) => w.weekStart === weekStart));
} finally {
  server.close();
  rmSync(path.dirname(process.env.DB_PATH), { recursive: true, force: true });
}

console.log(`\n${passed} réussi(s), ${failed} échoué(s)`);
process.exit(failed ? 1 : 0);
