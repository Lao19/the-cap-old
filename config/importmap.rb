# Pin npm packages by running ./bin/importmap

pin "application"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"
pin "bootstrap", to: "https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"
pin "jquery", to: "https://ga.jspm.io/npm:jquery@3.7.1/dist/jquery.js"
pin "@popperjs/core", to: "popper.js", preload: true
pin "aos", to: "https://unpkg.com/aos@2.3.4/dist/aos.js"
pin "aos-css", to: "https://unpkg.com/aos@2.3.4/dist/aos.css" # Nota: Esto no es JS, lo usaremos diferente
pin "@rails/request.js", to: "@rails--request.js.js" # @0.0.12
