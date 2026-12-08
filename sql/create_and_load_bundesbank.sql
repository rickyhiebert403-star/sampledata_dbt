CREATE TABLE IF NOT EXISTS bundesbank_exchange_rates (
  rate_date      DATE          NOT NULL,
  base_currency  CHAR(3)       NOT NULL,
  quote_currency CHAR(3)       NOT NULL,
  rate           DECIMAL(12,3) NULL,
  PRIMARY KEY (rate_date, base_currency, quote_currency)
);

LOAD DATA INFILE '/var/lib/mysql-files/bundesbank_exchange_rates.csv'
INTO TABLE bundesbank_exchange_rates
FIELDS TERMINATED BY ',' LINES TERMINATED BY '\n'
IGNORE 1 LINES
(rate_date, base_currency, quote_currency, @rate)
SET rate = NULLIF(@rate, '');