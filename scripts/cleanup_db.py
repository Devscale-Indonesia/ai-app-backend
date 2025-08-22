import os
import sys

from sqlmodel import delete

sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from sqlmodel import Session

from app.database.engine import engine
from app.database.models import ChatSession, Resume


def delete_all_resumes():
    statement = delete(Resume)
    with Session(engine) as session:
        session.exec(statement)
        session.commit()
        print("All resumes have been deleted successfully.")


def delete_chat_sessions():
    statement = delete(ChatSession)
    with Session(engine) as session:
        session.exec(statement)
        session.commit()
        print("All chat sessions have been deleted successfully.")


if __name__ == "__main__":
    delete_all_resumes()
    delete_chat_sessions()
