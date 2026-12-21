from __future__ import annotations

from typing import Optional

from fastapi import FastAPI, HTTPException, Query
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field

from analytics import (
    get_dashboard_data,
    get_daily_mood_trends,
    get_mood_summary,
    get_time_of_day_patterns,
    get_intervention_effectiveness,
)
from database import DatabaseManager
from personalization import get_personalized_suggestions
from schema import InterventionLog, MoodEntry, VALID_MOODS


app = FastAPI(title="MoodCloud API", version="2.0.0", description="Mental wellness check-in backend")

app.add_middleware(
    CORSMiddleware,
    allow_origins=[
        "http://localhost:5173",
        "http://127.0.0.1:5173",
        "http://localhost:3000",
        "http://127.0.0.1:3000",
    ],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

db = DatabaseManager()
db.init_db()


# ---------------------------------------------------------------------------
# Request / Response models
# ---------------------------------------------------------------------------

class CheckInRequest(BaseModel):
    mood: str
    stress_level: int = Field(ge=1, le=5)
    energy_level: int = Field(ge=1, le=5)
    note: Optional[str] = None
    suggestion_limit: int = Field(default=3, ge=1, le=10)


class FeedbackRequest(BaseModel):
    intervention_log_id: int = Field(gt=0)
    selected: bool = True
    helpful: Optional[bool] = None
    completed: Optional[bool] = None
    duration_seconds: Optional[int] = Field(default=None, ge=0)
    journal_prompt_text: Optional[str] = None
    copied_from_optional_note: bool = False


# ---------------------------------------------------------------------------
# Health
# ---------------------------------------------------------------------------

@app.get("/health", tags=["system"])
def health() -> dict:
    return {"status": "ok", "version": "2.0.0"}


@app.get("/moods/valid", tags=["moods"])
def valid_moods() -> dict:
    """Return the list of accepted mood values."""
    return {"moods": sorted(VALID_MOODS)}


# ---------------------------------------------------------------------------
# Check-in
# ---------------------------------------------------------------------------

@app.post("/checkin", tags=["check-in"])
def create_checkin(payload: CheckInRequest) -> dict:
    """Submit a mood check-in and receive personalised suggestions."""
    if payload.mood.lower() not in VALID_MOODS:
        raise HTTPException(
            status_code=422,
            detail=f"Invalid mood '{payload.mood}'. Valid values: {sorted(VALID_MOODS)}"
        )

    entry = MoodEntry(
        mood=payload.mood,
        stress_level=payload.stress_level,
        energy_level=payload.energy_level,
        note=payload.note,
    )
    mood_entry_id = db.insert_mood_entry(entry)

    suggestions = get_personalized_suggestions(
        db=db,
        mood=entry.mood,
        stress_level=entry.stress_level,
        energy_level=entry.energy_level,
        limit=payload.suggestion_limit,
    )

    enriched = []
    for suggestion in suggestions:
        log_id = db.insert_intervention_log(
            InterventionLog(
                mood_entry_id=mood_entry_id,
                suggestion_name=suggestion["name"],
                selected=False,
                helpful=None,
                completed=False,
            )
        )
        row = dict(suggestion)
        row["intervention_log_id"] = log_id
        enriched.append(row)

    return {
        "mood_entry_id": mood_entry_id,
        "mood_entry": db.get_mood_entry(mood_entry_id),
        "suggestions": enriched,
    }


# ---------------------------------------------------------------------------
# Feedback
# ---------------------------------------------------------------------------

@app.post("/feedback", tags=["check-in"])
def submit_feedback(payload: FeedbackRequest) -> dict:
    """Record user feedback for a suggestion."""
    log = db.get_intervention_log(payload.intervention_log_id)
    if not log:
        raise HTTPException(status_code=404, detail="Intervention log not found")

    db.update_intervention_log(
        payload.intervention_log_id,
        selected=payload.selected,
        helpful=payload.helpful,
        completed=payload.completed,
        duration_seconds=payload.duration_seconds,
        journal_prompt_text=payload.journal_prompt_text,
        # Preserve the source on unrelated updates. Replacement text defaults to original writing.
        copied_from_optional_note=(
            payload.copied_from_optional_note
            if payload.journal_prompt_text is not None or "copied_from_optional_note" in payload.model_fields_set
            else None
        ),
    )
    return {
        "message": "Feedback saved",
        "intervention_log": db.get_intervention_log(payload.intervention_log_id),
    }


# ---------------------------------------------------------------------------
# Mood entries
# ---------------------------------------------------------------------------

@app.get("/moods/recent", tags=["moods"])
def recent_moods(limit: int = Query(default=20, ge=1, le=100)) -> dict:
    return {"entries": db.get_recent_mood_entries(limit=limit)}


@app.get("/moods/{mood_entry_id}", tags=["moods"])
def get_mood(mood_entry_id: int) -> dict:
    entry = db.get_mood_entry(mood_entry_id)
    if not entry:
        raise HTTPException(status_code=404, detail="Mood entry not found")
    return entry


# ---------------------------------------------------------------------------
# Journal
# ---------------------------------------------------------------------------

@app.get("/journal", tags=["journal"])
def journal_entries(limit: int = Query(default=50, ge=1, le=200)) -> dict:
    return {"entries": db.get_journal_entries()[:limit]}


# ---------------------------------------------------------------------------
# Analytics
# ---------------------------------------------------------------------------

@app.get("/analytics/summary", tags=["analytics"])
def analytics_summary() -> dict:
    return get_mood_summary(db)


@app.get("/analytics/trends", tags=["analytics"])
def analytics_trends() -> dict:
    return {"daily_trends": get_daily_mood_trends(db)}


@app.get("/analytics/time-of-day", tags=["analytics"])
def analytics_time_of_day() -> dict:
    return get_time_of_day_patterns(db)


@app.get("/analytics/interventions", tags=["analytics"])
def analytics_interventions() -> dict:
    return {"interventions": get_intervention_effectiveness(db)}


@app.get("/dashboard", tags=["analytics"])
def dashboard() -> dict:
    return get_dashboard_data(db)


# ---------------------------------------------------------------------------
# Suggestions preview (no side-effects)
# ---------------------------------------------------------------------------

@app.get("/suggestions", tags=["check-in"])
def preview_suggestions(
    mood: str,
    stress_level: int = Query(ge=1, le=5),
    energy_level: int = Query(ge=1, le=5),
    limit: int = Query(default=3, ge=1, le=10),
) -> dict:
    """Preview personalised suggestions without saving a mood entry."""
    if mood.lower() not in VALID_MOODS:
        raise HTTPException(
            status_code=422,
            detail=f"Invalid mood '{mood}'. Valid values: {sorted(VALID_MOODS)}"
        )
    suggestions = get_personalized_suggestions(
        db=db,
        mood=mood,
        stress_level=stress_level,
        energy_level=energy_level,
        limit=limit,
    )
    return {"suggestions": suggestions}
