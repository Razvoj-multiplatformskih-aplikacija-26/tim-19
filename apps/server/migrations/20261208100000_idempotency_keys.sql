-- migrate:up

-- Ključevi operacija (zaglavlje Idempotency-Key), po korisniku. Prvi zahtev zauzme ključ i posle obrade
-- upiše odgovor; ponovljeni zahtev sa istim ključem i istim telom (fingerprint) dobija sačuvan odgovor.
-- status IS NULL znači da se operacija još izvršava. Ključ se pamti 24 h (IdempotencyKeys.keepFor).
CREATE TABLE idempotency_keys (
  user_id text NOT NULL REFERENCES users (id) ON DELETE CASCADE,
  key text NOT NULL CHECK (char_length(key) BETWEEN 1 AND 255),
  fingerprint text NOT NULL,
  status integer,
  media_type text,
  body text,
  created_at timestamptz NOT NULL,
  PRIMARY KEY (user_id, key)
);

CREATE INDEX idempotency_keys_by_age ON idempotency_keys (created_at);

-- migrate:down
DROP TABLE idempotency_keys;
