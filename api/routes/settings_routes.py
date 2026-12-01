from fastapi import APIRouter
from fastapi import Depends
from fastapi import HTTPException

import src.server.database.settings_db as sdb
from src.server.security.token_verifier import get_current_user

router = APIRouter(prefix="/settings")

# DONATION PURPOSE LIST

@router.get("/get_donation_purpose_list")
def get_donation_purpose_list(token_verifier: int = Depends(get_current_user)) -> list:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return sdb.get_donation_purpose_list(ch_id)

@router.get("/get_latest_donation_purpose")
def get_latest_donation_purpose(token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return sdb.get_latest_donation_purpose(ch_id)


@router.get("/get_budget_list")
def get_budget_list(token_verifier: int = Depends(get_current_user)) -> list:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return sdb.get_budget_list(ch_id)

@router.post("/create_donation_purpose")
def create_donation_purpose(data : dict, token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    purpose_code = data['purpose_code']
    purpose_name = data.get('purpose_name')
    purpose_category = data['purpose_category']
    fund_id = data['fund_id']
    account_id = data['account_id']
    logged_by = token_verifier['user_id']

    budget_amount = data.get('budget_amount')
    budget_period = data.get('budget_period')
    budget_start_date = data.get('budget_start_date')
    budget_end_date = data.get('budget_end_date')
    budget_purpose = data.get('budget_purpose')

    try:
        sdb.create_donation_purpose(
            ch_id, purpose_code, purpose_name, purpose_category, fund_id, account_id, logged_by,
            budget_amount=budget_amount,
            budget_period=budget_period,
            budget_start_date=budget_start_date,
            budget_end_date=budget_end_date,
            budget_purpose=budget_purpose
        )
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))

    return {"message": "Donation purpose created successfully"}

    
@router.delete("/delete_donation_purpose")
def delete_donation_purpose(data: dict, token_verifier: int = Depends(get_current_user)) -> None:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    donation_purpose_id = data['donation_purpose_id']


    sdb.delete_donation_purpose(donation_purpose_id, ch_id)

    return






@router.get("/get_account_id")
def get_account_id(account_name: str, token_verifier: int = Depends(get_current_user)) -> int:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    return sdb.get_account_id(account_name)





    

@router.get("/get_fund_name")
def get_fund_name(fund_id: int, token_verifier: int = Depends(get_current_user)) -> str:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return sdb.get_fund_name(fund_id, ch_id)


@router.get("/get_expense_purpose_list")
def get_expense_purpose_list(token_verifier: int = Depends(get_current_user)) -> list:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return sdb.get_expense_purpose_list(ch_id)

@router.get("/get_latest_expense_purpose")
def get_latest_expense_purpose(token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return sdb.get_latest_expense_purpose(ch_id)

@router.post("/create_expense_purpose")
def create_expense_purpose(data : dict, token_verifier: int = Depends(get_current_user)) -> None:


    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    purpose_code = data['purpose_code']
    expense_purpose = data['expense_purpose']
    purpose_category = data['purpose_category']
    fund_id = data['fund_id']
    account_id = data['account_id']
    logged_by = token_verifier['user_id']

    sdb.create_expense_purpose(ch_id, purpose_code, expense_purpose, purpose_category, fund_id, account_id, logged_by)

    return 



@router.delete("/delete_expense_purpose")
def delete_expense_purpose(data : dict, token_verifier: int = Depends(get_current_user)) -> None:


    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    expense_purpose = data['expense_purpose']

    is_used = sdb.check_expense_purpose_used(expense_purpose, ch_id)

    if is_used:
        raise HTTPException(status_code=400, detail="This purpose is already used.")

    sdb.delete_expense_purpose(expense_purpose, ch_id)

    return 



@router.get("/get_accounts_list")
def get_accounts_list(token_verifier: int = Depends(get_current_user)) -> list:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return sdb.get_accounts_list(ch_id)


@router.post("/save_payment_routing")
def save_payment_routing(data: dict, token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    payment_method = data['payment_method']
    account_id = data['account_id']
    logged_by = token_verifier['user_id']

    
    sdb.save_payment_routing(ch_id, payment_method, account_id, logged_by)

    return {"success": True}


@router.get("/get_payment_routing")
def get_payment_routing(token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return sdb.get_payment_routing(ch_id)