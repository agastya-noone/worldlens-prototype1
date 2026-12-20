BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "venue" (
    "id" bigserial PRIMARY KEY,
    "venueKey" text NOT NULL,
    "canonicalName" text NOT NULL,
    "aliases" json NOT NULL,
    "category" text NOT NULL,
    "address" text,
    "latitude" double precision NOT NULL,
    "longitude" double precision NOT NULL,
    "website" text,
    "description" text,
    "isVerified" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "venue_key_unique_idx" ON "venue" USING btree ("venueKey");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "venue_event" (
    "id" bigserial PRIMARY KEY,
    "venueKey" text NOT NULL,
    "identityKey" text,
    "sourceType" text NOT NULL,
    "hasVerifiedDate" boolean NOT NULL,
    "title" text NOT NULL,
    "description" text NOT NULL,
    "startAt" timestamp without time zone NOT NULL,
    "endAt" timestamp without time zone NOT NULL,
    "sourceUrl" text,
    "registrationUrl" text,
    "isVerified" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "venue_event_key_dates_idx" ON "venue_event" USING btree ("venueKey", "startAt", "endAt");
CREATE UNIQUE INDEX "venue_event_identity_unique_idx" ON "venue_event" USING btree ("identityKey");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "venue_offer" (
    "id" bigserial PRIMARY KEY,
    "venueKey" text NOT NULL,
    "title" text NOT NULL,
    "description" text NOT NULL,
    "validFrom" timestamp without time zone NOT NULL,
    "validUntil" timestamp without time zone NOT NULL,
    "terms" text,
    "redemptionUrl" text,
    "isVerified" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "venue_offer_key_validity_idx" ON "venue_offer" USING btree ("venueKey", "validFrom", "validUntil");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "venue_review" (
    "id" bigserial PRIMARY KEY,
    "venueKey" text NOT NULL,
    "reviewerName" text NOT NULL,
    "rating" bigint NOT NULL,
    "reviewText" text NOT NULL,
    "clientSubmissionId" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "venue_review_key_created_idx" ON "venue_review" USING btree ("venueKey", "createdAt");
CREATE UNIQUE INDEX "venue_review_client_submission_unique_idx" ON "venue_review" USING btree ("clientSubmissionId");


--
-- MIGRATION VERSION FOR backend
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('backend', '20261219235910609-worldlens-schema', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219235910609-worldlens-schema', "timestamp" = now();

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
