# cps_standup.py

## Purpose

The script collects data for the CPS performance standup report. It does three jobs:

1. It reads performance results from Jenkins (k6 KPIs and Groovy graphs).
2. It reads error lines from the console logs of failed builds.
3. It records the result of each run (passed, failed, still running).

It also does simple maths on the results: medians and percent changes. It makes **no judgement**. It does not say that a KPI is degraded or that a run is a problem. The aiops agent `cps-standup-report` reads the numbers and applies the rules in its prompt (`shared/agents/cps-standup-report.md`). This script is part of the aiops ability `cps_standup`; the ability runs it through `run_report.sh`. It started as the Kiro PoC in the CPS repo (`test-tools/ai-ops`).

All times are UTC. This is the Jenkins server time, so the times match the logs.

## Requirements

- Python 3. The script uses only the standard library.
- Network access to `https://jenkins.nordix.org`.
- The script works the same on Windows, Linux and macOS.

## Usage

```
python cps_standup.py              # print the compact findings to stdout
python cps_standup.py --csv DIR    # also write the full detail to DIR
```

A run takes about 5 to 10 seconds. By default the script writes no files: it prints the compact findings (about 10,000 characters) to stdout. aiops cuts every tool result to 15,000 characters, so this is what the agent reads.

With `--csv DIR`, the script also writes these files to `DIR` and prints their paths on stderr. Use them to check a number by hand; they hold every value at full precision.

| File | Content |
|---|---|
| `findings.txt` | the compact findings (same as stdout) |
| `overview.csv` | `as_of`, `timezone`, `author`, `windows`, `warnings` |
| `k6.csv` | everything under `k6` |
| `groovy.csv` | everything under `groovy` |
| `endurance.csv` | everything under `endurance` |

The environment variable `CPS_REPORT_AUTHOR` sets the author name in the output. If it is not set, the script builds the name from the login name.

## Compact findings format

- Single values are `path=value` lines.
- Lists of items (series, groups, latest runs, night runs, gaps, failed runs, weekend runs) are tables: one row per item, columns separated by ` | `, with the original field names as headers.
- For `series` and `groups`, only the fields the report rules use are kept. `page_text` is left out.
- Numbers are rounded (fractions to 3 decimals). Long evidence lines are cut at 200 characters.
- A long `evidence` or `failed_tests` cell that repeats an earlier row is written as `same as #<build>`.
- Evidence lines skip JSON dumps (lines starting with `{` or `[`); `FATAL:` lines count as decisive.
- If `summary.csv` in the k6 plot zip is empty, the KPI list is read from `test-cases.csv` and `k6.data_notes` says so. If a plot zip has no usable data at all, that source fails with a clear message in `warnings`.
- If the text is longer than 14,000 characters, the script adds a warning line at the end.

The settings are the constants `SERIES_FIELDS`, `GROUP_FIELDS`, `COMPACT_SIZE_LIMIT` and `EVIDENCE_MAX_CHARS`.

## CSV format (`--csv`)

Each CSV file is a table with two columns: `path` and `value`. Each row is one value: about 830 rows for k6, 530 for Groovy, 35 for endurance and 10 for the overview.

```
path,value
k6.plot_status.build,11159
k6.groups[0].group,3a-3e ID searches
k6.groups[0].kpis[0],3a
k6.groups[0].kpis_breaching_threshold,[]
```

- A path uses dots for names and `[n]` for the position in a list. `k6.groups[0]` is the first item of the list `k6.groups`.
- The first name in a path is the section name. It is the same as the file name, except for the values in `overview.csv`.
- Strings are plain text. Numbers, `null`, `true`, `false`, `[]` and `{}` use their JSON form.

## What the script collects

### Top-level values

| Section | Content |
|---|---|
| `as_of` | The time of the run, for example `Mon 23 Nov 2026 10:36 UTC`. |
| `timezone`, `author` | The time zone note and the author name. |
| `windows` | The time windows used for the comparisons. |
| `warnings` | One line for each source that failed to load. Empty if all is well. |

### k6 KPIs (`k6`)

Source: job `onap-kpi-regular-performance-test-k6` and its plot page.

| Section | Content |
|---|---|
| `plot_status` | The last build that is plotted, its start time and its age in hours (`age_h`). |
| `series` | One entry for each KPI. See "Numbers for each KPI or graph" below. |
| `groups` | The KPIs in 9 groups. Each group has the median change against yesterday and the KPIs over their threshold. |
| `latest_runs` | The last 5 builds with result and `building`. |
| `gaps` | Builds with no plotted results, with the failed tests and error lines. |
| `night_runs` | The runs between 00:00 and 02:30 today and on the 3 nights before. |
| `ref_changes_last_24_runs` | Changes of the tested branch or ref in the last 24 runs. Empty means no change. |
| `failed_runs_24h` | Failed builds in the last 24 hours, with the KPIs that failed. |

