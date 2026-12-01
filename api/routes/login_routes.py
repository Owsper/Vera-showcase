from fastapi import APIRouter, HTTPException, Request

import src.server.database.login_db as ldb

from src.server.security.token_gen import token_generator

router = APIRouter(prefix="/auth")


@router.post("/login")
def login(data: dict, request: Request) -> dict:

    email = data["email"]
    password = data["password"]

    ip_address = request.headers.get("X-Forwarded-For", request.client.host if request.client else "unknown")
    device_info = request.headers.get("User-Agent", "unknown")

    user = ldb.auth_user(email, password)

    if user is None:
        raise HTTPException(status_code=401, detail="Invalid email or password")

    ldb.log_login(user["user_id"], user["ch_id"], user["email"], ip_address, device_info, status=True)

    token = token_generator(user["user_id"], user["email"], user["ch_id"], user["role"])

    return {
        "access_token": token,
        "token_type": "bearer"
    }

