// app/javascript/controllers/toggler_controller.js
import { Controller } from "@hotwired/stimulus";

export default class extends Controller {
  // Define los "targets" si necesitas aplicar clases a elementos específicos dentro del controlador.
  // Por ejemplo, si el controlador está en un div padre y quieres cambiar clases en un botón hijo.
  static targets = ["targetElement"];

  // Define los "values" para configurar el comportamiento del toggler.
  static values = {
    // La clase CSS principal que se añadirá/quitará al elemento `this.element` (donde reside el controlador).
    toggleClass: { type: String, default: "active" },

    // Un umbral de scroll para activar la clase (similar a lo que hicimos con el header).
    // Si se usa, el controlador escuchará el evento 'scroll'.
    scrollThreshold: { type: Number, default: null },

    // Un booleano para indicar si la clase debe ser removida cuando el scroll vuelve al inicio.
    // Solo relevante si 'scrollThreshold' está definido.
    removeOnUnscroll: { type: Boolean, default: true },

    // Un nombre de evento personalizado que el controlador debe escuchar para activar/desactivar el toggle.
    // Ej: "scrolled" (del scroll_controller), "menu-open", "item-added".
    listenTo: { type: String, default: null },

    // Un nombre de evento personalizado que el controlador despachará cuando cambie su estado.
    // Ej: "toggled:on", "toggled:off".
    dispatchEvents: { type: Boolean, default: false },

    // La clase a añadir a los targets (si definidos) cuando se activa el toggle.
    targetToggleClass: { type: String, default: null }
  };

  connect() {
    this.initialStateApplied = false; // Flag para manejar el estado inicial

    // Si hay un scrollThreshold, inicia la escucha del scroll
    if (this.scrollThresholdValue !== null) {
      this.scrollHandler = this._handleScroll.bind(this); // Bind 'this' para el event listener
      window.addEventListener("scroll", this.scrollHandler);
      this._handleScroll(); // Llama una vez para el estado inicial al cargar la página
    }

    // Si hay un evento personalizado para escuchar, inicia la escucha
    if (this.listenToValue) {
      document.addEventListener(this.listenToValue, this._handleCustomEvent.bind(this));
    }

    this.updateState(); // Llamar para asegurar que el estado inicial se aplica si hay contenido o condiciones
  }

  disconnect() {
    // Limpia los event listeners para evitar fugas de memoria
    if (this.scrollHandler) {
      window.removeEventListener("scroll", this.scrollHandler);
    }
    if (this.listenToValue) {
      document.removeEventListener(this.listenToValue, this._handleCustomEvent.bind(this));
    }
  }

  // --- Acciones Públicas (para usar con data-action) ---

  // Acción para simplemente alternar la clase (útil para botones, clics, etc.)
  toggle(event) {
    event.preventDefault(); // Evita el comportamiento por defecto si es un enlace o botón
    this.element.classList.toggle(this.toggleClassValue);
    this._toggleTargetClasses(); // También alterna en los targets
    this._dispatchToggleEvent(); // Despacha un evento
  }

  // Acción para añadir la clase
  add(event) {
    if (event) event.preventDefault();
    this.element.classList.add(this.toggleClassValue);
    this._toggleTargetClasses(true);
    this._dispatchToggleEvent(true);
  }

  // Acción para remover la clase
  remove(event) {
    if (event) event.preventDefault();
    this.element.classList.remove(this.toggleClassValue);
    this._toggleTargetClasses(false);
    this._dispatchToggleEvent(false);
  }

  // Acción para actualizar el estado basado en el contenido del input (ej. label flotante)
  // Usar en inputs con data-action="input->toggler#updateState blur->toggler#updateState"
  updateState() {
    if (this.element.tagName === 'INPUT' || this.element.tagName === 'TEXTAREA') {
      if (this.element.value.length > 0) {
        this.add(); // Añade la clase si hay contenido
      } else {
        this.remove(); // Remueve la clase si no hay contenido
      }
    }
  }

  // --- Métodos Privados para Lógica Interna ---

  // Maneja el evento de scroll
  _handleScroll() {
    const isScrolled = window.scrollY > this.scrollThresholdValue;

    if (isScrolled) {
      this.element.classList.add(this.toggleClassValue);
      this._toggleTargetClasses(true);
      if (!this.initialStateApplied) { // Solo despacha si cambió el estado
        this._dispatchToggleEvent(true);
        this.initialStateApplied = true;
      }
    } else if (this.removeOnUnscrollValue) {
      this.element.classList.remove(this.toggleClassValue);
      this._toggleTargetClasses(false);
      if (this.initialStateApplied) { // Solo despacha si cambió el estado
        this._dispatchToggleEvent(false);
        this.initialStateApplied = false;
      }
    }
  }

  // Maneja eventos personalizados despachados desde otros lugares (ej. scroll_controller)
  _handleCustomEvent(event) {
    if (event.detail && typeof event.detail.scrolled !== 'undefined') {
      if (event.detail.scrolled) {
        this.add();
      } else if (this.removeOnUnscrollValue) {
        this.remove();
      }
    }
    // Aquí puedes añadir más lógica para otros tipos de eventos personalizados
  }

  // Alterna clases en los targets definidos
  _toggleTargetClasses(add = null) {
    if (!this.hasTargetElement) return; // Si no hay targets, sal

    this.targetElements.forEach(target => {
      const classToToggle = this.targetToggleClassValue || this.toggleClassValue;
      if (add === true) {
        target.classList.add(classToToggle);
      } else if (add === false) {
        target.classList.remove(classToToggle);
      } else { // Si 'add' es null, simplemente alterna
        target.classList.toggle(classToToggle);
      }
    });
  }

  // Despacha un evento personalizado cuando el estado del toggle cambia
  _dispatchToggleEvent(isOn = null) {
    if (!this.dispatchEventsValue) return;

    const eventName = isOn === true ? "toggled:on" : (isOn === false ? "toggled:off" : "toggled:toggled");
    this.dispatch(eventName, { detail: { isOn: isOn, element: this.element } });
  }
}