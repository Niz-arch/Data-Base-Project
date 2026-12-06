-- ============================================================
-- load_rlms.sql -- Lab 8: bulk-load the generated dataset
--
-- Run from the folder that contains data/ :
--     mysql --local-infile=1 -u root -p rlms_perf
--     mysql> SOURCE load_rlms.sql;
--
-- Requires:  SET GLOBAL local_infile = 1;   (once, as root)
-- Record the time reported for each LOAD DATA statement.
-- ============================================================
SET foreign_key_checks = 0;
SET unique_checks      = 0;
SET autocommit         = 0;

LOAD DATA LOCAL INFILE 'data/Person.csv'            INTO TABLE Person            FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Student.csv'           INTO TABLE Student           FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Employee.csv'          INTO TABLE Employee          FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Academic.csv'          INTO TABLE Academic          FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Administrative.csv'    INTO TABLE Administrative    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Technical.csv'         INTO TABLE Technical         FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Faculty.csv'           INTO TABLE Faculty           FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Advises.csv'           INTO TABLE Advises           FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Laboratory.csv'        INTO TABLE Laboratory        FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Attached.csv'          INTO TABLE Attached          FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/ResearchProject.csv'   INTO TABLE ResearchProject   FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Participates.csv'      INTO TABLE Participates      FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Budget.csv'            INTO TABLE Budget            FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/FundsPrj.csv'          INTO TABLE FundsPrj          FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/FundsLab.csv'          INTO TABLE FundsLab          FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/EquipmentModel.csv'    INTO TABLE EquipmentModel    FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/EquipmentUnit.csv'     INTO TABLE EquipmentUnit     FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Certification.csv'     INTO TABLE Certification     FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Requires.csv'          INTO TABLE Requires          FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Holds.csv'             INTO TABLE Holds             FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Reservation.csv'       INTO TABLE Reservation       FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Reserves.csv'          INTO TABLE Reserves          FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Consumable.csv'        INTO TABLE Consumable        FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Supplier.csv'          INTO TABLE Supplier          FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Supplies.csv'          INTO TABLE Supplies          FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Stocks.csv'            INTO TABLE Stocks            FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Consumes.csv'          INTO TABLE Consumes          FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/Maintenance.csv'       INTO TABLE Maintenance       FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';
LOAD DATA LOCAL INFILE 'data/CalibrationRecord.csv' INTO TABLE CalibrationRecord FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"' LINES TERMINATED BY '\n';

COMMIT;
SET foreign_key_checks = 1;
SET unique_checks      = 1;
SET autocommit         = 1;

-- Refresh optimizer statistics after a bulk load.
ANALYZE TABLE Reservation, Reserves, EquipmentUnit, Consumes;

-- IMPORTANT: re-enabling foreign_key_checks does NOT re-validate rows
-- loaded while it was off. The loader owns integrity: verify it.
-- Both queries must return 0.
SELECT COUNT(*) AS orphan_approvers
FROM Reservation r LEFT JOIN Person p ON p.pid = r.approverPid
WHERE r.approverPid IS NOT NULL AND p.pid IS NULL;

SELECT COUNT(*) AS orphan_supervisors
FROM Employee e LEFT JOIN Employee s ON s.pid = e.supervisorPid
WHERE e.supervisorPid IS NOT NULL AND s.pid IS NULL;

-- Sanity check: row counts.
SELECT 'Person'      AS tbl, COUNT(*) FROM Person
UNION ALL SELECT 'Reservation', COUNT(*) FROM Reservation
UNION ALL SELECT 'Reserves',    COUNT(*) FROM Reserves
UNION ALL SELECT 'Consumes',    COUNT(*) FROM Consumes
UNION ALL SELECT 'Maintenance', COUNT(*) FROM Maintenance;
