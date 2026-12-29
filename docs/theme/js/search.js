/* Search dialog with the behavior of the local search of VitePress, on the Pagefind index.
 * Replaces the script of the calepin theme that has the same name.
 *
 * - Opens with the button, Ctrl+K or Cmd+K, and `/` outside of text fields.
 * - Each result is a section, with its path: page, then heading.
 * - Arrow keys or the pointer select a result, Enter opens it, Escape closes the dialog.
 * - The query is kept during the session, and the choice of the detailed list is remembered.
 */
(() => {
  "use strict";

  const dialog = document.querySelector("[data-uf-search]");
  if (!dialog) return;

  const maxPages = 12;
  const maxResults = 24;
  const queryKey = "ufffiles-docs-search";
  const detailsKey = "ufffiles-docs-search-details";

  const input = dialog.querySelector(".uf-search-input");
  const list = dialog.querySelector(".uf-search-results");
  const status = dialog.querySelector(".uf-search-status");
  const clearButton = dialog.querySelector("[data-uf-search-clear]");
  const detailsButton = dialog.querySelector("[data-uf-search-details]");

  // Storage can be unavailable, for instance in private windows.
  const read = (storage, key) => { try { return window[storage].getItem(key) ?? ""; } catch { return ""; } };
  const write = (storage, key, value) => { try { window[storage].setItem(key, value); } catch { /* Not essential */ } };

  let engine;
  let selected = -1;
  let searches = 0;
  // The pointer does not select a result that moves under it when the list scrolls.
  let usesKeyboard = false;

  function load() {
    engine ??= import(new URL("pagefind.js", new URL(dialog.dataset.bundle.replace(/\/?$/, "/"), location.href)).href)
      .then(async (pagefind) => {
        await pagefind.options({ excerptLength: 26 });
        await pagefind.init();
        return pagefind;
      })
      .catch((error) => {
        engine = undefined; // Tries again at the next search.
        throw error;
      });
    return engine;
  }

  // --- Results

  /** Keeps only the text and the marks of an excerpt. */
  function excerptOf(html) {
    const result = document.createElement("p");
    result.className = "uf-search-excerpt";
    for (const node of new DOMParser().parseFromString(html, "text/html").body.childNodes) {
      const isMark = node.nodeName === "MARK";
      const part = isMark ? document.createElement("mark") : document.createTextNode("");
      part.textContent = node.textContent;
      result.append(part);
    }
    return result;
  }

  function highlighted(text, terms) {
    const result = document.createElement("span");
    const escaped = terms.map((term) => term.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"));
    const parts = escaped.length > 0 ? text.split(new RegExp(`(${escaped.join("|")})`, "gi")) : [text];
    parts.forEach((part, i) => {
      if (part === "") return;
      // `split` puts the matches at the odd positions.
      const node = i % 2 === 1 ? document.createElement("mark") : document.createTextNode("");
      node.textContent = part;
      result.append(node);
    });
    return result;
  }

  function optionOf({ titles, url, excerpt }, index, terms) {
    const item = document.createElement("li");
    item.role = "option";
    item.id = `uf-search-option-${index}`;
    item.ariaSelected = "false";
    const link = document.createElement("a");
    link.href = url;
    link.tabIndex = -1;
    const path = document.createElement("div");
    path.className = "uf-search-path";
    const sign = document.createElement("span");
    sign.className = "uf-search-sign";
    sign.textContent = "#";
    sign.ariaHidden = "true";
    path.append(sign);
    titles.forEach((title, i) => {
      if (i > 0) {
        const separator = document.createElement("span");
        separator.className = "uf-search-separator";
        separator.textContent = "›";
        path.append(separator);
      }
      path.append(highlighted(title, terms));
    });
    link.append(path, excerptOf(excerpt));
    link.addEventListener("click", (event) => {
      // Opening in another tab keeps the dialog.
      if (!event.metaKey && !event.ctrlKey && !event.shiftKey) close();
    });
    item.append(link);
    item.addEventListener("mousemove", () => {
      if (usesKeyboard) usesKeyboard = false;
      else if (selected !== index) select(index, false);
    });
    return item;
  }

  function select(index, scroll = true) {
    list.children[selected]?.setAttribute("aria-selected", "false");
    selected = index;
    const item = list.children[index];
    if (item) {
      item.setAttribute("aria-selected", "true");
      input.setAttribute("aria-activedescendant", item.id);
      // The first result also shows the top of the list.
      if (scroll) index === 0 ? list.scrollTo({ top: 0 }) : item.scrollIntoView({ block: "nearest" });
    } else {
      input.removeAttribute("aria-activedescendant");
    }
  }

  function show(results, terms, message = "") {
    list.replaceChildren(...results.map((result, i) => optionOf(result, i, terms)));
    input.setAttribute("aria-expanded", String(results.length > 0));
    status.textContent = message;
    status.hidden = message === "";
    select(results.length > 0 ? 0 : -1);
  }

  async function search() {
    const query = input.value.trim();
    const current = ++searches;
    clearButton.disabled = input.value === "";
    write("sessionStorage", queryKey, input.value);
    if (query === "") {
      show([], []);
      return;
    }
    try {
      const pagefind = await load();
      const found = await pagefind.debouncedSearch(query, {}, 120);
      // `null`: the user has typed something else.
      if (!found || current !== searches) return;
      const pages = await Promise.all(found.results.slice(0, maxPages).map((result) => result.data()));
      if (current !== searches) return;
      const results = pages.flatMap((page) => {
        const title = page.meta.title ?? page.url;
        return page.sub_results.map((section) => ({
          titles: section.title === title ? [title] : [title, section.title],
          url: section.url,
          excerpt: section.excerpt,
        }));
      }).slice(0, maxResults);
      show(results, query.split(/\s+/), results.length > 0 ? "" : `No results for “${query}”`);
    } catch {
      if (current === searches) show([], [], "The search is not available.");
    }
  }

  // --- Dialog

  function open() {
    if (dialog.open) return;
    dialog.showModal();
    document.documentElement.classList.add("uf-search-open");
    input.value = read("sessionStorage", queryKey);
    input.focus();
    input.select();
    search();
  }

  const close = () => dialog.close();

  function showDetails(details) {
    dialog.classList.toggle("is-detailed", details);
    detailsButton.setAttribute("aria-pressed", String(details));
    list.children[selected]?.scrollIntoView({ block: "nearest" });
  }

  showDetails(read("localStorage", detailsKey) === "true");
  detailsButton.addEventListener("click", () => {
    const details = !dialog.classList.contains("is-detailed");
    write("localStorage", detailsKey, String(details));
    showDetails(details);
    input.focus();
  });
  clearButton.addEventListener("click", () => {
    input.value = "";
    search();
    input.focus();
  });
  dialog.querySelector("[data-uf-search-close]").addEventListener("click", close);
  dialog.addEventListener("close", () => document.documentElement.classList.remove("uf-search-open"));
  // The box covers the dialog, except for its backdrop.
  dialog.addEventListener("mousedown", ({ target }) => target === dialog && close());

  input.addEventListener("input", search);
  dialog.querySelector("[data-uf-search-form]").addEventListener("submit", (event) => event.preventDefault());
  input.addEventListener("keydown", (event) => {
    if (event.isComposing) return;
    const count = list.children.length;
    if (event.key === "ArrowDown" || event.key === "ArrowUp") {
      event.preventDefault();
      if (count === 0) return;
      usesKeyboard = true;
      select((selected + (event.key === "ArrowDown" ? 1 : -1) + count) % count);
    } else if (event.key === "Enter") {
      event.preventDefault();
      const link = list.children[selected]?.querySelector("a");
      if (!link) return;
      if (event.metaKey || event.ctrlKey) window.open(link.href, "_blank", "noopener");
      else link.click();
    }
  });

  const isMac = /Mac|iPhone|iPad|iPod/.test(navigator.platform);
  for (const keys of document.querySelectorAll("[data-uf-search-keys]")) keys.textContent = isMac ? "⌘ K" : "Ctrl K";
  for (const button of document.querySelectorAll("[data-uf-search-open]")) {
    button.addEventListener("click", open);
    // Loads the index before the click.
    button.addEventListener("pointerenter", () => load().catch(() => {}), { once: true });
  }

  const isTextField = (element) =>
    element?.isContentEditable || ["INPUT", "SELECT", "TEXTAREA"].includes(element?.tagName);
  window.addEventListener("keydown", (event) => {
    const isShortcut = event.key.toLowerCase() === "k" && (event.metaKey || event.ctrlKey) && !event.altKey && !event.shiftKey;
    const isSlash = event.key === "/" && !event.metaKey && !event.ctrlKey && !isTextField(document.activeElement);
    if (!isShortcut && !(isSlash && !dialog.open)) return;
    event.preventDefault();
    if (dialog.open) close();
    else open();
  });
})();
