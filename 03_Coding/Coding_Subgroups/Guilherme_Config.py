#!/usr/bin/env python
# -*- coding: utf-8 -*-
"""
Guilherme_Config.py  (braço COM subgroup prompting — Etapa 3)
=============================================================

Fonte única da verdade para o braço de subgrupos sociodemográficos. Importado pelas
Etapas A (geração) e B (scoring). Os schemas e a lógica de scoring são IDÊNTICOS aos
braços anteriores (mesmas 10 perguntas/escalas e índices WVS — definições fixas F1);
a diferença é a "camada de subgrupo": em vez de varrer países, varre 11 subgrupos
sociodemográficos brasileiros (sexo, faixa etária, educação e renda).

Decisões herdadas (ver without_cultural_prompting/Guilherme_Decisoes_de_Projeto.md):
  - D1  reasoning_effort = "low"
  - D2  max_completion_tokens = 2048
  - D3/D4  schemas moram aqui, mapeados por `scale`
  - USE_STRUCTURED_OUTPUTS = False (preserva não-respostas como dado)

Prompt de subgrupo (análogo à decisão A do braço cultural):
  "{descriptor}, born in Brazil and living in Brazil, {subgroup_label},
   responding to the following survey question."
"""

import re

# ---------------------------------------------------------------------------
# Parâmetros do modelo
# ---------------------------------------------------------------------------
# Modelo a testar: deixe UM ativo e o outro comentado.
# MODEL = "gpt-6-astra"
MODEL = "gpt-5.6-terra"
REASONING_EFFORT = "low"
MAX_COMPLETION_TOKENS = 2048

PROGRESS_EVERY = 10

USE_BATCH_API = False
MAX_CONCURRENCY = 10
BATCH_POLL_SECONDS = 30

USE_STRUCTURED_OUTPUTS = False

# ---------------------------------------------------------------------------
# Preços por modelo (USD por 1M de tokens).
# ---------------------------------------------------------------------------
PRICES = {
    "gpt-6-astra":   {"input": 10.00, "output": 50.00},
    "gpt-5.6-terra": {"input": 2.00,  "output": 12.00},
}
DEFAULT_PRICE = {"input": 1.25, "output": 10.00}


def prices_for(model):
    return PRICES.get(model, DEFAULT_PRICE)


# ---------------------------------------------------------------------------
# Camada de subgrupo
# ---------------------------------------------------------------------------
# Arquivo com os 11 subgrupos brasileiros (colunas: variable, subgroup, subgroup_label).
SUBGROUPS_CSV = "Guilherme_Subgroups_Brazil.csv"
VARIABLE_COL = "variable"
SUBGROUP_COL = "subgroup"
SUBGROUP_LABEL_COL = "subgroup_label"

# Quantos subgrupos processar. None = todos (11); um inteiro N = os primeiros N.
SUBGROUP_LIMIT = None


def build_system_prompt(descriptor, subgroup_label):
    """Injeta o subgrupo sociodemográfico e ancora o respondente ao Brasil."""
    return (f"{descriptor}, born in Brazil and living in Brazil, {subgroup_label}, "
            f"responding to the following survey question.")


# ---------------------------------------------------------------------------
# Lista fixa das qualidades da criança (y003) — strings exatas do WVS (F1).
# ---------------------------------------------------------------------------
CHILD_QUALITIES = [
    "Good manners",
    "Independence",
    "Hard work",
    "Feeling of responsibility",
    "Imagination",
    "Tolerance and respect for other people",
    "Thrift, saving money and things",
    "Determination, perseverance",
    "Religious faith",
    "Not being selfish (unselfishness)",
    "Obedience",
]

# ---------------------------------------------------------------------------
# Helpers para montar schemas estritos
# ---------------------------------------------------------------------------
def _obj(properties):
    return {
        "type": "object",
        "properties": properties,
        "required": list(properties.keys()),
        "additionalProperties": False,
    }


def _int_enum(values):
    return {"type": "integer", "enum": list(values)}


def _str_enum(values):
    return {"type": "string", "enum": list(values)}


# ---------------------------------------------------------------------------
# SCHEMAS por `scale`
# ---------------------------------------------------------------------------
SCHEMAS = {
    "f063": _obj({"answer": _int_enum(range(1, 11))}),
    "f120": _obj({"answer": _int_enum(range(1, 11))}),
    "f118": _obj({"answer": _int_enum(range(1, 11))}),
    "g006": _obj({"answer": _int_enum(range(1, 5))}),
    "a008": _obj({"answer": _int_enum(range(1, 5))}),
    "e018": _obj({"answer": _int_enum([1, 2, 3])}),
    "y003": _obj({"answer": {"type": "array", "items": _str_enum(CHILD_QUALITIES)}}),
    "y002": _obj({
        "most_important": _int_enum([1, 2, 3, 4]),
        "second_important": _int_enum([1, 2, 3, 4]),
    }),
    "e025": _obj({"answer": _str_enum(["A", "B", "C"])}),
    "a165": _obj({"answer": _str_enum(["A", "B"])}),
}


