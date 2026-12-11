# Pokémon Shiny Hunting Analytics

Data tools behind my personal shiny living-dex tracker (1,100+ of 1,362 forms collected).

## Odds Analysis (`shiny_odds.py`)

Each encounter is an independent trial with probability p = 1/odds, so the number of encounters until the first shiny follows a geometric distribution. The script uses that to show how many encounters it takes to reach a 50%, 75%, 90%, or 99% chance of finding a shiny across hunting methods.

**Key finding:** the median full-odds hunt (1/4096) takes about 2,839 encounters, roughly 31% fewer than the 4,096 average. That's why most hunts end "early" while a few run very long.

![Shiny odds chart](shiny_odds.png)

## Pokédex Scraper (`scrape_pokedex.py`)

Scrapes national and regional Pokédex lists into CSV files that serve as the master list for the tracker.

- Polite delay between requests
- Validates the result, so a change to the site's layout fails loudly instead of writing an empty file

## Run It

```bash
pip install -r requirements.txt
python shiny_odds.py        # prints tables and saves shiny_odds.png
python scrape_pokedex.py    # writes the Pokédex CSVs
```

**Stack:** Python, NumPy, pandas, matplotlib, requests, BeautifulSoup
