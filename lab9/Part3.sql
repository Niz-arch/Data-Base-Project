-- Paste one labeled block at a time into the specified mysql session.

-- Setup in Session A.
tee part3A.log
USE DBPROJECT;
SELECT CONNECTION_ID(), @@autocommit, @@transaction_isolation;

-- Setup in Session B.
tee part3B.log
USE DBPROJECT;
SELECT CONNECTION_ID(), @@autocommit, @@transaction_isolation;

-- Task 1, step 1 — Session A. Leave the transaction open.
START TRANSACTION;
UPDATE Stocks SET quantityOnHand = quantityOnHand - 5
WHERE labId = 1 AND consId = 1;
SELECT quantityOnHand FROM Stocks WHERE labId = 1 AND consId = 1;

-- Task 1, step 2 — Session B, outside an explicit transaction.
SELECT quantityOnHand FROM Stocks WHERE labId = 1 AND consId = 1;

-- Task 1, step 3 — Session B.
START TRANSACTION;
SELECT quantityOnHand FROM Stocks WHERE labId = 1 AND consId = 1;

-- Task 1, step 4 — Session A.
COMMIT;

-- Task 1, step 5 — Session B.
SELECT quantityOnHand FROM Stocks WHERE labId = 1 AND consId = 1;

-- Task 1, step 6 — Session B.
COMMIT;
SELECT quantityOnHand FROM Stocks WHERE labId = 1 AND consId = 1;

-- Task 1, step 7 — Session A. Restore the stock.
UPDATE Stocks SET quantityOnHand = quantityOnHand + 5
WHERE labId = 1 AND consId = 1;

-- Task 2, step 1 — Session A.
START TRANSACTION;
SELECT resId, status FROM Reservation WHERE resId = 9 FOR UPDATE;

-- Task 2, step 2 — Session B. When the SELECT waits, switch to Session A.
START TRANSACTION;
SELECT resId, status FROM Reservation WHERE resId = 9 FOR UPDATE;

-- Task 2, step 3 — Session A.
UPDATE Reservation SET status = 'Approved', approverPid = 3
WHERE resId = 9;
COMMIT;

-- Task 2, step 4 — Session B. Record the SELECT result, then roll back.
ROLLBACK;

-- End of Part 3. Run in both sessions.
notee
