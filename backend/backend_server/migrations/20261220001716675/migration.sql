BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "external_event_cache" (
    "id" bigserial PRIMARY KEY,
    "venueKey" text NOT NULL,
    "payload" text NOT NULL,
    "refreshedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "external_event_venue_idx" ON "external_event_cache" USING btree ("venueKey");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "external_venue_cache" (
    "id" bigserial PRIMARY KEY,
    "queryKey" text NOT NULL,
    "venueKey" text NOT NULL,
    "provider" text NOT NULL,
    "externalId" text,
    "refreshedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "external_venue_query_idx" ON "external_venue_cache" USING btree ("queryKey");


--
-- MIGRATION VERSION FOR backend
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('backend', '20261220001716675', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261220001716675', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
