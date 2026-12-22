#!/usr/bin/env python3
"""LA8DKA: trial translation of 50 app texts to Norwegian Bokmål.

Sends 50 texts from lib/l10n/app_en.arb, one at a time, to a local
NorMistral-11B-translate running in llama-server, using the prompt format
from the model's chat_template.jinja:

    <s><source> TEXT</source>

    ## bokmål:
    <target>

For every text it prints the English and the Norwegian, whether the
placeholders ({name}, {count} and so on) came back unchanged, and whether
llama.cpp split the prompt into the same tokens as the Hugging Face
tokenizer (when --hf-tokenizer is given and transformers is installed).
The full result is also written to nb_translate_test.json.

This is a one-off quality test, not part of the app or its build.

Usage, on the machine that runs llama-server:

    python3 nb_translate_test.py --arb app_en.arb \\
        --server http://127.0.0.1:8081 \\
        --hf-tokenizer ~/models/normistral-11b-translate
"""

import argparse
import json
import os
import re
import sys
import time
import urllib.request

# 50 texts: short buttons, sentences, LA8DKA additions (channel check, tune
# delays, simple mode, quick messages), radio terms (region, advert, flood,
# repeater), placeholders and two plural forms.
KEYS = [
    "common_cancel",
    "common_done",
    "common_settings",
    "connectSheet_title",
    "channels_hideFromList",
    "channels_keepHidden",
    "channelCheck_title",
    "channelCheck_settingsSubtitle",
    "channelCheck_noPlace",
    "channelCheck_nearest",
    "channelCheck_postcodeUnknown",
    "channelCheck_tooFar",
    "channelCheck_otherChannels",
    "channelCheck_fixSelected",
    "channelCheck_allGood",
    "settings_regionSettingsSubtitle",
    "settings_regionEmptyExplanation",
    "settings_regionFetchFromRepeaters",
    "settings_regionDefaultSubtitle",
    "settings_regionNoRegion",
    "settings_regionRadioDefaultSubtitle",
    "settings_advertLocationSubtitle",
    "settings_sendAdvertisementSubtitle",
    "appSettings_floodRetries",
    "appSettings_keepScreenOn",
    "routing_modeFloodHint",
    "repeater_errorLoadingStatus",
    "repeater_packetTxTotal",
    "channelPath_copyReversePath",
    "timingTune_title",
    "timingTune_hubSubtitle",
    "timingTune_intro",
    "timingTune_stepDiscover",
    "timingTune_waitNote",
    "timingTune_left",
    "simpleMode_connected",
    "simpleMode_connecting",
    "simpleMode_hello",
    "simpleMode_newCount",
    "simpleMode_disconnectedText",
    "simpleMode_noRadioText",
    "simpleMode_reconnectFailed",
    "quickMessages_description",
    "quickMessages_add",
    "chat_tooLongForOneMessage",
    "losSelectedObstructionDetails",
    "coverage_removeAll",
    "coverage_failed",
    "messageStatus_heardRepeatedCount",
    "channelParticipants_count",
]

PLACEHOLDER = re.compile(r"\{(\w+)")


def prompt_for(text, target):
    # Same as chat_template.jinja: the source text always starts with a space.
    source = text if text.startswith(" ") else " " + text
    return f"<source>{source}</source>\n\n## {target}:\n<target>"


def post(server, path, body):
    req = urllib.request.Request(
        server.rstrip("/") + path,
        data=json.dumps(body).encode("utf-8"),
        headers={"Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req, timeout=600) as resp:
        return json.loads(resp.read().decode("utf-8"))


def load_hf_tokenizer(path):
    if not path:
        return None, "not asked for"
    try:
        from transformers import AutoTokenizer
    except ImportError:
        return None, "transformers is not installed"
    return AutoTokenizer.from_pretrained(os.path.expanduser(path)), "loaded"


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    here = os.path.dirname(os.path.abspath(__file__))
    ap.add_argument(
        "--arb",
        default=os.path.join(here, "..", "..", "lib", "l10n", "app_en.arb"),
        help="path to app_en.arb",
    )
    ap.add_argument("--server", default="http://127.0.0.1:8081")
    ap.add_argument("--target", default="bokmål")
    ap.add_argument("--hf-tokenizer", default="")
    ap.add_argument("--limit", type=int, default=len(KEYS))
    ap.add_argument("--out", default="nb_translate_test.json")
    args = ap.parse_args()

    with open(args.arb, encoding="utf-8") as f:
        arb = json.load(f)
    missing = [k for k in KEYS if k not in arb]
    if missing:
        sys.exit(f"Missing in {args.arb}: {', '.join(missing)}")

    hf, hf_state = load_hf_tokenizer(args.hf_tokenizer)
    print(f"Server {args.server}, target {args.target}, HF tokenizer: {hf_state}")

    results = []
    started = time.time()
    for n, key in enumerate(KEYS[: args.limit], 1):
        en = arb[key]
        prompt = prompt_for(en, args.target)
        t0 = time.time()
        reply = post(
            args.server,
            "/completion",
            {
                "prompt": prompt,
                "n_predict": 256,
                "temperature": 0,
                "cache_prompt": True,
            },
        )
        seconds = time.time() - t0
        nb = reply.get("content", "").strip()
        placeholders_ok = sorted(PLACEHOLDER.findall(en)) == sorted(
            PLACEHOLDER.findall(nb)
        )
        tokens_same = None
        if hf is not None:
            ours = post(
                args.server,
                "/tokenize",
                {"content": prompt, "add_special": True, "parse_special": True},
            )["tokens"]
            theirs = hf("<s>" + prompt, add_special_tokens=False)["input_ids"]
            tokens_same = ours == theirs
        results.append(
            {
                "n": n,
                "key": key,
                "en": en,
                "nb": nb,
                "placeholders_ok": placeholders_ok,
                "tokens_same": tokens_same,
                "seconds": round(seconds, 1),
            }
        )
        flags = "placeholders OK" if placeholders_ok else "PLACEHOLDERS CHANGED"
        if tokens_same is not None:
            flags += ", tokens same" if tokens_same else ", TOKENS DIFFER"
        print(f"\n{n:02d} {key}  ({flags}, {seconds:.1f} s)")
        print(f"   EN: {en}")
        print(f"   NB: {nb}")

    total = time.time() - started
    bad_ph = [r["key"] for r in results if not r["placeholders_ok"]]
    bad_tok = [r["key"] for r in results if r["tokens_same"] is False]
    print(f"\nDone: {len(results)} texts in {total / 60:.1f} min.")
    print(f"Placeholders changed: {len(bad_ph)} {bad_ph}")
    if hf is not None:
        print(f"Tokens differ: {len(bad_tok)} {bad_tok}")
    with open(args.out, "w", encoding="utf-8") as f:
        json.dump(results, f, ensure_ascii=False, indent=2)
    print(f"Saved {args.out}")


if __name__ == "__main__":
    main()
