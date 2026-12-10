SELECT 
    e.employee_id,
    e.first_name || ' ' || e.last_name AS barber_name,
    p.position_name,
    COUNT(DISTINCT a.appointment_id) AS visits_count,
    SUM(ad.quantity * ad.actual_price) AS total_revenue
FROM Employees e
JOIN Positions p ON e.position_id = p.position_id
JOIN Appointments a ON e.employee_id = a.employee_id
JOIN Appointment_Details ad ON a.appointment_id = ad.appointment_id
WHERE a.payment_status = 'Оплачено'
GROUP BY e.employee_id, barber_name, p.position_name
HAVING SUM(ad.quantity * ad.actual_price) > 2000
ORDER BY total_revenue DESC;

SELECT 
    s.service_id,
    s.service_name,
    SUM(ad.quantity) AS times_ordered,
    SUM(ad.quantity * ad.actual_price) AS total_service_income
FROM Services s
JOIN Appointment_Details ad ON s.service_id = ad.service_id
JOIN Appointments a ON ad.appointment_id = a.appointment_id
WHERE a.payment_status = 'Оплачено'
GROUP BY s.service_id, s.service_name
HAVING SUM(ad.quantity) >= 2
ORDER BY times_ordered DESC, total_service_income DESC;

SELECT 
    a.appointment_id,
    a.appointment_datetime,
    c.first_name || ' ' || c.last_name AS client_name,
    e.last_name AS barber_last_name,
    SUM(s.duration_min * ad.quantity) AS total_duration_min,
    SUM(ad.actual_price * ad.quantity) AS check_sum,
    a.payment_status
FROM Appointments a
JOIN Clients c ON a.client_id = c.client_id
JOIN Employees e ON a.employee_id = e.employee_id
JOIN Appointment_Details ad ON a.appointment_id = ad.appointment_id
JOIN Services s ON ad.service_id = s.service_id
GROUP BY a.appointment_id, a.appointment_datetime, client_name, barber_last_name, a.payment_status
HAVING SUM(ad.actual_price * ad.quantity) > 0
ORDER BY a.appointment_datetime DESC;

SELECT 
    c.client_id,
    c.first_name || ' ' || c.last_name AS client_name,
    c.phone,
    COUNT(a.appointment_id) AS visits_count
FROM Clients c
JOIN Appointments a ON c.client_id = a.client_id
GROUP BY c.client_id, client_name, c.phone
HAVING COUNT(a.appointment_id) > 1
ORDER BY visits_count DESC;

SELECT 
    a.payment_method,
    COUNT(DISTINCT a.appointment_id) AS checks_count,
    SUM(ad.quantity * ad.actual_price) AS total_amount,
    ROUND(SUM(ad.quantity * ad.actual_price) / COUNT(DISTINCT a.appointment_id), 2) AS avg_check
FROM Appointments a
JOIN Appointment_Details ad ON a.appointment_id = ad.appointment_id
WHERE a.payment_status = 'Оплачено'
GROUP BY a.payment_method
HAVING SUM(ad.quantity * ad.actual_price) > 0
ORDER BY total_amount DESC;




SELECT 
    a.appointment_id,
    a.appointment_datetime,
    c.first_name || ' ' || c.last_name AS client_name,
    c.phone AS client_phone,
    e.first_name || ' ' || e.last_name AS barber_name,
    p.position_name,
    a.payment_status,
    COALESCE(a.payment_method, 'Не указан') AS payment_method
FROM Appointments a
JOIN Clients c ON a.client_id = c.client_id
JOIN Employees e ON a.employee_id = e.employee_id
JOIN Positions p ON e.position_id = p.position_id;

SELECT * FROM v_admin_schedule ORDER BY appointment_datetime;




CREATE OR REPLACE PROCEDURE close_appointment(
    p_appointment_id INT,
    p_payment_method VARCHAR
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Appointments WHERE appointment_id = p_appointment_id) THEN
        RAISE EXCEPTION 'Запись с ID % не найдена', p_appointment_id;
    END IF;

    UPDATE Appointments
    SET payment_status = 'Оплачено',
        payment_method = p_payment_method
    WHERE appointment_id = p_appointment_id;
END;
$$;

CALL close_appointment(11, 'Карта');
SELECT * FROM Appointments WHERE appointment_id = 11;




CREATE TABLE IF NOT EXISTS Price_Audit_Log (
    log_id SERIAL PRIMARY KEY,
    service_id INT NOT NULL,
    service_name VARCHAR(150),
    old_price DECIMAL(10, 2),
    new_price DECIMAL(10, 2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION log_service_price_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    IF NEW.price <> OLD.price THEN
        INSERT INTO Price_Audit_Log (service_id, service_name, old_price, new_price)
        VALUES (OLD.service_id, OLD.service_name, OLD.price, NEW.price);
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_audit_service_price
AFTER UPDATE ON Services
FOR EACH ROW
EXECUTE FUNCTION log_service_price_change();

UPDATE Services SET price = 2000.00 WHERE service_id = 1;
SELECT * FROM Price_Audit_Log;
