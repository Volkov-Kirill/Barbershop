CREATE ROLE barber_admin WITH LOGIN PASSWORD 'AdminPassword123';
CREATE ROLE barber_operator WITH LOGIN PASSWORD 'OperatorPassword123';

GRANT CONNECT ON DATABASE barber TO barber_admin, barber_operator;
GRANT USAGE ON SCHEMA public TO barber_admin, barber_operator;

GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO barber_admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO barber_admin;

GRANT SELECT ON ALL TABLES IN SCHEMA public TO barber_operator;
GRANT INSERT, UPDATE ON Appointments, Appointment_Details, Clients TO barber_operator;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO barber_operator;

REVOKE DELETE ON ALL TABLES IN SCHEMA public FROM barber_operator;
REVOKE INSERT, UPDATE, DELETE ON Services, Employees, Positions FROM barber_operator;
