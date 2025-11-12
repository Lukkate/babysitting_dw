
/* ==============================
   2) INSERT SAMPLE DATA + ETL
   ============================== */

USE babysitting_dw;

-- ---------- OLTP sample data ----------
INSERT INTO Customer VALUES
(301, 'กิตติชัย อินทร', '24 ถ.เพชรบุรีตัดใหม่, กทม', '0911112233', '2024-02-01'),
(302, 'ศศิธร ศรีวงศ์', '101 ซ.สุขาภิบาล, สมุทรปราการ', '0922223344', '2024-03-15'),
(303, 'ธนวรรณ ทองสุก', '99 ม.6 เชียงราย', '0933334455', '2024-04-10'),
(304, 'วีระยุทธ ชื่นใจ', '55 ถ.พระราม 9, กทม', '0944445566', '2024-01-05'),
(305, 'ปาริชาติ สร้อยคำ', '88/2 ถ.รัตนาธิเบศร์, นนทบุรี', '0955556677', '2024-05-20');

INSERT INTO Club VALUES
(11, 'Bright Minds Club', 'ลาดพร้าว', '021234567', 'กทม', 'พงศ์ภัค ชินวัตร'),
(12, 'Little Explorers', 'เชียงใหม่', '053123456', 'ภาคเหนือ', 'นุชจรี ศิริเวช'),
(13, 'Happy Kids Center', 'ขอนแก่น', '043987654', 'ภาคอีสาน', 'นฤดล โชคดี'),
(14, 'Rising Stars', 'บางแค', '024567890', 'กทม', 'ปภาวี สุธรรม'),
(15, 'Smart Steps Club', 'โคราช', '044556677', 'ภาคอีสาน', 'อดิศักดิ์ โพธิ์ทอง');

INSERT INTO Employee VALUES
(401, 'ชนิดา ใจดี', 'Babysitter', '2023-09-10', 11, '0961111222'),
(402, 'เกรียงไกร สวนสันต์', 'Babysitter', '2023-07-05', 12, '0962222333'),
(403, 'วาสนา ศักดิ์สุวรรณ', 'Babysitter', '2024-01-20', 13, '0963333444'),
(404, 'ปริญญา ทองพูล', 'Babysitter', '2023-06-18', 11, '0964444555'),
(405, 'เพ็ญนภา ชูศรี', 'Babysitter', '2024-02-10', 15, '0965555666');

INSERT INTO JobType VALUES
(1, 'Basic Care', 145.00),
(2, 'Special Needs', 150.00),
(3, 'Overnight Stay', 155.00);

INSERT INTO Job VALUES
(1001, 301, 401, 11, 1, '2024-02-01', '08:00', '11:00', 435.00, 'Completed'),
(1002, 302, 402, 12, 2, '2024-02-02', '10:00', '12:00', 300.00, 'Completed'),
(1003, 303, 403, 13, 1, '2024-02-03', '09:00', '12:00', 465.00, 'Completed'),
(1004, 304, 401, 11, 3, '2024-02-04', '07:00', '11:00', 580.00, 'Completed'),
(1005, 305, 405, 15, 2, '2024-02-05', '13:00', '16:00', 405.00, 'Completed');

-- ---------- ETL: Load Dims ----------
INSERT INTO customer_dim (
    customer_id, customer_name, customer_address,
    customer_phone, registration_date,
    effective_date, expiry_date, current_flag
)
SELECT
    CustomerID,
    CustomerName,
    Address,
    Phone,
    RegDate,
    RegDate,
    DATE_ADD(RegDate, INTERVAL 1 YEAR),
    'Y'
FROM Customer;

INSERT INTO club_dim (
    club_id, club_name, club_location, club_manager
)
SELECT
    ClubID,
    ClubName,
    Address,
    ManagerName
FROM Club;

-- Use BaseRate of JobTypeID = 1 as starting hourly_rate
INSERT INTO employee_dim (
    employee_id, employee_name, club_id,
    employee_phone, hire_date, hourly_rate
)
SELECT
    e.EmployeeID,
    e.EmployeeName,
    e.ClubID,
    e.Phone,
    e.HireDate,
    jt.BaseRate
FROM Employee e
JOIN JobType jt ON jt.JobTypeID = 1;

-- ---------- date_dim ----------
INSERT INTO date_dim (
    date_key, full_date, day_of_week, day_name,
    day_of_month, month, month_name, quarter, year, is_weekend
)
VALUES
(20240201, '2024-02-01', 5, 'Thursday', 1, 2, 'February', 1, 2024, 'N'),
(20240202, '2024-02-02', 6, 'Friday',   2, 2, 'February', 1, 2024, 'N'),
(20240203, '2024-02-03', 7, 'Saturday', 3, 2, 'February', 1, 2024, 'Y'),
(20240204, '2024-02-04', 1, 'Sunday',   4, 2, 'February', 1, 2024, 'Y'),
(20240205, '2024-02-05', 2, 'Monday',   5, 2, 'February', 1, 2024, 'N');

-- ---------- Load Fact ----------
INSERT INTO babysitting_fact (
    customer_key, employee_key, club_key,
    date_key, amount_paid, hours_worked
)
SELECT
    cd.customer_key,
    ed.employee_key,
    cld.club_key,
    CAST(DATE_FORMAT(j.`Date`, '%Y%m%d') AS UNSIGNED),
    j.Amount,
    ROUND(
        TIMESTAMPDIFF(MINUTE, CONCAT(j.`Date`, ' ', j.TimeBegin), CONCAT(j.`Date`, ' ', j.TimeEnd)) / 60,
        2
    ) AS hours_worked
FROM Job j
JOIN customer_dim cd ON cd.customer_id = j.CustomerID
JOIN employee_dim ed ON ed.employee_id = j.EmployeeID
JOIN club_dim cld     ON cld.club_id     = j.ClubID;
