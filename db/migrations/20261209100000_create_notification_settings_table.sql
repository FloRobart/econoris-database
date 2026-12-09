-- ============================================
-- Migration: 20261209100000_create_notification_settings_table
-- Description: Notification settings of each user, shared by all their devices.
--              Two kinds of notifications:
--              - reminders to note the expenses, on the chosen days of the
--                week, at the chosen time, every 1 to 4 weeks;
--              - the money left to spend, a few days before the end of the
--                financial month (the month between two salaries).
--              A user without a row has the default settings, written in the
--              API (NotificationSettingsService): no default value here, so
--              that they are written in one place only.
--
--              The mobile application schedules its own notifications from
--              these settings. The API only sends the web push notifications
--              of the browsers: the last columns remember what it already sent.
-- Author: Floris Robart
-- ============================================



-- migrate:up

CREATE TABLE notification_settings (
    -- The users live in the authentication server: no foreign key, as for the other tables
    user_id INTEGER PRIMARY KEY,

    -- Reminders to note the expenses
    reminders_enabled BOOLEAN NOT NULL,
    -- ISO days of the week: 1 = Monday ... 7 = Sunday
    reminder_days SMALLINT[] NOT NULL,
    reminder_time TIME NOT NULL,
    -- 1 = every week, 2 = every other week... up to 4
    reminder_week_interval SMALLINT NOT NULL,
    -- Monday of a week with reminders: with an interval above 1 week, the weeks with reminders
    -- are counted from this one
    reminder_week_anchor DATE NOT NULL,

    -- Money left to spend near the end of the financial month
    month_end_enabled BOOLEAN NOT NULL,
    month_end_days_before SMALLINT NOT NULL,

    -- IANA name of the time zone of the user ("Europe/Paris"): the days and the time are local to it
    time_zone VARCHAR(64) NOT NULL,

    -- What the API already sent by web push, so that a notification is never sent twice
    last_reminder_sent_on DATE,
    -- First day of the financial month whose end was already notified
    month_end_notified_month_start DATE,
    -- Day when the end of the financial month was last checked: it is checked once a day only
    month_end_checked_on DATE,

    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,

    -- At least one day, each one between Monday (1) and Sunday (7)
    CONSTRAINT check_notification_reminder_days CHECK (
        cardinality(reminder_days) BETWEEN 1 AND 7
        AND reminder_days <@ ARRAY[1, 2, 3, 4, 5, 6, 7]::SMALLINT[]
    ),
    CONSTRAINT check_notification_reminder_week_interval CHECK (reminder_week_interval BETWEEN 1 AND 4),
    CONSTRAINT check_notification_month_end_days_before CHECK (month_end_days_before BETWEEN 5 AND 10)
);

CREATE TRIGGER update_notification_settings_updated_at
BEFORE UPDATE ON notification_settings
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();



-- migrate:down

-- Dropping the table also drops its trigger
DROP TABLE IF EXISTS notification_settings;
