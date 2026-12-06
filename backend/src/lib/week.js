export const TASKS = [
  { day: "Lundi", emoji: "🍽️", task: "Mettre le couvert" },
  { day: "Mardi", emoji: "🍴", task: "Débarrasser la table" },
  { day: "Mercredi", emoji: "👕", task: "S'habiller tout seul" },
  { day: "Jeudi", emoji: "🍽️", task: "Mettre le couvert" },
  { day: "Vendredi", emoji: "🍴", task: "Débarrasser la table" },
  { day: "Samedi", emoji: "👨‍🍳", task: "Aider à faire à manger" },
  { day: "Dimanche", emoji: "🧸", task: "Ranger sa chambre" },
];

export function mondayOf(date) {
  const d = new Date(date.getFullYear(), date.getMonth(), date.getDate());
  const day = (d.getDay() + 6) % 7;
  d.setDate(d.getDate() - day);
  return d;
}

export function weekKey(date = new Date()) {
  const m = mondayOf(date);
  return `${m.getFullYear()}-${String(m.getMonth() + 1).padStart(2, "0")}-${String(m.getDate()).padStart(2, "0")}`;
}

export function isValidWeekStart(key) {
  if (!/^\d{4}-\d{2}-\d{2}$/.test(key)) return false;
  const d = new Date(`${key}T00:00:00`);
  if (Number.isNaN(d.getTime())) return false;
  return (d.getDay() + 6) % 7 === 0;
}

export function addDaysToWeek(key, days) {
  const d = new Date(`${key}T00:00:00`);
  d.setDate(d.getDate() + days);
  return weekKey(d);
}
