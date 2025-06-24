import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  static targets = ["element"];


  static values = { threshold: { type: Number, default: 50 } };

  connect() {
    this.handleScroll = this.handleScroll.bind(this);
    window.addEventListener("scroll", this.handleScroll);
    this.handleScroll();
  }

  disconnect() {
    window.removeEventListener("scroll", this.handleScroll);
  }

  handleScroll() {
    if (window.scrollY > this.thresholdValue) {
      this.element.classList.add("scrolled");
      this.dispatch("scrolled", { detail: { scrolled: true, scrollY: window.scrollY } }); 
    } else {
      this.element.classList.remove("scrolled");
      this.dispatch("unscrolled", { detail: { scrolled: false, scrollY: window.scrollY } }); 
    }
  }
}