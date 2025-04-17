import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["itemTotal", "quoteTotal"]

  connect() {
    this.calculateTotal()
  }

  calculateTotal() {
    let total = 0
    const itemTotals = this.element.querySelectorAll('.item-total')
    
    itemTotals.forEach(itemTotal => {
      const price = parseFloat(itemTotal.previousElementSibling.querySelector('input').value) || 0
      const quantity = parseInt(itemTotal.closest('tr').querySelector('td:nth-child(3)').textContent)
      const itemTotalValue = price * quantity
      
      itemTotal.textContent = this.formatCurrency(itemTotalValue)
      total += itemTotalValue
    })

    this.element.querySelector('.quote-total').textContent = this.formatCurrency(total)
  }

  formatCurrency(value) {
    return new Intl.NumberFormat('en-US', {
      style: 'currency',
      currency: 'USD'
    }).format(value)
  }
} 