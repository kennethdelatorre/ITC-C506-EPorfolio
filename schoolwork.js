/* ==========================================================================
   schoolwork.js — Reads ?term=...&category=... from the URL and renders
   the matching schoolwork page using window.PORTFOLIO_DATA from data.js.
   ========================================================================== */

(function () {
  var data = window.PORTFOLIO_DATA;

  // Read query parameters from the address bar (similar to req.query in Express)
  var params = new URLSearchParams(window.location.search);
  var termKey = params.get("term");
  var categoryKey = params.get("category");

  // Grab the HTML elements we will populate
  var backLink = document.getElementById("back-link");
  var eyebrow = document.getElementById("work-eyebrow");
  var titleEl = document.getElementById("work-title");
  var descEl = document.getElementById("work-description");
  var container = document.getElementById("work-container");

  var term = data.terms[termKey];
  var category = data.categories[categoryKey];

  // Validate query parameters so bad or missing URLs show a helpful fallback instead of crashing
  if (!term || !category) {
    document.title = "ITC-C506 ePortfolio — Page Not Found";
    eyebrow.textContent = "Invalid Schoolwork Route";
    titleEl.textContent = "Category Not Found";
    descEl.textContent =
      "This schoolwork link is missing a valid term or category. Pick a period below to continue.";

    var box = document.createElement("div");
    box.className = "empty-state";

    var heading = document.createElement("h2");
    heading.textContent = "Choose a Term Page";

    var note = document.createElement("p");
    note.textContent =
      "Open Prelim Term, Midterm, or Final Term from the top navigation bar, then click one of the four schoolwork cards.";

    var homeBtn = document.createElement("a");
    homeBtn.className = "btn-primary";
    homeBtn.href = "index.html";
    homeBtn.textContent = "Return to Home";

    box.appendChild(heading);
    box.appendChild(note);
    box.appendChild(homeBtn);
    container.appendChild(box);
    return;
  }

  // Highlight the matching term tab in the top navigation bar
  var activeNav = document.querySelector('.site-nav a[data-term="' + termKey + '"]');
  if (activeNav) {
    activeNav.classList.add("active");
    activeNav.setAttribute("aria-current", "page");
  }

  // Update page title, back button, and banner text
  document.title = "ITC-C506 — " + term.label + ": " + category.label;
  backLink.href = term.page;
  backLink.textContent = "\u2190 Back to " + term.label;
  eyebrow.textContent = term.label + " \u00b7 ITC-C506";
  titleEl.textContent = category.label;
  descEl.textContent = category.description;

  // Fetch the list of schoolwork items for this term + category
  var entries = (data.items[termKey] && data.items[termKey][categoryKey]) || [];

  // Show a clean empty-state card when no submissions have been added yet
  if (entries.length === 0) {
    var empty = document.createElement("div");
    empty.className = "empty-state";

    var emptyTitle = document.createElement("h2");
    emptyTitle.textContent = "No " + category.label + " Posted Yet";

    var emptyMsg = document.createElement("p");
    emptyMsg.textContent =
      "This container is ready for your " +
      term.label +
      " " +
      category.label.toLowerCase() +
      ". Add entries inside data.js whenever you have coursework to upload.";

    var backBtn = document.createElement("a");
    backBtn.className = "btn-primary";
    backBtn.href = term.page;
    backBtn.textContent = "Back to " + term.label;

    empty.appendChild(emptyTitle);
    empty.appendChild(emptyMsg);
    empty.appendChild(backBtn);
    container.appendChild(empty);
    return;
  }

  // Render each schoolwork entry safely using createElement + textContent (prevents HTML injection)
  var list = document.createElement("div");
  list.className = "work-list";

  entries.forEach(function (item) {
    var card = document.createElement("article");
    card.className = "work-entry";

    var header = document.createElement("div");
    header.className = "work-entry-header";

    var itemTitle = document.createElement("h2");
    itemTitle.textContent = item.title || "Untitled Submission";
    header.appendChild(itemTitle);

    if (item.status || item.date) {
      var badge = document.createElement("span");
      badge.className = "work-status";
      badge.textContent = [item.status, item.date].filter(Boolean).join(" \u00b7 ");
      header.appendChild(badge);
    }

    card.appendChild(header);

    if (item.summary) {
      var summary = document.createElement("p");
      summary.textContent = item.summary;
      card.appendChild(summary);
    }

    // Only render links with http(s) or clean relative file paths (blocks javascript: URLs)
    if (item.link && /^(https?:\/\/|(?!\/\/)[a-z0-9._/-]+)$/i.test(item.link.trim())) {
      var link = document.createElement("a");
      link.className = "link-secondary";
      link.href = item.link.trim();
      link.target = "_blank";
      link.rel = "noopener noreferrer";
      link.textContent = "View artifact >";
      card.appendChild(link);
    }

    list.appendChild(card);
  });

  container.appendChild(list);
})();
