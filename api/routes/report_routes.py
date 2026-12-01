from fastapi import APIRouter, HTTPException, Depends
import src.server.database.report_db as rdb
from src.server.security.token_verifier import get_current_user

router = APIRouter(prefix="/report")


@router.get("/get_report_filters")
def get_report_filters(token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return rdb.get_report_filters(ch_id)


@router.get("/get_donation_report")
def get_donation_report(from_date: str, to_date: str, fund_id: int = None, purpose_category: str = None, payment_method: str = None, donor_type: str = None, token_verifier: int = Depends(get_current_user)) -> list:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return rdb.get_donation_report(ch_id, from_date, to_date, fund_id, purpose_category, payment_method, donor_type)


@router.get("/get_expense_report")
def get_expense_report(from_date: str, to_date: str, category: str = None, expense_purpose: str = None, payment_method: str = None, token_verifier: int = Depends(get_current_user)) -> list:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return rdb.get_expense_report(ch_id, from_date, to_date, category, expense_purpose, payment_method)
