"""Trains the category model on names.txt and writes the app's assets.

    python train.py <folder with MiniLM's model.onnx and tokenizer.json> <app folder>

Needs numpy, scipy, scikit-learn, onnxruntime and tokenizers. The MiniLM files are
onnx/model_quint8_avx2.onnx and tokenizer.json from sentence-transformers/all-MiniLM-L6-v2.
clean, char_features and the feature order must match lib/categories/ in the app.
"""

import json
import random
import re
import shutil
import sys
from pathlib import Path

import numpy as np
import onnxruntime as ort
import scipy.sparse as sp
from sklearn.linear_model import LogisticRegression
from sklearn.model_selection import GroupKFold
from tokenizers import Tokenizer

BUCKETS = 8192
C = 5
PERSON = "person"  # Not one of the app's categories.
HERE = Path(__file__).resolve().parent


def clean(name):
    name = re.sub(r"@.*$", "", name.lower())
    name = re.sub(r"['’]", "", name)
    name = re.sub(r"\d{3,}", " ", name)
    return " ".join(re.sub(r"[^\w]|_", " ", name).split())


def fnv(data):
    h = 0x811C9DC5
    for byte in data:
        h = ((h ^ byte) * 0x01000193) & 0xFFFFFFFF
    return h


def char_features(names):
    rows, cols, values = [], [], []
    for row, name in enumerate(names):
        found = set()
        for word in name.split():
            word = f" {word} "
            for n in range(2, 6):
                for i in range(len(word) - n + 1):
                    found.add(fnv(word[i : i + n].encode()) % BUCKETS)
        for col in found:
            rows.append(row)
            cols.append(col)
            values.append(len(found) ** -0.5)
    return sp.csr_matrix((values, (rows, cols)), shape=(len(names), BUCKETS))


class Encoder:
    def __init__(self, folder):
        options = ort.SessionOptions()
        options.intra_op_num_threads = 2
        self.session = ort.InferenceSession(str(folder / "model.onnx"), options)
        self.tokenizer = Tokenizer.from_file(str(folder / "tokenizer.json"))
        self.tokenizer.no_padding()
        self.tokenizer.enable_truncation(32)

    def ids(self, name):
        return self.tokenizer.encode(name).ids

    def __call__(self, names):
        out = []
        for name in names:
            ids = np.array([self.ids(name)])
            tokens = self.session.run(
                None,
                {
                    "input_ids": ids,
                    "attention_mask": np.ones_like(ids),
                    "token_type_ids": np.zeros_like(ids),
                },
            )[0][0]
            mean = tokens.mean(0)
            out.append(mean / np.linalg.norm(mean))
        return np.array(out)


def load_names():
    pairs = []
    for line in (HERE / "names.txt").read_text(encoding="utf-8").splitlines():
        category, names = line.split(": ", 1)
        pairs += [(name, category) for name in names.split(" | ")]
    return pairs + [(name, PERSON) for name in people()]


def people(count=400, seed=3):
    """Made-up names. Nobody can tell what a payment to a person was for, so the app asks."""
    first, last = (
        line.split(": ", 1)[1].split(" | ")
        for line in (HERE / "people.txt").read_text(encoding="utf-8").splitlines()
    )
    pick = random.Random(seed)
    names = {f"{pick.choice(first)} {pick.choice(last)}" for _ in range(count * 3 // 4)}
    names |= {f"{pick.choice(first)} {pick.choice(first)} {pick.choice(last)}" for _ in range(count // 4)}
    return sorted(names)


def as_banks_write(names, seed=1):
    """Capitals, cut short, or a UPI id."""
    pick = random.Random(seed)
    return [
        pick.choice([n.upper(), n.upper()[:14], re.sub("[^a-z]", "", n.lower()) + "@okbank"])
        for n in names
    ]


def fit(x, y):
    return LogisticRegression(C=C, max_iter=500, class_weight="balanced").fit(x, y)


def main():
    model_folder, app = Path(sys.argv[1]), Path(sys.argv[2])
    pairs = load_names()
    categories = list(dict.fromkeys(c for _, c in pairs))
    names = [n for n, _ in pairs]
    texts = [clean(n) for n in names + as_banks_write(names)]
    y = np.array([categories.index(c) for _, c in pairs] * 2)
    groups = np.array([clean(n) for n in names] * 2)
    encoder = Encoder(model_folder)
    x = sp.hstack([sp.csr_matrix(encoder(texts)), char_features(texts)]).tocsr()

    held_out = np.zeros((len(y), len(categories)))
    for train, test in GroupKFold(5).split(x, y, groups):
        held_out[test] = fit(x[train], y[train]).predict_proba(x[test])
    bank = slice(len(names), None)
    confidence, right = held_out[bank].max(1), held_out[bank].argmax(1) == y[bank]
    top3 = (np.argsort(-held_out[bank], 1)[:, :3] == y[bank][:, None]).any(1)
    person = categories.index(PERSON)
    shop = y[bank] != person
    guess = held_out[bank].argmax(1)
    print(f"People seen as shops {(guess[~shop] != person).mean():.3f}, shops seen as people {(guess[shop] == person).mean():.3f}")
    confidence, right, top3 = confidence[shop], right[shop], top3[shop]
    sure_shop = guess[shop] != person
    print(f"{shop.sum()} names. Held out, as banks write them: first guess {right.mean():.3f}, top 3 {top3.mean():.3f}")
    for t in (0.4, 0.5, 0.6, 0.7):
        sure = (confidence >= t) & sure_shop
        print(f"  confidence {t}: suggests {sure.mean():.3f}, right {right[sure].mean():.3f}")

    model = fit(x, y)
    assets = app / "assets" / "category_model"
    assets.mkdir(parents=True, exist_ok=True)
    # One row per category: 384 meaning weights, the character buckets, then the bias.
    np.hstack([model.coef_, model.intercept_[:, None]]).astype("<f4").tofile(assets / "weights.bin")
    (assets / "categories.txt").write_text("\n".join(categories) + "\n", encoding="utf-8", newline="\n")
    vocabulary = json.loads((model_folder / "tokenizer.json").read_text(encoding="utf-8"))["model"]["vocab"]
    words = sorted(vocabulary, key=vocabulary.get)
    assert [vocabulary[w] for w in words] == list(range(len(words)))
    (assets / "vocab.txt").write_text("\n".join(words) + "\n", encoding="utf-8", newline="\n")
    shutil.copyfile(model_folder / "model.onnx", assets / "minilm.onnx")

    # What the app's Dart code must reproduce. The first one also checks the model on the phone.
    samples = ["Udupi Restaurant", "SRI LAKSHMI MEDICALS", "Domino's-Pizza_12345", "tatapower@okbank", "Café Déjà", "RAMESH KUMAR"]
    vectors = encoder([clean(s) for s in samples])
    scores = model.predict_proba(sp.hstack([sp.csr_matrix(vectors), char_features([clean(s) for s in samples])]).tocsr())
    fixture = [
        {
            "name": s, "clean": clean(s), "ids": encoder.ids(clean(s)),
            "embedding": [round(float(v), 5) for v in vector],
            "best": categories[p.argmax()], "confidence": round(float(p.max()), 4),
        }
        for s, vector, p in zip(samples, vectors, scores)
    ]
    (app / "test" / "categories").mkdir(parents=True, exist_ok=True)
    (app / "test" / "categories" / "model_samples.json").write_text(json.dumps(fixture, ensure_ascii=False), encoding="utf-8")
    (assets / "check.json").write_text(json.dumps(fixture[0]["embedding"]), encoding="utf-8")


if __name__ == "__main__":
    main()
