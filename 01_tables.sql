CREATE SCHEMA recon;

-- Invoices: money to be collected
CREATE TABLE recon.invoices (
    id         SERIAL PRIMARY KEY,
    invoice_no TEXT UNIQUE NOT NULL,
    client     TEXT NOT NULL,
    amount     NUMERIC(12,2) NOT NULL,
    status     TEXT NOT NULL DEFAULT 'PENDING'
);

-- Bank entries: payments received
CREATE TABLE recon.bank_entries (
    id         SERIAL PRIMARY KEY,
    narration  TEXT NOT NULL,
    amount     NUMERIC(12,2) NOT NULL,
    invoice_id INT REFERENCES recon.invoices(id)  -- empty until matched
);

-- Corrections: human decisions, used as feedback memory
CREATE TABLE recon.corrections (
    id        SERIAL PRIMARY KEY,
    narration TEXT NOT NULL,
    client    TEXT NOT NULL
);

-- Dummy data
INSERT INTO recon.invoices (invoice_no, client, amount) VALUES
('INV-101', 'Sharma Traders',  45000),
('INV-102', 'Sharma Textiles', 45000),
('INV-103', 'Verma Infotech',  18000);