import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["price", "itemTotal", "quoteTotal"]

  connect() {
    this.calculateTotal()
  }

  calculateTotal() {
    let total = 0
    const priceInputs = this.priceTargets
    const itemTotals = this.itemTotalTargets

    priceInputs.forEach((input, index) => {
      const price = parseFloat(input.value) || 0
      const quantity = parseInt(input.closest('tr').querySelector('td:nth-child(3)').textContent) || 0
      const itemTotal = price * quantity
      
      if (itemTotals[index]) {
        itemTotals[index].textContent = this.formatCurrency(itemTotal)
      }
      
      total += itemTotal
    })

    if (this.hasQuoteTotalTarget) {
      this.quoteTotalTarget.textContent = this.formatCurrency(total)
    }
  }

  formatCurrency(amount) {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD'
    }).format(amount)
  }
} 