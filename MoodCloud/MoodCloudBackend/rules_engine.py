from __future__ import annotations

from typing import Any


INTERVENTIONS: dict[str, dict[str, Any]] = {
    'box_breathing': {
        'label': 'Box Breathing',
        'description': 'Inhale, hold, exhale, hold for 4 counts each.',
        'category': 'calming',
        'target_moods': {'stressed', 'anxious', 'overwhelmed'},
        'duration_minutes': 2,
    },
    'grounding_54321': {
        'label': '5-4-3-2-1 Grounding',
        'description': 'Use your senses to ground yourself in the present.',
        'category': 'calming',
        'target_moods': {'anxious', 'stressed', 'distracted'},
        'duration_minutes': 3,
    },
    'two_minute_walk': {
        'label': '2-Minute Walk',
        'description': 'Step away briefly and reset with movement.',
        'category': 'movement',
        'target_moods': {'stressed', 'tired', 'overwhelmed', 'sad'},
        'duration_minutes': 2,
    },
    'task_simplify': {
        'label': 'Reduce to Top 3 Tasks',
        'description': 'Cut your list down to the 3 most important tasks.',
        'category': 'focus',
        'target_moods': {'overwhelmed', 'stressed', 'distracted'},
        'duration_minutes': 5,
    },
    'brain_dump': {
        'label': 'Brain Dump',
        'description': 'Write everything on your mind for 2 minutes.',
        'category': 'reflection',
        'target_moods': {'overwhelmed', 'anxious', 'distracted'},
        'duration_minutes': 2,
    },
    'hydration_break': {
        'label': 'Hydration Break',
        'description': 'Drink water and sit still for a minute.',
        'category': 'physical_reset',
        'target_moods': {'tired', 'stressed', 'sad'},
        'duration_minutes': 1,
    },
    'stretch_reset': {
        'label': 'Stretch Reset',
        'description': 'Do light stretches for 2 minutes.',
        'category': 'movement',
        'target_moods': {'tired', 'distracted', 'low'},
        'duration_minutes': 2,
    },
    'journal_prompt': {
        'label': 'Journal Prompt',
        'description': 'Write one sentence about what you are feeling and why.',
        'category': 'reflection',
        'target_moods': {'sad', 'anxious', 'calm', 'overwhelmed', 'low'},
        'duration_minutes': 5,
    },
    'gratitude_reflection': {
        'label': 'Gratitude Reflection',
        'description': 'List 3 things that are okay right now.',
        'category': 'reflection',
        'target_moods': {'sad', 'low', 'calm'},
        'duration_minutes': 3,
    },
    'calm_mode': {
        'label': 'Calm Mode',
        'description': 'Open a guided breathing and grounding session.',
        'category': 'calming',
        'target_moods': {'stressed', 'anxious', 'overwhelmed', 'sad'},
        'duration_minutes': 5,
    },
    'focus_sprint': {
        'label': '5-Minute Focus Sprint',
        'description': 'Pick one tiny task and work on it for just 5 minutes.',
        'category': 'focus',
        'target_moods': {'distracted', 'low', 'overwhelmed'},
        'duration_minutes': 5,
    },
    'rest_eyes': {
        'label': 'Rest Your Eyes',
        'description': 'Look away from screens and relax your eyes for 60 seconds.',
        'category': 'physical_reset',
        'target_moods': {'tired', 'distracted', 'low'},
        'duration_minutes': 1,
    },
    # New interventions
    'cold_water_face': {
        'label': 'Cold Water Reset',
        'description': 'Splash cold water on your face to activate your dive reflex.',
        'category': 'physical_reset',
        'target_moods': {'stressed', 'anxious', 'overwhelmed'},
        'duration_minutes': 1,
    },
    'positive_affirmation': {
        'label': 'Positive Affirmation',
        'description': 'Say 3 kind, honest things to yourself out loud.',
        'category': 'reflection',
        'target_moods': {'sad', 'low', 'anxious'},
        'duration_minutes': 2,
    },
}


def score_intervention(
    suggestion_name: str,
    mood: str,
    stress_level: int,
    energy_level: int,
) -> int:
    if suggestion_name not in INTERVENTIONS:
        return 0

    suggestion = INTERVENTIONS[suggestion_name]
    score = 0

    # Base mood match
    if mood in suggestion['target_moods']:
        score += 5

    # High stress boosts calming tools
    if suggestion['category'] == 'calming' and stress_level >= 4:
        score += 3

    # Overwhelmed/distracted boosts organisation tools
    if suggestion_name in {'task_simplify', 'brain_dump', 'focus_sprint'} and mood in {'overwhelmed', 'distracted'}:
        score += 3

    # Low energy boosts movement/reset tools
    if suggestion['category'] in {'movement', 'physical_reset'} and energy_level <= 2:
        score += 3

    # Sad/low boosts reflection tools
    if suggestion['category'] == 'reflection' and mood in {'sad', 'low'}:
        score += 3

    # Bonus: high energy focus sprint
    if suggestion_name == 'focus_sprint' and energy_level >= 3 and stress_level <= 4:
        score += 1

    # Short interventions (≤2 min) bonus when user seems depleted
    if suggestion.get('duration_minutes', 5) <= 2 and energy_level <= 2 and stress_level >= 4:
        score += 1

    return score


def get_rule_based_suggestions(
    mood: str,
    stress_level: int,
    energy_level: int,
    limit: int = 3,
) -> list[dict[str, Any]]:
    mood = mood.strip().lower()
    scored: list[tuple[str, int]] = []

    for suggestion_name in INTERVENTIONS:
        score = score_intervention(
            suggestion_name=suggestion_name,
            mood=mood,
            stress_level=stress_level,
            energy_level=energy_level,
        )
        if score > 0:
            scored.append((suggestion_name, score))

    scored.sort(key=lambda item: item[1], reverse=True)

    results = []
    for suggestion_name, score in scored[:limit]:
        item = INTERVENTIONS[suggestion_name]
        results.append(
            {
                'name': suggestion_name,
                'label': item['label'],
                'description': item['description'],
                'category': item['category'],
                'duration_minutes': item.get('duration_minutes', 5),
                'score': score,
            }
        )

    return results
