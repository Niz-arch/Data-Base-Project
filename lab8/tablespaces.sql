USE rlms_perf;

-- Allows for check on innodb_file_per_table = ON
SHOW VARIABLES LIKE 'innodb_file_per_table';


-- Lists data files of our DB
SELECT FILE_NAME
FROM information_schema.FILES 
WHERE FILE_NAME LIKE '%rlms_perf%';

SELECT NAME, ROUND(FILE_SIZE / 1048576) AS sizeMB
FROM information_schema.INNODB_TABLESPACES
WHERE NAME = 'rlms_perf/reservation';


-- Archived tablespace creation
CREATE TABLESPACE rlms_arch
ADD DATAFILE 'rlms_arch.ibd' ENGINE = InnoDB ;

-- Created table within the latter
CREATE TABLE ReservationArchive2025Q1 (
resId INT PRIMARY KEY ,
plannedStart DATETIME NOT NULL ,
plannedEnd TIMESTAMP NOT NULL ,
status VARCHAR (20) NOT NULL ,
madeByPid INT NOT NULL
) TABLESPACE rlms_arch ;


-- Populated it
INSERT INTO ReservationArchive2025Q1
SELECT resId , plannedStart , plannedEnd , status , madeByPid
FROM Reservation WHERE plannedStart < '2025-04-01';


SELECT NAME , SPACE_TYPE
FROM information_schema . INNODB_TABLESPACES
WHERE NAME = 'rlms_arch';

-- Fails: partitioned tables cannot be assigned to a shared general tablespace
-- ALTER TABLE ReservationP TABLESPACE rlms_arch;
