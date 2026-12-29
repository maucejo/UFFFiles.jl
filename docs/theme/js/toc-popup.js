/* Progressive "On this page" table of contents.
 *
 * The entries of level N+1 are only displayed while the reader is in their parent section of
 * level N. The scroll-spy of Calepin marks the current entry with the class `active`; this script
 * follows it and hides (class `uf-toc-hidden`, see theme/css/ufffiles.css) the entries
 * whose parent is neither the current entry nor one of its ancestors. Without JavaScript, all the
 * entries stay visible. Depth of the table: [toc] in calepin.toml.
 *
 * On narrow screens, where Calepin hides the table, a floating button at the bottom right opens it
 * as a pop-up panel, with all its entries: any subsection is reached with a single tap.
 */
(() => {
  "use strict";

  const PADDING = 12;                                // margin around the current entry [px]

  const ICON = `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
    stroke-linecap="round" aria-hidden="true"><path d="M4 6h16M8 12h12M8 18h12"/></svg>`;

  // Scrolls the table so that the link is visible
  function reveal(toc, link) {
    const box = toc.getBoundingClientRect();
    const { top, bottom } = link.getBoundingClientRect();
    let shift = 0;
    if (top < box.top + PADDING) shift = top - box.top - PADDING;
    else if (bottom > box.bottom - PADDING) shift = bottom - box.bottom + PADDING;
    toc.scrollTo({ top: toc.scrollTop + shift, behavior: "instant" });
  }

  // Entries of the flat list, each with its parent: the closest previous entry of lower level
  function readEntries(toc) {
    const path = [];
    return Array.from(toc.querySelectorAll("li[class*='level-']"), (li) => {
      const level = Number(li.className.match(/level-(\d)/)[1]);
      while (path.length && path[path.length - 1].level >= level) path.pop();
      const entry = { li, level, link: li.querySelector("a"), parent: path[path.length - 1] || null };
      path.push(entry);
      return entry;
    });
  }

  function unfoldCurrentSection(toc) {
    const entries = readEntries(toc);
    if (!entries.some((entry) => entry.parent)) return;

    let current;

    function update() {
      const active = entries.find((entry) => entry.link.classList.contains("active")) || null;
      if (active === current) return;
      current = active;

      const open = new Set();                        // current entry and its ancestors
      for (let entry = active; entry; entry = entry.parent) open.add(entry);
      for (const { li, parent } of entries) {
        li.classList.toggle("uf-toc-hidden", parent !== null && !open.has(parent));
      }
      // Calepin scrolls the table before the entries are shown or hidden: redo it on the new layout
      if (active) reveal(toc, active.link);
    }

    new MutationObserver(update).observe(toc, { subtree: true, attributeFilter: ["class"] });
    update();
  }

  // Button and pop-up panel of the narrow screens (only displayed there, see the style sheet)
  function addPopup(toc) {
    if (!toc.querySelector("a")) return;
    toc.id ||= "uf-popup";

    const button = document.createElement("button");
    button.type = "button";
    button.className = "uf-toc-button";
    button.innerHTML = ICON;
    button.setAttribute("aria-label", toc.dataset.ufPopup || "On this page");
    button.setAttribute("aria-controls", toc.id);
    button.setAttribute("aria-expanded", "false");
    toc.before(button);                              // the panel follows the button in the tab order

    const isOpen = () => toc.classList.contains("uf-toc-open");

    function setOpen(open) {
      toc.classList.toggle("uf-toc-open", open);
      button.setAttribute("aria-expanded", String(open));
      const active = open && toc.querySelector("a.active");
      if (active) reveal(toc, active);
    }

    button.addEventListener("click", () => setOpen(!isOpen()));
    toc.addEventListener("click", (event) => {
      if (event.target.closest("a")) setOpen(false);
    });
    document.addEventListener("click", (event) => {
      if (isOpen() && !toc.contains(event.target) && !button.contains(event.target)) setOpen(false);
    });
    document.addEventListener("keydown", (event) => {
      if (event.key !== "Escape" || !isOpen()) return;
      setOpen(false);
      button.focus();
    });
  }

  function run() {
    const toc = document.querySelector(".calepin-website-toc");
    if (!toc?.querySelector("a")) {                  // no headings, or home page: menu of the site
      const menu = document.querySelector("[data-uf-popup]");
      if (menu) addPopup(menu);
      return;
    }
    unfoldCurrentSection(toc);
    addPopup(toc);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", run);
  } else {
    run();
  }
})();
