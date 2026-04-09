-- Q1. Last booked room per user

SELECT user_id, room_no
FROM (
  SELECT user_id, room_no,
         ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY booking_date DESC) as rn
  FROM bookings
) t
WHERE rn = 1;



-- Q2: November bookings total bill

SELECT bc.booking_id, 
       SUM(i.item_rate * bc.item_quantity) AS total_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE MONTH(bc.bill_date) = 11 AND YEAR(bc.bill_date) = 2021
GROUP BY bc.booking_id;


-- Q3: October bills > 1000

SELECT bill_id,
       SUM(i.item_rate * bc.item_quantity) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE MONTH(bc.bill_date) = 10 AND YEAR(bc.bill_date) = 2021
GROUP BY bill_id
HAVING SUM(i.item_rate * bc.item_quantity) > 1000;


-- Q4: Most & least ordered item per month

WITH item_orders AS (
  SELECT 
    MONTH(bill_date) AS month,
    item_id,
    SUM(item_quantity) AS total_qty,
    RANK() OVER (PARTITION BY MONTH(bill_date) ORDER BY SUM(item_quantity) DESC) as rnk_desc,
    RANK() OVER (PARTITION BY MONTH(bill_date) ORDER BY SUM(item_quantity)) as rnk_asc
  FROM booking_commercials
  WHERE YEAR(bill_date) = 2021
  GROUP BY MONTH(bill_date), item_id
)
SELECT * FROM item_orders
WHERE rnk_desc = 1 OR rnk_asc = 1;

-- Q5: Second highest bill per month

WITH bills AS (
  SELECT 
    MONTH(bill_date) AS month,
    user_id,
    SUM(i.item_rate * bc.item_quantity) AS total_bill,
    DENSE_RANK() OVER (PARTITION BY MONTH(bill_date) ORDER BY SUM(i.item_rate * bc.item_quantity) DESC) as rnk
  FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
JOIN bookings b ON bc.booking_id = b.booking_id
  WHERE YEAR(bill_date) = 2021
  GROUP BY MONTH(bill_date), user_id
)
SELECT * FROM bills WHERE rnk = 2;


-- 2. Clinic SQL

-- Revenue per sales channel
SELECT sales_channel, SUM(amount) AS revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel;

-- Top 10 customers

SELECT uid, SUM(amount) AS total_spent
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY uid
ORDER BY total_spent DESC
LIMIT 10;

-- Monthly profit

WITH revenue AS (
  SELECT MONTH(datetime) as month, SUM(amount) as revenue
  FROM clinic_sales
  WHERE YEAR(datetime) = 2021
  GROUP BY MONTH(datetime)
),
expense AS (
  SELECT MONTH(datetime) as month, SUM(amount) as expense
  FROM expenses
  WHERE YEAR(datetime) = 2021
  GROUP BY MONTH(datetime)
)
SELECT r.month, r.revenue, e.expense,
       (r.revenue - e.expense) as profit,
       CASE 
         WHEN (r.revenue - e.expense) > 0 THEN 'Profitable'
         ELSE 'Not Profitable'
       END as status
FROM revenue r
JOIN expense e ON r.month = e.month;

-- For each city  MOST profitable clinic

WITH revenue AS (
  SELECT 
    cid,
    SUM(amount) AS revenue
  FROM clinic_sales
  WHERE MONTH(datetime) = 9 AND YEAR(datetime) = 2021
  GROUP BY cid
),
expense AS (
  SELECT 
    cid,
    SUM(amount) AS expense
  FROM expenses
  WHERE MONTH(datetime) = 9 AND YEAR(datetime) = 2021
  GROUP BY cid
),
profit_calc AS (
  SELECT 
    c.cid,
    c.city,
    (COALESCE(r.revenue,0) - COALESCE(e.expense,0)) AS profit
  FROM clinics c
  LEFT JOIN revenue r ON c.cid = r.cid
  LEFT JOIN expense e ON c.cid = e.cid
),
ranked AS (
  SELECT *,
         RANK() OVER (PARTITION BY city ORDER BY profit DESC) AS rnk
  FROM profit_calc
)
SELECT cid, city, profit
FROM ranked
WHERE rnk = 1;


-- For each state → SECOND LEAST profitable clinic

WITH revenue AS (
  SELECT 
    cid,
    SUM(amount) AS revenue
  FROM clinic_sales
  WHERE MONTH(datetime) = 9 AND YEAR(datetime) = 2021
  GROUP BY cid
),
expense AS (
  SELECT 
    cid,
    SUM(amount) AS expense
  FROM expenses
  WHERE MONTH(datetime) = 9 AND YEAR(datetime) = 2021
  GROUP BY cid
),
profit_calc AS (
  SELECT 
    c.cid,
    c.state,
    (COALESCE(r.revenue,0) - COALESCE(e.expense,0)) AS profit
  FROM clinics c
  LEFT JOIN revenue r ON c.cid = r.cid
  LEFT JOIN expense e ON c.cid = e.cid
),
ranked AS (
  SELECT *,
         DENSE_RANK() OVER (PARTITION BY state ORDER BY profit ASC) AS rnk
  FROM profit_calc
)
SELECT cid, state, profit
FROM ranked
WHERE rnk = 2;