BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "blocked_device" (
    "id" bigserial PRIMARY KEY,
    "deviceId" text NOT NULL,
    "reason" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "blocked_device_id_unique" ON "blocked_device" USING btree ("deviceId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "channel_report" (
    "id" bigserial PRIMARY KEY,
    "channel" bigint NOT NULL,
    "deviceId" text NOT NULL,
    "broadcasterId" text,
    "reason" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "closed_channel" (
    "id" bigserial PRIMARY KEY,
    "channel" bigint NOT NULL,
    "until" timestamp without time zone NOT NULL,
    "reason" text NOT NULL
);

-- Indexes
CREATE INDEX "closed_channel_number" ON "closed_channel" USING btree ("channel");


--
-- MIGRATION VERSION FOR radio_server
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('radio_server', '20261211185825587', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261211185825587', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();


COMMIT;
