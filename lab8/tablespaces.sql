USE rlms_perf;
SET time_zone = '+00:00';

-- Task 19: Check file-per-table placement and compare with Task 4.
SHOW VARIABLES LIKE 'innodb_file_per_table';

SELECT FILE_NAME
FROM information_schema.FILES
WHERE FILE_NAME LIKE '%rlms_perf%'
ORDER BY FILE_NAME;

SELECT NAME, ROUND(FILE_SIZE / 1048576, 2) AS sizeMB
FROM information_schema.INNODB_TABLESPACES
WHERE NAME IN ('rlms_perf/Reservation', 'rlms_perf/Reserves');

-- Task 20: Put the archive in a general tablespace.
CREATE TABLESPACE rlms_arch
ADD DATAFILE 'rlms_arch.ibd' ENGINE = InnoDB;

CREATE TABLE ReservationArchive2025Q1 (
    resId INT PRIMARY KEY,
    plannedStart DATETIME NOT NULL,
    plannedEnd TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL,
    madeByPid INT NOT NULL
) ENGINE = InnoDB TABLESPACE rlms_arch;

INSERT INTO ReservationArchive2025Q1
SELECT resId, plannedStart, plannedEnd, status, madeByPid
FROM Reservation
WHERE plannedStart < '2025-04-01';

SELECT COUNT(*) AS archived_rows FROM ReservationArchive2025Q1;

SELECT NAME, SPACE_TYPE
FROM information_schema.INNODB_TABLESPACES
WHERE NAME = 'rlms_arch';

-- Task 20: Run separately to reproduce the expected rejection.
-- ERROR 1478 (HY000): InnoDB : A partitioned table is not allowed in a shared tablespace.
-- ALTER TABLE ReservationP TABLESPACE rlms_arch;
