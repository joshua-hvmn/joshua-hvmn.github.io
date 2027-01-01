// The theme menu. The saved choice is applied in <head>, before the page is drawn.
const menu = document.getElementById("theme");
const root = document.documentElement;
menu.value = root.dataset.theme || "";
menu.closest("label").hidden = false;
menu.addEventListener("change", () => {
  if (menu.value) root.dataset.theme = menu.value;
  else delete root.dataset.theme;
  try {
    if (menu.value) localStorage.setItem("theme", menu.value);
    else localStorage.removeItem("theme");
  } catch {} // private windows may refuse: the choice then lasts for this page
});
