# PodoCenter — Sistema de gestión para centros de podología

Proyecto de Fin de Carrera — Ingeniería de Sistemas, Universidad Católica de Santa María.
Equipo: Coila Centeno, Sergio Daniel · Huaroc Condori, Andre Nicolas.

Sistema web multi-sede y multi-centro (SaaS) para la gestión de pacientes, citas,
atenciones e inventario de un centro de podología.

## Estructura

    backend/     API REST (Django 5.2 + Django REST Framework), organizada en capas
    frontend/    Cliente SPA (Vue 3 + Pinia + Vite)
    infra/       Docker Compose, Dockerfile, Nginx y despliegue
    docs/        Estado del proyecto, coherencia con el informe, pruebas y bitácora
    .github/     Pipeline de integración continua

## Puesta en marcha (desarrollo)

Requiere **Python 3.12** (la versión de producción y del pipeline), Node.js y Docker.

    docker compose -f infra/docker-compose.yml up -d db     # PostgreSQL 17

    python3.12 -m venv .venv && source .venv/bin/activate
    pip install -r requirements.txt -r requirements-dev.txt
    cd backend
    export DJANGO_SETTINGS_MODULE=config.settings.dev
    python manage.py migrate
    python manage.py cargar_demo                             # datos de demostración
    python manage.py runserver 127.0.0.1:8000

    cd frontend && npm install && npm run dev                # http://localhost:5173

Las cuentas de demostración y la contraseña están en `CLAUDE.md`. Las dos cuentas
administrativas piden activar la verificación en dos pasos en su primer ingreso.

## Verificación

    ruff check .
    bandit -c pyproject.toml -r backend/apps
    pip-audit -r requirements.txt
    pytest --cov --cov-fail-under=80
    cd frontend && npm run lint

## Documentación

- `docs/ESTADO.md` — qué está construido, qué falta y qué está en riesgo
- `docs/COHERENCIA.md` — afirmaciones del informe y las prácticas, contrastadas con el código
- `docs/DESPLIEGUE.md` — despliegue en producción
- `docs/CONVENCIONES.md` — convención de codificación del equipo
- `docs/pruebas/` — evidencia de la ejecución de pruebas (Práctica N.° 9)
- `docs/bitacora/` — bitácora de avance por sprint
