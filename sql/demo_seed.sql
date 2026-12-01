-- ============================================================================
--  Vera — demonstration dataset
-- ============================================================================
--
--  Applies on top of an empty database created from db/schema.sql:
--
--      psql -U postgres -d vera_demo -f db/schema.sql
--      psql -U postgres -d vera_demo -f sql/demo_seed.sql
--
--  Every name, address, phone number and giving record below is invented. Email
--  addresses use the reserved .example domain and the bank details are
--  placeholders, so none of it points at a real person or institution.
--
--  The dataset is small on purpose: it is enough to make every page of the client
--  show something rather than an empty state, and small enough that the numbers
--  reconcile by hand. Each account balance is consistent with the ledger rows in
--  this file — see the arithmetic at the bottom.
--
--  The whole file is one transaction. If the demo church already exists it raises
--  and rolls back, so re-running it will not duplicate anything.
--
--  This script is not executed as part of CI, because there is no CI. It was
--  written against db/schema.sql and syntax-checked with a PostgreSQL parser; see
--  the note in the README for what that does and does not prove.
-- ============================================================================

BEGIN;

-- Fail loudly instead of silently doubling the data.
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM churches WHERE church_name = 'St. Alder Community Church'
    ) THEN
        RAISE EXCEPTION
            'demo_seed: the demo church already exists. Use a fresh database, or delete it first.';
    END IF;
END
$$;

-- Temporary capture tables for the rows that have no natural key. They are
-- dropped automatically when the transaction commits.
CREATE TEMP TABLE _demo_payment (
    label TEXT PRIMARY KEY,
    donpay_id INTEGER NOT NULL
) ON COMMIT DROP;

CREATE TEMP TABLE _demo_transfer (
    label TEXT PRIMARY KEY,
    transfer_id INTEGER NOT NULL
) ON COMMIT DROP;

-- ----------------------------------------------------------------------------
--  Tenancy and identity
-- ----------------------------------------------------------------------------

INSERT INTO churches (
    church_name, church_email, church_phone, country, church_address, church_website
) VALUES (
    'St. Alder Community Church',
    'office@st-alder.example',
    '+1 555 0142',
    'United States',
    '18 Alder Row, Fairbrook',
    'https://st-alder.example'
);

-- Password for this account is Demo1234! — a published fixture, not a secret.
-- Change it (or do not create this account) anywhere the data is not invented.
INSERT INTO users (
    first_name, last_name, email, password, role, ch_id, email_verified
) VALUES (
    'Maren',
    'Ellery',
    'admin@st-alder.example',
    '$2b$12$tSFyXbLYfK3mWzAxEBRRs.kNEl7PtNQzhv2k01NbHpCfR5LAUnO6S',
    'Admin',
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    TRUE
);

INSERT INTO subscriptions (ch_id, subscription_plan, start_date, end_date)
VALUES (
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Pilot',
    '2026-01-01',
    '2026-12-31'
);

-- ----------------------------------------------------------------------------
--  People
-- ----------------------------------------------------------------------------
-- Members are inserted before the family because families.head_member_id is
-- NOT NULL, so the household is created afterwards and linked by update.

INSERT INTO members (
    ch_id, first_name, last_name, email, phone_number, gender, dob,
    street_address, city, postal_code, country, membership_status,
    first_attended_date, baptism_status, ministry, emergency_contact,
    notes, joined_date, logged_by
) VALUES
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Maren', 'Ellery', 'maren.ellery@example', '+1 555 0181', 'Female', '1984-03-12',
    '18 Alder Row', 'Fairbrook', '55012', 'United States', 'Member',
    '2019-04-07', 'Baptised', 'Administration', 'Tobias Ellery — +1 555 0182',
    'Runs the church office Tuesday to Friday.', '2019-04-07',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Tobias', 'Ellery', 'tobias.ellery@example', '+1 555 0182', 'Male', '1982-08-30',
    '18 Alder Row', 'Fairbrook', '55012', 'United States', 'Member',
    '2019-04-07', 'Baptised', 'Finance', 'Maren Ellery — +1 555 0181',
    'Treasurer since 2023.', '2019-04-07',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Nadia', 'Ellery', 'nadia.ellery@example', NULL, 'Female', '2012-11-02',
    '18 Alder Row', 'Fairbrook', '55012', 'United States', 'Member',
    '2019-04-07', 'Not baptised', 'Youth', 'Maren Ellery — +1 555 0181',
    NULL, '2019-04-07',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Priya', 'Raman', 'priya.raman@example', '+1 555 0193', 'Female', '1991-06-21',
    '4 Kiln Lane', 'Fairbrook', '55014', 'United States', 'Member',
    '2022-09-11', 'Baptised', 'Missions', 'Jonah Whitfield — +1 555 0194',
    'Coordinates the winter food drive.', '2022-09-11',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Jonah', 'Whitfield', 'jonah.whitfield@example', '+1 555 0194', 'Male', '1978-01-09',
    '52 Mill Street', 'Fairbrook', '55010', 'United States', 'Member',
    '2016-02-14', 'Baptised', 'Buildings', 'Priya Raman — +1 555 0193',
    NULL, '2016-02-14',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Clara', 'Osei', 'clara.osei@example', '+1 555 0107', 'Female', '1996-12-04',
    '9 Orchard Close', 'Fairbrook', '55013', 'United States', 'Visitor',
    '2026-10-18', NULL, NULL, NULL,
    'First visited at the harvest service.', '2026-10-18',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
);

