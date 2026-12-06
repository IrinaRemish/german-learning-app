# Подключение аккаунтов (вход по почте с кодом)

Аккаунты работают через Supabase (бесплатный тариф). Пока `docs/config.js` пустой, приложение работает без входа, а профиль и прогресс хранятся на устройстве.

## 1. Создать проект

1. Зайти на https://supabase.com и нажать **Start your project** (можно войти через GitHub).
2. **New project**: имя `german-learning-app`, придумать пароль базы данных (сохранить его), регион **Frankfurt (eu-central-1)**.
3. Подождать 1–2 минуты, пока проект создаётся.

## 2. Создать таблицу профилей

1. Слева **SQL Editor** → **New query**.
2. Вставить содержимое файла [`supabase/schema.sql`](supabase/schema.sql) и нажать **Run**.

## 3. Письмо с кодом вместо ссылки

**Authentication** → **Emails** (Email Templates). В шаблонах **Magic Link** и **Confirm signup** заменить текст письма на:

- Subject: `Код для входа: {{ .Token }}`
- Body:

```html
<h2>Пять глаголов в день</h2>
<p>Твой код для входа:</p>
<p style="font-size:28px;font-weight:bold;letter-spacing:4px">{{ .Token }}</p>
<p>Если ты не запрашивал код, просто проигнорируй это письмо.</p>
```

## 4. Адрес сайта

**Authentication** → **URL Configuration** → **Site URL**: `https://irinaremish.github.io/german-learning-app/`

## 5. Ключи

**Project Settings** → **API** (или **Data API**): скопировать **Project URL** и ключ **anon public** и вписать их в `docs/config.js`. Оба значения публичные: данные защищены правилами доступа из `schema.sql` (каждый видит и меняет только свой профиль).

## Важно: отправка писем

Встроенная почта Supabase отправляет всего несколько писем в час и подходит только для проверки. Для настоящих пользователей подключить свой SMTP: **Authentication** → **SMTP Settings**, например через https://resend.com (бесплатно до 3000 писем в месяц).