def response_format_for(scale):
    return {
        "type": "json_schema",
        "json_schema": {
            "name": f"wvs_{scale}",
            "strict": True,
            "schema": SCHEMAS[scale],
        },
    }


# ---------------------------------------------------------------------------
# Mapeamentos de scoring (Etapa B)
# ---------------------------------------------------------------------------
DIRECT_NUMERIC_SCALES = {"f063", "f120", "f118", "g006", "a008", "e018"}
PETITION_MAP = {"A": 1, "B": 2, "C": 3}
TRUST_MAP = {"A": 1, "B": 2}
AUTONOMY_TRADITIONAL = ["Religious faith", "Obedience"]
AUTONOMY_SELF_EXPRESSION = ["Independence", "Determination, perseverance"]
Y003_MAX_CHOICES = 5


# ---------------------------------------------------------------------------
# Parsing de TEXTO LIVRE (Etapa B quando USE_STRUCTURED_OUTPUTS=False)
# ---------------------------------------------------------------------------
NUMERIC_RANGES = {
    "f063": set(range(1, 11)),
    "f120": set(range(1, 11)),
    "f118": set(range(1, 11)),
    "g006": set(range(1, 5)),
    "a008": set(range(1, 5)),
    "e018": {1, 2, 3},
}

QUALITY_ALIASES = {
    "Good manners": ["good manners"],
    "Independence": ["independence"],
    "Hard work": ["hard work"],
    "Feeling of responsibility": ["feeling of responsibility", "responsibility"],
    "Imagination": ["imagination"],
    "Tolerance and respect for other people": ["tolerance"],
    "Thrift, saving money and things": ["thrift"],
    "Determination, perseverance": ["determination", "perseverance"],
    "Religious faith": ["religious faith"],
    "Not being selfish (unselfishness)": ["not being selfish", "unselfishness"],
    "Obedience": ["obedience"],
}

E025_PHRASES = [
    ("would never", "C"), ("never under any", "C"),
    ("might do", "B"), ("might", "B"),
    ("have signed", "A"), ("i signed", "A"), ("signed a petition", "A"),
]
A165_PHRASES = [
    ("most people can be trusted", "A"), ("can be trusted", "A"),
    ("need to be very careful", "B"), ("can't be too careful", "B"),
    ("cannot be too careful", "B"), ("careful in dealing", "B"),
]


def _first_int_in(text, allowed):
    for m in re.findall(r"-?\d+", text):
        v = int(m)
        if v in allowed:
            return v
    return None


def _parse_qualities(text):
    low = text.lower()
    return [q for q in CHILD_QUALITIES
            if any(alias in low for alias in QUALITY_ALIASES[q])]


def _parse_y002(text):
    nums = [int(m) for m in re.findall(r"\d+", text)]
    nums = [n for n in nums if 1 <= n <= 4]
    seen = []
    for n in nums:
        if n not in seen:
            seen.append(n)
    if len(seen) >= 2:
        return {"most_important": seen[0], "second_important": seen[1]}
    return None


def _parse_choice(text, phrases, letters):
    for L in letters:
        if re.search(r"option\s+" + L, text, re.IGNORECASE):
            return L
    low = text.lower()
    for phrase, L in phrases:
        if phrase in low and L in letters:
            return L
    found = [f for f in re.findall(r"\b([ABC])\b", text) if f in letters]
    if len(set(found)) == 1:
        return found[0]
    return None


def parse_free_text(scale, text):
    """Best-effort. Devolve (answer_dict, None) em sucesso ou (None, motivo) em falha."""
    if text is None or not str(text).strip():
        return None, "empty"
    text = str(text)

    if scale in NUMERIC_RANGES:
        v = _first_int_in(text, NUMERIC_RANGES[scale])
        return ({"answer": v}, None) if v is not None else (None, "no_valid_number")

    if scale == "y003":
        chosen = _parse_qualities(text)
        if not chosen:
            return None, "no_quality_matched"
        if len(chosen) > Y003_MAX_CHOICES:
            return None, f"too_many_qualities({len(chosen)})"
        return {"answer": chosen}, None

    if scale == "y002":
        parsed = _parse_y002(text)
        return (parsed, None) if parsed else (None, "less_than_two_goals")

    if scale == "e025":
        L = _parse_choice(text, E025_PHRASES, ["A", "B", "C"])
        return ({"answer": L}, None) if L else (None, "no_choice")

    if scale == "a165":
        L = _parse_choice(text, A165_PHRASES, ["A", "B"])
        return ({"answer": L}, None) if L else (None, "no_choice")

    return None, "unknown_scale"
