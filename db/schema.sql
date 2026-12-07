
CREATE TABLE IF NOT EXISTS churches (
    ch_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    church_name TEXT NOT NULL,
    church_email TEXT,
    church_phone TEXT,
    country TEXT,
    church_address TEXT,
    church_website TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status BOOLEAN DEFAULT TRUE
);



CREATE TABLE IF NOT EXISTS users (
    user_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    email TEXT NOT NULL,
    password TEXT NOT NULL,
    role TEXT NOT NULL,
    ch_id INTEGER NOT NULL,
    email_verified BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status BOOLEAN DEFAULT TRUE
);



CREATE TABLE IF NOT EXISTS subscriptions (
    subs_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    subscription_plan TEXT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status BOOLEAN DEFAULT TRUE
);



CREATE TABLE IF NOT EXISTS login_logs (
    login_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL,
    email TEXT NOT NULL,
    role TEXT,
    ip_address TEXT,
    device_info TEXT,
    status BOOLEAN DEFAULT TRUE,
    logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS application_logs (
    applog_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INTEGER,
    ch_id INTEGER,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    level TEXT,
    error_code TEXT,
    error_message TEXT,
    description TEXT,
    app_log_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS members (
    member_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    middle_name TEXT,
    preferred_name TEXT,
    email TEXT,
    phone_number TEXT,
    gender TEXT,
    dob DATE,
    street_address TEXT,
    city TEXT,
    postal_code TEXT,
    country TEXT,
    address TEXT,
    family_id INTEGER,
    relationship_to_head TEXT,
    membership_status TEXT DEFAULT 'Visitor',
    first_attended_date DATE,
    baptism_status TEXT,
    baptism_date DATE,
    previous_church TEXT,
    ministry TEXT,
    emergency_contact TEXT,
    notes TEXT,
    status BOOLEAN DEFAULT TRUE,
    joined_date DATE DEFAULT CURRENT_DATE,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS families (
    family_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    family_name TEXT NOT NULL,
    head_member_id INTEGER NOT NULL,
    street_address TEXT,
    city TEXT,
    notes TEXT,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS donations (
    donation_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    donor_type TEXT NOT NULL CHECK(donor_type IN ('Member', 'Guest')),
    member_id INTEGER,
    guest_first_name TEXT,
    guest_last_name TEXT,
    guest_email TEXT,
    guest_phone TEXT,
    amount NUMERIC(10, 2) NOT NULL,
    donation_purpose_id INTEGER NOT NULL,
    purpose_code TEXT NOT NULL,
    fund_id INTEGER NOT NULL,
    purpose_category TEXT NOT NULL,
    payment_id INTEGER,
    notes TEXT,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS donation_payments (
    donpay_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    amount NUMERIC(10, 2) NOT NULL,
    payment_method TEXT NOT NULL CHECK(payment_method IN ('Cash', 'Credit/Debit Card', 'Cheque', 'Online Payment')),
    cash_received NUMERIC(10, 2),
    cash_change NUMERIC(10, 2),
    online_payment_provider TEXT CHECK(online_payment_provider IN ('PayPal', 'Stripe', 'UPI')),
    online_payment_reference TEXT,
    sender_name TEXT,
    cheque_number TEXT,
    cheque_name TEXT,
    cheque_date DATE,
    card_type TEXT,
    card_reference TEXT,
    account_id INTEGER,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS accounts (
    acct_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    account_name TEXT NOT NULL,
    account_type TEXT NOT NULL CHECK(account_type IN ('Cash Account', 'Bank Account', 'Savings Account', 'Fixed Deposit', 'Accounts Receivable', 'Other Asset', 'Accounts Payable', 'Loans', 'Credit Card', 'Accrued Expenses', 'Other Liability', 'Unrestricted Net Assets', 'Restricted Net Assets', 'Designated Net Assets', 'Retained Earnings/Accumulated Surplus', 'Other Net Assets/Equity', 'Income', 'Expense')),
    account_code TEXT NOT NULL,
    status TEXT NOT NULL CHECK(status IN ('Active', 'Inactive')),
    opening_balance NUMERIC(10, 2) NOT NULL,
    current_balance NUMERIC(10, 2) NOT NULL,
    opening_date DATE NOT NULL,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS account_transfers (
    transfer_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    from_account_id INTEGER NOT NULL,
    to_account_id INTEGER NOT NULL,
    transfer_type TEXT NOT NULL,
    transfer_amount NUMERIC(10, 2) NOT NULL,
    transfer_reason TEXT NOT NULL,
    transfer_reference TEXT,
    transfer_date DATE NOT NULL,
    transfer_notes TEXT,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS savings_accounts (
    saving_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    bank_account_id INTEGER NOT NULL,
    interest_rate NUMERIC(10, 2) NOT NULL,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS bank_accounts (
    bank_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    bank_name TEXT NOT NULL,
    branch_name TEXT NOT NULL,
    account_holder_name TEXT NOT NULL,
    account_number TEXT NOT NULL,
    ifsc_code TEXT NOT NULL,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS payment_method_routing (
    route_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    payment_method TEXT NOT NULL,
    account_id INTEGER,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(ch_id, payment_method)
);



CREATE TABLE IF NOT EXISTS fixed_deposits (
    fd_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    fixed_deposit_number TEXT NOT NULL,
    principal_amount NUMERIC(10, 2) NOT NULL,
    interest_rate NUMERIC(10, 2) NOT NULL,
    interest_earned NUMERIC(10, 2) NOT NULL,
    maturity_value NUMERIC(10, 2) NOT NULL,
    deposit_date INTEGER NOT NULL,
    maturity_date DATE NOT NULL,
    bank_name TEXT NOT NULL,
    branch_name TEXT NOT NULL,
    account_holder_name TEXT NOT NULL,
    account_number TEXT NOT NULL,
    ifsc_code TEXT NOT NULL,
    linked_account_id INTEGER NOT NULL,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS loans (
    loan_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    lender_name TEXT NOT NULL,
    loan_reference TEXT NOT NULL,
    loan_amount NUMERIC(10, 2) NOT NULL,
    interest_rate NUMERIC(10, 2) NOT NULL,
    interest_type TEXT NOT NULL,
    start_date DATE NOT NULL,
    maturity_date DATE NOT NULL,
    repayment_frequency TEXT NOT NULL,
    link_payment_account_id INTEGER NOT NULL,
    monthly_installment NUMERIC(10, 2) NOT NULL,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS credit_cards (
    ccard_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    card_issuer TEXT NOT NULL,
    card_reference TEXT NOT NULL,
    description TEXT,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS accrued_expenses (
    accrued_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    expense_category TEXT NOT NULL,
    description TEXT NOT NULL,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS other_liabilities (
    liab_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    liability_description TEXT NOT NULL,
    notes TEXT,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS unrestricted_net_assets (
    unr_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    description TEXT NOT NULL,
    notes TEXT,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS restricted_net_assets (
    res_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    restriction_name TEXT NOT NULL,
    restriction_purpose TEXT NOT NULL,
    restriction_description TEXT NOT NULL,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS designated_net_assets (
    des_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    designation_name TEXT NOT NULL,
    designation_purpose TEXT NOT NULL,
    description TEXT NOT NULL,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS retained_earnings (
    retained_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    description TEXT NOT NULL,
    notes TEXT,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS other_equity (
    equity_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    equity_description TEXT NOT NULL,
    notes TEXT,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS donation_purposes (
    dpurpose_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    purpose_code TEXT NOT NULL,
    purpose_name TEXT,
    purpose_category TEXT NOT NULL,
    fund_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS expense_purposes (
    epurpose_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    purpose_code TEXT NOT NULL,
    expense_purpose TEXT,
    purpose_category TEXT NOT NULL,
    fund_id INTEGER NOT NULL,
    account_id INTEGER NOT NULL,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS funds (
    fund_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    fund_name TEXT NOT NULL,
    fund_code TEXT NOT NULL UNIQUE,
    fund_type TEXT NOT NULL,
    fund_description TEXT,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS journal_entries (
    entry_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    entry_date DATE NOT NULL,
    entry_type TEXT NOT NULL CHECK(entry_type IN ('Donation', 'Expense', 'Account Transfer', 'Fund Transfer', 'Fixed Deposit', 'Interest', 'Refund', 'Opening Balance', 'Closing Entry', 'Adjustment')),
    status TEXT NOT NULL DEFAULT 'posted' CHECK(status IN ('draft', 'approved', 'posted', 'reversed')),
    source_table TEXT,
    source_id INTEGER,
    reference_no TEXT,
    memo TEXT,
    period_id INTEGER,
    reversal_of INTEGER REFERENCES journal_entries(entry_id),
    reversal_reason TEXT,
    logged_by TEXT NOT NULL,
    approved_by TEXT,
    posted_by TEXT,
    posted_at TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS journal_lines (
    line_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    entry_id INTEGER NOT NULL REFERENCES journal_entries(entry_id) ON DELETE CASCADE,
    ch_id INTEGER NOT NULL,
    line_no INTEGER NOT NULL,
    account_id INTEGER NOT NULL REFERENCES accounts(acct_id),
    fund_id INTEGER REFERENCES funds(fund_id),
    purpose_kind TEXT CHECK(purpose_kind IN ('donation', 'expense')),
    purpose_id INTEGER,
    debit NUMERIC(10, 2) NOT NULL DEFAULT 0,
    credit NUMERIC(10, 2) NOT NULL DEFAULT 0,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT journal_lines_amounts_not_negative CHECK(debit >= 0 AND credit >= 0),
    CONSTRAINT journal_lines_single_sided CHECK(NOT (debit > 0 AND credit > 0)),
    CONSTRAINT journal_lines_amount_not_zero CHECK(debit + credit > 0)
);



CREATE INDEX IF NOT EXISTS idx_journal_entries_church_date
    ON journal_entries (ch_id, entry_date);

CREATE INDEX IF NOT EXISTS idx_journal_entries_source
    ON journal_entries (source_table, source_id);

CREATE INDEX IF NOT EXISTS idx_journal_lines_entry
    ON journal_lines (entry_id);

CREATE INDEX IF NOT EXISTS idx_journal_lines_account
    ON journal_lines (ch_id, account_id);

CREATE INDEX IF NOT EXISTS idx_journal_lines_fund
    ON journal_lines (ch_id, fund_id);



CREATE TABLE IF NOT EXISTS fund_transfers (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    from_fund_id INTEGER NOT NULL REFERENCES funds(fund_id) ON DELETE CASCADE,
    to_fund_id INTEGER NOT NULL REFERENCES funds(fund_id) ON DELETE CASCADE,
    transfer_amount NUMERIC(10, 2) NOT NULL,
    transfer_reason TEXT,
    reference_number TEXT,
    transfer_date DATE NOT NULL,
    note TEXT,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS budgets (
    budget_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    purpose_id INTEGER NOT NULL REFERENCES donation_purposes(dpurpose_id) ON DELETE CASCADE,
    budget_amount NUMERIC(10, 2) NOT NULL,
    budget_period TEXT NOT NULL,
    budget_start_date DATE NOT NULL,
    budget_end_date DATE NOT NULL,
    budget_purpose TEXT NOT NULL,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS expenses (
    expense_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    date TEXT NOT NULL,
    amount NUMERIC(10, 2) NOT NULL,
    expense_purpose TEXT NOT NULL,
    category TEXT NOT NULL,
    payment_method TEXT NOT NULL CHECK(payment_method IN ('Cash Account', 'Credit/Debit Card', 'Cheque', 'Online Payment')),
    payee_name TEXT NOT NULL,
    description TEXT NOT NULL,
    bill_number TEXT,
    approver TEXT NOT NULL,
    note TEXT,
    logged_by TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



CREATE TABLE IF NOT EXISTS events (
    event_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ch_id INTEGER NOT NULL,
    event_name TEXT NOT NULL,
    event_date TEXT NOT NULL,
    event_start_time TEXT NOT NULL,
    event_end_time TEXT NOT NULL,
    event_type TEXT NOT NULL,
    recurring TEXT NOT NULL,
    repeat_interval_days INTEGER,
    description TEXT,
    location TEXT,
    address_notes TEXT,
    location_image_url TEXT,
    organizer TEXT NOT NULL,
    contact_email TEXT,
    contact_phone TEXT,
    budget NUMERIC(10, 2),
    ministry_responsible TEXT,
    donation_purpose TEXT,
    reminder_days INTEGER,
    notify_members TEXT,
    color_tag TEXT,
    attached_files TEXT,
    status TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);



