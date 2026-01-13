import { Controller } from "@hotwired/stimulus"

// data-controller="nested-form"
export default class extends Controller {
  static targets = ["template", "container"]

  add(event) {
    console.log("Adding nested form item")
    event.preventDefault()

    const content = this.templateTarget.innerHTML
    const uniqueId = new Date().getTime().toString()
    const html = content.replaceAll("NEW_RECORD", uniqueId)

    this.containerTarget.insertAdjacentHTML("beforeend", html)
  }

  remove(event) {
    event.preventDefault()

    const wrapper = event.target.closest("[data-nested-form-wrapper]")
    if (!wrapper) return

    // If there is a hidden _destroy field, set it and hide row (for persisted records)
    const destroyInput = wrapper.querySelector('input[name*="[_destroy]"]')
    if (destroyInput) {
      destroyInput.value = "1"
      wrapper.style.display = "none"
      return
    }

    // Otherwise remove the newly added row completely
    wrapper.remove()
  }
}
