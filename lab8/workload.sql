-- ============================================================
-- workload.sql -- Lab 8: the RLMS workload under study
-- Run with the slow query log enabled (see Part 2).
-- ============================================================

-- W1. Look up one reservation by its identifier.
SELECT *
FROM Reservation
WHERE resId = 654321;

-- W2. The Dean's monthly report: completed reservations in
--     September 2026 and their average duration in hours.
SELECT COUNT(*) AS nCompleted,
       AVG(TIMESTAMPDIFF(HOUR, plannedStart, plannedEnd)) AS avgHours
FROM Reservation
WHERE status = 'Completed'
  AND plannedStart >= '2026-09-01'
  AND plannedStart <  '2026-10-01';

-- W3. Equipment utilization per laboratory in September 2026.
SELECT l.labId, l.name, COUNT(DISTINCT r.resId) AS nReservations
FROM Reservation r
JOIN Reserves      v ON v.resId    = r.resId
JOIN EquipmentUnit u ON u.serialNo = v.serialNo
JOIN Laboratory    l ON l.labId    = u.labId
WHERE r.status = 'Completed'
  AND r.plannedStart >= '2026-09-01'
  AND r.plannedStart <  '2026-10-01'
GROUP BY l.labId, l.name
ORDER BY nReservations DESC;

-- W4. A nested formulation: which laboratories had at least one
--     completed reservation in September 2026?
SELECT DISTINCT l.name
FROM Laboratory l
WHERE l.labId IN (
    SELECT u.labId
    FROM EquipmentUnit u
    WHERE u.serialNo IN (
        SELECT v.serialNo
        FROM Reserves v
        WHERE v.resId IN (
            SELECT r.resId
            FROM Reservation r
            WHERE r.status = 'Completed'
              AND r.plannedStart >= '2026-09-01'
              AND r.plannedStart <  '2026-10-01')));

-- W5. One researcher's upcoming approved reservations.
SELECT resId, plannedStart, plannedEnd
FROM Reservation
WHERE madeByPid = 12345
  AND status = 'Approved'
  AND plannedStart >= '2026-11-20'
ORDER BY plannedStart;
