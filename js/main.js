(function () {
  "use strict";

  var nav = document.querySelector(".site-nav");
  var menuButton = document.querySelector(".menu-toggle");

  if (menuButton && nav) {
    menuButton.addEventListener("click", function () {
      var expanded = menuButton.getAttribute("aria-expanded") === "true";
      menuButton.setAttribute("aria-expanded", String(!expanded));
      nav.classList.toggle("open");
    });

    nav.querySelectorAll("a").forEach(function (link) {
      link.addEventListener("click", function () {
        nav.classList.remove("open");
        menuButton.setAttribute("aria-expanded", "false");
      });
    });
  }

  var revealItems = document.querySelectorAll(".reveal");
  if ("IntersectionObserver" in window && revealItems.length > 0) {
    var observer = new IntersectionObserver(
      function (entries) {
        entries.forEach(function (entry) {
          if (entry.isIntersecting) {
            entry.target.classList.add("in");
            observer.unobserve(entry.target);
          }
        });
      },
      { threshold: 0.2 }
    );

    revealItems.forEach(function (item) {
      observer.observe(item);
    });
  } else {
    revealItems.forEach(function (item) {
      item.classList.add("in");
    });
  }

  var yearTarget = document.querySelector("[data-current-year]");
  if (yearTarget) {
    yearTarget.textContent = String(new Date().getFullYear());
  }

  // Parallax drift for hero media makes the page feel less static.
  var hero = document.querySelector(".hero");
  var floating = document.querySelectorAll(".hero-float");
  if (hero && floating.length > 0 && window.matchMedia("(pointer: fine)").matches) {
    hero.addEventListener("mousemove", function (event) {
      var rect = hero.getBoundingClientRect();
      var centerX = rect.left + rect.width / 2;
      var centerY = rect.top + rect.height / 2;
      var dx = (event.clientX - centerX) / rect.width;
      var dy = (event.clientY - centerY) / rect.height;

      floating.forEach(function (item, idx) {
        var factor = (idx + 1) * 5;
        item.style.transform = "translate(" + dx * factor + "px," + dy * factor + "px)";
      });
    });

    hero.addEventListener("mouseleave", function () {
      floating.forEach(function (item) {
        item.style.transform = "translate(0, 0)";
      });
    });
  }
})();
