from fastapi import APIRouter, HTTPException, Depends
import src.server.database.member_db as mdb
from src.server.security.token_verifier import get_current_user
from src.server.validation import Household, date_validator, email_validator

router = APIRouter(prefix="/member")


#======================================
#   MEMBERS
#======================================


# --- CREATE ---

@router.post("/create_member")
def create_member(member_data: dict, token_verifier: int = Depends(get_current_user)) -> int:


    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")
    
    ch_id = token_verifier['ch_id']
    logged_by = token_verifier['user_id']

    try:
        first_name = member_data['first_name']
        last_name = member_data['last_name']
        middle_name = member_data.get('middle_name', '')
        preferred_name = member_data.get('preferred_name', '')
        email = email_validator(member_data.get('email'))
        phone_number = member_data.get('phone_number', '')
        gender = member_data.get('gender', '')
        dob = date_validator(member_data.get('dob'))
        street_address = member_data.get('street_address', '')
        city = member_data.get('city', '')
        postal_code = member_data.get('postal_code', '')
        country = member_data.get('country', '')
        address = member_data.get('address', '')
        family_id = member_data.get('family_id')
        relationship_to_head = member_data.get('relationship_to_head', '')
        membership_status = member_data.get('membership_status', 'Visitor')
        first_attended_date = date_validator(member_data.get('first_attended_date'))
        baptism_status = member_data.get('baptism_status', '')
        baptism_date = date_validator(member_data.get('baptism_date'))
        previous_church = member_data.get('previous_church', '')
        ministry = member_data.get('ministry', '')
        emergency_contact = member_data.get('emergency_contact', '')
        notes = member_data.get('notes', '')
        status = member_data.get('status', True)
    except ValueError as e:
        raise HTTPException(status_code=422, detail=str(e))

    try:
        member_id = mdb.create_member(ch_id, first_name, last_name, middle_name, preferred_name, email, phone_number, gender, dob, street_address, city, postal_code, country, address, family_id, relationship_to_head, membership_status, first_attended_date, baptism_status, baptism_date, previous_church, ministry, emergency_contact, notes, status, logged_by)
    except ValueError as e:
        raise HTTPException(status_code=409, detail=str(e))

    return member_id


@router.post("/create_household")
def create_household(data: Household, token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    logged_by = token_verifier['user_id']

    household_data = data.household.model_dump()
    member_data = data.model_dump(exclude={"household"})

    try:
        household_result = mdb.create_household(ch_id, member_data, household_data, logged_by)
    except ValueError as e:
        raise HTTPException(status_code=409, detail=str(e))

    return household_result


# --- READ ---

@router.get("/get_members")
def get_all_members(token_verifier: int = Depends(get_current_user)) -> list:
    
    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = mdb.get_all_members(ch_id)

    return data


@router.get("/latest_member")
def get_latest_member(token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = mdb.get_latest_member(ch_id)
    return data


@router.get("/get_member_data/{member_id}")
def get_member_data(member_id: int, token_verifier: int = Depends(get_current_user)) -> dict:
    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    response = mdb.get_member_data(member_id, ch_id)

    return response


@router.get("/search_member_suggestor")
def search_member_completer(token_verifier: int = Depends(get_current_user)) -> list:
    
    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")
    
    ch_id = token_verifier['ch_id']
    response = mdb.search_member_suggestor(ch_id)

    return response


# --- UPDATE ---

@router.put("/update_member")
def update_member(update_data: dict, token_verifier: int = Depends(get_current_user)) -> None:
    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    if "member_id" not in update_data:
        raise HTTPException(status_code=422, detail="member_id is required")

    ch_id = token_verifier['ch_id']

    try:
        member_id = update_data['member_id']
        first_name = update_data['first_name']
        last_name = update_data['last_name']
        middle_name = update_data.get('middle_name', '')
        preferred_name = update_data.get('preferred_name', '')
        email = email_validator(update_data.get('email'))
        phone_number = update_data.get('phone_number', '')
        gender = update_data.get('gender', '')
        dob = date_validator(update_data.get('dob'))
        street_address = update_data.get('street_address', '')
        city = update_data.get('city', '')
        postal_code = update_data.get('postal_code', '')
        country = update_data.get('country', '')
        address = update_data.get('address', '')
        family_id = update_data.get('family_id')
        relationship_to_head = update_data.get('relationship_to_head', '')
        membership_status = update_data.get('membership_status', 'Visitor')
        first_attended_date = date_validator(update_data.get('first_attended_date'))
        baptism_status = update_data.get('baptism_status', '')
        baptism_date = date_validator(update_data.get('baptism_date'))
        previous_church = update_data.get('previous_church', '')
        ministry = update_data.get('ministry', '')
        emergency_contact = update_data.get('emergency_contact', '')
        notes = update_data.get('notes', '')
        status = update_data.get('status')
    except ValueError as e:
        raise HTTPException(status_code=422, detail=str(e))

    try:
        mdb.update_member(member_id, ch_id, first_name, last_name, middle_name, preferred_name, email, phone_number, gender, dob, street_address, city, postal_code, country, address, family_id, relationship_to_head, membership_status, first_attended_date, baptism_status, baptism_date, previous_church, ministry, emergency_contact, notes, status)
    except ValueError as e:
        raise HTTPException(status_code=409, detail=str(e))

    return None


@router.put("/update_family_id")
def update_family_id(update_data: dict, token_verifier: int = Depends(get_current_user)) -> None:
    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    member_id = update_data['member_id']
    family_id = update_data['family_id']

    family_id = mdb.update_family_id(member_id, family_id, ch_id)

    return family_id


#======================================
#   FAMILIES
#======================================


# --- CREATE ---

@router.post("/create_family")
def create_family(family_data: dict, token_verifier: int = Depends(get_current_user)) -> int:


    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")
    
    ch_id = token_verifier['ch_id']
    family_name = family_data['family_name']
    head_member_id = family_data['head_member_id']
    street_address = family_data.get('street_address', '')
    city = family_data.get('city', '')
    notes = family_data.get('notes', '')
    logged_by = token_verifier['user_id']

    family_id = mdb.create_family(ch_id, family_name, head_member_id, street_address, city, notes, logged_by)

    return family_id


# --- READ ---

@router.get("/get_families")
def get_all_families(token_verifier: int = Depends(get_current_user)) -> list:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = mdb.get_families(ch_id)
    return data


@router.get("/fetch_family_id")
def fetch_family_id(family_name : str, token_verifier: int = Depends(get_current_user)) -> int:
    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    response = mdb.get_family_id(family_name, ch_id)

    return response


@router.get("/get_family_name/{family_id}")
def get_family_name(family_id: int, token_verifier: int = Depends(get_current_user)) -> str:
    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    response = mdb.get_family_name(family_id, ch_id)

    return response
