# The Cap

## Technologies

- **Ruby:** 3.3.4
- **Rails:** 8.0.1
- **CSS Framework:** Bootstrap 5
- **JavaScript Management:** Importmaps
- **Interactive Features:** Hotwire (Turbo & Stimulus)
- **Database:** SQLite (development), PostgreSQL (production)
- **Deployment Platform:** Heroku

## Getting Started

### Prerequisites

Ensure you have the following installed:

- Ruby 3.3.4 (recommended via `rbenv`)
- Rails 8.0.1
- SQLite3
- Git
- Heroku CLI

### Setup

1. **Clone the repository:**

```bash
git clone <your-repo-url>
cd the_cap
```

2. **Install Dependencies:**

```bash
bundle install
```

3. **Database Setup:**

```bash
rails db:create
rails db:migrate
```

4. **Populate Reference Data:**

The application uses reference data for materials, finishes, categories, etc. You can populate this data in either English or Spanish:

```bash
# For English
rake reference_data:populate

# For Spanish
LANGUAGE=es rake reference_data:populate
```

The script will:
- Create or update reference data based on the selected language
- Show progress with dots (.) for new records and 'u' for updated records
- Handle hierarchical categories automatically

5. **Run the Server:**

```bash
bin/dev
```

Visit your application at [http://localhost:3000](http://localhost:3000)

## How to Add New Features

### Workflow

1. **Create a new branch** for your feature or fix:

```bash
git checkout -b your-feature-branch-name
```

2. **Make your changes**, commit, and push:

```bash
git add .
git commit -m "Your commit message"
git push origin your-feature-branch-name
```

3. **Create a Pull Request** on GitHub targeting the `main` branch. Once the PR is reviewed and merged, it will automaticall y deploy to Heroku.

## Production (Heroku)

The project is configured to automatically deploy to Heroku when pull requests are merged into the `main` branch.

### Useful Heroku Commands

- **Run migrations:**

```bash
heroku run rails db:migrate
```

- **Restart the app:**

```bash
heroku restart
```

- **Access logs:**

```bash
heroku logs --tail
```

- **Open Rails console:**

```bash
heroku run rails console
```

- **SSH into the app (Dyno):**

```bash
heroku run bash
```

## Working with Bootstrap and Hotwire

### Bootstrap

Bootstrap 5 is included using Importmaps. To add new Bootstrap components, simply use the appropriate Bootstrap classes in your HTML or ERB files.

### Hotwire (Turbo & Stimulus)

Hotwire is automatically set up with Rails. To add new Stimulus controllers:

```bash
rails generate stimulus YourControllerName
```

Then edit your Stimulus controller in `app/javascript/controllers/`.

Turbo works automatically to optimize page navigation and updates.

### Precompile Assets with Importmaps

Assets managed by Importmaps usually do not require explicit precompilation. However, if necessary:

```bash
rails assets:precompile
```

### Development Server

Use `bin/dev` to run your development server. This ensures all required services (e.g., Hotwire, Stimulus, Rails server) start correctly:

```bash
bin/dev
```

## Project Structure

- **Static pages controller:** Used for static pages like `home`.
- **Stimulus controllers:** Managed under `app/javascript/controllers` for interactive features.

## Contributions

Contributions are welcome! Please create a pull request with your proposed changes.

## License

This project is open-source and available under the [MIT License](LICENSE).


