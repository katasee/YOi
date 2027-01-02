---
paths:
  - "YOi/Localizable/**"
  - "YOi/InfoPlist.xcstrings"
  - "YOi/Models/Profession/**"
---
# Copy

- User-facing text lives in `Localizable.xcstrings` under `feature.kind.name`, added in the change
  that uses it. Not localized: the "YOi" name, and the default message texts in `MessageLanguage`,
  which are in the language picked per send; `professions.json`, whose names become the
  master's own data, and the joined "Brows and lashes" name beside it in `ProfessionCatalog`.
- **Every key carries `uk` (source), `en` and `pl`.** Without `pl` a Polish iPhone shows English,
  silently. Plurals need Polish `one` / `few` / `many` / `other`.
- After merging `main` compare every key's `pl` with its `uk`: git merges the JSON as text and has
  moved a `pl` block onto a neighbouring key.
- No long dash (— or –) in any language: a comma, a colon or a new sentence.
- The app is for any master, not only nails; the client is gender-neutral.
- **Ukrainian** addresses the master as «ви».
- **Polish** uses the informal «ty», written for sense, lowercase «twój», no gendered verb forms
  («Już potwierdzono»). Terms: window «okienko», booking «wizyta», plan «plan», client «klient»,
  Розклад «Grafik», to book «Umów» («Zapisz» is Save).
- A copy-only change runs no tests.
