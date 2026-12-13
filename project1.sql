DROP VIEW IF EXISTS ExportHMDA;
DROP TABLE IF EXISTS Preliminary;
DROP TABLE IF EXISTS RawHMDA;


CREATE TABLE RawHMDA (
    import_order BIGSERIAL,

    as_of_year TEXT,
    respondent_id TEXT,
    agency_name TEXT,
    agency_abbr TEXT,
    agency_code TEXT,
    loan_type_name TEXT,
    loan_type TEXT,
    property_type_name TEXT,
    property_type TEXT,
    loan_purpose_name TEXT,
    loan_purpose TEXT,
    owner_occupancy_name TEXT,
    owner_occupancy TEXT,
    loan_amount_000s TEXT,
    preapproval_name TEXT,
    preapproval TEXT,
    action_taken_name TEXT,
    action_taken TEXT,
    msamd_name TEXT,
    msamd TEXT,
    state_name TEXT,
    state_abbr TEXT,
    state_code TEXT,
    county_name TEXT,
    county_code TEXT,
    census_tract_number TEXT,
    applicant_ethnicity_name TEXT,
    applicant_ethnicity TEXT,
    co_applicant_ethnicity_name TEXT,
    co_applicant_ethnicity TEXT,
    applicant_race_name_1 TEXT,
    applicant_race_1 TEXT,
    applicant_race_name_2 TEXT,
    applicant_race_2 TEXT,
    applicant_race_name_3 TEXT,
    applicant_race_3 TEXT,
    applicant_race_name_4 TEXT,
    applicant_race_4 TEXT,
    applicant_race_name_5 TEXT,
    applicant_race_5 TEXT,
    co_applicant_race_name_1 TEXT,
    co_applicant_race_1 TEXT,
    co_applicant_race_name_2 TEXT,
    co_applicant_race_2 TEXT,
    co_applicant_race_name_3 TEXT,
    co_applicant_race_3 TEXT,
    co_applicant_race_name_4 TEXT,
    co_applicant_race_4 TEXT,
    co_applicant_race_name_5 TEXT,
    co_applicant_race_5 TEXT,
    applicant_sex_name TEXT,
    applicant_sex TEXT,
    co_applicant_sex_name TEXT,
    co_applicant_sex TEXT,
    applicant_income_000s TEXT,
    purchaser_type_name TEXT,
    purchaser_type TEXT,
    denial_reason_name_1 TEXT,
    denial_reason_1 TEXT,
    denial_reason_name_2 TEXT,
    denial_reason_2 TEXT,
    denial_reason_name_3 TEXT,
    denial_reason_3 TEXT,
    rate_spread TEXT,
    hoepa_status_name TEXT,
    hoepa_status TEXT,
    lien_status_name TEXT,
    lien_status TEXT,
    edit_status_name TEXT,
    edit_status TEXT,
    sequence_number TEXT,
    population TEXT,
    minority_population TEXT,
    hud_median_family_income TEXT,
    tract_to_msamd_income TEXT,
    number_of_owner_occupied_units TEXT,
    number_of_1_to_4_family_units TEXT,
    application_date_indicator TEXT
);


\copy RawHMDA (as_of_year, respondent_id, agency_name, agency_abbr, agency_code, loan_type_name, loan_type, property_type_name, property_type, loan_purpose_name, loan_purpose, owner_occupancy_name, owner_occupancy, loan_amount_000s, preapproval_name, preapproval, action_taken_name, action_taken, msamd_name, msamd, state_name, state_abbr, state_code, county_name, county_code, census_tract_number, applicant_ethnicity_name, applicant_ethnicity, co_applicant_ethnicity_name, co_applicant_ethnicity, applicant_race_name_1, applicant_race_1, applicant_race_name_2, applicant_race_2, applicant_race_name_3, applicant_race_3, applicant_race_name_4, applicant_race_4, applicant_race_name_5, applicant_race_5, co_applicant_race_name_1, co_applicant_race_1, co_applicant_race_name_2, co_applicant_race_2, co_applicant_race_name_3, co_applicant_race_3, co_applicant_race_name_4, co_applicant_race_4, co_applicant_race_name_5, co_applicant_race_5, applicant_sex_name, applicant_sex, co_applicant_sex_name, co_applicant_sex, applicant_income_000s, purchaser_type_name, purchaser_type, denial_reason_name_1, denial_reason_1, denial_reason_name_2, denial_reason_2, denial_reason_name_3, denial_reason_3, rate_spread, hoepa_status_name, hoepa_status, lien_status_name, lien_status, edit_status_name, edit_status, sequence_number, population, minority_population, hud_median_family_income, tract_to_msamd_income, number_of_owner_occupied_units, number_of_1_to_4_family_units, application_date_indicator) FROM 'hmda_2017_nj_all-records_labels.csv' WITH (FORMAT CSV, HEADER);


