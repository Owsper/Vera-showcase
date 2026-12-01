from fastapi import APIRouter, HTTPException, Depends
import src.server.database.donation_db as ddb
from src.server.security.token_verifier import get_current_user

router = APIRouter(prefix="/donation")

@router.post("/create_donation")
def create_donation(donation_data: dict, token_verifier: int = Depends(get_current_user)) -> None:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    donor_type = donation_data['donor_type']
    member_id = donation_data['member_id']
    first_name = donation_data['first_name']
    last_name = donation_data['last_name']
    email = donation_data['email']
    phone = donation_data['phone']
    amount = donation_data['amount']
    donation_purpose_id = donation_data['donation_purpose_id']
    purpose_code = donation_data['purpose_code']
    fund_id = donation_data['fund_id']
    purpose_category = donation_data['purpose_category']
    payment_id = donation_data['payment_id']
    notes = donation_data['notes']
    logged_by = token_verifier['user_id']

    ddb.add_donation(ch_id, donor_type, member_id, first_name, last_name, email, phone, amount, donation_purpose_id, purpose_code, fund_id, purpose_category, payment_id, notes, logged_by)

    return


@router.post("/create_payment")
def create_payment(payment_data: dict, token_verifier: int = Depends(get_current_user)) -> int:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    amount = payment_data['amount']
    payment_method = payment_data['payment_method']
    cash_received = payment_data['cash_received']
    cash_change = payment_data['cash_change']
    online_payment_provider = payment_data['online_payment_provider']
    reference_number = payment_data['reference_number']
    sender_name = payment_data['sender_name']
    cheque_number = payment_data['cheque_number']
    cheque_name = payment_data['cheque_name']
    cheque_date = payment_data['cheque_date']
    card_type = payment_data['card_type']
    card_reference = payment_data['card_reference']
    account_id = payment_data['account_id']
    logged_by = token_verifier['user_id']

    payment_id = ddb.create_payment(ch_id, amount, payment_method, cash_received, cash_change, online_payment_provider, reference_number, sender_name, cheque_number, cheque_name, cheque_date, card_type, card_reference, account_id, logged_by)

    return payment_id


@router.get("/unique_ref_no")
def unique_ref(payment_method: str, reference: str, token_verifier: int = Depends(get_current_user)) -> bool:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    return ddb.unique_ref(payment_method, reference)



@router.get("/get_connected_account_id")
def get_connected_account_id(token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    return ddb.get_connected_account_id(ch_id)
