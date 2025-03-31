import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["link"]

  navigate(event) {
    // This is mostly handled by the link's href, but we can add animations or other effects here
    // For now, we'll just let the default link behavior work
  }
} 