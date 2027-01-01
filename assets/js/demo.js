// Loads the player when a demo comes into view, so a page costs nothing until then.
function load(demo) {
  const { css, js, cast, still } = demo.dataset;
  for (const href of css.split(" ")) {
    document.head.append(Object.assign(document.createElement("link"), { rel: "stylesheet", href }));
  }
  const script = Object.assign(document.createElement("script"), { src: js });
  script.onload = () => {
    demo.replaceChildren();
    AsciinemaPlayer.create(cast, demo, {
      theme: "site",
      terminalFontFamily: getComputedStyle(demo).getPropertyValue("--mono"),
      idleTimeLimit: 3,
      poster: `npt:${still}`,
      fit: "width",
    });
  };
  script.onerror = () => (demo.firstElementChild.textContent = "The player didn't load. Reload the page to try again.");
  document.head.append(script);
}

const watcher = new IntersectionObserver((entries) => {
  for (const { isIntersecting, target } of entries) {
    if (!isIntersecting) continue;
    watcher.unobserve(target);
    load(target);
  }
}, { rootMargin: "200px" });
document.querySelectorAll("[data-cast]").forEach((demo) => watcher.observe(demo));