CREATE TABLE Preliminary AS
SELECT
    NULLIF(as_of_year, '')::INTEGER AS as_of_year,
    respondent_id,
    agency_name,
    agency_abbr,
    NULLIF(agency_code, '')::INTEGER AS agency_code,

    loan_type_name,
    NULLIF(loan_type, '')::INTEGER AS loan_type,

    property_type_name,
    NULLIF(property_type, '')::INTEGER AS property_type,

    loan_purpose_name,
    NULLIF(loan_purpose, '')::INTEGER AS loan_purpose,

    owner_occupancy_name,
    NULLIF(owner_occupancy, '')::INTEGER AS owner_occupancy,

    NULLIF(loan_amount_000s, '')::INTEGER AS loan_amount_000s,

    preapproval_name,
    NULLIF(preapproval, '')::INTEGER AS preapproval,

    action_taken_name,
    NULLIF(action_taken, '')::INTEGER AS action_taken,

    msamd_name,
    NULLIF(msamd, '')::INTEGER AS msamd,

    state_name,
    state_abbr,
    NULLIF(state_code, '')::INTEGER AS state_code,

    county_name,
    NULLIF(county_code, '')::INTEGER AS county_code,

    census_tract_number,

    applicant_ethnicity_name,
    NULLIF(applicant_ethnicity, '')::INTEGER AS applicant_ethnicity,

    co_applicant_ethnicity_name,
    NULLIF(co_applicant_ethnicity, '')::INTEGER AS co_applicant_ethnicity,

    applicant_race_name_1,
    NULLIF(applicant_race_1, '')::INTEGER AS applicant_race_1,

    applicant_race_name_2,
    NULLIF(applicant_race_2, '')::INTEGER AS applicant_race_2,

    applicant_race_name_3,
    NULLIF(applicant_race_3, '')::INTEGER AS applicant_race_3,

    applicant_race_name_4,
    NULLIF(applicant_race_4, '')::INTEGER AS applicant_race_4,

    applicant_race_name_5,
    NULLIF(applicant_race_5, '')::INTEGER AS applicant_race_5,

    co_applicant_race_name_1,
    NULLIF(co_applicant_race_1, '')::INTEGER AS co_applicant_race_1,

    co_applicant_race_name_2,
    NULLIF(co_applicant_race_2, '')::INTEGER AS co_applicant_race_2,

    co_applicant_race_name_3,
    NULLIF(co_applicant_race_3, '')::INTEGER AS co_applicant_race_3,

    co_applicant_race_name_4,
    NULLIF(co_applicant_race_4, '')::INTEGER AS co_applicant_race_4,

    co_applicant_race_name_5,
    NULLIF(co_applicant_race_5, '')::INTEGER AS co_applicant_race_5,

    applicant_sex_name,
    NULLIF(applicant_sex, '')::INTEGER AS applicant_sex,

    co_applicant_sex_name,
    NULLIF(co_applicant_sex, '')::INTEGER AS co_applicant_sex,

    NULLIF(applicant_income_000s, '')::INTEGER AS applicant_income_000s,

    purchaser_type_name,
    NULLIF(purchaser_type, '')::INTEGER AS purchaser_type,

    denial_reason_name_1,
    NULLIF(denial_reason_1, '')::INTEGER AS denial_reason_1,

    denial_reason_name_2,
    NULLIF(denial_reason_2, '')::INTEGER AS denial_reason_2,

    denial_reason_name_3,
    NULLIF(denial_reason_3, '')::INTEGER AS denial_reason_3,

    NULLIF(rate_spread, '')::NUMERIC AS rate_spread,

    hoepa_status_name,
    NULLIF(hoepa_status, '')::INTEGER AS hoepa_status,

    lien_status_name,
    NULLIF(lien_status, '')::INTEGER AS lien_status,

    edit_status_name,
    NULLIF(edit_status, '')::INTEGER AS edit_status,

    import_order::INTEGER AS sequence_number,

    NULLIF(population, '')::INTEGER AS population,
    NULLIF(minority_population, '')::NUMERIC AS minority_population,
    NULLIF(hud_median_family_income, '')::INTEGER AS hud_median_family_income,
    NULLIF(tract_to_msamd_income, '')::NUMERIC AS tract_to_msamd_income,
    NULLIF(number_of_owner_occupied_units, '')::INTEGER AS number_of_owner_occupied_units,
    NULLIF(number_of_1_to_4_family_units, '')::INTEGER AS number_of_1_to_4_family_units,
    NULLIF(application_date_indicator, '')::INTEGER AS application_date_indicator

