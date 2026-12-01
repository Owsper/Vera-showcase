from fastapi import APIRouter, HTTPException, Depends
import src.server.database.event_db as edb
from src.server.security.token_verifier import get_current_user

router = APIRouter(prefix="/event")


@router.get("/get_events")
def get_all_events(token_verifier: int = Depends(get_current_user)) -> list:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = edb.get_all_events(ch_id)
    return data


@router.get("/get_event/{event_id}")
def get_event(event_id: int, token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    data = edb.get_event_by_id(event_id, ch_id)
    if data is None:
        raise HTTPException(status_code=404, detail="Event not found")

    return data


@router.post("/create_event")
def create_event(event_data: dict, token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']

    event_id = edb.create_event(
        ch_id,
        event_data.get('event_name'),
        event_data.get('event_date'),
        event_data.get('event_start_time'),
        event_data.get('event_end_time'),
        event_data.get('event_type'),
        event_data.get('recurring', ''),
        event_data.get('repeat_interval_days'),
        event_data.get('description', ''),
        event_data.get('location', ''),
        event_data.get('address_notes', ''),
        event_data.get('location_image_url'),
        event_data.get('organizer', ''),
        event_data.get('contact_email'),
        event_data.get('contact_phone'),
        event_data.get('budget'),
        event_data.get('ministry_responsible', ''),
        event_data.get('donation_purpose', ''),
        event_data.get('reminder_days'),
        event_data.get('notify_members', ''),
        event_data.get('color_tag', ''),
        event_data.get('attached_files'),
        event_data.get('status', 'Open')
    )

    return {"event_id": event_id}


@router.put("/update_event")
def update_event(update_data: dict, token_verifier: int = Depends(get_current_user)) -> dict:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    if "event_id" not in update_data:
        raise HTTPException(status_code=422, detail="event_id is required")

    ch_id = token_verifier['ch_id']
    event_id = update_data['event_id']

    updated = edb.update_event(
        event_id,
        ch_id,
        update_data.get('event_name'),
        update_data.get('event_date'),
        update_data.get('event_start_time'),
        update_data.get('event_end_time'),
        update_data.get('event_type'),
        update_data.get('recurring', ''),
        update_data.get('repeat_interval_days'),
        update_data.get('description', ''),
        update_data.get('location', ''),
        update_data.get('address_notes', ''),
        update_data.get('location_image_url'),
        update_data.get('organizer', ''),
        update_data.get('contact_email'),
        update_data.get('contact_phone'),
        update_data.get('budget'),
        update_data.get('ministry_responsible', ''),
        update_data.get('donation_purpose', ''),
        update_data.get('reminder_days'),
        update_data.get('notify_members', ''),
        update_data.get('color_tag', ''),
        update_data.get('attached_files'),
        update_data.get('status', 'Open')
    )

    if not updated:
        raise HTTPException(status_code=404, detail="Event not found")

    return {"success": True}


@router.delete("/delete_event")
def delete_event(delete_data: dict, token_verifier: int = Depends(get_current_user)) -> bool:

    if token_verifier is None:
        raise HTTPException(status_code=401, detail="Unauthorized")

    ch_id = token_verifier['ch_id']
    event_id = delete_data['event_id']

    deleted = edb.delete_event(event_id, ch_id)
    if not deleted:
        raise HTTPException(status_code=404, detail="Event not found")

    return True