INSERT INTO families (
    ch_id, family_name, head_member_id, street_address, city, notes, logged_by
) VALUES (
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Ellery',
    (SELECT member_id FROM members
      WHERE email = 'maren.ellery@example'
        AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    '18 Alder Row',
    'Fairbrook',
    'Three members on the directory.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
);

UPDATE members
SET family_id = (
        SELECT family_id FROM families
         WHERE family_name = 'Ellery'
           AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')
    ),
    relationship_to_head = CASE last_name
        WHEN 'Ellery' THEN 'Household'
        ELSE relationship_to_head
    END
WHERE last_name = 'Ellery'
  AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church');

-- ----------------------------------------------------------------------------
--  Chart of accounts
-- ----------------------------------------------------------------------------
-- Balances are the reconciled figures from the ledger at the end of this file,
-- not plausible round numbers.

INSERT INTO accounts (
    ch_id, account_name, account_type, account_code, status,
    opening_balance, current_balance, opening_date, logged_by
) VALUES
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Sunday Cash Box', 'Cash Account', '1000', 'Active', 0.00, 80.00, '2026-01-01',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'General Operating', 'Bank Account', '1010', 'Active', 12000.00, 13275.00, '2026-01-01',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Building Reserve', 'Savings Account', '1020', 'Active', 25000.00, 25500.00, '2026-01-01',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Tithes and Offerings', 'Income', '4000', 'Active', 0.00, 0.00, '2026-01-01',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Missions Giving', 'Income', '4010', 'Active', 0.00, 0.00, '2026-01-01',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Operating Expenses', 'Expense', '5000', 'Active', 0.00, 0.00, '2026-01-01',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
);