FROM RawHMDA
ORDER BY import_order;


ALTER TABLE Preliminary
ADD PRIMARY KEY (sequence_number);


CREATE TABLE Location (
    location_id SERIAL PRIMARY KEY,
    county_code INTEGER,
    msamd INTEGER,
    state_code INTEGER,
    census_tract_number TEXT,
    population INTEGER,
    minority_population NUMERIC,
    hud_median_family_income INTEGER,
    tract_to_msamd_income NUMERIC,
    number_of_owner_occupied_units INTEGER,
    number_of_1_to_4_family_units INTEGER
);

INSERT INTO Location (
    county_code,
    msamd,
    state_code,
    census_tract_number,
    population,
    minority_population,
    hud_median_family_income,
    tract_to_msamd_income,
    number_of_owner_occupied_units,
    number_of_1_to_4_family_units
)
SELECT DISTINCT
    county_code,
    msamd,
    state_code,
    census_tract_number,
    population,
    minority_population,
    hud_median_family_income,
    tract_to_msamd_income,
    number_of_owner_occupied_units,
    number_of_1_to_4_family_units
FROM Preliminary;

CREATE INDEX idx_location_attributes ON Location (
    county_code,
    msamd,
    state_code,
    census_tract_number,
    population,
    minority_population,
    hud_median_family_income,
    tract_to_msamd_income,
    number_of_owner_occupied_units,
    number_of_1_to_4_family_units
);


ALTER TABLE Preliminary
ADD COLUMN location_id INTEGER;

UPDATE Preliminary AS p
SET location_id = l.location_id
FROM Location AS l
WHERE p.county_code IS NOT DISTINCT FROM l.county_code
  AND p.msamd IS NOT DISTINCT FROM l.msamd
  AND p.state_code IS NOT DISTINCT FROM l.state_code
  AND p.census_tract_number IS NOT DISTINCT FROM l.census_tract_number
  AND p.population IS NOT DISTINCT FROM l.population
  AND p.minority_population IS NOT DISTINCT FROM l.minority_population
  AND p.hud_median_family_income IS NOT DISTINCT FROM l.hud_median_family_income
  AND p.tract_to_msamd_income IS NOT DISTINCT FROM l.tract_to_msamd_income
  AND p.number_of_owner_occupied_units IS NOT DISTINCT FROM l.number_of_owner_occupied_units
  AND p.number_of_1_to_4_family_units IS NOT DISTINCT FROM l.number_of_1_to_4_family_units;

CREATE TABLE ApplicantRace (
    application_id INTEGER NOT NULL,
    race_number INTEGER NOT NULL,
    race_code INTEGER NOT NULL,
    PRIMARY KEY (application_id, race_number)
);

INSERT INTO ApplicantRace (application_id, race_number, race_code)
SELECT sequence_number, 1, applicant_race_1
FROM Preliminary WHERE applicant_race_1 IS NOT NULL
UNION ALL
SELECT sequence_number, 2, applicant_race_2
FROM Preliminary WHERE applicant_race_2 IS NOT NULL
UNION ALL
SELECT sequence_number, 3, applicant_race_3
FROM Preliminary WHERE applicant_race_3 IS NOT NULL
UNION ALL
SELECT sequence_number, 4, applicant_race_4
FROM Preliminary WHERE applicant_race_4 IS NOT NULL
UNION ALL
SELECT sequence_number, 5, applicant_race_5
FROM Preliminary WHERE applicant_race_5 IS NOT NULL;

