tee part2.log
USE university;
SELECT @@autocommit, @@transaction_isolation;
SELECT resId FROM Reservation WHERE resId = 9;

START TRANSACTION;
INSERT INTO Reservation
    (resId, submissionTS, plannedStart, plannedEnd, purpose, status,
     madeByPid, projectCode, approverPid)
VALUES
    (9, CURRENT_TIMESTAMP, '2026-12-15 09:00:00', '2026-12-17 18:00:00',
     'Benchmark runs', 'Pending', 2, 'P1', NULL);

INSERT INTO Reserves (resId, serialNo) VALUES (9, 'U3');
INSERT INTO Reserves (resId, serialNo) VALUES (9, 'U99');

SELECT COUNT(*) FROM Reservation WHERE resId = 9;
SELECT COUNT(*) FROM Reserves WHERE resId = 9;

ROLLBACK;
SELECT COUNT(*) FROM Reservation WHERE resId = 9;
SELECT COUNT(*) FROM Reserves WHERE resId = 9;

START TRANSACTION;
INSERT INTO Reservation
    (resId, submissionTS, plannedStart, plannedEnd, purpose, status,
     madeByPid, projectCode, approverPid)
VALUES
    (9, CURRENT_TIMESTAMP, '2026-12-15 09:00:00', '2026-12-17 18:00:00',
     'Benchmark runs', 'Pending', 2, 'P1', NULL);

INSERT INTO Reserves (resId, serialNo) VALUES (9, 'U3');
INSERT INTO Reserves (resId, serialNo) VALUES (9, 'U7');

COMMIT;
SELECT * FROM Reservation WHERE resId = 9;
SELECT * FROM Reserves WHERE resId = 9 ORDER BY serialNo;

SELECT quantityOnHand FROM Stocks WHERE labId = 1 AND consId = 1;

START TRANSACTION;
INSERT INTO Consumes (resId, labId, consId, quantityUsed)
VALUES (6, 1, 1, 5.00);

SELECT quantityOnHand FROM Stocks WHERE labId = 1 AND consId = 1;

ROLLBACK;
SELECT quantityOnHand FROM Stocks WHERE labId = 1 AND consId = 1;
SELECT COUNT(*) FROM Consumes
WHERE resId = 6 AND labId = 1 AND consId = 1;

notee
