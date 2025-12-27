#!/usr/bin/env python3
"""Python Sample - User Management System"""

from dataclasses import dataclass, field
from datetime import datetime
from enum import Enum
from typing import Optional, List, Dict, Any
import asyncio
import json


class Role(Enum):
    ADMIN = "admin"
    USER = "user"
    GUEST = "guest"


@dataclass
class User:
    id: int
    name: str
    email: str
    role: Role = Role.USER
    created_at: datetime = field(default_factory=datetime.now)
    metadata: Dict[str, Any] = field(default_factory=dict)

    def to_dict(self) -> Dict[str, Any]:
        return {
            "id": self.id,
            "name": self.name,
            "email": self.email,
            "role": self.role.value,
            "created_at": self.created_at.isoformat(),
            "metadata": self.metadata,
        }

    @classmethod
    def from_dict(cls, data: Dict[str, Any]) -> "User":
        return cls(
            id=data["id"],
            name=data["name"],
            email=data["email"],
            role=Role(data.get("role", "user")),
            created_at=datetime.fromisoformat(data["created_at"]),
            metadata=data.get("metadata", {}),
        )


class UserRepository:
    def __init__(self):
        self._users: Dict[int, User] = {}
        self._next_id = 1

    async def create(self, name: str, email: str, role: Role = Role.USER) -> User:
        user = User(
            id=self._next_id,
            name=name,
            email=email,
            role=role,
        )
        self._users[self._next_id] = user
        self._next_id += 1
        return user

    async def get_by_id(self, user_id: int) -> Optional[User]:
        return self._users.get(user_id)

    async def get_all(self) -> List[User]:
        return list(self._users.values())

    async def update(self, user_id: int, **updates) -> Optional[User]:
        user = self._users.get(user_id)
        if not user:
            return None
        for key, value in updates.items():
            if hasattr(user, key):
                setattr(user, key, value)
        return user

    async def delete(self, user_id: int) -> bool:
        if user_id in self._users:
            del self._users[user_id]
            return True
        return False


# Context manager example
class DatabaseConnection:
    def __init__(self, connection_string: str):
        self.connection_string = connection_string
        self.connected = False

    async def __aenter__(self):
        print(f"Connecting to {self.connection_string}")
        self.connected = True
        return self

    async def __aexit__(self, exc_type, exc_val, exc_tb):
        print("Closing connection")
        self.connected = False


# Decorator example
def log_calls(func):
    async def wrapper(*args, **kwargs):
        print(f"Calling {func.__name__}")
        result = await func(*args, **kwargs)
        print(f"Finished {func.__name__}")
        return result
    return wrapper


@log_calls
async def main():
    repo = UserRepository()

    # Create some users
    admin = await repo.create("Admin User", "admin@example.com", Role.ADMIN)
    user = await repo.create("Regular User", "user@example.com")

    # List all users
    all_users = await repo.get_all()
    for u in all_users:
        print(json.dumps(u.to_dict(), indent=2))

    # Update a user
    await repo.update(user.id, name="Updated User")


if __name__ == "__main__":
    asyncio.run(main())
