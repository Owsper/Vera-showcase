from fastapi import APIRouter, HTTPException, Depends
import src.server.database.finance_db as fdb
from src.server.security.token_verifier import get_current_user

router = APIRouter(prefix="/finance")

@router.post("/create_account_transfer")
def create_account_transfer(account_transfer_data: dict, token_verifier: int = Depends(get_current_user)) -> int:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    from_account_id = account_transfer_data['from_account_id']
    to_account_id = account_transfer_data['to_account_id']
    transfer_type = account_transfer_data['transfer_type']
    transfer_amount = account_transfer_data['transfer_amount']
    transfer_reason = account_transfer_data['transfer_reason']
    transfer_reference = account_transfer_data['reference_number']
    transfer_date = account_transfer_data['transfer_date']
    transfer_notes = account_transfer_data['transfer_notes']
    logged_by = token_verifier['user_id']

    transfer_id = fdb.create_account_transfer(ch_id, from_account_id, to_account_id, transfer_type, transfer_amount, transfer_reason, transfer_reference, transfer_date, transfer_notes, logged_by)

    return transfer_id



@router.get("/get_transfer_no")
def get_transfer_no(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    return fdb.get_transfer_no()

@router.get("/list_transfer_accounts")
def list_transfer_accounts(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return fdb.list_transfer_accounts(ch_id)

@router.post("/create_account")
def create_account(account_data: dict, token_verifier: int = Depends(get_current_user)) -> int:


    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_name = account_data['account_name']
    account_type = account_data['account_type']
    account_code = account_data['account_code']
    status = account_data['status']
    opening_balance = account_data['opening_balance']
    current_balance = account_data['current_balance']
    opening_date = account_data['opening_date']
    logged_by = token_verifier['user_id']

    account_id = fdb.create_account(ch_id, account_name, account_type, account_code, status, opening_balance, current_balance, opening_date, logged_by)

    return account_id


@router.post("/create_bank_account")
def create_bank_account(account_data: dict, token_verifier: int = Depends(get_current_user)) -> int:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_id = account_data['account_id']
    bank_name = account_data['bank_name']
    branch_name = account_data['branch_name']
    account_holder_name = account_data['account_holder_name']
    account_number = account_data['account_number']
    ifsc_code = account_data['ifsc_code']
    logged_by = token_verifier['user_id']

    bank_account_id = fdb.create_bank_account(ch_id, account_id, bank_name, branch_name, account_holder_name, account_number, ifsc_code, logged_by)

    return bank_account_id



@router.post("/create_savings_account")
def create_savings_account(account_data: dict, token_verifier: int = Depends(get_current_user)) -> None:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_id = account_data['account_id']
    bank_account_id = account_data['bank_account_id']
    interest_rate = account_data['interest_rate']
    logged_by = token_verifier['user_id']

    fdb.create_savings_account(ch_id, account_id, bank_account_id, interest_rate, logged_by)

    return 


@router.get("/list_bank_accounts_for_linking")
def list_bank_accounts_for_linking(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return fdb.list_bank_accounts_for_linking(ch_id)


@router.post("/create_fixed_deposit")
def create_fixed_deposit(fixed_deposit_data: dict, token_verifier: int = Depends(get_current_user)) -> None:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_id = fixed_deposit_data['account_id']
    fixed_deposit_number = fixed_deposit_data['fixed_deposit_number']
    principal_amount = fixed_deposit_data['principal_amount']
    interest_rate = fixed_deposit_data['interest_rate']
    interest_earned = fixed_deposit_data['interest_earned']
    maturity_value = fixed_deposit_data['maturity_value']
    deposit_date = fixed_deposit_data['deposit_date']
    maturity_date = fixed_deposit_data['maturity_date']
    bank_name = fixed_deposit_data['bank_name']
    branch_name = fixed_deposit_data['branch_name']
    account_holder_name = fixed_deposit_data['account_holder_name']
    account_number = fixed_deposit_data['account_number']
    ifsc_code  = fixed_deposit_data['ifsc_code']
    linked_account_id = fixed_deposit_data['linked_account_id']
    logged_by = token_verifier['user_id']

    fdb.add_fixed_deposit(ch_id, account_id, fixed_deposit_number, principal_amount, interest_rate, interest_earned, maturity_value, deposit_date, maturity_date, bank_name, branch_name, account_holder_name, account_number, ifsc_code, linked_account_id, logged_by)

    return

    

@router.get("/list_all_linkable_accounts")
def list_all_linkable_accounts(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return fdb.list_linkable_accounts(ch_id)

@router.get("/get_account_balance")
def get_account_balance(account_name: str, token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    balance = fdb.get_account_balance(ch_id, account_name)

    return {"account_balance": balance}

@router.get("/get_all_accounts")
def get_all_accounts(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    accounts = fdb.fetch_all_accounts(ch_id)

    return accounts

@router.get("/get_latest_account")
def get_latest_account(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    return fdb.fetch_latest_account(ch_id)

@router.get("/get_all_fixed_deposits")
def get_all_fixed_deposits(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return fdb.fetch_all_fixed_deposits(ch_id)

@router.get("/get_latest_fixed_deposit")
def get_latest_fixed_deposit(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return fdb.fetch_latest_fixed_deposit(ch_id)

@router.get("/get_fixed_deposit_name")
def get_fixed_deposit_name(fixed_deposit_id: int, token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return fdb.fetch_fixed_deposit_name(ch_id, fixed_deposit_id)

@router.get("/get_account_data")
def get_account_data(account_id: int, token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = fdb.fetch_account_data(ch_id, account_id)

    return data

@router.post("/update_account_status")
def update_account_status(account_data: dict, token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_id = account_data['account_id']
    status = account_data['status']

    fdb.update_account_status(ch_id, account_id, status)

    return {"success": True}

@router.post("/delete_account")
def delete_account(account_data: dict, token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_id = account_data['account_id']

    try:
        fdb.delete_account(ch_id, account_id)
        return {"success": True}
    except Exception as e:
        return {"success": False, "error": str(e)}


@router.post("/create_loan")
def create_loan(loan_data: dict, token_verifier: int = Depends(get_current_user)) -> None:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_id = loan_data['account_id']
    lender_name = loan_data['lender_name']
    loan_reference = loan_data['loan_reference']
    loan_amount = loan_data['loan_amount']
    interest_rate = loan_data['interest_rate']
    interest_type = loan_data['interest_type']
    start_date = loan_data['start_date']
    maturity_date = loan_data['maturity_date']
    repayment_frequency = loan_data['repayment_frequency']
    link_payment_account_id = loan_data['link_payment_account_id']
    monthly_installment_amount = loan_data['monthly_installment_amount']
    logged_by = token_verifier['user_id']  

    fdb.add_loan(ch_id, account_id, lender_name, loan_reference, loan_amount, interest_rate, interest_type, start_date, maturity_date, repayment_frequency, link_payment_account_id, monthly_installment_amount, logged_by) 

    return

    

# LIABILITY

@router.post("/create_credit_card")
def create_credit_card(data: dict, token_verifier: int = Depends(get_current_user)) -> None:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_id = data['account_id']
    card_issuer = data['card_issuer']
    card_reference = data['card_reference']
    description = data.get('description', '')
    logged_by = token_verifier['user_id']

    fdb.add_credit_card(
        ch_id,
        account_id,
        card_issuer,
        card_reference,
        description,
        logged_by
    )

    return 



@router.get("/get_credit_cards")
def get_credit_cards(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = fdb.get_credit_cards(ch_id)

    return data


@router.post("/create_accrued_expense")
def create_accrued_expense(data: dict, token_verifier: int = Depends(get_current_user)) -> None:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_id = data['account_id']
    expense_category = data['expense_category']
    description = data['description']
    logged_by = token_verifier['user_id']

    fdb.add_accrued_expense(
        ch_id,
        account_id,
        expense_category,
        description,
        logged_by
    )

    return 



@router.get("/get_accrued_expenses")
def get_accrued_expenses(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = fdb.get_accrued_expenses(ch_id)

    return data


@router.post("/create_other_liability")
def create_other_liability(data: dict, token_verifier: int = Depends(get_current_user)) -> None:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_id = data['account_id']
    liability_description = data['liability_description']
    notes = data.get('notes', '')
    logged_by = token_verifier['user_id']

    fdb.add_other_liability(
        ch_id,
        account_id,
        liability_description,
        notes,
        logged_by
    )

    return



@router.get("/get_other_liabilities")
def get_other_liabilities(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = fdb.get_other_liabilities(ch_id)

    return data


# NET ASSETS

@router.post("/create_unrestricted_net_asset")
def create_unrestricted_net_asset(data: dict, token_verifier: int = Depends(get_current_user)) -> None:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_id = data['account_id']
    description = data['description']
    notes = data.get('notes', '')
    logged_by = token_verifier['user_id']

    fdb.add_unrestricted_net_asset(
        ch_id,
        account_id,
        description,
        notes,
        logged_by
    )

    return 



@router.get("/get_unrestricted_net_assets")
def get_unrestricted_net_assets(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = fdb.get_unrestricted_net_assets(ch_id)

    return data


@router.post("/create_restricted_net_asset")
def create_restricted_net_asset(data: dict, token_verifier: int = Depends(get_current_user)) -> None:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_id = data['account_id']
    restriction_name = data['restriction_name']
    restriction_purpose = data['restriction_purpose']
    restriction_description = data['restriction_description']
    logged_by = token_verifier['user_id']

    fdb.add_restricted_net_asset(
        ch_id,
        account_id,
        restriction_name,
        restriction_purpose,
        restriction_description,
        logged_by
    )

    return


@router.get("/get_restricted_net_assets")
def get_restricted_net_assets(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = fdb.get_restricted_net_assets(ch_id)

    return data


@router.post("/create_designated_net_asset")
def create_designated_net_asset(data: dict, token_verifier: int = Depends(get_current_user)) -> None:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_id = data['account_id']
    designation_name = data['designation_name']
    designation_purpose = data['designation_purpose']
    description = data['description']
    logged_by = token_verifier['user_id']

    fdb.add_designated_net_asset(
        ch_id,
        account_id,
        designation_name,
        designation_purpose,
        description,
        logged_by
    )

    return

@router.get("/get_designated_net_assets")
def get_designated_net_assets(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = fdb.get_designated_net_assets(ch_id)

    return data


@router.post("/create_retained_earnings")
def create_retained_earnings(data: dict, token_verifier: int = Depends(get_current_user)) -> None:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_id = data['account_id']
    description = data['description']
    notes = data.get('notes', '')
    logged_by = token_verifier['user_id']

    fdb.add_retained_earnings(
        ch_id,
        account_id,
        description,
        notes,
        logged_by
    )

    return


@router.get("/get_retained_earnings")
def get_retained_earnings(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = fdb.get_retained_earnings(ch_id)

    return data


@router.post("/create_other_equity")
def create_other_equity(data: dict, token_verifier: int = Depends(get_current_user)) -> None:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    account_id = data['account_id']
    equity_description = data['equity_description']
    notes = data.get('notes', '')
    logged_by = token_verifier['user_id']

    fdb.add_other_equity(
        ch_id,
        account_id,
        equity_description,
        notes,
        logged_by
    )

    return


@router.get("/get_other_equity")
def get_other_equity(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = fdb.get_other_equity(ch_id)

    return data


# INCOME

@router.post("/create_fund")
def create_fund(data: dict, token_verifier: int = Depends(get_current_user)) -> dict:
    
    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    fund_name = data.get('fund_name')
    fund_code = data.get('fund_code')
    fund_type = data.get('fund_type')
    description = data.get('description', '')

    if fdb.fund_exists(ch_id, fund_name, fund_code):
        raise HTTPException(status_code=409, detail="A fund with this name or code already exists")

    logged_by = token_verifier['user_id']

    try:
        fund_id = fdb.create_fund(ch_id, fund_name, fund_code, fund_type, description, logged_by)
    except Exception:
        raise HTTPException(status_code=500, detail="Failed to create fund")

    return {"fund_id": fund_id}

@router.get("/get_all_funds")
def get_all_funds(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return fdb.fetch_all_funds(ch_id)


@router.get("/get_latest_fund")
def get_latest_fund(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    return fdb.fetch_latest_fund(ch_id)


@router.post("/create_fund_transfer")
def create_fund_transfer(data: dict, token_verifier: int = Depends(get_current_user)) -> int:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    from_fund_id = data['from_fund_id']
    to_fund_id = data['to_fund_id']
    transfer_amount = data['transfer_amount']
    transfer_reason = data['transfer_reason']
    reference_number = data.get('reference_number', '')
    transfer_date = data['transfer_date']
    note = data.get('note', '')
    logged_by = token_verifier['user_id']

    transfer_id = fdb.create_fund_transfer(ch_id, from_fund_id, to_fund_id, transfer_amount, transfer_reason, reference_number, transfer_date, note, logged_by)

    return transfer_id


@router.get("/get_all_fund_transfers")
def get_all_fund_transfers(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return fdb.fetch_all_fund_transfers(ch_id)


@router.get("/get_transactions")
def get_transactions(token_verifier: int = Depends(get_current_user)) -> object:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = fdb.get_all_transactions(ch_id)

    return data

