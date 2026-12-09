-- ============================================
-- Migration: 20261209100100_create_push_subscriptions_table
-- Description: Web push subscriptions of the browsers of each user.
--              A browser that accepts the notifications gets an endpoint from
--              the push service of its vendor (Google, Mozilla, Apple,
--              Microsoft), and two keys that encrypt the notifications for it.
--              The API sends the notifications to this endpoint.
--
--              The endpoint identifies the browser: a browser used by another
--              account afterwards keeps its endpoint, which moves to that
--              account. It is unique for this reason.
-- Author: Floris Robart
-- ============================================



-- migrate:up

CREATE TABLE push_subscriptions (
    id INTEGER PRIMARY KEY GENERATED ALWAYS AS IDENTITY,

    -- The users live in the authentication server: no foreign key, as for the other tables
    user_id INTEGER NOT NULL,

    -- URL of the push service, given by the browser
    endpoint VARCHAR(2048) NOT NULL,
    -- Public key of the browser (P-256), which encrypts the notifications, in base64url
    p256dh_key VARCHAR(255) NOT NULL,
    -- Secret shared with the browser, which authenticates the notifications, in base64url
    auth_secret VARCHAR(255) NOT NULL,

    created_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT push_subscriptions_endpoint_unique UNIQUE (endpoint)
);

-- The notifications of a user go to all their browsers
CREATE INDEX push_subscriptions_user_id_idx ON push_subscriptions (user_id);

CREATE TRIGGER update_push_subscriptions_updated_at
BEFORE UPDATE ON push_subscriptions
FOR EACH ROW
EXECUTE FUNCTION update_updated_at();



-- migrate:down

-- Dropping the table also drops its index and its trigger
DROP TABLE IF EXISTS push_subscriptions;