CREATE TABLE CoApplicantRace (
    application_id INTEGER NOT NULL,
    race_number INTEGER NOT NULL,
    race_code INTEGER NOT NULL,
    PRIMARY KEY (application_id, race_number)
);

INSERT INTO CoApplicantRace (application_id, race_number, race_code)
SELECT sequence_number, 1, co_applicant_race_1
FROM Preliminary WHERE co_applicant_race_1 IS NOT NULL
UNION ALL
SELECT sequence_number, 2, co_applicant_race_2
FROM Preliminary WHERE co_applicant_race_2 IS NOT NULL
UNION ALL
SELECT sequence_number, 3, co_applicant_race_3
FROM Preliminary WHERE co_applicant_race_3 IS NOT NULL
UNION ALL
SELECT sequence_number, 4, co_applicant_race_4
FROM Preliminary WHERE co_applicant_race_4 IS NOT NULL
UNION ALL
SELECT sequence_number, 5, co_applicant_race_5
FROM Preliminary WHERE co_applicant_race_5 IS NOT NULL;

CREATE TABLE DenialReason (
    application_id INTEGER NOT NULL,
    reason_number INTEGER NOT NULL,
    reason_code INTEGER NOT NULL,
    PRIMARY KEY (application_id, reason_number)
);

INSERT INTO DenialReason (application_id, reason_number, reason_code)
SELECT sequence_number, 1, denial_reason_1
FROM Preliminary WHERE denial_reason_1 IS NOT NULL
UNION ALL
SELECT sequence_number, 2, denial_reason_2
FROM Preliminary WHERE denial_reason_2 IS NOT NULL
UNION ALL
SELECT sequence_number, 3, denial_reason_3
FROM Preliminary WHERE denial_reason_3 IS NOT NULL;


CREATE TABLE LoanType (
    loan_type INTEGER PRIMARY KEY,
    loan_type_name TEXT
);

INSERT INTO LoanType (loan_type, loan_type_name)
SELECT
    loan_type,
    MIN(loan_type_name)
FROM Preliminary
WHERE loan_type IS NOT NULL
GROUP BY loan_type;


CREATE TABLE PropertyType (
    property_type INTEGER PRIMARY KEY,
    property_type_name TEXT
);

INSERT INTO PropertyType
SELECT property_type, MIN(property_type_name)
FROM Preliminary
WHERE property_type IS NOT NULL
GROUP BY property_type;

CREATE TABLE LoanPurpose (
    loan_purpose INTEGER PRIMARY KEY,
    loan_purpose_name TEXT
);

INSERT INTO LoanPurpose
SELECT loan_purpose, MIN(loan_purpose_name)
FROM Preliminary
WHERE loan_purpose IS NOT NULL
GROUP BY loan_purpose;

CREATE TABLE OwnerOccupancy (
    owner_occupancy INTEGER PRIMARY KEY,
    owner_occupancy_name TEXT
);

INSERT INTO OwnerOccupancy
SELECT owner_occupancy, MIN(owner_occupancy_name)
FROM Preliminary
WHERE owner_occupancy IS NOT NULL
GROUP BY owner_occupancy;

CREATE TABLE Preapproval (
    preapproval INTEGER PRIMARY KEY,
    preapproval_name TEXT
);

INSERT INTO Preapproval
SELECT preapproval, MIN(preapproval_name)
FROM Preliminary
WHERE preapproval IS NOT NULL
GROUP BY preapproval;


CREATE TABLE ActionTaken (
    action_taken INTEGER PRIMARY KEY,
    action_taken_name TEXT
);

INSERT INTO ActionTaken
SELECT action_taken, MIN(action_taken_name)
FROM Preliminary
WHERE action_taken IS NOT NULL
GROUP BY action_taken;

CREATE TABLE Ethnicity (
    ethnicity_code INTEGER PRIMARY KEY,
    ethnicity_name TEXT
);

INSERT INTO Ethnicity
SELECT ethnicity_code, MIN(ethnicity_name)
FROM (
    SELECT applicant_ethnicity AS ethnicity_code, applicant_ethnicity_name AS ethnicity_name FROM Preliminary
    UNION ALL
    SELECT co_applicant_ethnicity, co_applicant_ethnicity_name FROM Preliminary
) AS ethnicities
WHERE ethnicity_code IS NOT NULL
GROUP BY ethnicity_code;

