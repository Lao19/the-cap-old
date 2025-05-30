import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "form",
    "measurementSystem",
    "measurementsSection",
    "material",
    "materialGradeSection"
  ]

  connect() {
    // Initialize all options when the controller connects
    this.loadInitialOptions()
    this.setSelectedValues()
    this.updateSectionVisibility()
  }

  submit(event) {
    // Only submit if it's not a material selection
    if (event.target.name === 'material_id') {
      event.preventDefault()
      return
    }
    
    event.preventDefault()
    const formData = new FormData(this.element)
    const queryString = new URLSearchParams(formData).toString()
    
    // Always redirect to the catalog index page with filters
    Turbo.visit(`/catalog?${queryString}`, { action: "replace" })
  }

  loadInitialOptions() {
    // Load all options for the current measurement system
    const measurementSystem = this.measurementSystemTarget.value
    if (measurementSystem) {
      this.updateAllMeasurementOptions(measurementSystem)
    }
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
            const materialId = urlParams.get('material_id')
            if (materialId) {
              this.updateMaterialGradeOptions(materialId)
                .then(() => {
                  select.value = paramValue
                })
            }
          }
        } else {
          select.value = paramValue
        }
      }
    })

    this.updateSectionVisibility()
  }

  updateSectionVisibility() {
    // Show/hide measurements section based on measurement system
    if (this.measurementSystemTarget.value) {
      this.measurementsSectionTarget.style.display = 'block'
    } else {
      this.measurementsSectionTarget.style.display = 'none'
    }

    // Show/hide material grade section based on material selection
    if (this.materialTarget.value) {
      this.materialGradeSectionTarget.style.display = 'block'
    } else {
      this.materialGradeSectionTarget.style.display = 'none'
    }
  }

  updateAllMeasurementOptions(measurementSystem) {
    if (!measurementSystem) {
      this.measurementsSectionTarget.style.display = 'none'
      return Promise.resolve()
    }

    this.measurementsSectionTarget.style.display = 'block'
    return Promise.all([
      this.updateLengthOptions(measurementSystem),
      this.updateThreadLengthOptions(measurementSystem),
      this.updateDiameterOptions(measurementSystem)
    ])
  }

  updateOptions() {
    const measurementSystem = this.measurementSystemTarget.value
    if (measurementSystem) {
      this.updateAllMeasurementOptions(measurementSystem)
    }
  }

  updateLengthOptions(measurementSystem = null) {
    const system = measurementSystem || this.measurementSystemTarget.value
    if (!system) return Promise.resolve()

    return fetch(`/catalog/length_options?measurement_system=${system}`)
      .then(response => response.json())
      .then(data => {
        const select = this.element.querySelector('select[name="length"]')
        this.updateSelectOptions(select, data)
      })
  }

  updateThreadLengthOptions(measurementSystem = null) {
    const system = measurementSystem || this.measurementSystemTarget.value
    if (!system) return Promise.resolve()

    return fetch(`/catalog/thread_length_options?measurement_system=${system}`)
      .then(response => response.json())
      .then(data => {
        const select = this.element.querySelector('select[name="thread_length"]')
        this.updateSelectOptions(select, data)
      })
  }

  updateDiameterOptions(measurementSystem = null) {
    const system = measurementSystem || this.measurementSystemTarget.value
    if (!system) return Promise.resolve()

    return fetch(`/catalog/diameter_options?measurement_system=${system}`)
      .then(response => response.json())
      .then(data => {
        const select = this.element.querySelector('select[name="diameter"]')
        this.updateSelectOptions(select, data)
      })
  }

  updateMaterialGradeOptions(event) {
    // Get the material ID from the event target if it's an event, otherwise use the passed value
    const materialId = event?.target?.value || event
    
    if (!materialId) {
      this.materialGradeSectionTarget.style.display = 'none'
      return Promise.resolve()
    }

    this.materialGradeSectionTarget.style.display = 'block'
    console.log('Fetching material grades for material_id:', materialId)
    
    return fetch(`/catalog/material_grade_options?material_id=${materialId}`, {
      headers: {
        'Accept': 'application/json',
        'X-Requested-With': 'XMLHttpRequest'
      }
    })
      .then(response => {
        console.log('Response status:', response.status)
        if (!response.ok) {
          throw new Error(`HTTP error! status: ${response.status}`)
        }
        return response.json()
      })
      .then(data => {
        console.log('Received material grades:', data)
        const select = this.element.querySelector('select[name="material_grade_id"]')
        if (select) {
          this.updateSelectOptions(select, data)
        } else {
          console.error('Material grade select element not found')
        }
      })
      .catch(error => {
        console.error('Error fetching material grades:', error)
        this.materialGradeSectionTarget.style.display = 'none'
      })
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