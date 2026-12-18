-- Paste one labeled block at a time into the specified mysql session.

-- Setup in Session A. Record the initial quantities.
tee part6A.log
USE DBPROJECT;
SELECT labId, consId, quantityOnHand FROM Stocks
WHERE labId = 1 AND consId IN (1, 2) ORDER BY consId;

-- Setup in Session B.
tee part6B.log
USE DBPROJECT;

-- Task 1, step 1 — Session A.
START TRANSACTION;
UPDATE Stocks SET quantityOnHand = quantityOnHand - 1
WHERE labId = 1 AND consId = 1;

-- Task 1, step 2 — Session B.
START TRANSACTION;
UPDATE Stocks SET quantityOnHand = quantityOnHand - 1
WHERE labId = 1 AND consId = 2;

-- Task 1, step 3 — Session A. Leave this statement waiting and switch to Session B.
UPDATE Stocks SET quantityOnHand = quantityOnHand - 1
WHERE labId = 1 AND consId = 2;

-- Task 1, step 4 — Session B. For step 5, record the full error from whichever session gets it.
UPDATE Stocks SET quantityOnHand = quantityOnHand - 1
WHERE labId = 1 AND consId = 1;

-- Task 1, step 6 — Surviving session. Keep LATEST DETECTED DEADLOCK in the log.
SHOW ENGINE INNODB STATUS\G

-- Task 1, step 7 — Surviving session. Roll back and compare with the initial quantities.
ROLLBACK;
SELECT labId, consId, quantityOnHand FROM Stocks
WHERE labId = 1 AND consId IN (1, 2) ORDER BY consId;

-- End of Part 6. Run in both sessions.
notee
