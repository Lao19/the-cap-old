import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = [
    "measurementSystem",
    "measurementsSection",
    "diameterField",
    "lengthField", 
    "threadLengthField",
    "material",
    "materialSection",
    "materialGradeSection",
    "physicalCharacteristicsSection",
    "threadTypeField",
    "headTypeField",
    "pointTypeField",
    "additionalPropertiesSection",
    "finishField",
    "driveTypeField"
  ]

  connect() {
    console.log('Filter form controller connected')
    // Initialize all options when the controller connects
    this.loadInitialOptions()
    this.setSelectedValues()
    this.updateSectionVisibility()
  }

  updateOptions(event) {
    console.log('updateOptions called with event:', event)
    // Only update options for measurement selections
    if (event.target.name === 'measurement_system' || 
        event.target.name === 'diameter' || 
        event.target.name === 'length' || 
        event.target.name === 'thread_length') {
      event.preventDefault()
      return
    }
  }

  updateProductList(event) {
    console.log('updateProductList called with event:', event)
    console.log('Event target:', event?.target)
    console.log('Event target name:', event?.target?.name)
    console.log('Event target value:', event?.target?.value)

    // Don't update if this is triggered by option loading
    if (this.isUpdatingOptions) {
      console.log('Skipping update - options are being updated')
      return
    }

    // Get current URL parameters
    const currentParams = new URLSearchParams(window.location.search)
    console.log('Current URL parameters:', Object.fromEntries(currentParams))
    
    // Create a new FormData object
    const formData = new FormData()
    
    // Get all select elements and add their values to formData
    this.element.querySelectorAll('select').forEach(select => {
      console.log(`Processing select: ${select.name}`, {
        value: select.value,
        hasValue: select.value && select.value.trim() !== ''
      })
      if (select.value && select.value.trim() !== '') {
        formData.append(select.name, select.value)
        console.log(`Added to formData: ${select.name}=${select.value}`)
      }
    })
    
    // Create URLSearchParams from the form data
    const params = new URLSearchParams()
    
    // First, add all existing parameters
    for (let [key, value] of currentParams.entries()) {
      params.append(key, value)
      console.log(`Added existing param: ${key}=${value}`)
    }
    
    // Then, update with new values from the form
    for (let [key, value] of formData.entries()) {
      params.set(key, value)
      console.log(`Updated param: ${key}=${value}`)
    }
    
    // Update URL and trigger Turbo visit
    const url = `/catalog?${params.toString()}`
    console.log('Navigating to URL:', url)
    
    // Use Turbo.visit without a frame target to update the entire page
    Turbo.visit(url, { 
      action: "replace"
    })

    // Update all filter options after a short delay to ensure the product list is updated
    setTimeout(() => {
      this.loadInitialOptions()
    }, 500)
  }

  loadInitialOptions() {
    console.log('Loading initial options')
    
    // Get current URL parameters
    const urlParams = new URLSearchParams(window.location.search)
    
    // Load measurement system options
    const measurementSystem = this.measurementSystemTarget.value
    if (measurementSystem) {
      console.log('Loading measurement options for system:', measurementSystem)
      this.updateAllMeasurementOptions(measurementSystem)
    }

    // Load material options
    const params = new URLSearchParams(window.location.search)
    fetch(`/catalog/material_options?${params.toString()}`)
      .then(response => response.json())
      .then(data => {
        console.log('Received material options:', data)
        const select = this.element.querySelector('select[name="material_id"]')
        if (select) {
          this.updateSelectOptions(select, data)
          this.updateFieldVisibility('materialSection', data.length > 0)
          // If material is selected, update material grade options
          if (select.value) {
            this.updateMaterialGradeOptions(select.value)
          }
        }
      })
      .catch(error => console.error('Error fetching material options:', error))

    // Load all other filter options
    this.updateThreadTypeOptions()
    this.updateHeadTypeOptions()
    this.updatePointTypeOptions()
    this.updateFinishOptions()
    this.updateDriveTypeOptions()
  }

  updateThreadTypeOptions() {
    const params = new URLSearchParams(window.location.search)
    fetch(`/catalog/thread_type_options?${params.toString()}`)
      .then(response => response.json())
      .then(data => {
        console.log('Received thread type options:', data)
        const select = this.element.querySelector('select[name="thread_type_id"]')
        if (select) {
          this.updateSelectOptions(select, data)
          this.updateFieldVisibility('threadTypeField', data.length > 0)
          this.updateSectionVisibility()
        }
      })
      .catch(error => console.error('Error fetching thread type options:', error))
  }

  updateHeadTypeOptions() {
    const params = new URLSearchParams(window.location.search)
    fetch(`/catalog/head_type_options?${params.toString()}`)
      .then(response => response.json())
      .then(data => {
        console.log('Received head type options:', data)
        const select = this.element.querySelector('select[name="head_type_id"]')
        if (select) {
          this.updateSelectOptions(select, data)
          this.updateFieldVisibility('headTypeField', data.length > 0)
          this.updateSectionVisibility()
        }
      })
      .catch(error => console.error('Error fetching head type options:', error))
  }

  updatePointTypeOptions() {
    const params = new URLSearchParams(window.location.search)
    fetch(`/catalog/point_type_options?${params.toString()}`)
      .then(response => response.json())
      .then(data => {
        console.log('Received point type options:', data)
        const select = this.element.querySelector('select[name="point_type_id"]')
        if (select) {
          this.updateSelectOptions(select, data)
          this.updateFieldVisibility('pointTypeField', data.length > 0)
          this.updateSectionVisibility()
        }
      })
      .catch(error => console.error('Error fetching point type options:', error))
  }

  updateFinishOptions() {
    const params = new URLSearchParams(window.location.search)
    fetch(`/catalog/finish_options?${params.toString()}`)
      .then(response => response.json())
      .then(data => {
        console.log('Received finish options:', data)
        const select = this.element.querySelector('select[name="finish_id"]')
        if (select) {
          this.updateSelectOptions(select, data)
          this.updateFieldVisibility('finishField', data.length > 0)
          this.updateSectionVisibility()
        }
      })
      .catch(error => console.error('Error fetching finish options:', error))
  }

  updateDriveTypeOptions() {
    const params = new URLSearchParams(window.location.search)
    fetch(`/catalog/drive_type_options?${params.toString()}`)
      .then(response => response.json())
      .then(data => {
        console.log('Received drive type options:', data)
        const select = this.element.querySelector('select[name="drive_type_id"]')
        if (select) {
          this.updateSelectOptions(select, data)
          this.updateFieldVisibility('driveTypeField', data.length > 0)
          this.updateSectionVisibility()
        }
      })
      .catch(error => console.error('Error fetching drive type options:', error))
  }

  setSelectedValues() {
    console.log('Setting selected values')
    // Get URL parameters
    const urlParams = new URLSearchParams(window.location.search)
    console.log('URL parameters:', Object.fromEntries(urlParams))
    
    // Set values for all select elements
    this.element.querySelectorAll('select').forEach(select => {
      const paramName = select.name
      const paramValue = urlParams.get(paramName)
      
      if (paramValue) {
        console.log(`Setting value for ${paramName}:`, paramValue)
        // For measurement-dependent selects, we need to wait for options to load
        if (['length', 'thread_length', 'diameter'].includes(paramName)) {
          const measurementSystem = urlParams.get('measurement_system')
          if (measurementSystem) {
            const methodName = `update${paramName.split('_').map(word => word.charAt(0).toUpperCase() + word.slice(1)).join('')}Options`
            if (this[methodName]) {
              console.log(`Updating ${paramName} options for measurement system:`, measurementSystem)
              this[methodName](measurementSystem)
                .then(() => {
                  // After options are loaded, set the value
                  const escapedValue = paramValue.replace(/"/g, '\\"')
                  const option = select.querySelector(`option[value="${escapedValue}"]`)
                  if (option) {
                    select.value = paramValue
                    console.log(`Set ${paramName} value to:`, paramValue)
                  } else {
                    console.log(`Option not found for ${paramName}:`, paramValue)
                  }
                })
            }
          }
        }
        // For material grade, wait for options to load
        else if (paramName === 'material_grade_id') {
          const materialId = urlParams.get('material_id')
          if (materialId) {
            console.log(`Updating material grade options for material:`, materialId)
            this.updateMaterialGradeOptions(materialId)
              .then(() => {
                // After options are loaded, set the value
                const escapedValue = paramValue.replace(/"/g, '\\"')
                const option = select.querySelector(`option[value="${escapedValue}"]`)
                if (option) {
                  select.value = paramValue
                  console.log(`Set material grade value to:`, paramValue)
                } else {
                  console.log(`Material grade option not found:`, paramValue)
                }
              })
          }
        }
        // For all other selects, set the value directly
        else {
          const escapedValue = paramValue.replace(/"/g, '\\"')
          const option = select.querySelector(`option[value="${escapedValue}"]`)
          if (option) {
            select.value = paramValue
            console.log(`Set ${paramName} value to:`, paramValue)
          } else {
            console.log(`Option not found for ${paramName}:`, paramValue)
          }
        }
      }
    })

    this.updateSectionVisibility()
  }

  updateSectionVisibility() {
    console.log('Updating section visibility')
    
    // Show/hide measurements section based on measurement system
    if (this.measurementSystemTarget.value) {
      this.measurementsSectionTarget.style.display = 'block'
      console.log('Showing measurements section')
    } else {
      this.measurementsSectionTarget.style.display = 'none'
      console.log('Hiding measurements section')
    }

    // Show/hide material grade section based on material selection
    if (this.materialTarget.value) {
      this.materialGradeSectionTarget.style.display = 'block'
      console.log('Showing material grade section')
    } else {
      this.materialGradeSectionTarget.style.display = 'none'
      console.log('Hiding material grade section')
    }

    // Update section visibility based on available fields
    this.updatePhysicalCharacteristicsSection()
    this.updateAdditionalPropertiesSection()
  }

  updatePhysicalCharacteristicsSection() {
    const hasThreadTypes = this.threadTypeFieldTarget && this.threadTypeFieldTarget.style.display !== 'none'
    const hasHeadTypes = this.headTypeFieldTarget && this.headTypeFieldTarget.style.display !== 'none'
    const hasPointTypes = this.pointTypeFieldTarget && this.pointTypeFieldTarget.style.display !== 'none'
    
    if (hasThreadTypes || hasHeadTypes || hasPointTypes) {
      this.physicalCharacteristicsSectionTarget.style.display = 'block'
    } else {
      this.physicalCharacteristicsSectionTarget.style.display = 'none'
    }
  }

  updateAdditionalPropertiesSection() {
    const hasFinishes = this.finishFieldTarget && this.finishFieldTarget.style.display !== 'none'
    const hasDriveTypes = this.driveTypeFieldTarget && this.driveTypeFieldTarget.style.display !== 'none'
    
    if (hasFinishes || hasDriveTypes) {
      this.additionalPropertiesSectionTarget.style.display = 'block'
    } else {
      this.additionalPropertiesSectionTarget.style.display = 'none'
    }
  }

  updateFieldVisibility(fieldTarget, hasOptions) {
    const targetName = `${fieldTarget}Target`
    if (this[targetName]) {
      this[targetName].style.display = hasOptions ? 'block' : 'none'
      console.log(`${fieldTarget} visibility updated:`, hasOptions ? 'visible' : 'hidden')
    } else {
      console.log(`Target ${fieldTarget} not found, skipping visibility update`)
    }
  }

  updateAllMeasurementOptions(measurementSystem) {
    if (!measurementSystem) {
      this.measurementsSectionTarget.style.display = 'none'
      return Promise.resolve()
    }

    this.measurementsSectionTarget.style.display = 'block'
    this.isUpdatingOptions = true
    console.log('Updating all measurement options for system:', measurementSystem)

    return Promise.all([
      this.updateLengthOptions(measurementSystem),
      this.updateThreadLengthOptions(measurementSystem),
      this.updateDiameterOptions(measurementSystem)
    ]).then(() => {
      this.isUpdatingOptions = false
      console.log('Finished updating measurement options')
      // Only update product list if this was triggered by a user action
      if (measurementSystem?.target) {
        this.updateProductList({ target: this.measurementSystemTarget })
      }
    })
  }

  updateLengthOptions(measurementSystem = null) {
    const system = measurementSystem?.target?.value || measurementSystem || this.measurementSystemTarget.value
    if (!system) return Promise.resolve()

    // Get current values of other measurements
    const diameter = this.element.querySelector('select[name="diameter"]').value
    const threadLength = this.element.querySelector('select[name="thread_length"]').value

    // Ensure we're passing the numeric value for measurement system
    const systemValue = system === '0' || system === '1' ? system : this.measurementSystemTarget.value

    console.log('Fetching length options for:', { systemValue, diameter, threadLength })

    // Get all current filter values
    const formData = new FormData()
    this.element.querySelectorAll('select').forEach(select => {
      if (select.value && select.value.trim() !== '') {
        formData.append(select.name, select.value)
      }
    })
    
    // Convert FormData to URLSearchParams
    const params = new URLSearchParams(formData)

    return fetch(`/catalog/dependent_length_options?${params.toString()}`)
      .then(response => response.json())
      .then(data => {
        console.log('Received length options:', data)
        const select = this.element.querySelector('select[name="length"]')
        const currentValue = select.value
        
        // Update options
        this.updateSelectOptions(select, data)
        this.updateFieldVisibility('lengthField', data.length > 0)
        
        // If current value is no longer valid, clear it and update dependent fields
        if (currentValue && !data.some(option => option.id === currentValue)) {
          select.value = ''
          this.updateDiameterOptions(systemValue)
          this.updateThreadLengthOptions(systemValue)
        }
      })
  }

  updateThreadLengthOptions(measurementSystem = null) {
    const system = measurementSystem?.target?.value || measurementSystem || this.measurementSystemTarget.value
    if (!system) return Promise.resolve()

    // Get current values of other measurements
    const length = this.element.querySelector('select[name="length"]').value
    const diameter = this.element.querySelector('select[name="diameter"]').value

    // Ensure we're passing the numeric value for measurement system
    const systemValue = system === '0' || system === '1' ? system : this.measurementSystemTarget.value

    console.log('Fetching thread length options for:', { systemValue, length, diameter })

    return fetch(`/catalog/dependent_thread_length_options?measurement_system=${systemValue}&length=${encodeURIComponent(length)}&diameter=${encodeURIComponent(diameter)}`)
      .then(response => response.json())
      .then(data => {
        console.log('Received thread length options:', data)
        const select = this.element.querySelector('select[name="thread_length"]')
        const currentValue = select.value
        
        // Update options
        this.updateSelectOptions(select, data)
        this.updateFieldVisibility('threadLengthField', data.length > 0)
        
        // If current value is no longer valid, clear it and update dependent fields
        if (currentValue && !data.some(option => option.id === currentValue)) {
          select.value = ''
          this.updateLengthOptions(systemValue)
          this.updateDiameterOptions(systemValue)
        }
      })
  }

  updateDiameterOptions(measurementSystem = null) {
    const system = measurementSystem?.target?.value || measurementSystem || this.measurementSystemTarget.value
    if (!system) return Promise.resolve()

    // Get current values of other measurements
    const length = this.element.querySelector('select[name="length"]').value
    const threadLength = this.element.querySelector('select[name="thread_length"]').value

    // Ensure we're passing the numeric value for measurement system
    const systemValue = system === '0' || system === '1' ? system : this.measurementSystemTarget.value

    console.log('Fetching diameter options for:', { systemValue, length, threadLength })

    // Get all current filter values
    const formData = new FormData()
    this.element.querySelectorAll('select').forEach(select => {
      if (select.value && select.value.trim() !== '') {
        formData.append(select.name, select.value)
      }
    })
    
    // Convert FormData to URLSearchParams
    const params = new URLSearchParams(formData)

    return fetch(`/catalog/dependent_diameter_options?${params.toString()}`)
      .then(response => response.json())
      .then(data => {
        console.log('Received diameter options:', data)
        const select = this.element.querySelector('select[name="diameter"]')
        const currentValue = select.value
        
        // Update options
        this.updateSelectOptions(select, data)
        this.updateFieldVisibility('diameterField', data.length > 0)
        
        // If current value is no longer valid, clear it and update dependent fields
        if (currentValue && !data.some(option => option.id === currentValue)) {
          select.value = ''
          this.updateLengthOptions(systemValue)
          this.updateThreadLengthOptions(systemValue)
        }
      })
  }

  updateMaterialGradeOptions(event) {
    // Get the material ID from the event target if it's an event, otherwise use the passed value
    const materialId = event?.target?.value || event
    
    if (!materialId) {
      this.materialGradeSectionTarget.style.display = 'none'
      console.log('No material selected, hiding material grade section')
      return Promise.resolve()
    }

    this.materialGradeSectionTarget.style.display = 'block'
    console.log('Fetching material grades for material_id:', materialId)
    
    // Get all current filter values
    const formData = new FormData()
    this.element.querySelectorAll('select').forEach(select => {
      if (select.value && select.value.trim() !== '') {
        formData.append(select.name, select.value)
      }
    })
    
    // Convert FormData to URLSearchParams
    const params = new URLSearchParams(formData)
    
    return fetch(`/catalog/material_grade_options?${params.toString()}`, {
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
          console.log('Updated material grade options')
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
    console.log(`Updating options for ${select.name}:`, options)
    
    // Store the current value
    const currentValue = select.value
    console.log(`Current value for ${select.name}:`, currentValue)
    
    // Clear existing options except the first one (blank option)
    while (select.options.length > 1) {
      select.remove(1)
    }

    // Add new options
    options.forEach(option => {
      const optionElement = new Option(option.name, option.id)
      select.add(optionElement)
    })

    // Restore the selected value if it exists in the new options
    if (currentValue && options.some(option => option.id.toString() === currentValue.toString())) {
      select.value = currentValue
      console.log(`Restored value for ${select.name}:`, currentValue)
    } else {
      console.log(`Could not restore value for ${select.name} - value not in new options`)
    }
  }
} 