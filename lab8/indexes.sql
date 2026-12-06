USE rlms_perf;

-- Task 8: Test an index on status alone.
CREATE INDEX ix_status ON Reservation (status);

-- Task 9: Remove the low-selectivity index after comparing the scan.
DROP INDEX ix_status ON Reservation;

-- Task 10: Test equality first.
CREATE INDEX ix_comp1 ON Reservation (status, plannedStart);
-- Task 10: Remove the first candidate before testing the second.
DROP INDEX ix_comp1 ON Reservation;

-- Task 10: Test range first.
CREATE INDEX ix_comp2 ON Reservation (plannedStart, status);
-- Task 10: Remove the range-first candidate.
DROP INDEX ix_comp2 ON Reservation;

-- Task 11: Keep the covering index for W2 and W3.
CREATE INDEX ix_cover ON Reservation (status, plannedStart, plannedEnd);
