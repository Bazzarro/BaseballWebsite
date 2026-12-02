---
title: 'User Manual'
description: 'How to install and run the Baseball Attendance Simulator, its analytics dashboard, and the query benchmark.'
pubDate: 'Dec 02 2026'
heroImage: '../../assets/blog-placeholder-1.jpg'
---

## Technical PDF
See our attached [technical PDF](https://github.com/Bazzarro/BaseBallAttendanceSimulator/blob/main/BAS_Technical_Report.pdf) for more detail on our execution and thinking process, or visit our GitHub for the full open-source repository.

## Quick start

- **Analytics Dashboard (Dash v2.0.0):** multi-page web interface featuring league-wide overview metrics, detailed park and weather analytics, and the interactive Game Simulator.
- **Query benchmark:** measures how much the composite indexes speed up the simulator's queries.

Requires Python 3.10+.

### Option A: Automated Setup Script (macOS / Linux / Git Bash)

Clone the repository and run `./run.sh`. The script executes sequentially—installing dependencies, building `baseball_attendance.db` (if not already present), and launching the Dash server only after database setup completes:

```bash
git clone https://github.com/Bazzarro/BaseBallAttendanceSimulator.git
cd BaseBallAttendanceSimulator
chmod +x run.sh
./run.sh
```

### Option B: Manual Step-by-Step Setup (All Platforms)

If you are on Windows Command Prompt/PowerShell or prefer running each step manually:

```bash
git clone https://github.com/Bazzarro/BaseBallAttendanceSimulator.git
cd BaseBallAttendanceSimulator
pip install -r requirements.txt
pip install -r frontend/requirements.txt
python db_setup.py              # builds baseball_attendance.db from the CSVs
cd frontend/src
python app.py                   # start the dashboard & simulator
```

Once running, open **http://localhost:8050** in your browser.

> **Windows:** if `python` can't find pandas or dash, you may have more than one Python installed. Use the launcher with a version, e.g. `py -3.13 db_setup.py`.

## Dashboard & Simulator Usage

The simulator is built directly into the Dash web application (v2.0.0) alongside the league analytics views, removing the need to run separate CLI commands for forecasts. See [frontend/README.md](https://github.com/Bazzarro/BaseBallAttendanceSimulator/blob/main/frontend/README.md) for adding pages and styling.

### 1. League Overview (`/`)
The landing page displays executive summary cards and high-level league trends:
- **KPI Cards:** Total regular-season games, active stadiums (since 2020), average attendance, average runs per game, and average listed ballpark capacity filled.
- **Charts:** League-wide attendance trends (2000–present) and average attendance by day of the week.

### 2. Attendance Analytics (`/analytics`)
Explores the park, environmental, and scheduling factors behind attendance (excluding 2020):
- **Ballpark Run Factors:** Compares park scoring environments against the league average (100 = neutral; above 100 is hitter-friendly).
- **Runs and Attendance by Temperature:** Dual-axis comparison of average fan turnout and scoring across game-time temperature ranges.
- **Recent Attendance by Home Team:** Average attendance over the last 5 seasons by franchise.
- **Average Listed Capacity Filled by Season:** Tracks historical stadium fill percentages over time.
- **Top Matchups by Average Attendance:** Ranks the highest-drawing home-vs.-visiting team pairings.

### 3. Game Simulator (`/simulator`)
The **MLB Game Attendance & Ticket Pricing Simulator** provides an interactive **Matchup & Lineup Card** that runs parameterized forecasts against historical Retrosheet logs and secondary ticket listings:

| Field | Required | Options / Values |
| :--- | :---: | :--- |
| **Home Team** | yes | 3-letter Retrosheet team code (e.g., `BOS`) |
| **Visiting Team** | yes | 3-letter Retrosheet team code (must differ from Home Team) |
| **Day of Week** | yes | `Monday` … `Sunday` |
| **First Pitch** | yes | `Day Game` (`day`) or `Night Game` (`night`) |
| **Sky Condition** | no | `sunny`, `cloudy`, `overcast`, `dome` |
| **Precipitation** | no | `none`, `drizzle`, `rain`, `showers`, `snow` |
| **Temp (°F)** | no | Temperature in °F (`0` to `120`) |

> **Note:** Weather modifiers are applied only when **Sky Condition**, **Precipitation**, and **Temp (°F)** are all populated.

Click **Play Ball — Run Simulation** to view the report in the **Scoreboard Forecast** panel:

```
1. ATTENDANCE PREDICTION
  Predicted Attendance: 35,684
  Expected Range:       32,695 to 38,170
  Confidence Basis:     Exact Match (n=49)

2. FACTOR IMPACT ANALYSIS
  Day of Week (Saturday)   : +934 fans
  Weather (sunny, none, Moderate): -2,197 fans

3. SECONDARY TICKET MARKET PREDICTION
  Predicted Floor Price:   $85.00
  Predicted Average Price: $166.00
  Predicted Ceiling Price: $1,081.00
  Data Source:             Exact Matchup (n=14)
```

**Confidence Basis** shows how the prediction was made. The simulator first averages past games with the same matchup, weekday, and day/night. If there are too few of those, it widens the search in steps: matchup + weekday, then matchup only, then the home team's overall average. `n` is the number of games used.

*(Note: Advanced users can still invoke `python simulator.py -i` or pass CLI flags directly from the root directory if needed, as the dashboard's `/simulator` page executes `simulator.py` under the hood.)*

### Team codes

Codes follow Retrosheet, which marks the league in two-team cities (`NYA` Yankees / `NYN` Mets, `CHA` White Sox / `CHN` Cubs).

| Code | Team | Code | Team | Code | Team |
| :--- | :--- | :--- | :--- | :--- | :--- |
| ARI | Diamondbacks | HOU | Astros | PHI | Phillies |
| ATL | Braves | KCA | Royals | PIT | Pirates |
| BAL | Orioles | ANA | Angels | SDN | Padres |
| BOS | Red Sox | LAN | Dodgers | SFN | Giants |
| CHN | Cubs | MIA | Marlins | SEA | Mariners |
| CHA | White Sox | MIL | Brewers | SLN | Cardinals |
| CIN | Reds | MIN | Twins | TBA | Rays |
| CLE | Guardians | NYN | Mets | TEX | Rangers |
| COL | Rockies | NYA | Yankees | TOR | Blue Jays |
| DET | Tigers | ATH | Athletics | WAS | Nationals |

### Benchmark

Run from the project root to time four simulator queries with and without the composite indexes, then restore the indexes:

```bash
python benchmark.py
```

Recorded results are in [benchmark_results.md](https://github.com/Bazzarro/BaseBallAttendanceSimulator/blob/main/benchmark_results.md).

### Rebuilding the database

`db_setup.py` won't overwrite an existing database. To rebuild after changing the CSVs:

```bash
python db_setup.py --force
```

## How it works

```
clean_*.csv ──► db_setup.py ──► baseball_attendance.db ──► queries.py ──┬─► frontend/ (Dash UI) ──► simulator.py
                                                                        └─► benchmark.py
```

- **`db_setup.py`** creates the schema, loads the CSVs, and links the ticket data to the game data. Ticket sites name games in text ("Pittsburgh Pirates at New York Mets"), so a regex and a team lookup table turn those names into team codes. A venue map does the same for stadium IDs. Gametime prices are stored in cents and converted to dollars.
- **`queries.py`** holds all the SQL in one class, `AttendanceAnalyzer`. Every method runs a parameterized query and returns a pandas DataFrame.
- **`frontend/` (Dash)** serves the multi-page web interface (`Overview`, `Attendance Analytics`, and `Game Simulator`). Analytics pages query `AttendanceAnalyzer` directly, while the `/simulator` page invokes `simulator.py` via subprocess and renders its live scoreboard output. Neither the dashboard, `simulator.py`, nor `benchmark.py` builds raw SQL from user input.

### Database

| Table | Rows | Contents |
| :--- | ---: | :--- |
| `games` | 84,430 | One row per game: date, park, teams, attendance, weather, score |
| `parks` | 672 | Every ballpark in the Retrosheet registry |
| `teams` | 36 | Team codes, including historical franchises |
| `team_lookup` | 30 | Full team name → team code |
| `venue_map` | 30 | Ticket-site venue IDs → park code |
| `gametime_events` | 2,437 | 2026 Gametime listings |
| `seatgeek_events` | 2,285 | 2026 SeatGeek listings |

Five views do the analysis: `v_ticket_pricing` (both ticket sources in one table), `v_team_attendance_stats`, `v_matchup_history`, `v_day_of_week_effects`, and `v_weather_impact`. Column definitions and data notes are in [DATA_GUIDE.md](https://github.com/Bazzarro/BaseBallAttendanceSimulator/blob/main/DATA_GUIDE.md).

## Project structure

```
BaseBallAttendanceSimulator/
├── clean_*.csv            # Cleaned source data (games, parks, teams, gametime, seatgeek)
├── db_setup.py            # Builds baseball_attendance.db
├── queries.py             # AttendanceAnalyzer: all SQL queries
├── simulator.py           # Backend simulation engine (invoked by the dashboard)
├── benchmark.py           # Index performance benchmark
├── run.sh                 # Automated setup & launch script (Unix / Git Bash)
├── requirements.txt
├── frontend/              # Dash multi-page web application (v2.0.0)
│   ├── requirements.txt
│   └── src/
│       ├── app.py         # Main Dash entry point & navigation bar
│       ├── assets/        # CSS & baseball scoreboard theme
│       ├── components/    # Stat and plot card builders
│       └── pages/         # Dashboard routes
│           ├── overview.py    # / (League Overview)
│           ├── analytics.py   # /analytics (Attendance Analytics)
│           └── simulator.py   # /simulator (Game Simulator UI)
└── docs/
    └── technical_report/  # Technical report source (report.html) and screenshots
```

`baseball_attendance.db` is generated and not committed.

## Known limitations

- 2020 games played without fans are stored with attendance 0, which lowers team averages slightly (excluded from historical comparisons on the Attendance Analytics page).
- Night games are recorded with sky = `night`, so "sunny" weather only describes day games.
- Some games, mostly in domes, have a temperature of 0 and are counted as "Cold".
- Some Gametime listings report a maximum price of 0, which lowers the predicted ceiling price.
- Park capacity fill percentages on the Attendance Analytics page use available park-level listings and may exceed 100% when recorded attendance exceeds listed capacity.

## Troubleshooting

| Problem | Fix |
| :--- | :--- |
| `No module named 'pandas'` or `'dash'` | Install both requirement files for the Python you're running (`pip install -r requirements.txt` and `pip install -r frontend/requirements.txt`). |
| `Database not found` | Run `python db_setup.py` from the project root before starting the dashboard. |
| `Database already exists` | Expected. Use `--force` only if you want to rebuild. |
| `Home team and visiting team cannot be the same franchise` | Select two different teams in the Game Simulator dropdowns. |
| `./run.sh` fails on Windows | Native Command Prompt and PowerShell do not execute `.sh` scripts. Use Git Bash or follow **Option B: Manual Step-by-Step Setup** in Quick Start. |

## Sources
- RetroSheet Spreadsheets Repositories: [Link](https://www.retrosheet.org/downloads/csvdownloads.html)
- MLB Park Data: [Link](https://www.retrosheet.org/downloads/csvparks.html)
- RetroSheet Data Legend: [Link](https://www.retrosheet.org/downloads/csvcontents.html)

## Team
CS 514 team project by:
- **Grant Trager:** data collection and cleaning, database design, queries, simulator, benchmark
- **Kyle Kline:** Dash dashboard & simulator UI integration
- **Rodolfo Baza Carrillo:** project website
- **Jimmy Ly:** website content, design support