### Groovy graphs (`groovy`)

Source: job `onap-cps-master-performance-test-java` and its plot page.

| Section | Content |
|---|---|
| `plot_status`, `latest_runs`, `gaps` | The same as for k6. |
| `series` | One entry for each of the 18 graphs. |
| `failures.today` | The last 24 finished builds: runs, failed runs, test failures, distinct tests, and the details of each failed run. |
| `failures.yesterday` | The same for the 24 builds before. |

A failed test has a `timing_limit` flag. It is true when the failure text contains `timeLimitFactor`.

### Endurance (`endurance`)

Source: job `onap-endurance-performance-test-k6`.

The top level describes the latest build: result, age, duration, `building`, `test_failures_line` and the last 7 results (`recent_results`). If the build failed, or `test_failures_line` is not 0, it also has `evidence` (error lines).

On **Mondays**, `weekend_runs` lists the Saturday and Sunday builds. Each entry has `day`, `ran` and the same fields as the latest build. If no build ran on a day, the entry has only `day` and `ran: false`.

## Numbers for each KPI or graph

Each entry in `series` has these values:

| Value | Meaning |
|---|---|
| `worse_pct_vs_previous_24h` | Median of recent runs (last 24 h) against the median of the 24 h before. |
| `night_worse_pct_vs_previous_nights` | Tonight's 00:00 to 02:30 median against each of the 3 nights before. |
| `worse_pct_vs_baseline`, `z`, `share_recent_same_side` | Recent runs against the last 72 runs before midnight. The `z` value is a measure of how far the recent median is from the baseline. The share is the part of the recent runs on the same side of the baseline median. |
| `changepoint` | The point in the last 24 runs where the level changed the most. It has the build, the time, the change and the `z` value. |
| `threshold`, `latest_value`, `threshold_breach_builds_since_recent` | k6 only. The limit, the last value and the recent builds over the limit. |
| `n_recent`, `n_baseline`, `n_previous_24h` | The number of runs used. |

**A positive "worse" value always means worse.** For KPIs where lower is better (times), a higher value is worse. For KPIs where higher is better (throughput), a lower value is worse. The script changes the sign so the meaning is the same everywhere. The `z` value uses the same sign.

If there are not enough runs, the value is left out. A baseline needs at least 20 runs. A recent window needs at least 6.

## Time windows

| Window | Period |
|---|---|
| Recent runs | the last 24 hours (rolling), without night runs |
| Baseline | the last 72 runs before the recent window, without night runs |
| Previous 24 h | the 24 hours before the recent window, without night runs |
| Night | 00:00 to 02:30, today and the 3 days before |

## How it works

1. `collect_all_findings` starts three collectors at the same time: `collect_k6`, `collect_groovy` and `collect_endurance`. If one fails, the others still finish. The error goes into `warnings`.
2. Each plotted job downloads its list of builds, the zip file of plot data and the plot page. `collect_plotted_job` does this for k6 and Groovy.
3. For each KPI or graph, `summarise_data` joins the values to the build times and works out the numbers above.
4. For failed builds and gaps, `read_console_facts` reads the last 400,000 bytes of the console log. It finds the failed tests, the failed KPIs, the crossed thresholds and the key error lines.
5. `write_findings_file` turns the findings into `path,value` rows and writes one file for the overview and one for each source.

Network errors are tried 3 times. Each request times out after 90 seconds.

## What the script does not do

- It does not decide if a result is good or bad.
- It does not send mail or change anything on Jenkins. It only reads.
- It does not store a history. Each run replaces the files from the last run.

## Main parts of the code

| Part | Role |
|---|---|
| `TimeWindows` | Builds the time windows from the current time. |
| `fetch`, `fetch_text`, `fetch_builds_by_number`, `fetch_zip`, `fetch_console_tail` | Read from Jenkins. |
| `median`, `percent_change`, `compare_to_baseline`, `find_changepoint` | The maths. |
| `read_k6_kpi_data`, `read_groovy_graph_data` | Read the values of each KPI or graph from the plot zip. |
| `summarise_data` | The numbers for one KPI or graph. |
| `parse_failed_tests`, `extract_error_lines`, `read_console_facts` | Read the console logs. |
| `describe_build` | The result, time, age and duration of one build. |
| `find_unplotted_builds` | The gaps: builds with no plotted results. |
| `summarise_kpi_group`, `summarise_groovy_failures` | The group and failure summaries. |
| `build_compact_text`, `compact_table`, `compact_value` | The compact findings. |
| `flatten_to_paths`, `write_findings_file`, `write_detail_files` | The `--csv` output. |

## Settings in the script

The settings are constants at the top of the file: the Jenkins job names, the 72-run baseline, the night window, the 24-hour recent window, the changepoint search size and the list of Groovy graphs and KPI groups. To change a window or a job name, change the constant. The prompt rules (for example the 5% and 10% limits) are not in the script.
