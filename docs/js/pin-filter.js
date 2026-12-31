// Filters the table on the "Find a pin" page while you type.
document$.subscribe(function () {
  var box = document.getElementById("pin-filter");
  if (!box) return;
  box.addEventListener("input", function () {
    var words = box.value.toLowerCase().split(/\s+/).filter(Boolean);
    document.querySelectorAll("article table tbody tr").forEach(function (row) {
      var text = row.textContent.toLowerCase();
      row.hidden = !words.every(function (w) { return text.includes(w); });
    });
  });
});