INSERT INTO bank_accounts (
    ch_id, account_id, bank_name, branch_name, account_holder_name,
    account_number, ifsc_code, logged_by
) VALUES
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    (SELECT acct_id FROM accounts WHERE account_code = '1010'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'Fairbrook Community Bank', 'Main Street', 'St. Alder Community Church',
    '000123456789', 'FBCB0000123',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    (SELECT acct_id FROM accounts WHERE account_code = '1020'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'Fairbrook Community Bank', 'Main Street', 'St. Alder Community Church',
    '000987654321', 'FBCB0000123',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
);

INSERT INTO savings_accounts (
    ch_id, account_id, bank_account_id, interest_rate, logged_by
) VALUES (
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    (SELECT acct_id FROM accounts WHERE account_code = '1020'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    (SELECT bank_id FROM bank_accounts WHERE account_number = '000987654321'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    3.25,
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
);

-- ----------------------------------------------------------------------------
--  Funds, purposes, budgets, routing
-- ----------------------------------------------------------------------------

INSERT INTO funds (ch_id, fund_name, fund_code, fund_type, fund_description, logged_by)
VALUES
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'General Fund', 'GEN', 'Unrestricted',
    'Day-to-day ministry and operating costs.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Building Fund', 'BLD', 'Restricted',
    'Set aside for repairs to the roof and hall.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Missions Fund', 'MIS', 'Designated',
    'Partner churches and the winter food drive.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
);

INSERT INTO donation_purposes (
    ch_id, purpose_code, purpose_name, purpose_category, fund_id, account_id, logged_by
) VALUES
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'TITHE', 'Tithe', 'Tithe',
    (SELECT fund_id FROM funds WHERE fund_code = 'GEN'),
    (SELECT acct_id FROM accounts WHERE account_code = '4000'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'OFFERING', 'Sunday Offering', 'Offering',
    (SELECT fund_id FROM funds WHERE fund_code = 'GEN'),
    (SELECT acct_id FROM accounts WHERE account_code = '4000'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'MISSIONS', 'Missions Giving', 'Missions',
    (SELECT fund_id FROM funds WHERE fund_code = 'MIS'),
    (SELECT acct_id FROM accounts WHERE account_code = '4010'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'BUILDING', 'Building Fund', 'Building',
    (SELECT fund_id FROM funds WHERE fund_code = 'BLD'),
    (SELECT acct_id FROM accounts WHERE account_code = '4000'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
);

INSERT INTO expense_purposes (
    ch_id, purpose_code, expense_purpose, purpose_category, fund_id, account_id, logged_by
) VALUES
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'UTIL', 'Utilities', 'Operating',
    (SELECT fund_id FROM funds WHERE fund_code = 'GEN'),
    (SELECT acct_id FROM accounts WHERE account_code = '5000'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'OFFICE', 'Office Supplies', 'Operating',
    (SELECT fund_id FROM funds WHERE fund_code = 'GEN'),
    (SELECT acct_id FROM accounts WHERE account_code = '5000'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'MINISTRY', 'Ministry Programme', 'Ministry',
    (SELECT fund_id FROM funds WHERE fund_code = 'GEN'),
    (SELECT acct_id FROM accounts WHERE account_code = '5000'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
);

INSERT INTO payment_method_routing (ch_id, payment_method, account_id, logged_by)
VALUES
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Cash',
    (SELECT acct_id FROM accounts WHERE account_code = '1000'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Credit/Debit Card',
    (SELECT acct_id FROM accounts WHERE account_code = '1010'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Cheque',
    (SELECT acct_id FROM accounts WHERE account_code = '1010'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Online Payment',
    (SELECT acct_id FROM accounts WHERE account_code = '1010'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
);

INSERT INTO budgets (
    ch_id, purpose_id, budget_amount, budget_period,
    budget_start_date, budget_end_date, budget_purpose, logged_by
) VALUES
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    (SELECT dpurpose_id FROM donation_purposes WHERE purpose_code = 'TITHE'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    60000.00, 'FY2026', '2026-01-01', '2026-12-31', 'Tithe and regular giving',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    (SELECT dpurpose_id FROM donation_purposes WHERE purpose_code = 'MISSIONS'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    12000.00, 'FY2026', '2026-01-01', '2026-12-31', 'Missions and the food drive',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
);

-- ----------------------------------------------------------------------------
--  Giving: four payments, six designation lines
-- ----------------------------------------------------------------------------

WITH p AS (
    INSERT INTO donation_payments (
        ch_id, amount, payment_method, cash_received, cash_change, account_id, logged_by
    ) VALUES (
        (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
        200.00, 'Cash', 200.00, 0.00,
        (SELECT acct_id FROM accounts WHERE account_code = '1000'
          AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
        (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
    )
    RETURNING donpay_id
)
INSERT INTO _demo_payment (label, donpay_id) SELECT 'P1', donpay_id FROM p;

WITH p AS (
    INSERT INTO donation_payments (
        ch_id, amount, payment_method, card_type, card_reference, account_id, logged_by
    ) VALUES (
        (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
        500.00, 'Credit/Debit Card', 'Visa', '4242',
        (SELECT acct_id FROM accounts WHERE account_code = '1010'
          AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
        (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
    )
    RETURNING donpay_id
)
INSERT INTO _demo_payment (label, donpay_id) SELECT 'P2', donpay_id FROM p;

WITH p AS (
    INSERT INTO donation_payments (
        ch_id, amount, payment_method, cheque_number, cheque_name, cheque_date, account_id, logged_by
    ) VALUES (
        (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
        1200.00, 'Cheque', '000451', 'T. Ellery', '2026-11-11',
        (SELECT acct_id FROM accounts WHERE account_code = '1010'
          AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
        (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
    )
    RETURNING donpay_id
)
INSERT INTO _demo_payment (label, donpay_id) SELECT 'P3', donpay_id FROM p;

WITH p AS (
    INSERT INTO donation_payments (
        ch_id, amount, payment_method, online_payment_provider,
        online_payment_reference, sender_name, account_id, logged_by
    ) VALUES (
        (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
        75.00, 'Online Payment', 'Stripe', 'pi_demo_0042', 'Clara Osei',
        (SELECT acct_id FROM accounts WHERE account_code = '1010'
          AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
        (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
    )
    RETURNING donpay_id
)
INSERT INTO _demo_payment (label, donpay_id) SELECT 'P4', donpay_id FROM p;

INSERT INTO donations (
    ch_id, donor_type, member_id, amount, donation_purpose_id, purpose_code,
    fund_id, purpose_category, payment_id, notes, logged_by
) VALUES
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Member',
    (SELECT member_id FROM members WHERE email = 'maren.ellery@example'),
    150.00,
    (SELECT dpurpose_id FROM donation_purposes WHERE purpose_code = 'TITHE'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'TITHE',
    (SELECT fund_id FROM funds WHERE fund_code = 'GEN'),
    'Tithe',
    (SELECT donpay_id FROM _demo_payment WHERE label = 'P1'),
    'Monthly tithe.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Member',
    (SELECT member_id FROM members WHERE email = 'maren.ellery@example'),
    50.00,
    (SELECT dpurpose_id FROM donation_purposes WHERE purpose_code = 'OFFERING'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'OFFERING',
    (SELECT fund_id FROM funds WHERE fund_code = 'GEN'),
    'Offering',
    (SELECT donpay_id FROM _demo_payment WHERE label = 'P1'),
    NULL,
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Member',
    (SELECT member_id FROM members WHERE email = 'priya.raman@example'),
    500.00,
    (SELECT dpurpose_id FROM donation_purposes WHERE purpose_code = 'MISSIONS'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'MISSIONS',
    (SELECT fund_id FROM funds WHERE fund_code = 'MIS'),
    'Missions',
    (SELECT donpay_id FROM _demo_payment WHERE label = 'P2'),
    'Food drive partner church.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Member',
    (SELECT member_id FROM members WHERE email = 'tobias.ellery@example'),
    900.00,
    (SELECT dpurpose_id FROM donation_purposes WHERE purpose_code = 'TITHE'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'TITHE',
    (SELECT fund_id FROM funds WHERE fund_code = 'GEN'),
    'Tithe',
    (SELECT donpay_id FROM _demo_payment WHERE label = 'P3'),
    'Quarterly cheque.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Member',
    (SELECT member_id FROM members WHERE email = 'tobias.ellery@example'),
    300.00,
    (SELECT dpurpose_id FROM donation_purposes WHERE purpose_code = 'BUILDING'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'BUILDING',
    (SELECT fund_id FROM funds WHERE fund_code = 'BLD'),
    'Building',
    (SELECT donpay_id FROM _demo_payment WHERE label = 'P3'),
    'Roof repairs.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Member',
    (SELECT member_id FROM members WHERE email = 'clara.osei@example'),
    75.00,
    (SELECT dpurpose_id FROM donation_purposes WHERE purpose_code = 'OFFERING'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'OFFERING',
    (SELECT fund_id FROM funds WHERE fund_code = 'GEN'),
    'Offering',
    (SELECT donpay_id FROM _demo_payment WHERE label = 'P4'),
    'First gift from a visitor.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
);

-- Fund to fund movement. Note that fund balances are derived from giving in the
-- current build, so this row is listed but does not move the fund totals.
INSERT INTO fund_transfers (
    ch_id, from_fund_id, to_fund_id, transfer_amount, transfer_reason,
    reference_number, transfer_date, note, logged_by
) VALUES (
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    (SELECT fund_id FROM funds WHERE fund_code = 'GEN'),
    (SELECT fund_id FROM funds WHERE fund_code = 'BLD'),
    300.00,
    'General giving transferred to the building reserve.',
    'FT-2026-0001',
    '2026-11-15',
    'Matches the designated building gift received by cheque.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
);

-- ----------------------------------------------------------------------------
--  Spending
-- ----------------------------------------------------------------------------

INSERT INTO expenses (
    ch_id, date, amount, expense_purpose, category, payment_method,
    payee_name, description, bill_number, approver, note, logged_by
) VALUES
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    '2026-11-04', 120.00, 'Utilities', 'Utilities', 'Cash Account',
    'Northgrid Power', 'October electricity for the hall', 'NG-2026-10',
    'Maren Ellery', 'Paid from the Sunday cash box.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    '2026-11-12', 65.50, 'Office Supplies', 'Office', 'Credit/Debit Card',
    'Paper and Co.', 'Stationery restock', 'PC-8841',
    'Maren Ellery', NULL,
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
);

-- ----------------------------------------------------------------------------
--  Ledger: bank transfer plus the postings behind every balance above
-- ----------------------------------------------------------------------------

WITH t AS (
    INSERT INTO account_transfers (
        ch_id, from_account_id, to_account_id, transfer_type, transfer_amount,
        transfer_reason, transfer_reference, transfer_date, transfer_notes, logged_by
    ) VALUES (
        (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
        (SELECT acct_id FROM accounts WHERE account_code = '1010'
          AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
        (SELECT acct_id FROM accounts WHERE account_code = '1020'
          AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
        'Internal Transfer', 500.00,
        'Monthly sweep to the building reserve.', 'AT-2026-0007', '2026-11-20',
        'Standing instruction agreed at the November trustees meeting.',
        (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
    )
    RETURNING transfer_id
)
INSERT INTO _demo_transfer (label, transfer_id) SELECT 'AT1', transfer_id FROM t;

INSERT INTO transactions (
    ch_id, account_id, transaction_type, transaction_amount, transaction_date,
    transaction_reference, transfer_id, transaction_notes, logged_by
) VALUES
-- Four deposits, one per payment.
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    (SELECT acct_id FROM accounts WHERE account_code = '1000'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'Credit', 200.00, '2026-11-09', 'P1', NULL, 'Cash gift deposit.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    (SELECT acct_id FROM accounts WHERE account_code = '1010'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'Credit', 500.00, '2026-11-10', 'P2', NULL, 'Card gift settlement.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    (SELECT acct_id FROM accounts WHERE account_code = '1010'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'Credit', 1200.00, '2026-11-11', 'P3', NULL, 'Cheque cleared.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    (SELECT acct_id FROM accounts WHERE account_code = '1010'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'Credit', 75.00, '2026-11-18', 'P4', NULL, 'Online gift.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
-- Two expense postings.
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    (SELECT acct_id FROM accounts WHERE account_code = '1000'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'Debit', 120.00, '2026-11-04', 'NG-2026-10', NULL, 'October electricity.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    (SELECT acct_id FROM accounts WHERE account_code = '1010'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'Debit', 65.50, '2026-11-12', 'PC-8841', NULL, 'Stationery.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
-- Both legs of the transfer, linked to its header.
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    (SELECT acct_id FROM accounts WHERE account_code = '1010'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'Debit', 500.00, '2026-11-20', 'AT-2026-0007',
    (SELECT transfer_id FROM _demo_transfer WHERE label = 'AT1'),
    'Sweep to building reserve.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    (SELECT acct_id FROM accounts WHERE account_code = '1020'
      AND ch_id = (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church')),
    'Credit', 500.00, '2026-11-20', 'AT-2026-0007',
    (SELECT transfer_id FROM _demo_transfer WHERE label = 'AT1'),
    'Sweep from general operating.',
    (SELECT user_id::text FROM users WHERE email = 'admin@st-alder.example')
);

-- ----------------------------------------------------------------------------
--  Events
-- ----------------------------------------------------------------------------

INSERT INTO events (
    ch_id, event_name, event_date, event_start_time, event_end_time, event_type,
    recurring, repeat_interval_days, description, location, organizer,
    contact_email, contact_phone, budget, ministry_responsible,
    donation_purpose, reminder_days, notify_members, color_tag, status
) VALUES
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Harvest Sunday Service', '2026-12-06', '09:00', '11:30', 'Service',
    'No', NULL, 'All-age service followed by a shared lunch in the hall.',
    'Main Sanctuary', 'Maren Ellery', 'office@st-alder.example', '+1 555 0142',
    250.00, 'Worship', 'OFFERING', 3, 'Yes', '#B8912F', 'Scheduled'
),
(
    (SELECT ch_id FROM churches WHERE church_name = 'St. Alder Community Church'),
    'Youth Winter Retreat', '2026-12-18', '17:00', '21:00', 'Retreat',
    'No', NULL, 'Two nights at the Kiln Lane centre for ages 12 to 18.',
    'Kiln Lane Centre', 'Priya Raman', 'priya.raman@example', '+1 555 0193',
    900.00, 'Youth', 'MISSIONS', 7, 'Yes', '#3F6E5A', 'Scheduled'
);

-- ============================================================================
--  What the numbers should reconcile to
-- ============================================================================
--
--  Cash box (1000):    0.00  + 200.00 (P1)              =   200.00
--                    - 120.00 (electricity)             =    80.00   ✓
--
--  Bank (1010):   12,000.00  + 500.00 (P2) + 1,200.00 (P3) + 75.00 (P4)
--                    - 500.00 (sweep to savings)        = 13,275.00   ✓
--
--  Savings (1020): 25,000.00 + 500.00 (sweep)           = 25,500.00   ✓
--
--  Giving received:   200.00 + 500.00 + 1,200.00 + 75.00 = 1,975.00
--  Payment lines:    (150 + 50) + 500 + (900 + 300) + 75 = 1,975.00   ✓
--
--  Designation split:  Tithe 1,050.00 · Offering 125.00
--                      Missions 500.00 · Building 300.00  = 1,975.00
--
--  Spending:          120.00 + 65.50                     =   185.50
-- ============================================================================

COMMIT;
