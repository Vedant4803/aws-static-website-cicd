// Small client-side enhancement for the UC11 demonstration page.
const yearElement = document.getElementById("year");
if (yearElement) {
  yearElement.textContent = new Date().getFullYear();
}
