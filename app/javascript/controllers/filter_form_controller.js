import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form"]

  connect() {
    // Initialize all options when the controller connects
    this.loadInitialOptions()
    this.setSelectedValues()
  }

  submit(event) {
    event.preventDefault()
    const formData = new FormData(this.element)
    const queryString = new URLSearchParams(formData).toString()
    
    // Always redirect to the catalog index page with filters
    Turbo.visit(`/catalog?${queryString}`, { action: "replace" })
  }

  loadInitialOptions() {
    // Load all options for the current measurement system
    const measurementSystem = this.element.querySelector('select[name="measurement_system"]')?.value
    if (measurementSystem) {
      this.updateAllMeasurementOptions(measurementSystem)
    }

    // Load all material grades
    this.loadAllMaterialGrades()
  }

  loadAllMaterialGrades() {
    return fetch('/catalog/material_grade_options')
      .then(response => response.json())
      .then(data => {
        const select = this.element.querySelector('select[name="material_grade_id"]')
        this.updateSelectOptions(select, data)
      })
  }

  setSelectedValues() {
    // Get URL parameters
    const urlParams = new URLSearchParams(window.location.search)
    
    // Set values for all select elements
    this.element.querySelectorAll('select').forEach(select => {
      const paramName = select.name
      const paramValue = urlParams.get(paramName)
      
      if (paramValue) {
        // If the option doesn't exist yet, we need to wait for the options to load
        const escapedValue = paramValue.replace(/"/g, '\\"')
        if (!select.querySelector(`option[value="${escapedValue}"]`)) {
          // For measurement-dependent selects, we need to wait for options to load
          if (['length', 'thread_length', 'diameter'].includes(paramName)) {
            const measurementSystem = urlParams.get('measurement_system')
            if (measurementSystem) {
              const methodName = `update${paramName.split('_').map(word => word.charAt(0).toUpperCase() + word.slice(1)).join('')}Options`
              if (this[methodName]) {
                this[methodName](measurementSystem)
                  .then(() => {
                    select.value = paramValue
                  })
              }
            }
          }
          // For material grade, wait for options to load
          else if (paramName === 'material_grade_id') {
            this.loadAllMaterialGrades()
              .then(() => {
                select.value = paramValue
              })
          }
        } else {
          select.value = paramValue
        }
      }
    })
  }

  updateAllMeasurementOptions(measurementSystem) {
    if (!measurementSystem) return

    return Promise.all([
      this.updateLengthOptions(measurementSystem),
      this.updateThreadLengthOptions(measurementSystem),
      this.updateDiameterOptions(measurementSystem)
    ])
  }

  updateOptions() {
    const measurementSystem = this.element.querySelector('select[name="measurement_system"]')?.value
    if (measurementSystem) {
      this.updateAllMeasurementOptions(measurementSystem)
    }

    // Load all material grades when material changes
    this.loadAllMaterialGrades()
  }

  updateLengthOptions(measurementSystem = null) {
    const system = measurementSystem || this.element.querySelector('select[name="measurement_system"]')?.value
    if (!system) return Promise.resolve()

    return fetch(`/catalog/length_options?measurement_system=${system}`)
      .then(response => response.json())
      .then(data => {
        const select = this.element.querySelector('select[name="length"]')
        this.updateSelectOptions(select, data)
      })
  }

  updateThreadLengthOptions(measurementSystem = null) {
    const system = measurementSystem || this.element.querySelector('select[name="measurement_system"]')?.value
    if (!system) return Promise.resolve()

    return fetch(`/catalog/thread_length_options?measurement_system=${system}`)
      .then(response => response.json())
      .then(data => {
        const select = this.element.querySelector('select[name="thread_length"]')
        this.updateSelectOptions(select, data)
      })
  }

  updateDiameterOptions(measurementSystem = null) {
    const system = measurementSystem || this.element.querySelector('select[name="measurement_system"]')?.value
    if (!system) return Promise.resolve()

    return fetch(`/catalog/diameter_options?measurement_system=${system}`)
      .then(response => response.json())
      .then(data => {
        const select = this.element.querySelector('select[name="diameter"]')
        this.updateSelectOptions(select, data)
      })
  }

  updateMaterialGradeOptions() {
    // Load all material grades instead of filtering by material
    return this.loadAllMaterialGrades()
  }

  updateSelectOptions(select, options) {
    // Clear existing options except the first one (blank option)
    while (select.options.length > 1) {
      select.remove(1)
    }

    // Add new options
    options.forEach(option => {
      const optionElement = new Option(option.name, option.id)
      select.add(optionElement)
    })
  }
} 