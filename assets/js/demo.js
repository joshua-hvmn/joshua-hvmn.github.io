// Loads the player when a demo comes into view, so a page costs nothing until then.
async function load(demo) {
  const { css, js, cast, still } = demo.dataset;
  const font = getComputedStyle(demo).getPropertyValue("--mono");
  try {
    // All of them first: the player takes its colors and letter size when it starts, and keeps them
    await Promise.all([
      added("link", { rel: "stylesheet", href: css }),
      added("script", { src: js }),
      document.fonts.load(`1em ${font}`).catch(() => { }), // the next font in the list will do
    ]);
  } catch {
    demo.firstElementChild.textContent =
      "The player didn't load. Reload the page to try again.";
    return;
  }
  demo.replaceChildren();
  AsciinemaPlayer.create(cast, demo, {
    theme: "site",
    terminalFontFamily: font,
    idleTimeLimit: 3,
    poster: `npt:${still}`,
    fit: "width",
  });
}

// Adds an element to the page's head, and waits until what it points to has loaded
function added(tag, properties) {
  return new Promise((onload, onerror) => {
    document.head.append(
      Object.assign(document.createElement(tag), {
        ...properties,
        onload,
        onerror,
      }),
    );
  });
}

const watcher = new IntersectionObserver(
  (entries) => {
    for (const { isIntersecting, target } of entries) {
      if (!isIntersecting) continue;
      watcher.unobserve(target);
      load(target);
    }
  },
  { rootMargin: "200px" },
);
document
  .querySelectorAll("[data-cast]")
  .forEach((demo) => watcher.observe(demo));
