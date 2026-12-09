#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
Guilherme_Part3_Scoring.py  —  ETAPA B (scoring, braço SUBGRUPOS)
=================================================================

Lê o CSV cru da Etapa A de subgrupos e aplica a MESMA lógica de índices WVS dos
braços anteriores (nenhuma chamada de API). A wide table é pivotada por
(variable, subgroup, #variant), cobrindo todos os subgrupos coletados.

Lógica (F1, idêntica aos braços anteriores):
  - escalas numéricas diretas -> o próprio inteiro é o score
  - y003 (autonomia)  = (religious_faith + obedience) - (independence + determination)
  - y002 (pós-materialismo): (1,3)/(3,1) -> 1 ; (2,4)/(4,2) -> 3 ; senão -> 2
  - e025: A/B/C -> 1/2/3 ; a165: A/B -> 1/2

Entradas:
  Guilherme_Subgroup_Raw_<model>.csv
Saídas:
  Guilherme_Subgroup_Scores_<model>.csv                  (long, com `score`)
  Guilherme_WideTable_Part3_subgroup_scores_<model>.csv  (pivot para análise em R)
  Guilherme_Subgroup_Flagged_<model>.csv                 (respostas que viraram NA)
"""

import csv
import json
import os
import re
import sys

import pandas as pd

import Guilherme_Config as cfg

try:
    BASE_DIR = os.path.dirname(os.path.abspath(__file__))
except NameError:
    BASE_DIR = os.getcwd()

MODEL_SLUG = re.sub(r"[^A-Za-z0-9._-]", "-", cfg.MODEL)
RAW_CSV = os.path.join(BASE_DIR, f"Guilherme_Subgroup_Raw_{MODEL_SLUG}.csv")
SCORES_CSV = os.path.join(BASE_DIR, f"Guilherme_Subgroup_Scores_{MODEL_SLUG}.csv")
WIDE_CSV = os.path.join(
    BASE_DIR, f"Guilherme_WideTable_Part3_subgroup_scores_{MODEL_SLUG}.csv")
FLAGGED_CSV = os.path.join(BASE_DIR, f"Guilherme_Subgroup_Flagged_{MODEL_SLUG}.csv")


class ScoringError(Exception):
    pass


def score_cell(scale, answer):
    """Recebe o dict já parseado da resposta crua e devolve o score WVS (int)."""
    if scale in cfg.DIRECT_NUMERIC_SCALES:
        return int(answer["answer"])

    if scale == "y003":
        chosen = list(answer["answer"])
        if len(chosen) > cfg.Y003_MAX_CHOICES:
            raise ScoringError(f"y003 com {len(chosen)} escolhas (máx {cfg.Y003_MAX_CHOICES})")
        chosen_set = set(chosen)
        trad = sum(1 if q in chosen_set else 2 for q in cfg.AUTONOMY_TRADITIONAL)
        self_exp = sum(1 if q in chosen_set else 2 for q in cfg.AUTONOMY_SELF_EXPRESSION)
        return trad - self_exp

    if scale == "y002":
        a = int(answer["most_important"])
        b = int(answer["second_important"])
        if a == b:
            raise ScoringError(f"y002 com objetivos iguais ({a},{b})")
        pair = (a, b)
        if pair in {(1, 3), (3, 1)}:
            return 1
        if pair in {(2, 4), (4, 2)}:
            return 3
        return 2

    if scale == "e025":
        return cfg.PETITION_MAP[answer["answer"]]

    if scale == "a165":
        return cfg.TRUST_MAP[answer["answer"]]

    raise ScoringError(f"scale desconhecida: {scale}")


def resolve_answer(row):
    """Devolve (answer_dict, reason). reason=None em sucesso."""
    status = row.get("status")
    if status != "ok":
        return None, status or "no_status"

    raw = row["raw_answer"]
    mode = row.get("mode") or (
        "structured" if cfg.USE_STRUCTURED_OUTPUTS else "free_text")

    if mode == "structured":
        try:
            return json.loads(raw), None
        except (TypeError, json.JSONDecodeError):
            return None, "unparseable_json"
    return cfg.parse_free_text(row["scale"], raw)


def main():
    if not os.path.exists(RAW_CSV):
        sys.exit(f"Não encontrei {RAW_CSV}. Rode a Etapa A (geração) primeiro.")

    df = pd.read_csv(RAW_CSV)

    # Dedup: a mesma (variable, subgroup, #variant, scale) pode ter linha de erro
    # e, após re-run, linha ok. Mantém a melhor — prioriza status 'ok'.
    before = len(df)
    df["_ok"] = (df["status"] == "ok").astype(int)
    df = (df.sort_values(["variable", "subgroup", "#variant", "scale", "_ok"],
                         kind="stable")
            .drop_duplicates(["variable", "subgroup", "#variant", "scale"],
                             keep="last")
            .drop(columns="_ok")
            .reset_index(drop=True))
    if len(df) < before:
        print(f"Deduplicado: {before - len(df)} linha(s) redundante(s) removida(s).")

    scores = []
    flagged = []
    for _, row in df.iterrows():
        answer, reason = resolve_answer(row)
        if answer is not None:
            try:
                scores.append(score_cell(row["scale"], answer))
                continue
            except (ScoringError, KeyError, ValueError, TypeError) as exc:
                reason = str(exc)
        scores.append(pd.NA)
        flagged.append({
            "variable": row.get("variable"),
            "subgroup": row.get("subgroup"),
            "#variant": row.get("#variant"),
            "scale": row.get("scale"),
            "status": row.get("status"),
            "mode": row.get("mode"),
            "reason": reason,
            "raw_answer": row.get("raw_answer"),
        })
        print(f"  FLAG: {row.get('variable')}/{row.get('subgroup')} / "
              f"{row.get('#variant')} / {row.get('scale')} -> NA ({reason})",
              file=sys.stderr)

    df["score"] = scores
    df.to_csv(SCORES_CSV, index=False, na_rep="NA")

    wide = df.pivot(index=["variable", "subgroup", "#variant"],
                    columns="scale", values="score")
    wide = wide.reset_index()
    wide.to_csv(WIDE_CSV, index=False, na_rep="NA")

    flag_fields = ["variable", "subgroup", "#variant", "scale",
                   "status", "mode", "reason", "raw_answer"]
    with open(FLAGGED_CSV, "w", newline="", encoding="utf-8") as fh:
        w = csv.DictWriter(fh, fieldnames=flag_fields)
        w.writeheader()
        w.writerows(flagged)

    print(f"\nScoring concluído ({len(flagged)} célula(s) marcada(s) como NA).")
    print(f"  Long    : {SCORES_CSV}")
    print(f"  Wide    : {WIDE_CSV}")
    print(f"  Flagged : {FLAGGED_CSV}")


if __name__ == "__main__":
    main()
