-- RLMS Performance Lab - Part 4: Horizontal Partitioning (Tasks 15-18)
USE rlms_perf;
SET time_zone = '+00:00';
SET SESSION information_schema_stats_expiry = 0;

-- Task 15: Partitioning Reservation into ReservationP

-- Attempt (a): ERROR 1503 (HY000): A PRIMARY KEY must include all columns in the table's partitioning function (prefixed columns are not considered).

/*CREATE TABLE ReservationP (
    resId INT NOT NULL,
    submissionTS TIMESTAMP NOT NULL,
    plannedStart DATETIME NOT NULL,
    plannedEnd TIMESTAMP NOT NULL,
    purpose VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    madeByPid INT NOT NULL,
    projectCode VARCHAR(50) NOT NULL,
    approverPid INT,
    PRIMARY KEY (resId)
) ENGINE=InnoDB
PARTITION BY RANGE COLUMNS(plannedStart) (
    PARTITION p2025q1 VALUES LESS THAN ('2025-04-01'),
    PARTITION p2025q2 VALUES LESS THAN ('2025-07-01'),
    PARTITION p2025q3 VALUES LESS THAN ('2025-10-01'),
    PARTITION p2025q4 VALUES LESS THAN ('2026-01-01'),
    PARTITION p2026q1 VALUES LESS THAN ('2026-04-01'),
    PARTITION p2026q2 VALUES LESS THAN ('2026-07-01'),
    PARTITION p2026q3 VALUES LESS THAN ('2026-10-01'),
    PARTITION p2026q4 VALUES LESS THAN ('2027-01-01'),
    PARTITION pmax    VALUES LESS THAN (MAXVALUE)
);
*/

-- Attempt (b): ERROR 1506 (HY000): Foreign keys are not yet supported in conjunction with partitioning

/*
CREATE TABLE ReservationP (
    resId INT NOT NULL,
    submissionTS TIMESTAMP NOT NULL,
    plannedStart DATETIME NOT NULL,
    plannedEnd TIMESTAMP NOT NULL,
    purpose VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    madeByPid INT NOT NULL,
    projectCode VARCHAR(50) NOT NULL,
    approverPid INT,
    PRIMARY KEY (resId, plannedStart),
    FOREIGN KEY (madeByPid) REFERENCES Person(pid),
    FOREIGN KEY (projectCode) REFERENCES ResearchProject(code),
    FOREIGN KEY (approverPid) REFERENCES Person(pid) ON DELETE SET NULL
) ENGINE=InnoDB
PARTITION BY RANGE COLUMNS(plannedStart) (
    PARTITION p2025q1 VALUES LESS THAN ('2025-04-01'),
    PARTITION p2025q2 VALUES LESS THAN ('2025-07-01'),
    PARTITION p2025q3 VALUES LESS THAN ('2025-10-01'),
    PARTITION p2025q4 VALUES LESS THAN ('2026-01-01'),
    PARTITION p2026q1 VALUES LESS THAN ('2026-04-01'),
    PARTITION p2026q2 VALUES LESS THAN ('2026-07-01'),
    PARTITION p2026q3 VALUES LESS THAN ('2026-10-01'),
    PARTITION p2026q4 VALUES LESS THAN ('2027-01-01'),
    PARTITION pmax    VALUES LESS THAN (MAXVALUE)
);
*/

-- Attempt (c): Succeeds - composite Primary key (resId, plannedStart), no foreign keys
DROP TABLE IF EXISTS ReservationP;

CREATE TABLE ReservationP (
    resId INT NOT NULL,
    submissionTS TIMESTAMP NOT NULL,
    plannedStart DATETIME NOT NULL,
    plannedEnd TIMESTAMP NOT NULL,
    purpose VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    madeByPid INT NOT NULL,
    projectCode VARCHAR(50) NOT NULL,
    approverPid INT,
    PRIMARY KEY (resId, plannedStart)
) ENGINE=InnoDB
PARTITION BY RANGE COLUMNS(plannedStart) (
    PARTITION p2025q1 VALUES LESS THAN ('2025-04-01'),
    PARTITION p2025q2 VALUES LESS THAN ('2025-07-01'),
    PARTITION p2025q3 VALUES LESS THAN ('2025-10-01'),
    PARTITION p2025q4 VALUES LESS THAN ('2026-01-01'),
    PARTITION p2026q1 VALUES LESS THAN ('2026-04-01'),
    PARTITION p2026q2 VALUES LESS THAN ('2026-07-01'),
    PARTITION p2026q3 VALUES LESS THAN ('2026-10-01'),
    PARTITION p2026q4 VALUES LESS THAN ('2027-01-01'),
    PARTITION pmax    VALUES LESS THAN (MAXVALUE)
);

-- Load 1.2M rows into ReservationP
INSERT INTO ReservationP
SELECT * FROM Reservation;

-- Task 16: Partition Pruning & Query Performance

-- Query 1a: Unpartitioned baseline (full scan)

EXPLAIN SELECT COUNT(*)
FROM Reservation IGNORE INDEX (ix_cover)
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

SELECT COUNT(*)
FROM Reservation IGNORE INDEX (ix_cover)
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

-- Query 1b: Single-quarter pruning (p2026q3)
EXPLAIN SELECT COUNT(*)
FROM ReservationP
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

SELECT COUNT(*)
FROM ReservationP
WHERE plannedStart >= '2026-07-01' AND plannedStart < '2026-10-01';

-- Query 2: Non-prunable function on plannedStart (scans all 9 partitions)
EXPLAIN SELECT COUNT(*)
FROM ReservationP
WHERE MONTH(plannedStart) = 9;

SELECT COUNT(*)
FROM ReservationP
WHERE MONTH(plannedStart) = 9;

-- Task 17: Partition Statistics & ANALYZE TABLE

-- Check estimated row counts before ANALYZE TABLE
SELECT PARTITION_NAME,
       TABLE_ROWS
FROM information_schema.PARTITIONS
WHERE TABLE_SCHEMA = 'rlms_perf'
  AND TABLE_NAME = 'ReservationP';

-- Refresh partition statistics
ANALYZE TABLE ReservationP;

-- Check estimated row counts after ANALYZE TABLE
SELECT PARTITION_NAME,
       TABLE_ROWS
FROM information_schema.PARTITIONS
WHERE TABLE_SCHEMA = 'rlms_perf'
  AND TABLE_NAME = 'ReservationP';

-- Task 18: Archival - DELETE vs. DROP PARTITION

-- (a) Row-by-row deletion and restoration for Q1 2025
DELETE FROM ReservationP
WHERE plannedStart < '2025-04-01';

INSERT INTO ReservationP
SELECT * FROM Reservation
WHERE plannedStart < '2025-04-01';

-- (b) Drop the partition and its tablespace
ALTER TABLE ReservationP
DROP PARTITION p2025q1;
