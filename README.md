<!-- Matthäus Stojak -->
<div align="center">

# Signs for Trucks

![Python version](https://img.shields.io/badge/Python-3.12.0-4c566a?logo=python&longCache=true&logoColor=white&colorB=pink&style=flat-square&colorA=4c566a) ![Django version](https://img.shields.io/badge/Django-5.2.8-4c566a?logo=django&longCache=truelogoColor=white&colorB=pink&style=flat-square&colorA=4c566a) ![Django-RestFramework](https://img.shields.io/badge/Django_Rest_Framework-3.16.1-red.svg?longCache=true&style=flat-square&logo=django&logoColor=white&colorA=4c566a&colorB=pink)

![Truck Signs](./src/screenshots/Truck_Signs_logo.png)

__Signs for Trucks__ is an online store to buy pre-designed vinyls with custom lines of letters (often call truck letterings).
The store also allows clients to upload their own designs and to customize them on the website as well.

</div>

## Table of Contents

- [Signs for Trucks](#signs-for-trucks)
  - [Table of Contents](#table-of-contents)
  - [Prerequisites](#prerequisites)
  - [Quickstart](#quickstart)
  - [Run with Docker Compose](#run-with-docker-compose)
    - [Quickstart (Docker Compose)](#quickstart-docker-compose)
    - [How to Build the Image](#how-to-build-the-image)
    - [Run the Image with docker run](#run-the-image-with-docker-run)
  - [Usage](#usage)
    - [Settings](#settings)
    - [Control Application Settings via Env-Variables](#control-application-settings-via-env-variables)
    - [Models](#models)
    - [Brief Explanation of the Views](#brief-explanation-of-the-views)
    - [Installation](#installation)
  - [CI/CD Pipelines](#cicd-pipelines)
  - [Screenshots of the Django Backend Admin Panel](#screenshots-of-the-django-backend-admin-panel)
    - [Mobile View](#mobile-view)
    - [Desktop View](#desktop-view)
  - [Additional Information](#additional-information)
    - [Postgresql Database](#postgresql-database)
    - [Docker](#docker)
    - [Django and DRF](#django-and-drf)
    - [Miscellaneous](#miscellaneous)

## Prerequisites

* [Python 3.12.0](https://www.python.org/downloads/release/python-3120/)
* [Git](https://git-scm.com/install/)
* [Docker](https://docs.docker.com/get-docker/)
* [Docker Compose](https://docs.docker.com/compose/)

## Quickstart

1. Clone the repo:
```bash
git clone git@github.com:Developer-Akademie-DevSecOpsKurs/truck-signs-api.git
cd truck-signs-api
```

2. Copy the content of the example.env file into a .env file:
```bash
cp example.env .env
```

3. Create virtual environment:
```bash
python -m venv <venv_name>
```

4. Activate virtual environment:
```bash
source <venv_name>/scripts/activate
# Linux / macOS
source <venv_name>/bin/activate
```

5. Install requirements:
```bash
pip install -r requirements.txt
```

6. Migrate database:
```bash
python src/manage.py makemigrations
python src/manage.py migrate
```

7. Collect static files:
```bash
python src/manage.py collectstatic
```

8. Start the Python Development Server:
```bash
python src/manage.py runserver
```

## Run with Docker Compose

This is the recommended way to run the whole stack (Django app + PostgreSQL) in containers.

### Quickstart (Docker Compose)

1. Create your `.env` from the template and fill in your own values:
   ```bash
   cp example.env .env
   ```
   Required values: `SECRET_KEY`, `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_HOST=db`,
   `DB_PORT=5432`, and the `DJANGO_SUPERUSER_*` variables for the auto-created admin user.

2. Build the image and start the containers:
   ```bash
   docker compose up --build -d
   ```
   On startup the app waits for the database, runs the migrations, collects the static
   files and creates the superuser (only if it does not exist yet).

3. Open the app at [http://localhost:8020](http://localhost:8020)
   (or your `APP_PORT`). The Django admin is at `/admin`.

4. Stop the containers (the database data is kept in a named volume):
   ```bash
   docker compose down
   ```
   Restarting keeps all data:
   ```bash
   docker compose down && docker compose up -d
   ```

### How to Build the Image

The `backend` service is built from the local `Dockerfile`. Build it explicitly with Compose:
```bash
docker compose build
```
Or build it directly with Docker (without Compose):
```bash
docker build -t tsa-backend:1.0.0 .
```

### Run the Image with `docker run`

You can also run the built backend image on its own. Pass the configuration via your `.env`
file (so no secrets end up in the command) and map the port:
```bash
docker run --env-file .env -p 8020:8020 tsa-backend:1.0.0
```
> This needs a reachable PostgreSQL database (set `DB_HOST` / `DB_PORT` in your `.env`).
> With Docker Compose the database is started for you automatically.

## Usage

### Settings

The `settings.py` folder inside the `src/tsa_app` folder contains the different settings configuration for the application.

The `example.env` file in the project root contains an overview about configuration values that can be set for the app.

### Control Application Settings via Env-Variables

You can provide all configuration via a `.env` file in the project root.
Copy `example.env` to `.env`, fill in the required values (DB, SECRET_KEY, etc.), and keep this file out of version 
control to avoid leaking secrets.

**Database switch via MODE**
- `MODE=prod` -> PostgreSQL, using `DB_NAME`, `DB_USER`, `DB_PASSWORD`, `DB_HOST`, `DB_PORT` from `.env`.
- `MODE` unset or `MODE=dev` -> SQLite at `src/db.sqlite3`; no DB env vars needed.

### Models

Most of the models do what can be inferred from their name. The following dots are notes about some of the models to make clearer their propose:
- __Category Model:__ The category of the vinyls in the store. It contains the title of the category as well as the basic properties shared among products that belong to a same category. For example, _Truck Logo_ is a category for all vinyls that has a logo of a truck plus some lines of letterings (note that the vinyls are instances of the model _Product_). Another category is _Fire Extinguisher_, that is for all vinyls that has a logo of a fire extinguisher.
- __Lettering Item Category:__ This is the category of the lettering, for example: _Company Name_, _VIM NUMBER_, ... Each has a different pricing.
- __Lettering Item Variations:__ This contains a foreign key to the __Lettering Item Category__ and the text added by the client.
- __Product Variation:__ This model has the original product as a foreign key, plus the lettering lines (instances of the __Lettering Item Variations__ model) added by the client.

### Brief Explanation of the Views

Most of the views are CBV imported from _rest_framework.generics_, and they allow the backend api to do the basic CRUD operations expected, and so they inherit from the _ListAPIView_, _CreateAPIView_, _RetrieveAPIView_, ..., and so on.

The behavior of some of the views had to be modified to address functionalities such as creation of order and payment, as in this case, for example, both functionalities are implemented in the same view, and so a _GenericAPIView_ was the view from which it inherits. Another example of this is the _UploadCustomerImage_ View that takes the vinyl template uploaded by the clients and creates a new product based on it.

### Installation

1. Clone the repo:
    ```bash
    git clone <INSERT URL>
    cd truck-signs-api
    ```
1. Configure a virtual env
    ```bash
    python -m venv venv
    # Windows
    venv\Scripts\activate
    # Linux / macOS
    source venv/bin/activate
    ```
1. Configure the environment variables.
    1. Copy the content of the `example.env` file that is on projects root level into a `.env` file:
        ```bash
        cp example.env .env
        ```
    2. The new `.env` file should contain all the environment variables necessary to run all the django app in all the environments. However, the only needed variables for the development environment to run are the following:
        ```bash
        SECRET_KEY
        DB_NAME
        DB_USER
        DB_PASSWORD
        DB_HOST
        DB_PORT
        EMAIL_HOST_USER
        EMAIL_HOST_PASSWORD
        ```
    3. For the `postgres` database, the default configuration should be:
        ```bash
        DB_NAME=trucksigns_db
        DB_USER=trucksigns_user
        DB_PASSWORD=<your-db-password>
        DB_HOST=localhost
        DB_PORT=5432
        ```
    4. The SECRET_KEY is the django secret key. To generate a new one see: [Stackoverflow Link](https://stackoverflow.com/questions/41298963/is-there-a-function-for-generating-settings-secret-key-in-django)

    5. The `EMAIL_HOST_USER` and the `EMAIL_HOST_PASSWORD` are the credentials to send emails from the website when a client makes a purchase. This is currently disable, but the code to activate this can be found in views.py in the create order view as comments. Therefore, any valid email and password will work.
1. Run the migrations:
    ```bash
    python src/manage.py makemigrations
    python src/manage.py migrate
    ```
1. Collect static files:
    ```bash
    python src/manage.py collectstatic
    ```
1. Run the app:
    ```bash
    python src/manage.py runserver
    ```
1. (Optional step) To create a super user run:
    ```bash
    python src/manage.py createsuperuser
    ```
1. (Optional step) Set up the database. [Django database setup example](https://www.digitalocean.com/community/tutorials/how-to-set-up-django-with-postgres-nginx-and-gunicorn-on-ubuntu-16-04).

Congratulations =) !!! The App should be running in [localhost:8000](http://localhost:8000)

> [!NOTE]
> To create Truck vinyls with Truck logos in them, first create the __Category__ Truck Sign,
> and then the __Product__ (can have any name). This is to make sure the frontend retrieves
> the Truck vinyls for display in the Product Grid as it only fetches the products of the
> category Truck Sign.

---

## CI/CD Pipelines

The GitHub Actions workflows live in `.github/workflows/`:

- **`test.yaml` – Lint and Test:** Runs on every push and pull request to `main`
  (when Python files or `requirements.txt` change). It first checks code style and
  formatting with `flake8`, `black` and `isort`, then runs the Django test suite
  (`python manage.py test`) on Python 3.12.
- **`build.yaml` – Build Application:** Runs when a git tag is pushed (or manually via
  *workflow_dispatch*). It builds the Docker image and pushes it to the GitHub Container
  Registry (`ghcr.io`), tagged with `latest` and the tag name.
- **`check-open-pr.yaml` – Check open PR:** Runs on pushes to any non-`main` branch and
  when a pull request is opened. It makes sure the current feature branch has an open
  pull request and fails otherwise — enforcing the feature-branch → pull-request workflow.

## Screenshots of the Django Backend Admin Panel

### Mobile View

<div style="padding: 0 5rem; width: 100%;  display: flex; gap: 5rem; justify-content: center; flex-wrap: wrap;">

![alt text](./src/screenshots/Admin_Panel_View_Mobile.png)

![alt text](./src/screenshots/Admin_Panel_View_Mobile_2.png)

![alt text](./src/screenshots/Admin_Panel_View_Mobile_3.png)

</div>

### Desktop View


<div style="padding: 0 5rem; width: 100%; display: flex; flex-direction: column; gap: 2rem; align-items: center; justify-content: center;">

![alt text](./src/screenshots/Admin_Panel_View.png)

![alt text](./src/screenshots/Admin_Panel_View_2.png)

![alt text](./src/screenshots/Admin_Panel_View_3.png)

</div>

## Additional Information

### Postgresql Database

- Setup Database: [Digital Ocean Link for Django Deployment on VPS](https://www.digitalocean.com/community/tutorials/how-to-set-up-django-with-postgres-nginx-and-gunicorn-on-ubuntu-16-04)

### Docker

- [Docker Oficial Documentation](https://docs.docker.com/)
- Dockerizing Django, PostgreSQL, guinicorn, and Nginx:
    - Github repo of sunilale0: [Link](https://github.com/sunilale0/django-postgresql-gunicorn-nginx-dockerized/blob/master/README.md#nginx)
    - Michael Herman article on testdriven.io: [Link](https://testdriven.io/blog/dockerizing-django-with-postgres-gunicorn-and-nginx/)

### Django and DRF

- [Django Official Documentation](https://docs.djangoproject.com/en/5.2/)
- Generate a new secret key: [Stackoverflow Link](https://stackoverflow.com/questions/41298963/is-there-a-function-for-generating-settings-secret-key-in-django)
- Modify the Django Admin:
    - Small modifications (add searching, columns, ...): [Link](https://realpython.com/customize-django-admin-python/)
    - Modify Templates and css: [Link from Medium](https://medium.com/@brianmayrose/django-step-9-180d04a4152c)
- [Django Rest Framework Official Documentation](https://www.django-rest-framework.org/)
- More about Nested Serializers: [Stackoverflow Link](https://stackoverflow.com/questions/51182823/django-rest-framework-nested-serializers)
- More about GenericViews: [Testdriver.io Link](https://testdriven.io/blog/drf-views-part-2/)

### Miscellaneous

- Create Virual Environment with Virtualenv and Virtualenvwrapper: [Link](https://docs.python-guide.org/dev/virtualenvs/)
- [Configure CORS](https://www.stackhawk.com/blog/django-cors-guide/)
- [Setup Django with Cloudinary](https://cloudinary.com/documentation/django_integration)
