---
name: cps_standup_ext
description: Collects the CPS performance standup data (k6 KPIs, Groovy graphs, gaps, failures, endurance) from Nordix Jenkins and returns compact findings for the daily standup report.
scripts:
  - name: run_report
    file: run_report.sh
    description: >-
      Fetch the CPS performance data from Nordix Jenkins and return the compact
      standup findings as text (about 10,000 characters). Takes no arguments.
      Read-only: it changes nothing in Jenkins and writes no files. Takes about
      5 to 10 seconds.
---

Use `run_report` to get the data for the CPS performance standup report. Call it once, with no arguments, and use its output as the findings. Do not fetch Jenkins any other way.
