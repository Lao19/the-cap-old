// app/javascript/controllers/flash_toasts_controller.js
import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  connect() {
    console.log("Flash Toasts controller connected.");
    this.showToasts();
  }

  initialize() {
    console.log("Flash Toasts controller initialized.");
    this.showToasts();
  }

  showToasts() {
    this.element.querySelectorAll('.toast').forEach(toastElement => {
      // Use a data attribute to mark if this specific toast element has been initialized
      if (toastElement.dataset.flashToastInitialized) {
        return; // Skip if already handled
      }
      toastElement.dataset.flashToastInitialized = 'true'; // Mark as initialized

      if (window.bootstrap && window.bootstrap.Toast) {
        // We'll manage the show/hide cycle manually using classes and Animate.css,
        // so Bootstrap's own animation should be disabled.
        const toastInstance = new window.bootstrap.Toast(toastElement, { animation: false });

        const animationInClass = toastElement.dataset.animationInClass || 'animate__fadeInRight';
        const animationOutClass = toastElement.dataset.animationOutClass || 'animate__fadeOutRight';
        const animateCssDurationMs = 1000; // Default duration of Animate.css animations
        const displayDurationMs = parseInt(toastElement.dataset.delay || '4000'); // Our custom delay for showing the toast

        // --- ENTRANCE ANIMATION ---
        // 1. Add base Animate.css class and the specific entrance animation class
        toastElement.classList.add('animate__animated', animationInClass);

        // 2. Force reflow to ensure initial styles are applied before animation starts
        // (This helps ensure the animation plays from the correct starting point)
        // eslint-disable-next-line no-unused-vars
        const reflow = toastElement.offsetHeight; 

        // 3. Show the toast using Bootstrap's JS. This removes 'hide' and adds 'show'.
        // This makes the element visible for Animate.css to play its entrance.
        toastInstance.show();

        // 4. Listen for the end of the entrance animation
        toastElement.addEventListener('animationend', (event) => {
          if (event.animationName && event.animationName.includes('In')) {
            toastElement.classList.remove(animationInClass); // Clean up entrance class
            // Optionally remove 'animate__animated' here if you want to apply it specifically for exit
            // toastElement.classList.remove('animate__animated');
          }
        }, { once: true });

        // --- AUTO-DISMISS BEHAVIOR (after displayDurationMs) ---
        if (displayDurationMs > 0) {
          setTimeout(() => {
            this.startOutAnimation(toastElement, animationOutClass, animateCssDurationMs);
          }, displayDurationMs);
        }

        // --- CLOSE BUTTON BEHAVIOR ---
        const closeButton = toastElement.querySelector('[data-bs-dismiss="toast"]');
        if (closeButton) {
          // IMPORTANT: We prevent Bootstrap's default dismiss behavior to control the animation.
          closeButton.addEventListener('click', (event) => {
            event.preventDefault(); // Prevent Bootstrap from immediately hiding the toast
            this.startOutAnimation(toastElement, animationOutClass, animateCssDurationMs);
          });
        }
        
        // --- FALLBACK / CLEANUP FOR BOOTSTRAP'S HIDE EVENT ---
        // This ensures the element is always removed, even if Bootstrap's internal hide() is called
        // through other means or if the animationend somehow fails.
        toastElement.addEventListener('hidden.bs.toast', () => {
          if (toastElement.parentNode) { // Check if it's still in the DOM
            toastElement.remove();
          }
        }, { once: true });

      } else {
        console.error("Bootstrap's Toast component not found on window.bootstrap. Make sure Bootstrap JavaScript is loaded correctly.");
      }
    });
  }

  // Helper function to start the exit animation and then remove the toast
  startOutAnimation(toastElement, animationOutClass, animateCssDurationMs) {
    // Prevent re-triggering if already animating out
    if (toastElement.classList.contains(animationOutClass)) {
      return;
    }

    // Ensure base animation class is present
    toastElement.classList.add('animate__animated');
    // Remove any lingering entrance animation class
    toastElement.classList.remove(toastElement.dataset.animationInClass || 'animate__fadeInRight');

    // Remove Bootstrap's 'show' class to allow Animate.css to take visual control
    // This is critical because 'show' keeps it visible.
    toastElement.classList.remove('show');
    // Also add 'hide' if you want Bootstrap to properly toggle its internal state for some reason
    // toastElement.classList.add('hide'); // Optional, could cause flash if not timed perfectly

    // Add the specific exit animation class
    toastElement.classList.add(animationOutClass);

    // Set a timeout to remove the element AFTER the animation duration
    // This is a more reliable fallback if animationend doesn't fire consistently
    // or if the element is removed by Turbo during the animation.
    setTimeout(() => {
        if (toastElement.parentNode) { // Ensure it's still in the DOM before trying to remove
            toastElement.remove();
        }
    }, animateCssDurationMs); // Wait for the animation to complete

    // ALSO listen for animationend as primary way to remove (more precise)
    // The timeout above is a fallback.
    toastElement.addEventListener('animationend', (event) => {
      if (event.animationName && event.animationName.includes('Out')) {
        if (toastElement.parentNode) { // Ensure it's still in the DOM before trying to remove
          toastElement.remove();
        }
      }
    }, { once: true }); // Only once for this element
  }
}