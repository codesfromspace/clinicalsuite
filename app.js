const apps = {
  synapse: {
    name: "Synapse",
    url: "http://127.0.0.1:3000/",
    health: "http://127.0.0.1:3000/",
  },
  paperbrief: {
    name: "PaperBrief",
    url: "http://127.0.0.1:8000/",
    health: "http://127.0.0.1:8000/health",
  },
  clock: {
    name: "Hodiny",
    url: "http://127.0.0.1:8123/",
    health: "http://127.0.0.1:8123/",
  },
};

const frame = document.querySelector("[data-app-frame]");
const nameEl = document.querySelector("[data-current-name]");
const urlEl = document.querySelector("[data-current-url]");
const openLink = document.querySelector("[data-open-link]");

function selectApp(id) {
  const app = apps[id];
  if (!app) return;

  document.querySelectorAll(".tab").forEach((button) => {
    button.classList.toggle("active", button.dataset.app === id);
  });

  nameEl.textContent = app.name;
  urlEl.textContent = app.url;
  openLink.href = app.url;
  frame.src = app.url;
}

async function checkHealth(id, app) {
  const dot = document.querySelector(`[data-status-dot="${id}"]`);
  if (!dot) return;

  try {
    const response = await fetch(app.health, { cache: "no-store", mode: "no-cors" });
    dot.className = response ? "dot ok" : "dot fail";
  } catch {
    dot.className = "dot fail";
  }
}

function refreshHealth() {
  Object.entries(apps).forEach(([id, app]) => checkHealth(id, app));
}

document.querySelectorAll(".tab").forEach((button) => {
  button.addEventListener("click", () => selectApp(button.dataset.app));
});

refreshHealth();
setInterval(refreshHealth, 10000);