CREATE TABLE Sex (
    sex_code INTEGER PRIMARY KEY,
    sex_name TEXT
);

INSERT INTO Sex
SELECT sex_code, MIN(sex_name)
FROM (
    SELECT applicant_sex AS sex_code, applicant_sex_name AS sex_name FROM Preliminary
    UNION ALL
    SELECT co_applicant_sex, co_applicant_sex_name FROM Preliminary
) AS sexes
WHERE sex_code IS NOT NULL
GROUP BY sex_code;

CREATE TABLE PurchaserType (
    purchaser_type INTEGER PRIMARY KEY,
    purchaser_type_name TEXT
);

INSERT INTO PurchaserType
SELECT purchaser_type, MIN(purchaser_type_name)
FROM Preliminary
WHERE purchaser_type IS NOT NULL
GROUP BY purchaser_type;

CREATE TABLE HOEPAStatus (
    hoepa_status INTEGER PRIMARY KEY,
    hoepa_status_name TEXT
);

INSERT INTO HOEPAStatus
SELECT hoepa_status, MIN(hoepa_status_name)
FROM Preliminary
WHERE hoepa_status IS NOT NULL
GROUP BY hoepa_status;

CREATE TABLE LienStatus (
    lien_status INTEGER PRIMARY KEY,
    lien_status_name TEXT
);

INSERT INTO LienStatus
SELECT lien_status, MIN(lien_status_name)
FROM Preliminary
WHERE lien_status IS NOT NULL
GROUP BY lien_status;


CREATE TABLE RaceType (
    race_code INTEGER PRIMARY KEY,
    race_name TEXT
);

INSERT INTO RaceType
SELECT race_code, MIN(race_name)
FROM (
    SELECT applicant_race_1 AS race_code, applicant_race_name_1 AS race_name FROM Preliminary
    UNION ALL
    SELECT applicant_race_2, applicant_race_name_2 FROM Preliminary
    UNION ALL
    SELECT applicant_race_3, applicant_race_name_3 FROM Preliminary
    UNION ALL
    SELECT applicant_race_4, applicant_race_name_4 FROM Preliminary
    UNION ALL
    SELECT applicant_race_5, applicant_race_name_5 FROM Preliminary
    UNION ALL
    SELECT co_applicant_race_1, co_applicant_race_name_1 FROM Preliminary
    UNION ALL
    SELECT co_applicant_race_2, co_applicant_race_name_2 FROM Preliminary
    UNION ALL
    SELECT co_applicant_race_3, co_applicant_race_name_3 FROM Preliminary
    UNION ALL
    SELECT co_applicant_race_4, co_applicant_race_name_4 FROM Preliminary
    UNION ALL
    SELECT co_applicant_race_5, co_applicant_race_name_5 FROM Preliminary
) AS races
WHERE race_code IS NOT NULL
GROUP BY race_code;

CREATE TABLE DenialReasonType (
    reason_code INTEGER PRIMARY KEY,
    reason_name TEXT
);

INSERT INTO DenialReasonType
SELECT reason_code, MIN(reason_name)
FROM (
    SELECT denial_reason_1 AS reason_code, denial_reason_name_1 AS reason_name FROM Preliminary
    UNION ALL
    SELECT denial_reason_2, denial_reason_name_2 FROM Preliminary
    UNION ALL
    SELECT denial_reason_3, denial_reason_name_3 FROM Preliminary
) AS reasons
WHERE reason_code IS NOT NULL
GROUP BY reason_code;


CREATE TABLE Agency (
    agency_code INTEGER PRIMARY KEY,
    agency_name TEXT,
    agency_abbr TEXT
);

INSERT INTO Agency
SELECT agency_code, MIN(agency_name), MIN(agency_abbr)
FROM Preliminary
WHERE agency_code IS NOT NULL
GROUP BY agency_code;

CREATE TABLE State (
    state_code INTEGER PRIMARY KEY,
    state_name TEXT,
    state_abbr TEXT
);

INSERT INTO State
SELECT state_code, MIN(state_name), MIN(state_abbr)
FROM Preliminary
WHERE state_code IS NOT NULL
GROUP BY state_code;

CREATE TABLE County (
    state_code INTEGER,
    county_code INTEGER,
    county_name TEXT,
    PRIMARY KEY (state_code, county_code)
);

