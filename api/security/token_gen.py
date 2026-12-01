from datetime import datetime, timedelta, timezone
from jose import jwt

from pathlib import Path
import os
from dotenv import load_dotenv

BASE_DIR = Path(__file__).resolve().parent.parent
load_dotenv(BASE_DIR / ".env")

JWT_SECRET = os.getenv("JWT_SECRET")
ALGORITHM = "HS256"


def token_generator(user_id: int, email: str, ch_id: int, role: str) -> str:

    expire = datetime.now(timezone.utc) + timedelta(hours=1)

    data = {
        "user_id": user_id,
        "email": email,
        "ch_id": ch_id,
        "role": role,
        "exp": expire
    }

    if not JWT_SECRET:
        raise RuntimeError("JWT_SECRET is not set")

    return jwt.encode(
        data,
        JWT_SECRET,
        algorithm=ALGORITHM
    )

