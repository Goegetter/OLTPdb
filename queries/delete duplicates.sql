DROP TABLE IF EXISTS #RawReading;
CREATE TABLE #RawReading
(
    RawId       int          NOT NULL PRIMARY KEY,
    SerialNo    varchar(20)  NOT NULL,
    MetricCode  varchar(30)  NOT NULL,
    MetricValue decimal(9,3) NOT NULL,
    ReceivedAt  datetime2(0) NOT NULL
);
INSERT INTO #RawReading (RawId, SerialNo, MetricCode, MetricValue, ReceivedAt) VALUES
    (1, 'OPT-0001', 'INSERTION_LOSS',  1.900, '2026-11-26T10:00:00'),
    (2, 'OPT-0001', 'INSERTION_LOSS',  1.400, '2026-11-26T10:05:00'),
    (3, 'OPT-0001', 'SWITCH_TIME',    18.000, '2026-11-26T10:00:00'),
    (4, 'OPT-0002', 'INSERTION_LOSS',  2.100, '2026-11-26T11:00:00'),
    (5, 'OPT-0002', 'INSERTION_LOSS',  1.500, '2026-11-26T11:00:00'),
    (6, 'OPT-0002', 'SWITCH_TIME',    19.000, '2026-11-26T11:02:00'),
    (7, 'OPT-0002', 'SWITCH_TIME',    31.000, '2026-11-26T11:01:00');

select * from #RawReading;

WITH CTE AS
(
SELECT
*,
RN = ROW_NUMBER() OVER (PARTITION BY SerialNo, MetricCode ORDER BY ReceivedAt DESC, RawId DESC)

FROM #RawReading
)

SELECT * FROM CTE
WHERE CTE.RN > 1;


WITH CTE AS
(
SELECT
*,
RN = ROW_NUMBER() OVER (PARTITION BY SerialNo, MetricCode ORDER BY ReceivedAt DESC, RawId DESC)

FROM #RawReading
)

DELETE FROM CTE
WHERE CTE.RN > 1
