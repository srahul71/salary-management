# Pin npm packages by running ./bin/importmap

pin "application"
pin "react", to: "https://esm.sh/react@19.2.0"
pin "react-dom/client", to: "https://esm.sh/react-dom@19.2.0/client"
pin "salary_app"
pin "@hotwired/turbo-rails", to: "turbo.min.js"
pin "@hotwired/stimulus", to: "stimulus.min.js"
pin "@hotwired/stimulus-loading", to: "stimulus-loading.js"
pin_all_from "app/javascript/controllers", under: "controllers"
