---
title: "Add ML-DSA-44 API key stamping"
date: "2026-12-15"
bump: "minor"
---

Sync the generated client to the current public API, including `API_KEY_CURVE_ML_DSA_44`. Pass `api_key_algorithm` when configuring a client. P-256 stays the default. An ML-DSA-44 client stamps the raw request body and sends `SIGNATURE_SCHEME_TK_API_ML_DSA_44`. Loading that key requires OpenSSL 3.5 or newer.
