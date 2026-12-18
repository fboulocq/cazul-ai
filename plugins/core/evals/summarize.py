"""Summarize `claude plugin eval --json` results as Markdown rows for evals/RUNS.md.

Usage: python -I plugins/core/evals/summarize.py <run>.json [<run>.json ...]
Tokens come from each run's trace (needs --keep-temp); read them before removing the temp folders.
"""
import json
import os
import sys


def trace_stats(path):
    cache_write = cache_read = 0
    skills = []
    # The trace logs one entry per content block, each repeating its API call's usage: count each message id once.
    counted_ids = set()
    if not path or not os.path.exists(path):
        return None, None, skills
    with open(path, encoding="utf-8") as trace:
        for line in trace:
            try:
                event = json.loads(line)
            except ValueError:
                continue
            message = event.get("message") if isinstance(event, dict) else None
            if not isinstance(message, dict):
                continue
            usage = message.get("usage") or {}
            if message.get("id") not in counted_ids:
                counted_ids.add(message.get("id"))
                cache_write += usage.get("cache_creation_input_tokens", 0) or 0
                cache_read += usage.get("cache_read_input_tokens", 0) or 0
            content = message.get("content")
            if not isinstance(content, list):
                continue
            for block in content:
                if isinstance(block, dict) and block.get("type") == "tool_use":
                    name = block.get("name")
                    tool_input = block.get("input") or {}
                    if name == "Skill":
                        skills.append(str(tool_input.get("skill")).replace("cazul-ai:", ""))
                    elif name == "Agent":
                        skills.append("agent:" + str(tool_input.get("subagent_type")).replace("cazul-ai:", ""))
    return cache_write, cache_read, skills


def arm_summary(runs):
    scores = [run["score"] for run in runs]
    stats = [trace_stats(run.get("tracePath")) for run in runs]
    writes = [s[0] for s in stats if s[0] is not None]
    reads = [s[1] for s in stats if s[1] is not None]
    average = lambda values: sum(values) / len(values) if values else None
    return average(scores), average(writes), average(reads), [s[2] for s in stats]


def kilo(value):
    return "—" if value is None else f"{value / 1000:.0f}k"


for file_name in sys.argv[1:]:
    with open(file_name, encoding="utf-8") as result_file:
        result = json.load(result_file)
    print(f"<!-- {os.path.basename(file_name)} · claude {result.get('claudeVersion')} · {result.get('startedAt')} -->")
    for case in result["cases"]:
        with_score, with_write, with_read, with_skills = arm_summary(case["arms"].get("with", []))
        without_score, without_write, without_read, _ = arm_summary(case["arms"].get("without", []))
        delta = "—" if without_score is None else f"{(with_score - without_score) * 100:+.0f}"
        without_text = "—" if without_score is None else f"{without_score * 100:.0f}%"
        print(
            f"| {case['name']} | {len(case['arms'].get('with', []))} | {with_score * 100:.0f}% | {without_text} | {delta} "
            f"| {kilo(with_write)} / {kilo(with_read)} | {kilo(without_write)} / {kilo(without_read)} |"
        )
        for index, skills in enumerate(with_skills, 1):
            print(f"<!--   with #{index}: {' → '.join(skills) or 'no skill'} -->")
