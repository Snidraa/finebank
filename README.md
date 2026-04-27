# Finebank

**Finebank** — это полнофункциональное веб-приложение для личного финансового трекинга. Проект разработан для управления транзакциями, категориями, бюджетами и финансовыми целями с акцентом на современные стандарты разработки.

## Технологический стек

### Backend

- **Java 21** & **Spring Boot 3.5.8**
- **Spring Security** (JJWT 0.13.0)
- **PostgreSQL 17** & **Flyway** (миграции)
- **Hibernate 6** (UUID v7 для Primary Keys)

### Frontend

- **React 19** & **TypeScript**
- **Vite**, **Tailwind CSS**
- **React Query** & **Redux Toolkit**

### Infrastructure

- **Docker & Docker Compose**
- **Nginx** (как Reverse Proxy для SPA)

## Окружение и переменные

Проект использует файл `.env` для управления конфигурацией. Создайте его на основе шаблона:

```bash
cp .env.example .env
```

## Запуск проекта

### 1. Режим разработки (Development)

В этом режиме в Docker поднимается только база данных. Приложение запускается локально.

- **Запуск базы:**
  ```bash
  docker-compose -f docker-compose.dev.yml up -d
  ```
- **Запуск бэкенда:**
  ```bash
  ./mvnw spring-boot:run -Dspring-boot.run.profiles=dev
  ```

### 2. Режим продакшена (Production)

Полный запуск всех сервисов (API, Frontend, DB) в единой сети Docker.

```bash
docker-compose -f docker-compose.prod.yml up -d --build
```

## 🗄 База данных

- **Миграции:** Управляются Flyway. Скрипты находятся в `src/main/resources/db/migration`.
- **Порт в Dev:** `5433` (внешний) / `5432` (внутренний).
- **ID:** Используется стандарт **UUID v7**, генерируемый на стороне приложения для оптимальной индексации.

---

_Проект находится в стадии активной разработки (MVP)._
