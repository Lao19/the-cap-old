import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["quantity"]

  connect() {
    // Initialize any necessary state
  }

  // Called when any quantity input changes
  quantityChanged() {
    // No need to sync quantities anymore since we're using a single form
  }

  // Called before form submission
  handleSubmit(event) {
    // Check if any quantities are entered
    const hasQuantities = this.quantityTargets.some(input => input.value.trim() !== "")
    
    if (!hasQuantities) {
      event.preventDefault()
      alert("Please enter quantities for the items you want to add.")
      return
    }

    // Remove any items with empty quantities
    this.quantityTargets.forEach(input => {
      if (!input.value.trim()) {
        const row = input.closest('tr')
        if (row) {
          // Find and remove the corresponding product_id input
          const productIdInput = row.querySelector('input[name*="[product_id]"]')
          if (productIdInput) {
            productIdInput.remove()
          }
          input.remove()
        }
      }
    })
  }

  // Handle single item addition
  addSingleItem(event) {
    event.preventDefault()
    const button = event.currentTarget
    const productId = button.dataset.productId
    const row = button.closest('tr')
    const quantityInput = row.querySelector('input[name*="[quantity]"]')
    
    if (!quantityInput.value.trim()) {
      alert("Please enter a quantity.")
      return
    }

    // Remove all other items from the form
    this.quantityTargets.forEach(input => {
      if (input !== quantityInput) {
        const otherRow = input.closest('tr')
        if (otherRow) {
          const otherProductIdInput = otherRow.querySelector('input[name*="[product_id]"]')
          if (otherProductIdInput) {
            otherProductIdInput.remove()
          }
          input.remove()
        }
      }
    })

    // Find the form and submit it
    const form = this.element.querySelector('form')
    if (form) {
      form.submit()
    }
  }

  // Called after form submission
  handleSubmitEnd(event) {
    // Clear all quantity inputs
    this.quantityTargets.forEach(input => {
      input.value = ""
    })
  }
} 