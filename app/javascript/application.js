// Entry point for the build script in your package.json
import { Turbo } from "@hotwired/turbo-rails"
import { confirmWithDialog } from "./confirm_dialog"

Turbo.config.forms.confirm = confirmWithDialog

// On touch screens there's no hover, so the first tap on a garden bee shows
// its name and a second tap follows the link.
document.addEventListener("click", (event) => {
  const bee = event.target.closest("[data-person]")
  if (!bee || !window.matchMedia("(hover: none)").matches || bee.classList.contains("revealed")) return

  event.preventDefault()
  document.querySelectorAll("[data-person].revealed").forEach((other) => other.classList.remove("revealed"))
  bee.classList.add("revealed")
})