INSERT INTO County
SELECT state_code, county_code, MIN(county_name)
FROM Preliminary
WHERE state_code IS NOT NULL
  AND county_code IS NOT NULL
GROUP BY state_code, county_code;

CREATE TABLE MSAMD (
    msamd INTEGER PRIMARY KEY,
    msamd_name TEXT
);

INSERT INTO MSAMD
SELECT msamd, MIN(msamd_name)
FROM Preliminary
WHERE msamd IS NOT NULL
GROUP BY msamd;


ALTER TABLE County
ADD FOREIGN KEY (state_code)
REFERENCES State(state_code);

ALTER TABLE Location
ADD FOREIGN KEY (state_code)
REFERENCES State(state_code);

ALTER TABLE Location
ADD FOREIGN KEY (state_code, county_code)
REFERENCES County(state_code, county_code);

ALTER TABLE Location
ADD FOREIGN KEY (msamd)
REFERENCES MSAMD(msamd);

CREATE TABLE Application AS
SELECT
    sequence_number AS application_id,
    location_id,
    as_of_year,
    respondent_id,
    agency_code,
    loan_type,
    property_type,
    loan_purpose,
    owner_occupancy,
    loan_amount_000s,
    preapproval,
    action_taken,
    applicant_ethnicity,
    co_applicant_ethnicity,
    applicant_sex,
    co_applicant_sex,
    applicant_income_000s,
    purchaser_type,
    rate_spread,
    hoepa_status,
    lien_status,
    edit_status,
    application_date_indicator
FROM Preliminary;

ALTER TABLE Application
ADD PRIMARY KEY (application_id);

ALTER TABLE Application
ALTER COLUMN location_id SET NOT NULL;

ALTER TABLE Application
ADD CONSTRAINT fk_application_location
FOREIGN KEY (location_id)
REFERENCES Location(location_id);


ALTER TABLE Application
ADD FOREIGN KEY (agency_code)
REFERENCES Agency(agency_code);

ALTER TABLE Application
ADD FOREIGN KEY (loan_type)
REFERENCES LoanType(loan_type);

ALTER TABLE Application
ADD FOREIGN KEY (property_type)
REFERENCES PropertyType(property_type);

ALTER TABLE Application
ADD FOREIGN KEY (loan_purpose)
REFERENCES LoanPurpose(loan_purpose);

ALTER TABLE Application
ADD FOREIGN KEY (owner_occupancy)
REFERENCES OwnerOccupancy(owner_occupancy);

ALTER TABLE Application
ADD FOREIGN KEY (preapproval)
REFERENCES Preapproval(preapproval);

ALTER TABLE Application
ADD FOREIGN KEY (action_taken)
REFERENCES ActionTaken(action_taken);

ALTER TABLE Application
ADD FOREIGN KEY (applicant_ethnicity)
REFERENCES Ethnicity(ethnicity_code);

ALTER TABLE Application
ADD FOREIGN KEY (co_applicant_ethnicity)
REFERENCES Ethnicity(ethnicity_code);

ALTER TABLE Application
ADD FOREIGN KEY (applicant_sex)
REFERENCES Sex(sex_code);

ALTER TABLE Application
ADD FOREIGN KEY (co_applicant_sex)
REFERENCES Sex(sex_code);

ALTER TABLE Application
ADD FOREIGN KEY (purchaser_type)
REFERENCES PurchaserType(purchaser_type);

ALTER TABLE Application
ADD FOREIGN KEY (hoepa_status)
REFERENCES HOEPAStatus(hoepa_status);

ALTER TABLE Application
ADD FOREIGN KEY (lien_status)
REFERENCES LienStatus(lien_status);


ALTER TABLE ApplicantRace
ADD FOREIGN KEY (application_id)
REFERENCES Application(application_id);

ALTER TABLE ApplicantRace
ADD FOREIGN KEY (race_code)
REFERENCES RaceType(race_code);

ALTER TABLE CoApplicantRace
ADD FOREIGN KEY (application_id)
REFERENCES Application(application_id);

ALTER TABLE CoApplicantRace
ADD FOREIGN KEY (race_code)
REFERENCES RaceType(race_code);

ALTER TABLE DenialReason
ADD FOREIGN KEY (application_id)
REFERENCES Application(application_id);

ALTER TABLE DenialReason
ADD FOREIGN KEY (reason_code)
REFERENCES DenialReasonType(reason_code);



